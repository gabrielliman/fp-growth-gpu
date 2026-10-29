#pragma once
// Ordenação de sequências de comprimento variável por radix sort em rodadas
// (usada na saída canônica, mine.cu, e na ordenação das transações da
// construção, build_tree.cu).
//
// Rodada r: cada elemento ainda ativo ganha uma chave de 128 bits (hi, lo) com
// a r-ésima janela da sua sequência, numa codificação em que a ordem das
// chaves é a ordem das sequências (o que vem depois do fim é zero, menor que
// qualquer valor de verdade). Rodada 0: radix sort de todos pela chave.
// Rodadas seguintes: só os elementos que empatam com um vizinho e ainda têm
// sequência depois da janela, ordenados por (grupo de empate, chave); cada
// grupo ocupa posições contíguas, então a ordem dentro do conjunto ativo volta
// para as mesmas posições. Elementos que empatam e terminaram na janela são
// iguais e ficam como estão.

#include <cstdint>
#include <stdexcept>

#include <cub/device/device_radix_sort.cuh>
#include <thrust/count.h>
#include <thrust/copy.h>
#include <thrust/functional.h>
#include <thrust/gather.h>
#include <thrust/iterator/permutation_iterator.h>
#include <thrust/scan.h>
#include <thrust/scatter.h>
#include <thrust/sequence.h>
#include <thrust/sort.h>

#include "gpu/gpu.cuh"

namespace fpg {
namespace gpu {
namespace segsort {

// Radix sort estável de (chave, valor) do CUB, com memória temporária do pool.
template <typename K>
void sort_pairs(dvec<K>& keys, dvec<K>& keys_tmp, dvec<int32_t>& vals, dvec<int32_t>& vals_out, int64_t m) {
    size_t tb = 0;
    CUDA_CHECK(cub::DeviceRadixSort::SortPairs(nullptr, tb, raw(keys), raw(keys_tmp), raw(vals), raw(vals_out),
                                               int(m)));
    dvec<char> tmp(tb);
    CUDA_CHECK(cub::DeviceRadixSort::SortPairs(raw(tmp), tb, raw(keys), raw(keys_tmp), raw(vals), raw(vals_out),
                                               int(m)));
}

// key(r, id, hi, lo) devolve a chave da janela r do elemento id e se a
// sequência continua depois dela. Elementos que empatam na janela e não
// continuam saem do conjunto ativo na ordem em que estão, então uma sequência
// que termina no fim da janela só pode dizer que não continua se nenhuma outra
// puder ter a mesma janela e continuar (a saída canônica garante isso com o
// '\n' no fim de cada linha); senão ela deve continuar, e a rodada seguinte
// (chave 0) a põe antes das mais longas.
template <class Key>
__global__ void key_kernel(Key key, const int32_t* idx, const int32_t* pos, int64_t m, int32_t r, uint64_t* hi,
                           uint64_t* lo, uint8_t* more) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < m; j += int64_t(gridDim.x) * blockDim.x)
        more[j] = key(r, idx[pos[j]], hi[j], lo[j]);
}

// Depois de ordenar o conjunto ativo por (grupo, hi, lo): tie[j] = 1 se o
// elemento empata com um vizinho e continua depois da janela (fica ativo), e
// head[j] = pos[j] se ele começa um grupo novo (-1 senão; um scan de máximo
// propaga o id do grupo, que é a posição do seu primeiro elemento).
__global__ inline void tie_kernel(const uint32_t* grp, const uint64_t* hi, const uint64_t* lo, const uint8_t* more,
                                  const int32_t* pos, int64_t m, uint8_t* tie, int32_t* head) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < m; j += int64_t(gridDim.x) * blockDim.x) {
        const bool prev = j > 0 && grp[j] == grp[j - 1] && hi[j] == hi[j - 1] && lo[j] == lo[j - 1];
        const bool next = j + 1 < m && grp[j] == grp[j + 1] && hi[j] == hi[j + 1] && lo[j] == lo[j + 1];
        tie[j] = (prev || next) && more[j];
        head[j] = prev ? -1 : pos[j];
    }
}

// Comparação de dois elementos do conjunto ativo (índices j do conjunto) por
// (grupo, sequência a partir da janela r), janela a janela com a própria chave.
template <class Key>
struct TailLess {
    Key key;
    const int32_t* idx;
    const int32_t* pos;
    const uint32_t* grp;
    int32_t r;
    __device__ bool operator()(int32_t a, int32_t b) const {
        if (grp[a] != grp[b]) return grp[a] < grp[b];
        const int32_t ia = idx[pos[a]], ib = idx[pos[b]];
        for (int32_t w = r;; ++w) {
            uint64_t ha, la, hb, lb;
            const bool ma = key(w, ia, ha, la), mb = key(w, ib, hb, lb);
            if (ha != hb) return ha < hb;
            if (la != lb) return la < lb;
            if (!ma || !mb) return !ma && mb;
        }
    }
};

struct NonZero8 {
    __device__ bool operator()(uint8_t x) const { return x != 0; }
};

inline int grid_of(int64_t m) {
    return int(std::max<int64_t>(1, std::min<int64_t>((m + 255) / 256, int64_t(1) << 16)));
}

}  // namespace segsort

// Ordena idx[0..n) (ids dos elementos; na entrada, qualquer permutação) pela
// ordem das sequências. Com wide = false, a chave usa só hi (lo deve ser 0) e
// economiza uma passada do radix sort. A partir da rodada kTailRound, quando
// sobram até kTail elementos ativos, eles são terminados por um merge sort
// com comparação (TailLess): sequências longas e repetidas (kosarak
// replicado) custariam centenas de rodadas de poucos elementos, cada uma com
// ~0,1 ms de lançamentos. Devolve o número de rodadas.
template <class Key>
int refine_sort(dvec<int32_t>& idx, int64_t n, Key key, bool wide, int max_rounds) {
    using namespace segsort;
    if (n >= INT32_MAX) throw std::runtime_error("refine_sort: elementos demais");
    dvec<int32_t> pos(n);
    thrust::sequence(exec(), pos.begin(), pos.end());
    dvec<uint32_t> grp(n, 0);
    int64_t m = n;
    int r = 0;
    // Medidos na etapa 4.1 (NOTES): começar antes da rodada 4 custa ~0,3 ms
    // fixos do merge sort em bases pequenas (chess); acima de 2^18 elementos
    // ativos o merge sort com comparação perde para as rodadas (accidents).
    constexpr int kTailRound = 4;
    constexpr int64_t kTail = int64_t(1) << 18;
    for (; m > 1; ++r) {
        if (r > max_rounds) throw std::logic_error("refine_sort: rodadas demais");
        if (r >= kTailRound && m <= kTail) {
            dvec<int32_t> v(m), ids(m);
            thrust::sequence(exec(), v.begin(), v.end());
            thrust::sort(exec(), v.begin(), v.end(), TailLess<Key>{key, raw(idx), raw(pos), raw(grp), r});
            thrust::gather(exec(), v.begin(), v.end(), thrust::make_permutation_iterator(idx.begin(), pos.begin()),
                           ids.begin());
            thrust::scatter(exec(), ids.begin(), ids.end(), pos.begin(), idx.begin());
            return r + 1;
        }
        const int grid = grid_of(m);
        dvec<uint64_t> hi(m), lo(m), k64(m), k64b(m);
        dvec<uint8_t> more(m);
        key_kernel<<<grid, 256>>>(key, raw(idx), raw(pos), m, r, raw(hi), raw(lo), raw(more));
        CUDA_CHECK_KERNEL();
        // LSD: lo, depois hi, depois o grupo (radix sort estável).
        dvec<int32_t> v(m), v2(m);
        thrust::sequence(exec(), v.begin(), v.end());
        if (wide) {
            sort_pairs(lo, k64, v, v2, m);
            thrust::gather(exec(), v2.begin(), v2.end(), hi.begin(), k64.begin());
            sort_pairs(k64, k64b, v2, v, m);
        } else {
            thrust::copy(exec(), hi.begin(), hi.end(), k64.begin());
            sort_pairs(k64, k64b, v, v2, m);
            v.swap(v2);
        }
        if (r > 0) {
            dvec<uint32_t> g(m), g2(m);
            thrust::gather(exec(), v.begin(), v.end(), grp.begin(), g.begin());
            sort_pairs(g, g2, v, v2, m);
            v.swap(v2);
        }
        // Elementos do conjunto ativo na nova ordem, de volta às mesmas posições.
        dvec<int32_t> ids(m);
        thrust::gather(exec(), v.begin(), v.end(), thrust::make_permutation_iterator(idx.begin(), pos.begin()),
                       ids.begin());
        thrust::scatter(exec(), ids.begin(), ids.end(), pos.begin(), idx.begin());
        // Chaves na nova ordem, para achar os empates e os grupos.
        dvec<uint64_t> shi(m), slo(m);
        dvec<uint32_t> sg(m);
        dvec<uint8_t> smore(m);
        thrust::gather(exec(), v.begin(), v.end(), hi.begin(), shi.begin());
        thrust::gather(exec(), v.begin(), v.end(), lo.begin(), slo.begin());
        thrust::gather(exec(), v.begin(), v.end(), grp.begin(), sg.begin());
        thrust::gather(exec(), v.begin(), v.end(), more.begin(), smore.begin());
        dvec<uint8_t> tie(m);
        dvec<int32_t> head(m);
        tie_kernel<<<grid, 256>>>(raw(sg), raw(shi), raw(slo), raw(smore), raw(pos), m, raw(tie), raw(head));
        CUDA_CHECK_KERNEL();
        thrust::inclusive_scan(exec(), head.begin(), head.end(), head.begin(), thrust::maximum<int32_t>());
        const int64_t m2 = thrust::count(exec(), tie.begin(), tie.end(), uint8_t(1));
        dvec<int32_t> pos2(m2);
        dvec<uint32_t> grp2(m2);
        thrust::copy_if(exec(), pos.begin(), pos.end(), tie.begin(), pos2.begin(), NonZero8{});
        thrust::copy_if(exec(), head.begin(), head.end(), tie.begin(), grp2.begin(), NonZero8{});
        pos.swap(pos2);
        grp.swap(grp2);
        m = m2;
    }
    return r;
}

}  // namespace gpu
}  // namespace fpg
