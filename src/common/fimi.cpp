#include "common/fimi.hpp"

#include "common/timer.hpp"

#include <fcntl.h>
#include <sys/mman.h>
#include <unistd.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <exception>
#include <functional>
#include <new>
#include <stdexcept>
#include <thread>

namespace fpg {

namespace {

// Linhas que começam em [begin, end) de buf (podem terminar depois de end).
void parse_lines(const char* buf, size_t size, size_t begin, size_t end, const std::string& path, FimiPart& out) {
    size_t p = begin;
    if (p > 0)
        while (p < size && buf[p - 1] != '\n') ++p;  // primeiro início de linha >= begin
    out.items.reserve((std::min(end, size) - std::min(p, end)) / 3);
    while (p < end && p < size) {
        const size_t first = out.items.size();
        bool content = false;
        int64_t cur = -1;
        size_t i = p;
        for (; i < size; ++i) {
            const char c = buf[i];
            if (c >= '0' && c <= '9') {
                cur = (cur < 0 ? 0 : cur * 10) + (c - '0');
                if (cur > INT32_MAX) throw std::runtime_error("item fora do intervalo int32");
                content = true;
            } else {
                if (cur >= 0) {
                    out.items.push_back(static_cast<int32_t>(cur));
                    cur = -1;
                }
                if (c == '\n') break;
                if (c != ' ' && c != '\t' && c != '\r') throw std::runtime_error("caractere inválido em " + path);
            }
        }
        if (cur >= 0) out.items.push_back(static_cast<int32_t>(cur));
        // A última linha sem '\n' só vira transação se tiver conteúdo.
        if (i < size || content) {
            auto b = out.items.begin() + static_cast<std::ptrdiff_t>(first);
            std::sort(b, out.items.end());
            out.items.erase(std::unique(b, out.items.end()), out.items.end());
            out.lens.push_back(static_cast<int32_t>(out.items.size() - first));
        }
        p = i + 1;
    }
}

}  // namespace

void* huge_alloc(size_t bytes) {
    void* p = ::mmap(nullptr, bytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (p == MAP_FAILED) throw std::bad_alloc();
    ::madvise(p, bytes, MADV_HUGEPAGE);
    return p;
}

void huge_free(void* p, size_t bytes) noexcept { ::munmap(p, bytes); }

int read_threads() {
    if (const char* e = std::getenv("FPG_READ_THREADS")) return std::max(1, std::atoi(e));
    return std::max(1u, std::thread::hardware_concurrency());
}

std::vector<FimiPart> read_fimi_parts(const std::string& path, int threads, size_t min_chunk,
                                      const std::function<void(int, const FimiPart&)>& on_part) {
    // FPG_READ_PROFILE=1 imprime o tempo de cada fase da leitura no stderr.
    const bool prof = std::getenv("FPG_READ_PROFILE") != nullptr;
    CpuTimer tp;
    const int fd = ::open(path.c_str(), O_RDONLY);
    if (fd < 0) throw std::runtime_error("não foi possível abrir " + path);
    const off_t end_off = ::lseek(fd, 0, SEEK_END);
    const size_t size = end_off > 0 ? size_t(end_off) : 0;
    if (threads <= 0) threads = read_threads();
    const size_t by_size = std::max<size_t>(1, size / std::max<size_t>(1, min_chunk));
    const int n = static_cast<int>(std::min<size_t>(size_t(threads), by_size));
    auto bound = [&](int t) { return size * size_t(t) / size_t(n); };

    // Fase 1: o arquivo é mapeado na memória (sem cópia); as faltas de página
    // acontecem nas threads da fase 2, cada uma no seu pedaço.
    const char* buf = nullptr;
    if (size > 0) {
        void* m = ::mmap(nullptr, size, PROT_READ, MAP_PRIVATE, fd, 0);
        if (m == MAP_FAILED) {
            ::close(fd);
            throw std::runtime_error("erro lendo " + path);
        }
        buf = static_cast<const char*>(m);
    }
    ::close(fd);
    // Desfaz o mapeamento em qualquer saída (inclusive com exceção).
    std::unique_ptr<const char, std::function<void(const char*)>> mapping(
        buf, [size](const char* b) { if (b) ::munmap(const_cast<char*>(b), size); });
    if (prof) std::fprintf(stderr, "[leitura] %d threads: arquivo %.1f ms\n", n, tp.ms()), tp.reset();

    // Fase 2: interpretação das linhas que começam em cada pedaço.
    std::vector<FimiPart> parts(static_cast<size_t>(n));
    std::vector<std::exception_ptr> errors(static_cast<size_t>(n));
    {
        auto work = [&](int t) {
            try {
                parse_lines(buf, size, bound(t), t + 1 == n ? size : bound(t + 1), path, parts[size_t(t)]);
                if (on_part) on_part(t, parts[size_t(t)]);
            } catch (...) {
                errors[size_t(t)] = std::current_exception();
            }
        };
        std::vector<std::thread> pool;
        for (int t = 1; t < n; ++t) pool.emplace_back(work, t);
        work(0);
        for (auto& th : pool) th.join();
    }
    // O erro da primeira parte com erro é o primeiro erro do arquivo.
    for (auto& e : errors)
        if (e) std::rethrow_exception(e);
    if (prof) std::fprintf(stderr, "[leitura] interpretacao %.1f ms\n", tp.ms());
    return parts;
}

Csr read_fimi(const std::string& path, int threads, size_t min_chunk) {
    std::vector<FimiPart> parts = read_fimi_parts(path, threads, min_chunk);
    const bool prof = std::getenv("FPG_READ_PROFILE") != nullptr;
    CpuTimer tp;
    const int n = static_cast<int>(parts.size());

    // Fase 3: junta as partes (prefix sum dos tamanhos, cópias em paralelo).
    std::vector<size_t> item_base(size_t(n) + 1, 0), tx_base(size_t(n) + 1, 0);
    for (int t = 0; t < n; ++t) {
        item_base[size_t(t) + 1] = item_base[size_t(t)] + parts[size_t(t)].items.size();
        tx_base[size_t(t) + 1] = tx_base[size_t(t)] + parts[size_t(t)].lens.size();
    }
    if (item_base[size_t(n)] > size_t(INT32_MAX)) throw std::runtime_error("base grande demais para offsets int32");
    Csr db;
    if (n == 1) {
        // Uma parte só: ela já é o resultado.
        db.items = std::move(parts[0].items);
        db.offsets.resize(tx_base[1] + 1);
        int32_t off = 0;
        for (size_t k = 0; k < parts[0].lens.size(); ++k) db.offsets[k + 1] = off += parts[0].lens[k];
        if (prof) std::fprintf(stderr, "[leitura] juncao %.1f ms\n", tp.ms());
        return db;
    }
    db.items.resize(item_base[size_t(n)]);
    db.offsets.resize(tx_base[size_t(n)] + 1);
    db.offsets[0] = 0;
    if (prof) std::fprintf(stderr, "[leitura] alocacao %.1f ms\n", tp.ms()), tp.reset();
    {
        auto merge = [&](int t) {
            FimiPart& part = parts[size_t(t)];
            std::copy(part.items.begin(), part.items.end(), db.items.begin() + static_cast<std::ptrdiff_t>(item_base[size_t(t)]));
            int32_t off = static_cast<int32_t>(item_base[size_t(t)]);
            int32_t* o = db.offsets.data() + tx_base[size_t(t)] + 1;
            for (int32_t len : part.lens) *o++ = off += len;
            part = FimiPart();
        };
        std::vector<std::thread> pool;
        for (int t = 1; t < n; ++t) pool.emplace_back(merge, t);
        merge(0);
        for (auto& th : pool) th.join();
    }
    if (prof) std::fprintf(stderr, "[leitura] juncao %.1f ms\n", tp.ms());
    return db;
}

Csr read_fimi_seq(const std::string& path) {
    FILE* f = std::fopen(path.c_str(), "rb");
    if (!f) throw std::runtime_error("não foi possível abrir " + path);
    std::vector<char> buf;
    std::fseek(f, 0, SEEK_END);
    long size = std::ftell(f);
    std::fseek(f, 0, SEEK_SET);
    buf.resize(size > 0 ? size_t(size) : 0);
    if (size > 0 && std::fread(buf.data(), 1, buf.size(), f) != buf.size()) {
        std::fclose(f);
        throw std::runtime_error("erro lendo " + path);
    }
    std::fclose(f);

    Csr db;
    db.items.reserve(buf.size() / 3);
    bool line_has_content = false;
    int64_t cur = -1;  // inteiro sendo lido (-1 = nenhum)
    auto flush_tx = [&]() {
        auto b = db.items.begin() + db.offsets.back();
        std::sort(b, db.items.end());
        db.items.erase(std::unique(b, db.items.end()), db.items.end());
        db.offsets.push_back(static_cast<int32_t>(db.items.size()));
    };
    for (size_t i = 0; i <= buf.size(); ++i) {
        char c = i < buf.size() ? buf[i] : '\n';
        if (c >= '0' && c <= '9') {
            cur = (cur < 0 ? 0 : cur * 10) + (c - '0');
            line_has_content = true;
        } else {
            if (cur >= 0) {
                if (cur > INT32_MAX) throw std::runtime_error("item fora do intervalo int32");
                db.items.push_back(static_cast<int32_t>(cur));
                cur = -1;
            }
            if (c == '\n') {
                // A última linha sem '\n' só vira transação se tiver conteúdo.
                if (i < buf.size() || line_has_content) flush_tx();
                line_has_content = false;
            } else if (c != ' ' && c != '\t' && c != '\r') {
                throw std::runtime_error("caractere inválido em " + path);
            }
        }
    }
    if (db.items.size() > size_t(INT32_MAX)) throw std::runtime_error("base grande demais para offsets int32");
    return db;
}

DatasetStats compute_stats(const Csr& db) {
    DatasetStats s;
    s.n_transactions = db.n_transactions();
    s.total_items = static_cast<int64_t>(db.items.size());
    for (int32_t x : db.items) s.max_item_id = std::max(s.max_item_id, x);
    std::vector<char> seen(size_t(s.max_item_id + 1), 0);
    for (int32_t x : db.items) seen[x] = 1;
    for (char c : seen) s.n_distinct_items += c;
    for (int32_t t = 0; t < db.n_transactions(); ++t) s.max_len = std::max<int64_t>(s.max_len, db.len(t));
    return s;
}

int32_t minsup_count(double minsup, int64_t n_transactions) {
    double v = std::ceil(minsup * double(n_transactions) - 1e-9);
    return static_cast<int32_t>(std::max(1.0, v));
}

std::string dataset_name(const std::string& path) {
    size_t slash = path.find_last_of('/');
    std::string base = slash == std::string::npos ? path : path.substr(slash + 1);
    size_t dot = base.find_last_of('.');
    return dot == std::string::npos ? base : base.substr(0, dot);
}

}  // namespace fpg
