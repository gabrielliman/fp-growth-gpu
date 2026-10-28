#pragma once
// Resumo da saída independente da ordem (modo --no-output, etapa 2.1 do plano).
//
// Em vez de guardar e escrever os itemsets, cada implementação acumula
//   n        número de itemsets
//   sum_sup  soma dos suportes
//   hash     soma (módulo 2^64) de set_hash(itemset)
// Os três são somas, então não dependem da ordem em que os itemsets aparecem nem
// de como o trabalho é dividido entre threads ou blocos. O hash de um itemset
// combina os ids originais por soma de item_mix (também independente da ordem
// dos itens), o tamanho e o suporte. Duas saídas diferentes só dão o mesmo
// resumo por colisão de 64 bits.
//
// Usado no host (fpg_seq, fpg_omp, fpg_canon) e na GPU (mine.cu).

#include <cstdint>
#include <cstdio>

#ifdef __CUDACC__
#define FPG_HD __host__ __device__
#else
#define FPG_HD
#endif

namespace fpg {

// Finalizador do splitmix64.
FPG_HD inline uint64_t mix64(uint64_t x) {
    x += 0x9E3779B97F4A7C15ull;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBull;
    return x ^ (x >> 31);
}

FPG_HD inline uint64_t item_mix(int32_t id) { return mix64(uint64_t(uint32_t(id)) ^ 0xA0761D6478BD642Full); }

// item_sum = soma de item_mix(id) sobre os itens do itemset.
FPG_HD inline uint64_t set_hash(uint64_t item_sum, int32_t len, int32_t sup) {
    return mix64(item_sum ^ mix64((uint64_t(uint32_t(sup)) << 32) | uint32_t(len)));
}

struct OutputSummary {
    uint64_t n = 0, sum_sup = 0, hash = 0;

    FPG_HD void add_set(uint64_t item_sum, int32_t len, int32_t sup) {
        ++n;
        sum_sup += uint64_t(uint32_t(sup));
        hash += set_hash(item_sum, len, sup);
    }
    // ids: ids originais (qualquer ordem).
    FPG_HD void add(const int32_t* ids, int32_t len, int32_t sup) {
        uint64_t s = 0;
        for (int32_t k = 0; k < len; ++k) s += item_mix(ids[k]);
        add_set(s, len, sup);
    }
    FPG_HD void merge(const OutputSummary& o) {
        n += o.n;
        sum_sup += o.sum_sup;
        hash += o.hash;
    }
    bool operator==(const OutputSummary& o) const { return n == o.n && sum_sup == o.sum_sup && hash == o.hash; }

    // Formato chave=valor do stderr (lido pelo bench.py).
    void print(FILE* f) const {
        std::fprintf(f, " soma_suportes=%llu hash_saida=%016llx", (unsigned long long)sum_sup,
                     (unsigned long long)hash);
    }
};

}  // namespace fpg
