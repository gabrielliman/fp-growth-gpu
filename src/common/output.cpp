#include "common/output.hpp"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include "common/timer.hpp"
#include <stdexcept>
#include <thread>

namespace fpg {

std::vector<std::string> to_canonical_lines(const ItemsetList& sets, const std::vector<int32_t>& rank_to_id) {
    std::vector<std::string> lines(sets.size());
    std::vector<int32_t> tmp;
    char num[16];
    for (size_t s = 0; s < sets.size(); ++s) {
        tmp.assign(sets.items.begin() + sets.offsets[s], sets.items.begin() + sets.offsets[s + 1]);
        if (!rank_to_id.empty())
            for (int32_t& x : tmp) x = rank_to_id[x];
        std::sort(tmp.begin(), tmp.end());
        std::string& line = lines[s];
        for (size_t i = 0; i < tmp.size(); ++i) {
            int n = std::snprintf(num, sizeof num, i ? " %d" : "%d", tmp[i]);
            line.append(num, n);
        }
        int n = std::snprintf(num, sizeof num, " (%d)", sets.support[s]);
        line.append(num, n);
    }
    std::sort(lines.begin(), lines.end());
    return lines;
}

void write_lines(const std::string& path, const std::vector<std::string>& lines) {
    FILE* f = std::fopen(path.c_str(), "wb");
    if (!f) throw std::runtime_error("não foi possível escrever " + path);
    std::vector<char> buf(1 << 20);
    std::setvbuf(f, buf.data(), _IOFBF, buf.size());
    for (const auto& l : lines) {
        std::fwrite(l.data(), 1, l.size(), f);
        std::fputc('\n', f);
    }
    std::fclose(f);
}

namespace {

// Acrescenta o inteiro não negativo x em decimal a buf.
inline void append_uint(std::vector<char>& buf, uint32_t x) {
    char tmp[12];
    int n = 0;
    do {
        tmp[n++] = char('0' + x % 10);
        x /= 10;
    } while (x);
    while (n) buf.push_back(tmp[--n]);
}

struct LineKey {
    uint64_t key;   // primeiros 8 bytes da linha, big-endian (depois do '\n', zeros)
    const char* p;  // início da linha (termina em '\n')
};

// '\n' é menor que qualquer caractere de uma linha, então comparar até o '\n'
// dá a mesma ordem de bytes que comparar as linhas sem ele; e zerar o que vem
// depois do '\n' na chave mantém essa ordem.
inline bool line_less(const char* p, const char* q) {
    while (*p == *q && *p != '\n') ++p, ++q;
    return uint8_t(*p) < uint8_t(*q);
}

inline bool key_less(const LineKey& x, const LineKey& y) {
    if (x.key != y.key) return x.key < y.key;
    return line_less(x.p, y.p);
}

template <class F>
void parallel_for(int n, F&& f) {
    if (n == 1) return f(0);
    std::vector<std::thread> pool;
    for (int t = 1; t < n; ++t) pool.emplace_back(f, t);
    f(0);
    for (auto& th : pool) th.join();
}

// Formata os itemsets [lo, hi) de `sets` em buf, uma linha "i1 i2 ... (sup)\n"
// por itemset. Canônica: ids em ordem crescente, e keys[s] recebe a chave e o
// início da linha s. Senão, itens na ordem em que estão.
void format_range(const ItemsetList& sets, const std::vector<int32_t>& rank_to_id, size_t lo, size_t hi,
                  bool canonical, std::vector<char>& buf, LineKey* keys) {
    buf.clear();
    buf.reserve(size_t(sets.offsets[hi] - sets.offsets[lo]) * 6 + (hi - lo) * 10);
    std::vector<uint64_t> start(canonical ? hi - lo : 0);
    std::vector<int32_t> tmp;
    for (size_t s = lo; s < hi; ++s) {
        if (canonical) start[s - lo] = buf.size();
        tmp.assign(sets.items.begin() + sets.offsets[s], sets.items.begin() + sets.offsets[s + 1]);
        if (!rank_to_id.empty())
            for (int32_t& x : tmp) x = rank_to_id[x];
        if (canonical) std::sort(tmp.begin(), tmp.end());
        for (size_t i = 0; i < tmp.size(); ++i) {
            if (i) buf.push_back(' ');
            append_uint(buf, uint32_t(tmp[i]));
        }
        buf.push_back(' ');
        buf.push_back('(');
        append_uint(buf, uint32_t(sets.support[s]));
        buf.push_back(')');
        buf.push_back('\n');
    }
    if (!canonical) return;
    // Só agora o buffer não cresce mais: ponteiros e chaves.
    for (size_t s = lo; s < hi; ++s) {
        const char* p = buf.data() + start[s - lo];
        uint64_t key = 0;
        bool ended = false;
        for (int b = 0; b < 8; ++b) {
            uint64_t c = 0;
            if (!ended) {
                c = uint8_t(p[b]);
                ended = p[b] == '\n';
            }
            key = (key << 8) | c;
        }
        keys[s] = LineKey{key, p};
    }
}

// Texto formatado de `sets` no host: o próprio `text` ou, se ele está na GPU,
// uma cópia em `hold`.
std::pair<const char*, size_t> host_text(const ItemsetList& sets, std::unique_ptr<char[]>& hold) {
    if (!sets.device_text) return {sets.text.data(), sets.text.size()};
    const size_t n = sets.device_text->bytes();
    hold.reset(new char[std::max<size_t>(n, 1)]);
    sets.device_text->fetch(hold.get());
    return {hold.get(), n};
}

}  // namespace

int write_threads() {
    if (const char* e = std::getenv("FPG_WRITE_THREADS")) return std::max(1, std::atoi(e));
    return std::max(1u, std::thread::hardware_concurrency());
}

void write_canonical(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id) {
    if (sets.n_text && !sets.text_sorted)
        throw std::logic_error("write_canonical: saída em qualquer ordem só vai para write_any");
    // FPG_WRITE_PROFILE=1 imprime o tempo de cada fase da escrita no stderr.
    const bool prof = std::getenv("FPG_WRITE_PROFILE") != nullptr;
    CpuTimer tp;
    // Formatação e ordenação em paralelo (etapa 3.2, passo 2): T faixas de
    // itemsets, cada uma formatada no seu buffer e ordenada por uma thread;
    // depois, fusões das faixas duas a duas, em paralelo, até sobrar uma.
    const size_t n = sets.size();
    const int T = int(std::max<size_t>(1, std::min<size_t>(size_t(write_threads()), n / 16384)));
    std::vector<size_t> b(T + 1);
    for (int t = 0; t <= T; ++t) b[t] = n * size_t(t) / size_t(T);
    std::vector<std::vector<char>> bufs(T);
    std::vector<LineKey> lines(n), other(T > 1 ? n : 0);
    parallel_for(T, [&](int t) { format_range(sets, rank_to_id, b[t], b[t + 1], true, bufs[t], lines.data()); });
    if (prof) std::fprintf(stderr, "[escrita] formatacao %.1f ms (%d threads)\n", tp.ms(), T), tp.reset();
    parallel_for(T, [&](int t) { std::sort(lines.begin() + b[t], lines.begin() + b[t + 1], key_less); });
    for (size_t w = 1; w < size_t(T); w *= 2) {
        std::vector<size_t> pairs;
        for (size_t t = 0; t < size_t(T); t += 2 * w) pairs.push_back(t);
        parallel_for(int(pairs.size()), [&](int k) {
            const size_t t = pairs[k], m = std::min<size_t>(t + w, T), e = std::min<size_t>(t + 2 * w, T);
            std::merge(lines.begin() + b[t], lines.begin() + b[m], lines.begin() + b[m], lines.begin() + b[e],
                       other.begin() + b[t], key_less);
        });
        lines.swap(other);
    }
    if (prof) std::fprintf(stderr, "[escrita] ordenacao %.1f ms\n", tp.ms()), tp.reset();
    FILE* f = std::fopen(path.c_str(), "wb");
    if (!f) throw std::runtime_error("não foi possível escrever " + path);
    // Buffer de E/S sem zerar: um std::vector de 4 MB zerado (e as faltas de
    // página) custava ~1,5 ms por execução, visível nas saídas pequenas.
    std::unique_ptr<char[]> io(new char[size_t(1) << 22]);
    std::setvbuf(f, io.get(), _IOFBF, size_t(1) << 22);
    if (sets.device_text && lines.empty()) {
        // Saída canônica da GPU sem nada do host: grava direto da GPU.
        sets.device_text->write(f);
        if (std::fclose(f) != 0) throw std::runtime_error("erro ao escrever " + path);
        if (prof) std::fprintf(stderr, "[escrita] gravacao (da GPU) %.1f ms\n", tp.ms());
        return;
    }
    // Intercala com o texto já ordenado (vazio, a não ser na saída canônica da GPU).
    std::unique_ptr<char[]> hold;
    const auto [t0, tn] = host_text(sets, hold);
    const char* t = t0;
    const char* t_end = t0 + tn;
    for (const LineKey& l : lines) {
        const char* e = std::strchr(l.p, '\n');
        while (t < t_end && line_less(t, l.p)) {
            const char* te = static_cast<const char*>(std::memchr(t, '\n', size_t(t_end - t)));
            std::fwrite(t, 1, size_t(te - t) + 1, f);
            t = te + 1;
        }
        std::fwrite(l.p, 1, size_t(e - l.p) + 1, f);
    }
    if (t < t_end) std::fwrite(t, 1, size_t(t_end - t), f);
    if (std::fclose(f) != 0) throw std::runtime_error("erro ao escrever " + path);
    if (prof) std::fprintf(stderr, "[escrita] gravacao %.1f ms\n", tp.ms());
}

void write_any(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id) {
    const bool prof = std::getenv("FPG_WRITE_PROFILE") != nullptr;
    CpuTimer tp;
    FILE* f = std::fopen(path.c_str(), "wb");
    if (!f) throw std::runtime_error("não foi possível escrever " + path);
    // Blocos de até 256 k itemsets por thread, formatados em paralelo e gravados
    // em ordem: sem buffer do tamanho da saída.
    const size_t n = sets.size();
    const int T = write_threads();
    const size_t per = size_t(1) << 18, block = per * size_t(T);
    std::vector<std::vector<char>> bufs(T);
    for (size_t lo = 0; lo < n; lo += block) {
        const size_t hi = std::min(n, lo + block);
        const int k = int((hi - lo + per - 1) / per);
        parallel_for(k, [&](int t) {
            format_range(sets, rank_to_id, lo + size_t(t) * per, std::min(hi, lo + size_t(t + 1) * per), false,
                         bufs[t], nullptr);
        });
        for (int t = 0; t < k; ++t) std::fwrite(bufs[t].data(), 1, bufs[t].size(), f);
    }
    if (prof) std::fprintf(stderr, "[escrita] csr: formatacao + gravacao %.1f ms\n", tp.ms()), tp.reset();
    if (sets.device_text) sets.device_text->write(f);
    else if (!sets.text.empty()) std::fwrite(sets.text.data(), 1, sets.text.size(), f);
    if (std::fclose(f) != 0) throw std::runtime_error("erro ao escrever " + path);
    if (prof) std::fprintf(stderr, "[escrita] texto pronto: gravacao %.1f ms\n", tp.ms());
}

std::vector<std::string> to_canonical_lines_all(const ItemsetList& sets, const std::vector<int32_t>& rank_to_id) {
    ItemsetList csr;
    csr.items = sets.items;
    csr.offsets = sets.offsets;
    csr.support = sets.support;
    std::vector<std::string> lines = to_canonical_lines(csr, rank_to_id);
    if (sets.n_text) {
        ItemsetList t;
        ItemsetTextParser parser;
        std::unique_ptr<char[]> hold;
        const auto [p, n] = host_text(sets, hold);
        parser.feed(p, n, [&](const int32_t* it, int len, int32_t sup) { t.add(it, len, sup); });
        parser.finish();
        if (t.size() != sets.n_text) throw std::runtime_error("texto da saída com número de linhas errado");
        std::vector<std::string> more = to_canonical_lines(t, {});
        lines.insert(lines.end(), more.begin(), more.end());
        std::sort(lines.begin(), lines.end());
    }
    return lines;
}

}  // namespace fpg
