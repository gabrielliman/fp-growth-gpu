#include "common/output.hpp"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include "common/timer.hpp"
#include <stdexcept>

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
    uint64_t key;    // primeiros 8 bytes da linha, big-endian (depois do '\n', zeros)
    uint64_t start;  // posição da linha no buffer
};

}  // namespace

void write_canonical(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id) {
    if (sets.n_text) throw std::logic_error("write_canonical: saída já formatada só vai para write_any");
    // FPG_WRITE_PROFILE=1 imprime o tempo de cada fase da escrita no stderr.
    const bool prof = std::getenv("FPG_WRITE_PROFILE") != nullptr;
    CpuTimer tp;
    std::vector<char> buf;
    buf.reserve(sets.items.size() * 6 + sets.size() * 10);
    std::vector<LineKey> lines(sets.size());
    std::vector<int32_t> tmp;
    for (size_t s = 0; s < sets.size(); ++s) {
        const uint64_t start = buf.size();
        tmp.assign(sets.items.begin() + sets.offsets[s], sets.items.begin() + sets.offsets[s + 1]);
        if (!rank_to_id.empty())
            for (int32_t& x : tmp) x = rank_to_id[x];
        std::sort(tmp.begin(), tmp.end());
        for (size_t i = 0; i < tmp.size(); ++i) {
            if (i) buf.push_back(' ');
            append_uint(buf, uint32_t(tmp[i]));
        }
        buf.push_back(' ');
        buf.push_back('(');
        append_uint(buf, uint32_t(sets.support[s]));
        buf.push_back(')');
        buf.push_back('\n');
        uint64_t key = 0;
        for (int b = 0; b < 8; ++b) {
            uint64_t c = 0;
            if (start + b < buf.size() && (b == 0 || buf[start + b - 1] != '\n')) c = uint8_t(buf[start + b]);
            key = (key << 8) | c;
        }
        lines[s] = LineKey{key, start};
    }
    if (prof) std::fprintf(stderr, "[escrita] formatacao %.1f ms\n", tp.ms()), tp.reset();
    // '\n' é menor que qualquer caractere de uma linha, então comparar até o
    // '\n' dá a mesma ordem de bytes que comparar as linhas sem ele; e zerar o
    // que vem depois do '\n' na chave mantém essa ordem.
    const char* b = buf.data();
    auto less = [b](const LineKey& x, const LineKey& y) {
        if (x.key != y.key) return x.key < y.key;
        const unsigned char* p = reinterpret_cast<const unsigned char*>(b + x.start);
        const unsigned char* q = reinterpret_cast<const unsigned char*>(b + y.start);
        while (*p == *q && *p != '\n') ++p, ++q;
        return *p < *q;
    };
    if (prof && lines.size() > 1) {
        size_t inv = 0, eqk = 0;
        for (size_t i = 1; i < lines.size(); ++i) {
            inv += less(lines[i], lines[i - 1]);
            eqk += lines[i].key == lines[i - 1].key;
        }
        std::fprintf(stderr, "[escrita] pares fora de ordem %.2f %%, vizinhos com mesma chave %.1f %%\n",
                     100.0 * inv / (lines.size() - 1), 100.0 * eqk / (lines.size() - 1));
        tp.reset();
    }
    std::sort(lines.begin(), lines.end(), [b](const LineKey& x, const LineKey& y) {
        if (x.key != y.key) return x.key < y.key;
        const unsigned char* p = reinterpret_cast<const unsigned char*>(b + x.start);
        const unsigned char* q = reinterpret_cast<const unsigned char*>(b + y.start);
        while (*p == *q && *p != '\n') ++p, ++q;
        return *p < *q;
    });
    if (prof) std::fprintf(stderr, "[escrita] ordenacao %.1f ms\n", tp.ms()), tp.reset();
    FILE* f = std::fopen(path.c_str(), "wb");
    if (!f) throw std::runtime_error("não foi possível escrever " + path);
    std::vector<char> io(1 << 22);
    std::setvbuf(f, io.data(), _IOFBF, io.size());
    for (const LineKey& l : lines) {
        const char* e = static_cast<const char*>(std::memchr(b + l.start, '\n', buf.size() - l.start));
        std::fwrite(b + l.start, 1, size_t(e - (b + l.start)) + 1, f);
    }
    std::fclose(f);
    if (prof) std::fprintf(stderr, "[escrita] gravacao %.1f ms\n", tp.ms());
}

void write_any(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id) {
    const bool prof = std::getenv("FPG_WRITE_PROFILE") != nullptr;
    CpuTimer tp;
    FILE* f = std::fopen(path.c_str(), "wb");
    if (!f) throw std::runtime_error("não foi possível escrever " + path);
    // Formata em blocos de ~4 MB e grava cada bloco: sem buffer do tamanho da saída.
    constexpr size_t kFlush = size_t(1) << 22;
    std::vector<char> buf;
    buf.reserve(kFlush + 4096);
    for (size_t s = 0; s < sets.size(); ++s) {
        for (int64_t p = sets.offsets[s]; p < sets.offsets[s + 1]; ++p) {
            if (p != sets.offsets[s]) buf.push_back(' ');
            append_uint(buf, uint32_t(rank_to_id.empty() ? sets.items[p] : rank_to_id[sets.items[p]]));
        }
        buf.push_back(' ');
        buf.push_back('(');
        append_uint(buf, uint32_t(sets.support[s]));
        buf.push_back(')');
        buf.push_back('\n');
        if (buf.size() >= kFlush) {
            std::fwrite(buf.data(), 1, buf.size(), f);
            buf.clear();
        }
    }
    std::fwrite(buf.data(), 1, buf.size(), f);
    if (prof) std::fprintf(stderr, "[escrita] csr: formatacao + gravacao %.1f ms\n", tp.ms()), tp.reset();
    if (!sets.text.empty()) std::fwrite(sets.text.data(), 1, sets.text.size(), f);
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
        parser.feed(sets.text.data(), sets.text.size(), [&](const int32_t* it, int n, int32_t sup) { t.add(it, n, sup); });
        parser.finish();
        if (t.size() != sets.n_text) throw std::runtime_error("texto da saída com número de linhas errado");
        std::vector<std::string> more = to_canonical_lines(t, {});
        lines.insert(lines.end(), more.begin(), more.end());
        std::sort(lines.begin(), lines.end());
    }
    return lines;
}

}  // namespace fpg
