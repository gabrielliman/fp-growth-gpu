// PFP-growth de Jiang e Meng (ICEBE 2017) reimplementado a partir do artigo.
// Ver literatura.cuh.
//
// Escolhas onde o artigo não detalha:
// - "Hash table" dos nós já gravados no FP-array: um vetor indexado pelo nó
//   (hash perfeito), o mais barato possível.
// - Identificador de um itemset k+1 (chave do Map<key,value> do Algoritmo 3):
//   (identificador do itemset k de onde veio, item do ancestral), em 64 bits.
//   Na GPU, o Map é uma ordenação por chave seguida de redução por chave
//   (Thrust/CUB), o jeito usual de agregar por chave em GPU.
// - Os itemsets de cada nível ficam na GPU como (pai no nível anterior, item,
//   suporte) e voltam para a CPU no fim, como no artigo.

#include <algorithm>
#include <stdexcept>
#include <string>
#include <vector>

#include <thrust/copy.h>
#include <thrust/reduce.h>
#include <thrust/scan.h>
#include <thrust/sort.h>
#include <thrust/transform.h>
#include <thrust/iterator/counting_iterator.h>
#include <thrust/iterator/transform_iterator.h>

#include "baselines/literatura.cuh"
#include "gpu/gpu.cuh"

namespace fpg {
namespace baselines {

using gpu::dvec;
using gpu::exec;
using gpu::raw;

namespace {

constexpr int kT = 256;

// Número de ancestrais (sem a raiz) do nó em pos do FP-array: quantos
// candidatos a entrada gera.
__global__ void count_ancestors(const int32_t* parent, const int32_t* pos, int64_t n, int64_t* out) {
    int64_t i = int64_t(blockIdx.x) * blockDim.x + threadIdx.x;
    if (i >= n) return;
    int64_t c = 0;
    for (int32_t t = parent[pos[i]]; t != -1; t = parent[t]) ++c;
    out[i] = c;
}

// Algoritmo 2: a entrada i (itemset id, nó pos, contador cnt) gera, para cada
// ancestral t, o candidato (id, item de t) no nó t com o mesmo contador.
__global__ void gen_candidates(const int32_t* item, const int32_t* parent, const int32_t* id, const int32_t* pos,
                               const int32_t* cnt, const int64_t* off, int64_t n, int32_t n_items,
                               uint64_t* key, uint64_t* val) {
    int64_t i = int64_t(blockIdx.x) * blockDim.x + threadIdx.x;
    if (i >= n) return;
    int64_t j = off[i];
    const uint64_t base = uint64_t(id[i]) * uint64_t(n_items);
    const uint64_t c = uint32_t(cnt[i]);
    for (int32_t t = parent[pos[i]]; t != -1; t = parent[t], ++j) {
        key[j] = base + uint64_t(item[t]);
        val[j] = (uint64_t(uint32_t(t)) << 32) | c;
    }
}

struct LowCount {
    __host__ __device__ int32_t operator()(uint64_t v) const { return int32_t(v & 0xffffffffu); }
};

// Cabeça de segmento das chaves ordenadas.
__global__ void head_flags(const uint64_t* key, int64_t n, int32_t* flag) {
    int64_t i = int64_t(blockIdx.x) * blockDim.x + threadIdx.x;
    if (i < n) flag[i] = (i == 0 || key[i] != key[i - 1]) ? 1 : 0;
}

// Itemsets frequentes do nível: para cada chave única frequente u, grava
// (pai, item, suporte) na posição newid[u].
__global__ void emit_level(const uint64_t* ukey, const int32_t* usum, const int32_t* newid, int64_t nu,
                           int32_t minsup, int32_t n_items, int32_t* lpar, int32_t* litem, int32_t* lsup) {
    int64_t u = int64_t(blockIdx.x) * blockDim.x + threadIdx.x;
    if (u >= nu || usum[u] < minsup) return;
    int32_t k = newid[u];
    lpar[k] = int32_t(ukey[u] / uint64_t(n_items));
    litem[k] = int32_t(ukey[u] % uint64_t(n_items));
    lsup[k] = usum[u];
}

// ElePos seguinte: candidatos cujo itemset é frequente, com o novo id.
__global__ void next_elepos(const uint64_t* val, const int32_t* seg, const int32_t* usum, const int32_t* newid,
                            const int64_t* dst, int64_t n, int32_t minsup, int32_t* id, int32_t* pos, int32_t* cnt) {
    int64_t j = int64_t(blockIdx.x) * blockDim.x + threadIdx.x;
    if (j >= n) return;
    int32_t s = seg[j];
    if (usum[s] < minsup) return;
    int64_t d = dst[j];
    id[d] = newid[s];
    pos[d] = int32_t(val[j] >> 32);
    cnt[d] = int32_t(val[j] & 0xffffffffu);
}

struct IsFrequent {
    const int32_t* usum;
    const int32_t* seg;
    int32_t minsup;
    __host__ __device__ int64_t operator()(int64_t j) const { return usum[seg[j]] >= minsup ? 1 : 0; }
};
struct AtLeast {
    int32_t minsup;
    __host__ __device__ int32_t operator()(int32_t v) const { return v >= minsup ? 1 : 0; }
};

size_t gpu_used() {
    size_t fr = 0, tot = 0;
    CUDA_CHECK(cudaMemGetInfo(&fr, &tot));
    return tot - fr;
}

// Falha limpa quando os candidatos de um nível não cabem: o artigo aponta essa
// limitação ("the candidate itemsets list is too large, resulting in GPU
// memory is insufficient"). Devolve a memória guardada no pool antes de medir.
void check_fits(int64_t n_cand, int64_t n_entries) {
    int dev = 0;
    CUDA_CHECK(cudaGetDevice(&dev));
    cudaMemPool_t pool;
    CUDA_CHECK(cudaDeviceGetDefaultMemPool(&pool, dev));
    CUDA_CHECK(cudaDeviceSynchronize());
    CUDA_CHECK(cudaMemPoolTrimTo(pool, 0));
    size_t fr = 0, tot = 0;
    CUDA_CHECK(cudaMemGetInfo(&fr, &tot));
    // Limite inferior do pico: chave + valor (16 B por candidato) e o buffer
    // da ordenação (mais 16 B), além do ElePos atual (12 B por entrada). Abaixo
    // disso a tentativa é feita; se a agregação ainda estourar, a falta de
    // memória aparece na própria alocação.
    const double need = double(n_cand) * 32.0 + double(n_entries) * 12.0;
    if (need > double(fr))
        throw std::runtime_error("memória da GPU insuficiente: " + std::to_string(n_cand) + " candidatos (" +
                                 std::to_string(int64_t(need / 1048576)) + " MB, livres " +
                                 std::to_string(int64_t(fr / 1048576)) + " MB)");
}

}  // namespace

ItemsetList mine_jiang_gpu(const Csr& pre, const RankTable& ranks, int32_t minsup, StageTimes& times,
                           LitStats& st) {
    const int32_t n_items = ranks.n_frequent();
    ItemsetList out;
    for (int32_t r = 0; r < n_items; ++r) out.add(&r, 1, ranks.rank_support[r]);
    if (n_items == 0) {
        times.add("construcao", 0);
        times.add("transferencia_h2d", 0);
        times.add("mineracao", 0);
        times.add("transferencia_d2h", 0);
        return out;
    }

    // ---- CPU: PFP-tree, FP-array (Algoritmo 1) e ElePos inicial.
    CpuTimer ct;
    FPTree tree = build_tree(pre, n_items);
    const int32_t nn = tree.n_nodes();
    st.tree_nodes = nn;
    // Lista encadeada das folhas, da mais à esquerda (percurso em profundidade).
    std::vector<int32_t> leaves;
    {
        std::vector<int32_t> stack;
        for (int32_t v = tree.first_child_[0]; v != -1; v = tree.next_sibling_[v]) stack.push_back(v);
        std::reverse(stack.begin(), stack.end());
        while (!stack.empty()) {
            int32_t v = stack.back();
            stack.pop_back();
            if (tree.first_child_[v] == -1) {
                leaves.push_back(v);
                continue;
            }
            size_t mark = stack.size();
            for (int32_t c = tree.first_child_[v]; c != -1; c = tree.next_sibling_[c]) stack.push_back(c);
            std::reverse(stack.begin() + mark, stack.end());
        }
    }
    // Cada folha sobe até a raiz; o primeiro nó já gravado encerra o caminho.
    std::vector<int32_t> idx(size_t(nn) + 1, -1);  // "Hash": nó -> índice no FP-array
    std::vector<int32_t> fa_item, fa_parent, fa_count;
    fa_item.reserve(nn);
    fa_parent.reserve(nn);
    fa_count.reserve(nn);
    for (int32_t leaf : leaves) {
        int32_t prev = -1;  // índice no FP-array do filho gravado por último neste caminho
        for (int32_t v = leaf; v != 0; v = tree.parent_[v]) {
            if (idx[v] != -1) {
                if (prev != -1) fa_parent[prev] = idx[v];
                prev = -1;
                break;
            }
            int32_t k = int32_t(fa_item.size());
            idx[v] = k;
            fa_item.push_back(tree.item_[v]);
            fa_count.push_back(tree.count_[v]);
            fa_parent.push_back(-1);  // pai da raiz ou preenchido no passo seguinte
            if (prev != -1) fa_parent[prev] = k;
            prev = k;
        }
    }
    st.array_cells = int64_t(fa_item.size());
    // ElePos inicial: uma entrada por nó; o id de um 1-itemset é o próprio item.
    const int64_t n0 = int64_t(fa_item.size());
    std::vector<int32_t> e_id(fa_item), e_pos(n0), e_cnt(fa_count);
    for (int64_t i = 0; i < n0; ++i) e_pos[i] = int32_t(i);
    times.add("construcao", ct.ms());

    // ---- transferência
    gpu::GpuTimer th;
    dvec<int32_t> d_item(fa_item.begin(), fa_item.end()), d_parent(fa_parent.begin(), fa_parent.end());
    dvec<int32_t> id(e_id.begin(), e_id.end()), pos(e_pos.begin(), e_pos.end()), cnt(e_cnt.begin(), e_cnt.end());
    times.add("transferencia_h2d", th.ms());

    // ---- GPU: níveis
    gpu::GpuTimer tm;
    std::vector<dvec<int32_t>> lpar, litem, lsup;  // itemsets frequentes de tamanho 2, 3, ...
    int64_t n = n0;
    size_t peak = gpu_used();
    while (n > 0) {
        dvec<int64_t> anc(n), off(n);
        count_ancestors<<<gpu::div_up(n, kT), kT>>>(raw(d_parent), raw(pos), n, raw(anc));
        CUDA_CHECK_KERNEL();
        thrust::exclusive_scan(exec(), anc.begin(), anc.end(), off.begin());
        const int64_t total = int64_t(off.back()) + int64_t(anc.back());
        if (total == 0) break;
        anc.clear();
        anc.shrink_to_fit();
        check_fits(total, n);
        st.candidates += total;
        ++st.levels;
        dvec<uint64_t> key(total), val(total);
        gen_candidates<<<gpu::div_up(n, kT), kT>>>(raw(d_item), raw(d_parent), raw(id), raw(pos), raw(cnt), raw(off),
                                                    n, n_items, raw(key), raw(val));
        CUDA_CHECK_KERNEL();
        ++st.launches;
        off.clear();
        off.shrink_to_fit();
        // Algoritmo 3: Map<id, suporte> = ordenação + redução por chave.
        thrust::sort_by_key(exec(), key.begin(), key.end(), val.begin());
        dvec<int32_t> seg(total);
        head_flags<<<gpu::div_up(total, kT), kT>>>(raw(key), total, raw(seg));
        CUDA_CHECK_KERNEL();
        thrust::inclusive_scan(exec(), seg.begin(), seg.end(), seg.begin());
        const int64_t nu = int64_t(seg.back());
        thrust::transform(exec(), seg.begin(), seg.end(), seg.begin(), [] __device__(int32_t s) { return s - 1; });
        dvec<uint64_t> ukey(nu);
        dvec<int32_t> usum(nu);
        auto counts = thrust::make_transform_iterator(val.begin(), LowCount());
        thrust::reduce_by_key(exec(), key.begin(), key.end(), counts, ukey.begin(), usum.begin());
        key.clear();
        key.shrink_to_fit();
        dvec<int32_t> newid(nu);
        auto freq = thrust::make_transform_iterator(usum.begin(), AtLeast{minsup});
        thrust::exclusive_scan(exec(), freq, freq + nu, newid.begin());
        const int32_t nf = nu ? int32_t(newid.back()) + (int32_t(usum.back()) >= minsup ? 1 : 0) : 0;
        if (nf == 0) break;
        lpar.emplace_back(nf);
        litem.emplace_back(nf);
        lsup.emplace_back(nf);
        emit_level<<<gpu::div_up(nu, kT), kT>>>(raw(ukey), raw(usum), raw(newid), nu, minsup, n_items,
                                                 raw(lpar.back()), raw(litem.back()), raw(lsup.back()));
        CUDA_CHECK_KERNEL();
        // ElePos seguinte.
        dvec<int64_t> dst(total);
        auto keep = thrust::make_transform_iterator(thrust::counting_iterator<int64_t>(0),
                                                    IsFrequent{raw(usum), raw(seg), minsup});
        thrust::exclusive_scan(exec(), keep, keep + total, dst.begin());
        const int32_t last_seg = seg.back();
        const int64_t n2 = int64_t(dst.back()) + (int32_t(usum[last_seg]) >= minsup ? 1 : 0);
        dvec<int32_t> id2(n2), pos2(n2), cnt2(n2);
        next_elepos<<<gpu::div_up(total, kT), kT>>>(raw(val), raw(seg), raw(usum), raw(newid), raw(dst), total,
                                                     minsup, raw(id2), raw(pos2), raw(cnt2));
        CUDA_CHECK_KERNEL();
        peak = std::max(peak, gpu_used());
        id.swap(id2);
        pos.swap(pos2);
        cnt.swap(cnt2);
        n = n2;
    }
    CUDA_CHECK(cudaDeviceSynchronize());
    times.add("mineracao", tm.ms());
    st.gpu_bytes_peak = peak;

    // ---- itemsets de volta para a CPU
    CpuTimer td;
    std::vector<int32_t> prev_items;  // itemsets do nível anterior, k itens cada (em ranks)
    prev_items.resize(n_items);
    for (int32_t r = 0; r < n_items; ++r) prev_items[r] = r;
    int k = 1;
    for (size_t l = 0; l < lpar.size(); ++l) {
        std::vector<int32_t> hp(lpar[l].size()), hi(litem[l].size()), hs(lsup[l].size());
        thrust::copy(lpar[l].begin(), lpar[l].end(), hp.begin());
        thrust::copy(litem[l].begin(), litem[l].end(), hi.begin());
        thrust::copy(lsup[l].begin(), lsup[l].end(), hs.begin());
        std::vector<int32_t> cur(hp.size() * size_t(k + 1));
        for (size_t i = 0; i < hp.size(); ++i) {
            int32_t* dstp = &cur[i * (k + 1)];
            std::copy_n(&prev_items[size_t(hp[i]) * k], k, dstp);
            dstp[k] = hi[i];
            out.add(dstp, k + 1, hs[i]);
        }
        prev_items.swap(cur);
        ++k;
    }
    times.add("transferencia_d2h", td.ms());
    return out;
}

}  // namespace baselines
}  // namespace fpg
