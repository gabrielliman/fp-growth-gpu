// gpuFP-growth+ de Arour e Belkahla (CIT 2014) reimplementado em CUDA a partir
// do artigo (o original é OpenCL). Ver literatura.cuh.
//
// Escolhas onde o artigo não detalha:
// - FP-array de Li e Liu: o item array guarda, para cada folha da FP-tree em
//   ordem de percurso, o caminho da raiz até ela sem a folha; um nó aponta para
//   o trecho da primeira folha abaixo dele. Elemento do node array = (início,
//   contador, tamanho): o prefixo do nó é item[início - tamanho, início). Assim
//   o item array dispensa os itens repetidos que o percurso de Li e Liu
//   copiaria, como Arour e Belkahla propõem (Fig. 1a).
// - Kernel: um bloco de 256 threads por lista (item frequente); cada thread
//   cuida de elementos da lista (cíclico). Um nível da recursão: (1) contagem
//   dos itens dos prefixos (histograma em memória compartilhada se couber,
//   senão em memória global), (2) itens frequentes = novos itemsets,
//   (3) item array projetado (prefixos só com os itens frequentes) e node array
//   projetado agrupado por item (listas). As listas projetadas vão para uma
//   pilha na memória global do bloco e são processadas uma a uma (a
//   "intersecção com o prefixo comum no topo da pilha" do artigo).
// - Memória: a memória livre é reservada uma vez e dividida em fatias; um bloco
//   pega uma fatia livre ao começar e a devolve ao terminar (o espaço de uma
//   lista é reaproveitado pela seguinte). A lista que não cabe na fatia é
//   refeita depois com fatias maiores (menos blocos ao mesmo tempo); os
//   itemsets que ela já tinha gravado são descartados.
// - Saída: itemsets gravados na memória global com contadores atômicos; se não
//   couberem, o kernel é repetido com o tamanho exato.

#include <algorithm>
#include <cstdlib>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

#include <cub/block/block_reduce.cuh>
#include <cub/block/block_scan.cuh>
#include <thrust/copy.h>

#include "baselines/literatura.cuh"
#include "gpu/gpu.cuh"

namespace fpg {
namespace baselines {

using gpu::dvec;
using gpu::raw;

namespace {

constexpr int kT = 256;
constexpr int kSmemHist = 8192;  // itens no histograma em memória compartilhada (32 KB)

struct Elem {
    int32_t b, c, s;  // início no item array, contador, tamanho do prefixo
};

// Um nível da pilha: base projetada de um sufixo, já agrupada por item.
struct Frame {
    int64_t a_off, e_off, f_off, l_off;  // deslocamentos (bytes) na fatia
    int64_t top0;                        // topo da fatia antes deste nível
    int32_t nf, next;
};

struct Ctx {
    const int32_t* A;    // item array global
    const Elem* E;       // node array global
    const int32_t* lo;   // lista do item r: E[lo[r] .. lo[r+1])
    const int32_t* roots;
    int32_t n_items, minsup, max_depth;
    char* arena;
    int64_t slice;       // bytes por fatia
    int32_t n_slices;
    int32_t* busy;       // fatia ocupada?
    // saída
    int32_t* o_items;
    int64_t* o_pos;
    int32_t *o_len, *o_sup, *o_root;
    unsigned long long *n_sets, *n_its;
    int64_t cap_sets, cap_its;
    int32_t* ovf_roots;
    int32_t* n_ovf;
};

using BScan = cub::BlockScan<int32_t, kT>;
using BReduce = cub::BlockReduce<int64_t, kT>;

struct Shared {
    union {
        typename BScan::TempStorage scan;
        typename BReduce::TempStorage red;
    } tmp;
    int64_t top;
    int32_t slot, ovf, carry, nf, nframes;
    int64_t i64;
    unsigned long long base_s, base_i;
};

__device__ __forceinline__ int64_t align16(int64_t x) { return (x + 15) & ~int64_t(15); }

// Reserva na fatia, chamada por todas as threads; devolve -1 se não couber.
__device__ int64_t arena_alloc(const Ctx& cx, Shared& sh, int64_t bytes) {
    __syncthreads();
    int64_t off = align16(sh.top);
    int64_t end = off + bytes;
    bool ok = end <= cx.slice;
    __syncthreads();
    if (threadIdx.x == 0) {
        if (ok) sh.top = end;
        else sh.ovf = 1;
    }
    __syncthreads();
    return ok ? off : -1;
}

template <class T>
__device__ __forceinline__ T* at(const Ctx& cx, Shared& sh, int64_t off) {
    return reinterpret_cast<T*>(cx.arena + int64_t(sh.slot) * cx.slice + off);
}

// Soma de prefixo exclusiva por blocos de kT valores; v = valor da thread na
// rodada; devolve a posição e acumula o total em sh.carry.
__device__ int32_t chunk_scan(Shared& sh, int32_t v) {
    int32_t x, agg;
    BScan(sh.tmp.scan).ExclusiveSum(v, x, agg);
    __syncthreads();
    int32_t r = x + sh.carry;
    __syncthreads();
    if (threadIdx.x == 0) sh.carry += agg;
    __syncthreads();
    return r;
}

// Processa uma lista (elementos L[0..nE) sobre o item array A) com o sufixo
// suffix[0..d): grava os itemsets sufixo ∪ {j} e, se houver o que projetar,
// empilha a base projetada. bound = itens possíveis nos prefixos (ranks < bound).
__device__ void process(const Ctx& cx, Shared& sh, int32_t* hist_s, int64_t hist_g_off, int32_t* suffix,
                        Frame* frames, const int32_t* A, const Elem* L, int32_t nE, int32_t bound, int32_t d,
                        int32_t root) {
    const int tid = threadIdx.x;
    int32_t* h = bound <= kSmemHist ? hist_s : at<int32_t>(cx, sh, hist_g_off);
    for (int32_t j = tid; j < bound; j += kT) h[j] = 0;
    __syncthreads();
    // (1) contagem dos itens nos prefixos da lista
    for (int32_t i = tid; i < nE; i += kT) {
        Elem e = L[i];
        for (int32_t p = e.b - e.s; p < e.b; ++p) atomicAdd(&h[A[p]], e.c);
    }
    __syncthreads();
    // (2) itens frequentes, em ordem de rank
    int64_t nf_local = 0;
    for (int32_t j = tid; j < bound; j += kT) nf_local += h[j] >= cx.minsup;
    int64_t nf = BReduce(sh.tmp.red).Sum(nf_local);
    if (tid == 0) sh.i64 = nf;
    __syncthreads();
    nf = sh.i64;
    if (nf == 0) return;
    int64_t f_off = arena_alloc(cx, sh, nf * 4);
    int64_t l_off = arena_alloc(cx, sh, (nf + 1) * 4);
    if (sh.ovf) return;
    int32_t* F = at<int32_t>(cx, sh, f_off);
    int32_t* Lc = at<int32_t>(cx, sh, l_off);
    if (tid == 0) {
        unsigned long long bs = atomicAdd(cx.n_sets, (unsigned long long)nf);
        unsigned long long bi = atomicAdd(cx.n_its, (unsigned long long)nf * (d + 1));
        sh.base_s = bs;
        sh.base_i = bi;
        sh.carry = 0;
    }
    __syncthreads();
    const unsigned long long base_s = sh.base_s, base_i = sh.base_i;
    const bool fits = base_s + nf <= (unsigned long long)cx.cap_sets &&
                      base_i + (unsigned long long)nf * (d + 1) <= (unsigned long long)cx.cap_its;
    for (int32_t j0 = 0; j0 < bound; j0 += kT) {
        int32_t j = j0 + tid;
        int32_t sup = j < bound ? h[j] : 0;
        int32_t fr = sup >= cx.minsup ? 1 : 0;
        int32_t k = chunk_scan(sh, fr);
        if (j < bound) {
            if (fr) {
                F[k] = j;
                Lc[k] = 0;
                h[j] = k;  // item -> índice em F
                if (fits) {
                    int64_t s = int64_t(base_s) + k;
                    int64_t ip = int64_t(base_i) + int64_t(k) * (d + 1);
                    for (int q = 0; q < d; ++q) cx.o_items[ip + q] = suffix[q];
                    cx.o_items[ip + d] = j;
                    cx.o_pos[s] = ip;
                    cx.o_len[s] = d + 1;
                    cx.o_sup[s] = sup;
                    cx.o_root[s] = root;
                }
            } else {
                h[j] = -1;
            }
        }
    }
    __syncthreads();
    // Com um item frequente só, a base projetada dele é vazia: nada a empilhar.
    if (nf < 2) return;  // F e Lc ficam até o nível de cima ser desempilhado
    // (3) tamanho dos prefixos filtrados e ocorrências por item
    int64_t len_local = 0;
    for (int32_t i = tid; i < nE; i += kT) {
        Elem e = L[i];
        for (int32_t p = e.b - e.s; p < e.b; ++p) {
            int32_t f = h[A[p]];
            if (f >= 0) {
                ++len_local;
                atomicAdd(&Lc[f], 1);
            }
        }
    }
    int64_t tot = BReduce(sh.tmp.red).Sum(len_local);
    if (tid == 0) sh.i64 = tot;
    __syncthreads();
    tot = sh.i64;
    // listas: soma de prefixo das ocorrências (Lc[nf] = total)
    if (tid == 0) sh.carry = 0;
    __syncthreads();
    for (int32_t f0 = 0; f0 <= nf; f0 += kT) {
        int32_t f = f0 + tid;
        int32_t v = f < nf ? Lc[f] : 0;
        int32_t x = chunk_scan(sh, v);
        if (f <= nf) Lc[f] = x;
    }
    __syncthreads();
    int64_t a_off = arena_alloc(cx, sh, tot * 4);
    int64_t e_off = arena_alloc(cx, sh, tot * int64_t(sizeof(Elem)));
    int64_t c_off = arena_alloc(cx, sh, nf * 4);  // cursores, liberados no fim
    if (sh.ovf) return;
    int32_t* A2 = at<int32_t>(cx, sh, a_off);
    Elem* E2 = at<Elem>(cx, sh, e_off);
    int32_t* cur = at<int32_t>(cx, sh, c_off);
    for (int32_t f = tid; f < nf; f += kT) cur[f] = Lc[f];
    if (tid == 0) sh.carry = 0;
    __syncthreads();
    // posição de cada elemento no item array projetado e escrita
    for (int32_t i0 = 0; i0 < nE; i0 += kT) {
        int32_t i = i0 + tid;
        Elem e{0, 0, 0};
        int32_t n = 0;
        if (i < nE) {
            e = L[i];
            for (int32_t p = e.b - e.s; p < e.b; ++p) n += h[A[p]] >= 0;
        }
        int32_t q = chunk_scan(sh, n);
        if (i < nE) {
            int32_t k = 0;
            for (int32_t p = e.b - e.s; p < e.b; ++p) {
                int32_t j = A[p];
                int32_t f = h[j];
                if (f < 0) continue;
                A2[q + k] = j;
                int32_t slot = atomicAdd(&cur[f], 1);
                E2[slot] = Elem{q + k, e.c, k};
                ++k;
            }
        }
    }
    __syncthreads();
    if (tid == 0) {
        sh.top = c_off;  // devolve os cursores
        Frame& fr = frames[sh.nframes];
        fr.a_off = a_off;
        fr.e_off = e_off;
        fr.f_off = f_off;
        fr.l_off = l_off;
        fr.top0 = f_off;
        fr.nf = int32_t(nf);
        fr.next = 0;
        sh.nframes += 1;
    }
    __syncthreads();
}

__global__ void __launch_bounds__(kT) generate_freq_itemsets(Ctx cx) {
    __shared__ Shared sh;
    __shared__ int32_t hist_s[kSmemHist];
    const int tid = threadIdx.x;
    const int32_t root = cx.roots[blockIdx.x];
    // pega uma fatia livre
    if (tid == 0) {
        int32_t s = int32_t(blockIdx.x % cx.n_slices);
        while (atomicCAS(&cx.busy[s], 0, 1) != 0) s = (s + 1) % cx.n_slices;
        __threadfence();
        sh.slot = s;
        sh.top = 0;
        sh.ovf = 0;
        sh.nframes = 0;
    }
    __syncthreads();
    // sufixo, pilha e histograma global (se o domínio não couber em shared)
    int64_t suf_off = arena_alloc(cx, sh, int64_t(cx.max_depth + 2) * 4);
    int64_t fr_off = arena_alloc(cx, sh, int64_t(cx.max_depth + 2) * int64_t(sizeof(Frame)));
    int64_t hg_off = cx.n_items > kSmemHist ? arena_alloc(cx, sh, int64_t(cx.n_items) * 4) : 0;
    if (!sh.ovf) {
        int32_t* suffix = at<int32_t>(cx, sh, suf_off);
        Frame* frames = at<Frame>(cx, sh, fr_off);
        if (tid == 0) suffix[0] = root;
        __syncthreads();
        const int32_t b = cx.lo[root], e = cx.lo[root + 1];
        process(cx, sh, hist_s, hg_off, suffix, frames, cx.A, cx.E + b, e - b, root, 1, root);
        while (!sh.ovf && sh.nframes > 0) {
            Frame& fr = frames[sh.nframes - 1];
            const int32_t next = fr.next, nf = fr.nf;
            __syncthreads();
            if (next >= nf) {
                if (tid == 0) {
                    sh.top = fr.top0;
                    sh.nframes -= 1;
                }
                __syncthreads();
                continue;
            }
            const int32_t* F = at<int32_t>(cx, sh, fr.f_off);
            const int32_t* Lc = at<int32_t>(cx, sh, fr.l_off);
            const int32_t item = F[next];
            const int32_t d = sh.nframes;  // tamanho do sufixo dos elementos deste nível
            __syncthreads();
            if (tid == 0) {
                fr.next = next + 1;
                suffix[d] = item;
            }
            __syncthreads();
            process(cx, sh, hist_s, hg_off, suffix, frames, at<int32_t>(cx, sh, fr.a_off),
                    at<Elem>(cx, sh, fr.e_off) + Lc[next], Lc[next + 1] - Lc[next], item, d + 1, root);
        }
    }
    __syncthreads();
    if (tid == 0) {
        if (sh.ovf) cx.ovf_roots[atomicAdd(cx.n_ovf, 1)] = root;
        __threadfence();
        atomicExch(&cx.busy[sh.slot], 0);
    }
}

size_t gpu_free() {
    size_t fr = 0, tot = 0;
    CUDA_CHECK(cudaMemGetInfo(&fr, &tot));
    return fr;
}
size_t gpu_used() {
    size_t fr = 0, tot = 0;
    CUDA_CHECK(cudaMemGetInfo(&fr, &tot));
    return tot - fr;
}

}  // namespace

ItemsetList mine_arour_gpu(const Csr& pre, const RankTable& ranks, int32_t minsup, StageTimes& times,
                           LitStats& st) {
    const int32_t n_items = ranks.n_frequent();
    ItemsetList out;
    for (int32_t r = 0; r < n_items; ++r) out.add(&r, 1, ranks.rank_support[r]);
    if (n_items < 2) {
        times.add("construcao", 0);
        times.add("transferencia_h2d", 0);
        times.add("mineracao", 0);
        times.add("transferencia_d2h", 0);
        return out;
    }

    // ---- CPU: FP-tree e FP-array (item array + node array em listas por item)
    CpuTimer ct;
    FPTree tree = build_tree(pre, n_items);
    const int32_t nn = tree.n_nodes();
    st.tree_nodes = nn;
    std::vector<int32_t> lo(size_t(n_items) + 1, 0);
    for (int32_t v = 1; v <= nn; ++v) ++lo[tree.item_[v] + 1];
    for (int32_t r = 0; r < n_items; ++r) lo[r + 1] += lo[r];
    std::vector<int32_t> fill(lo.begin(), lo.end() - 1);
    std::vector<Elem> E(nn);
    std::vector<int32_t> A;
    int32_t max_depth = 0;
    {
        // Percurso em profundidade com o caminho atual; ao chegar numa folha,
        // o caminho sem ela vai para o item array e os nós ainda sem trecho
        // (os que entraram depois da última folha) apontam para ele.
        std::vector<int32_t> path;          // nós da raiz até o atual
        std::vector<int32_t> pending;       // nós sem trecho, em ordem de profundidade
        std::vector<std::pair<int32_t, int32_t>> st_;  // (nó, profundidade)
        for (int32_t v = tree.first_child_[0]; v != -1; v = tree.next_sibling_[v]) st_.push_back({v, 0});
        std::reverse(st_.begin(), st_.end());
        while (!st_.empty()) {
            auto [v, dep] = st_.back();
            st_.pop_back();
            path.resize(dep);
            path.push_back(v);
            pending.push_back(v);
            max_depth = std::max(max_depth, dep + 1);
            if (tree.first_child_[v] == -1) {
                const int32_t P = int32_t(A.size());
                for (int32_t k = 0; k < dep; ++k) A.push_back(tree.item_[path[k]]);
                // os pendentes são o fim do caminho: profundidade = posição nele
                const int32_t d0 = dep + 1 - int32_t(pending.size());
                for (size_t q = 0; q < pending.size(); ++q) {
                    const int32_t u = pending[q], du = d0 + int32_t(q);
                    E[fill[tree.item_[u]]++] = Elem{P + du, tree.count_[u], du};
                }
                pending.clear();
                continue;
            }
            size_t mark = st_.size();
            for (int32_t c = tree.first_child_[v]; c != -1; c = tree.next_sibling_[c]) st_.push_back({c, dep + 1});
            std::reverse(st_.begin() + mark, st_.end());
        }
    }
    st.array_cells = int64_t(A.size());
    // Maior base condicional de primeiro nível (soma dos prefixos de uma lista),
    // para dimensionar as fatias da primeira rodada.
    int64_t max_cond = 0;
    for (int32_t r = 0; r < n_items; ++r) {
        int64_t c = 0;
        for (int32_t k = lo[r]; k < lo[r + 1]; ++k) c += E[k].s;
        max_cond = std::max(max_cond, c);
    }
    times.add("construcao", ct.ms());

    // ---- transferência
    gpu::GpuTimer th;
    dvec<int32_t> dA(A.begin(), A.end());
    if (A.empty()) dA.resize(1);
    dvec<Elem> dE(E.begin(), E.end());
    dvec<int32_t> dlo(lo.begin(), lo.end());
    times.add("transferencia_h2d", th.ms());

    // ---- GPU (cópias da saída contam como transferencia_d2h)
    CpuTimer tm;
    double d2h_ms = 0;
    int dev = 0, n_sm = 0, per_sm = 0;
    CUDA_CHECK(cudaGetDevice(&dev));
    CUDA_CHECK(cudaDeviceGetAttribute(&n_sm, cudaDevAttrMultiProcessorCount, dev));
    CUDA_CHECK(cudaOccupancyMaxActiveBlocksPerMultiprocessor(&per_sm, generate_freq_itemsets, kT, 0));
    const int32_t resident = std::max(1, per_sm * n_sm);

    // Listas com pelo menos um prefixo não vazio (o item 0 só tem prefixos vazios).
    std::vector<int32_t> todo;
    for (int32_t r = 1; r < n_items; ++r) todo.push_back(r);
    int64_t cap_sets = 1 << 22, cap_its = 1 << 25;
    std::vector<int32_t> h_len, h_sup, h_root, h_items;
    std::vector<int64_t> h_pos;
    int32_t slices = resident;
    // Primeira rodada: fatias de 4x a maior base condicional (cada nível da pilha
    // guarda prefixos filtrados, 16 B por item) mais sufixo, pilha e histograma.
    // O artigo reserva toda a memória livre; numa GPU de 24 GB isso custa de 20 a
    // 110 ms só para mapear a memória, um custo que não é do algoritmo. As listas
    // que não couberem são refeitas com fatias maiores.
    const int64_t fixed = int64_t(max_depth + 2) * int64_t(4 + sizeof(Frame)) +
                          (n_items > kSmemHist ? int64_t(n_items) * 4 : 0) + 4096;
    int64_t want = 4 * 16 * max_cond + fixed;
    if (const char* kb = std::getenv("FPG_AROUR_SLICE_KB")) want = std::atoll(kb) * 1024;  // teste das refeitas
    size_t peak = gpu_used();
    while (!todo.empty()) {
        dvec<int32_t> roots(todo.begin(), todo.end());
        dvec<int32_t> o_items(cap_its), o_len(cap_sets), o_sup(cap_sets), o_root(cap_sets);
        dvec<int64_t> o_pos(cap_sets);
        dvec<unsigned long long> counters(2, 0);
        dvec<int32_t> ovf(todo.size() + 1), n_ovf(1, 0), busy(slices, 0);
        // fatias: 85% da memória livre agora
        CUDA_CHECK(cudaDeviceSynchronize());
        const size_t fr = gpu_free();
        const int64_t full = std::min<int64_t>(int64_t(fr * 0.85) / slices, int64_t(1) << 34);
        const int64_t slice = (want > 0 ? std::min(want, full) : full) & ~int64_t(255);
        // reserva sem inicializar (o conteúdo é escrito antes de ser lido)
        std::unique_ptr<char, void (*)(char*)> arena(static_cast<char*>(gpu::pool_alloc(size_t(slice) * slices)),
                                                     [](char* p) { gpu::pool_free(p); });
        peak = std::max(peak, gpu_used());
        Ctx cx{raw(dA), raw(dE), raw(dlo), raw(roots), n_items, minsup, max_depth, arena.get(), slice, slices,
               raw(busy), raw(o_items), raw(o_pos), raw(o_len), raw(o_sup), raw(o_root), raw(counters),
               raw(counters) + 1, cap_sets, cap_its, raw(ovf), raw(n_ovf)};
        generate_freq_itemsets<<<int(todo.size()), kT>>>(cx);
        CUDA_CHECK_KERNEL();
        CUDA_CHECK(cudaDeviceSynchronize());
        ++st.launches;
        const unsigned long long ns = counters[0], ni = counters[1];
        if (int64_t(ns) > cap_sets || int64_t(ni) > cap_its) {
            // saída não coube: repete com o tamanho exato (mais folga)
            cap_sets = int64_t(ns) + 1024;
            cap_its = int64_t(ni) + 1024;
            continue;
        }
        CpuTimer tc;
        const int32_t nov = n_ovf[0];
        std::vector<int32_t> bad(nov);
        if (nov) thrust::copy(ovf.begin(), ovf.begin() + nov, bad.begin());
        // guarda a saída das listas que terminaram
        std::vector<int32_t> len(ns), sup(ns), rt(ns), its(ni);
        std::vector<int64_t> pos(ns);
        thrust::copy(o_len.begin(), o_len.begin() + ns, len.begin());
        thrust::copy(o_sup.begin(), o_sup.begin() + ns, sup.begin());
        thrust::copy(o_root.begin(), o_root.begin() + ns, rt.begin());
        thrust::copy(o_pos.begin(), o_pos.begin() + ns, pos.begin());
        thrust::copy(o_items.begin(), o_items.begin() + ni, its.begin());
        std::vector<char> is_bad(n_items, 0);
        for (int32_t r : bad) is_bad[r] = 1;
        for (size_t s = 0; s < ns; ++s) {
            if (is_bad[rt[s]]) continue;
            h_len.push_back(len[s]);
            h_sup.push_back(sup[s]);
            h_pos.push_back(int64_t(h_items.size()));
            h_items.insert(h_items.end(), its.begin() + pos[s], its.begin() + pos[s] + len[s]);
        }
        d2h_ms += tc.ms();
        if (nov == 0) break;
        if (slices == 1 && want == 0)
            throw std::runtime_error("memória da GPU insuficiente: a lista do item " + std::to_string(bad[0]) +
                                     " não cabe em " + std::to_string(slice >> 20) + " MB");
        st.reruns += nov;
        want = 0;  // daqui em diante, toda a memória livre
        todo = bad;
        std::sort(todo.begin(), todo.end());
        slices = std::max(1, std::min<int32_t>(slices / 8, int32_t(todo.size())));
    }
    const double total_ms = tm.ms();
    times.add("mineracao", total_ms - d2h_ms);
    st.gpu_bytes_peak = peak;

    // ---- itemsets para a lista do host
    CpuTimer td;
    for (size_t s = 0; s < h_len.size(); ++s) out.add(&h_items[h_pos[s]], h_len[s], h_sup[s]);
    times.add("transferencia_d2h", d2h_ms + td.ms());
    return out;
}

}  // namespace baselines
}  // namespace fpg
