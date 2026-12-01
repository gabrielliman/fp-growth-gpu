// Fases 4 e 5: mineração na GPU.
//
// Uma tarefa é o par (sufixo S, árvore linearizada T). Processar uma tarefa
// significa, para cada item frequente y de T (do menos para o mais frequente),
// emitir S ∪ {y}, construir a árvore condicional de y e continuar a recursão.
// A recursão é uma pilha explícita de quadros na arena do bloco.
//
// - Estática (Fase 4): um bloco por item da árvore raiz; o bloco resolve
//   sozinho toda a recursão do seu item.
// - Dinâmica (Fase 5): blocos persistentes consomem uma fila global de tarefas;
//   árvores condicionais com base >= grain viram tarefas novas na fila.
//
// Memória de um bloco: uma arena com duas pontas. Por baixo ficam os quadros
// da pilha e as árvores condicionais (LIFO); por cima, os temporários da
// construção da árvore, liberados ao fim de cada construção.

#include <algorithm>
#include <array>
#include <map>
#include <memory>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <cstdio>
#include <stdexcept>

#include <cub/block/block_scan.cuh>
#include <cub/device/device_radix_sort.cuh>
#include <cub/device/device_segmented_reduce.cuh>
#include <thrust/copy.h>
#include <thrust/count.h>
#include <thrust/iterator/counting_iterator.h>
#include <thrust/iterator/permutation_iterator.h>
#include <thrust/iterator/transform_iterator.h>
#include <thrust/execution_policy.h>
#include <thrust/fill.h>
#include <thrust/functional.h>
#include <thrust/gather.h>
#include <thrust/reduce.h>
#include <thrust/scan.h>
#include <thrust/scatter.h>
#include <thrust/sequence.h>
#include <thrust/transform.h>

#include "gpu/gpu.cuh"
#include "gpu/segment_sort.cuh"
#include "gpu/tree_core.cuh"

namespace fpg {
namespace gpu {

namespace {

// Threads por bloco da mineração; FPG_MINE_BLOCK permite compilar variantes
// (128, 512) para o estudo de ocupação. Padrão 256.
#ifndef FPG_MINE_BLOCK
#define FPG_MINE_BLOCK 256
#endif
constexpr int kBlock = FPG_MINE_BLOCK;
// Mínimo de blocos residentes por SM pedido ao compilador (__launch_bounds__),
// que limita os registradores por thread. 0 = sem pedido (padrão: ~120
// registradores, 2 blocos de 256 threads por SM, limitados pelos registradores).
#ifndef FPG_MINE_MINB
#define FPG_MINE_MINB 0
#endif
#if FPG_MINE_MINB > 0
#define FPG_MINE_BOUNDS __launch_bounds__(kBlock, FPG_MINE_MINB)
#else
#define FPG_MINE_BOUNDS __launch_bounds__(kBlock)
#endif
using BlockScanT = cub::BlockScan<int32_t, kBlock>;

// Árvore linearizada (a global, uma projetada ou uma condicional numa arena/pool).
struct TreeView {
    int32_t n_nodes = 0, n_items = 0, n_fitems = 0, single = 0, base_items = 0;
    int32_t *item = nullptr, *count = nullptr, *parent = nullptr, *depth = nullptr;
    int32_t *hdr_off = nullptr, *hdr_nodes = nullptr, *support = nullptr;
    int32_t* fitems = nullptr;  // itens frequentes em ordem decrescente de rank
};

struct Frame {
    TreeView t;
    int32_t next;   // próximo índice em t.fitems
    int32_t stop;   // fim (exclusivo) dos índices a expandir: t.n_fitems, ou next + 1 (kPrebuilt)
    int32_t depth;  // tamanho do sufixo associado a t
    size_t mark;    // fundo da arena antes de t (liberado ao desempilhar)
};

// kPrebuilt: item raiz y cuja árvore condicional de primeiro nível
// C foi construída antes do kernel pela grade inteira (Miner::prebuild). Com
// item = -1, a tarefa emite {y} (e o caminho único, se C for um); com item = i,
// expande o i-ésimo item frequente de C (uma tarefa por filho, para que as
// construções de segundo nível das árvores gigantes rodem em blocos diferentes).
// kFrame (estouros em lote): expande o item t.fitems[item] da árvore
// t (de um conjunto estourado X, construída em lote pela grade inteira) com o
// sufixo X da própria tarefa; X já foi emitido pelo bloco que estourou.
enum TaskKind : int32_t { kRootItem = 0, kSubtree = 1, kPrebuilt = 2, kFrame = 3 };

struct Task {
    TreeView t;          // kSubtree: árvore no pool; kPrebuilt e kFrame: árvore pré-construída
    int32_t* suffix;     // kSubtree: sufixo no pool; kFrame: sufixo X
    int32_t depth;       // tamanho do sufixo
    int32_t root;        // índice da tarefa raiz que originou esta (contagem por raiz)
    int32_t kind;
    int32_t item;        // kPrebuilt: índice em t.fitems, ou -1; kFrame: índice em t.fitems
};

struct MineCtx {
    TreeView root;
    const int32_t* prefix;   // sufixo comum a todas as tarefas desta execução
    int32_t prefix_len;
    int32_t root_lo, root_hi;  // faixa de índices em root.fitems processada nesta chamada
    int32_t max_depth;
    int32_t minsup;
    int32_t grain;
    int32_t write;  // 0: passada de contagem, 1: passada de escrita, 2: só o resumo (--no-output)
    const int32_t* ids;            // write == 2: rank -> id original
    unsigned long long* summary;   // write == 2: n, soma dos suportes, hash (summary.hpp)

    // Contagem por raiz (passada 1) e reserva global (passada 2).
    unsigned long long *root_sets, *root_items;
    unsigned long long *cnt_sets, *cnt_items;
    unsigned long long cap_sets, cap_items;
    int32_t* out_items;
    int64_t* out_start;
    int32_t* out_len;
    int32_t* out_sup;
    int* out_overflow;
    int32_t abort_ovf;  // Com a saída estourada, os blocos param de pegar trabalho
    int32_t force_ovf;  // testes: toda construção com sufixo deste tamanho estoura (0 = nunca)

    // Tarefas que estouraram a arena (só na passada 2).
    int32_t* ovf_suffix;  // max_ovf * max_depth
    int32_t* ovf_len;
    int* ovf_count;
    int max_ovf;

    // Arenas.
    char* arenas;
    size_t arena_bytes;
    int* slot_lock;
    int n_slots;
    int hist_cap;  // capacidade do histograma em memória compartilhada (itens)

    // Fila e pool (dinâmica).
    Task* q_task;
    unsigned long long* q_seq;
    unsigned long long *q_head, *q_tail;
    unsigned long long q_cap;
    unsigned long long q_low;  // grain auto: só publica com menos que isso na fila (~0ull: sempre)
    unsigned long long* pending;
    char* pool;
    unsigned long long* pool_used;
    unsigned long long* pool_free;  // kPoolClasses cabeças das listas livres (task_pool_alloc)
    unsigned long long pool_bytes;
    unsigned long long* n_enqueued;

    // Instrumentação por bloco.
    long long* blk_cycles;
    long long* blk_busy;
    int* blk_tasks;
    long long* blk_sets;
    int* blk_slot;
    int* error_flag;

    // --task-log: uma entrada por árvore condicional construída (kTaskLog
    // valores: início e fim da construção em ns, bloco, profundidade, base,
    // nós, raiz, item); nulo quando desligado.
    unsigned long long* tlog;
    unsigned long long* tlog_n;
    unsigned long long tlog_cap;
};

constexpr int kTaskLog = 8;

__device__ __forceinline__ unsigned long long global_ns() {
    unsigned long long t;
    asm volatile("mov.u64 %0, %%globaltimer;" : "=l"(t));
    return t;
}

struct Shared {
    typename BlockScanT::TempStorage scan;
    unsigned long long u0, u1;
    int32_t i0, i1;
    Task task;
};

// ---------------------------------------------------------------------------
// Arena: todas as threads mantêm cópias idênticas dos ponteiros, porque todas
// executam a mesma sequência de alocações com os mesmos tamanhos.

struct Arena {
    char* base;
    size_t bottom, top;
    bool failed;

    static __device__ size_t align(size_t b) { return (b + 15) & ~size_t(15); }
    template <typename T>
    __device__ T* push(int64_t n) {
        size_t b = align(size_t(n) * sizeof(T));
        if (failed || bottom + b > top) {
            failed = true;
            return nullptr;
        }
        T* p = reinterpret_cast<T*>(base + bottom);
        bottom += b;
        return p;
    }
    template <typename T>
    __device__ T* scratch(int64_t n) {
        size_t b = align(size_t(n) * sizeof(T));
        if (failed || top < bottom + b) {
            failed = true;
            return nullptr;
        }
        top -= b;
        return reinterpret_cast<T*>(base + top);
    }
};

// Scan exclusivo de bloco sobre n valores gerados por value(i); escreve out[0..n]
// (out[n] = total) e devolve o total a todas as threads. out pode ser a origem
// de value(i) (cada i é lido e escrito pela mesma thread).
template <typename F>
__device__ int32_t block_scan(F value, int32_t n, int32_t* out, Shared& sh) {
    int32_t carry = 0;
    for (int32_t base = 0; base < n; base += kBlock) {
        int32_t i = base + threadIdx.x;
        int32_t v = i < n ? value(i) : 0;
        int32_t ex, agg;
        BlockScanT(sh.scan).ExclusiveSum(v, ex, agg);
        if (i < n) out[i] = carry + ex;
        carry += agg;
        __syncthreads();
    }
    if (threadIdx.x == 0) out[n] = carry;
    __syncthreads();
    return carry;
}

// ---------------------------------------------------------------------------
// 4.2–4.4: árvore condicional de T para o item y, construída pelo bloco.
// Devolve false se a arena estourar (nada fica alocado nesse caso).

__device__ bool build_conditional(const TreeView& T, int32_t y, int32_t minsup, Arena& ar, TreeView& C,
                                  int32_t* smem_hist, int hist_cap, Shared& sh) {
    const int tid = threadIdx.x;
    const size_t top_mark = ar.top, bottom_mark = ar.bottom;
    auto fail = [&]() {
        ar.top = top_mark;
        ar.bottom = bottom_mark;
        ar.failed = false;
        return false;
    };
    C = TreeView{};
    C.n_items = y;

    // 4.2 Extração da base: offsets pelas profundidades e subida pelos pais.
    const int32_t h0 = T.hdr_off[y], m = T.hdr_off[y + 1] - h0;
    const int32_t* vs = T.hdr_nodes + h0;
    int32_t* poff = ar.scratch<int32_t>(m + 1);
    int32_t* cnt = y <= hist_cap ? smem_hist : ar.scratch<int32_t>(y);
    if (ar.failed) return fail();
    const int32_t P = block_scan([&](int32_t j) { return T.depth[vs[j]]; }, m, poff, sh);
    int32_t* buf = ar.scratch<int32_t>(P);
    if (ar.failed) return fail();
    for (int32_t i = tid; i < y; i += kBlock) cnt[i] = 0;
    __syncthreads();
    // 4.3 Histograma ponderado durante a extração.
    for (int32_t j = tid; j < m; j += kBlock) {
        int32_t v = vs[j], w = T.count[v], b = poff[j];
        for (int32_t u = T.parent[v]; u != -1; u = T.parent[u]) {
            int32_t it = T.item[u];
            buf[b + T.depth[u]] = it;
            atomicAdd(&cnt[it], w);
        }
    }
    __syncthreads();

    // 4.3 Filtro e compactação dos caminhos (removendo os vazios).
    int32_t* noff = ar.scratch<int32_t>(m + 1);
    int32_t* pidx = ar.scratch<int32_t>(m + 1);
    if (ar.failed) return fail();
    const int32_t P2 = block_scan(
        [&](int32_t j) {
            int32_t c = 0;
            for (int32_t p = poff[j]; p < poff[j + 1]; ++p) c += cnt[buf[p]] >= minsup;
            return c;
        },
        m, noff, sh);
    const int32_t n2 = block_scan([&](int32_t j) { return int32_t(noff[j + 1] > noff[j]); }, m, pidx, sh);
    C.base_items = P2;
    if (n2 == 0) {
        ar.top = top_mark;
        return true;  // árvore vazia
    }
    int32_t* citems = ar.scratch<int32_t>(P2);
    int32_t* coff = ar.scratch<int32_t>(n2 + 1);
    int32_t* cw = ar.scratch<int32_t>(n2);
    int32_t* ord = ar.scratch<int32_t>(n2);
    int32_t* tmp = ar.scratch<int32_t>(n2);
    if (ar.failed) return fail();
    // O que ainda falta reservar depois da ordenação, contando a
    // árvore com N = 0, é um limite inferior exato; se nem isso cabe, a
    // construção estouraria depois da ordenação (a parte cara: no webdocs,
    // 60–200 ms por construção descartada). Falha já, com o mesmo resultado.
    {
        auto al = [](int64_t n) { return Arena::align(size_t(n) * sizeof(int32_t)); };
        const size_t rest = al(n2 + 1) * 3 + al(P2) + al(n2) + al(y + 1) * 2 + al(y) * 2 +
                            al(int64_t(n2) * sparse_levels(n2));
        if (ar.top - ar.bottom < rest) return fail();
    }
    for (int32_t j = tid; j < m; j += kBlock) {
        if (noff[j + 1] == noff[j]) continue;
        int32_t k = pidx[j], o = noff[j];
        coff[k] = o;
        cw[k] = T.count[vs[j]];
        ord[k] = k;
        for (int32_t p = poff[j]; p < poff[j + 1]; ++p)
            if (cnt[buf[p]] >= minsup) citems[o++] = buf[p];
    }
    if (tid == 0) coff[n2] = P2;
    __syncthreads();

    // 4.4 Ordenação lexicográfica dos caminhos e reescrita em ordem.
    int32_t* sorted = block_merge_sort(ord, tmp, n2, citems, coff);
    int32_t* soff = ar.scratch<int32_t>(n2 + 1);
    int32_t* sitems = ar.scratch<int32_t>(P2);
    int32_t* lcp = ar.scratch<int32_t>(n2);
    int32_t* nbase = ar.scratch<int32_t>(n2 + 1);
    int32_t* W = ar.scratch<int32_t>(n2 + 1);
    if (ar.failed) return fail();
    block_scan([&](int32_t i) { return coff[sorted[i] + 1] - coff[sorted[i]]; }, n2, soff, sh);
    for (int32_t i = tid; i < n2; i += kBlock) {
        int32_t src = coff[sorted[i]], dst = soff[i], len = soff[i + 1] - dst;
        for (int32_t d = 0; d < len; ++d) sitems[dst + d] = citems[src + d];
    }
    __syncthreads();
    block_scan([&](int32_t i) { return cw[sorted[i]]; }, n2, W, sh);

    // LCP, nós novos e teste de caminho único (cada caminho estende o anterior).
    bool not_single = false;
    for (int32_t i = tid; i < n2; i += kBlock) {
        int32_t l = path_lcp(sitems, soff, i);
        lcp[i] = l;
        nbase[i] = soff[i + 1] - soff[i] - l;
        if (i > 0 && l != soff[i] - soff[i - 1]) not_single = true;
    }
    C.single = !__syncthreads_or(not_single);
    const int32_t N = block_scan([&](int32_t i) { return nbase[i]; }, n2, nbase, sh);

    // Árvore no fundo da arena.
    C.n_nodes = N;
    C.item = ar.push<int32_t>(N);
    C.count = ar.push<int32_t>(N);
    C.parent = ar.push<int32_t>(N);
    C.depth = ar.push<int32_t>(N);
    C.hdr_off = ar.push<int32_t>(y + 1);
    C.hdr_nodes = ar.push<int32_t>(N);
    C.support = ar.push<int32_t>(y);
    C.fitems = ar.push<int32_t>(y);
    const int levels = sparse_levels(n2);
    int32_t* node_tx = ar.scratch<int32_t>(N);
    int32_t* st = ar.scratch<int32_t>(int64_t(n2) * levels);
    int32_t* cursor = ar.scratch<int32_t>(y + 1);
    if (ar.failed) return fail();

    write_nodes(sitems, soff, lcp, nbase, n2, C.item, C.depth, node_tx, tid, kBlock);
    for (int32_t i = tid; i < n2; i += kBlock) st[i] = lcp[i];
    for (int32_t i = tid; i <= y; i += kBlock) cursor[i] = 0;
    __syncthreads();
    for (int j = 1; j < levels; ++j) {
        sparse_level(st, n2, j, tid, kBlock);
        __syncthreads();
    }
    node_parents(st, levels, lcp, nbase, n2, N, C.depth, node_tx, C.parent, tid, kBlock);
    node_counts(st, levels, W, n2, N, C.depth, node_tx, C.count, tid, kBlock);

    // Cabeçalho: contagem de nós por item, scan e posicionamento.
    for (int32_t v = tid; v < N; v += kBlock) atomicAdd(&cursor[C.item[v]], 1);
    __syncthreads();
    block_scan([&](int32_t i) { return cursor[i]; }, y, C.hdr_off, sh);
    for (int32_t i = tid; i < y; i += kBlock) {
        cursor[i] = C.hdr_off[i];
        C.support[i] = cnt[i] >= minsup ? cnt[i] : 0;
    }
    __syncthreads();
    for (int32_t v = tid; v < N; v += kBlock) C.hdr_nodes[atomicAdd(&cursor[C.item[v]], 1)] = v;
    // Itens frequentes em ordem decrescente.
    C.n_fitems = block_scan([&](int32_t i) { return int32_t(cnt[y - 1 - i] >= minsup); }, y, cursor, sh);
    for (int32_t i = tid; i < y; i += kBlock)
        if (cnt[y - 1 - i] >= minsup) C.fitems[cursor[i]] = y - 1 - i;
    __syncthreads();

    ar.top = top_mark;
    return true;
}

// ---------------------------------------------------------------------------
// Emissão de itemsets (4.5 e 4.7).

__device__ __forceinline__ unsigned long long popcount_prefix(unsigned long long m) {
    // Total de bits 1 nos inteiros 0 .. m-1.
    // Divisões por potências de 2 como deslocamentos (a divisão de 64 bits é
    // emulada e custava dezenas de instruções por bit, por itemset).
    unsigned long long s = 0;
    for (int b = 0; b < 63; ++b) {
        const unsigned long long half = 1ull << b;
        if (half > m) break;
        s += (m >> (b + 1)) << b;
        const unsigned long long r = m & ((half << 1) - 1);
        s += r > half ? r - half : 0;
    }
    return s;
}

// Thread 0: emite suffix[0..len) com suporte sup.
__device__ void emit_one(const MineCtx& cx, int32_t root, const int32_t* suffix, int32_t len, int32_t sup,
                         long long& sets, OutputSummary& sum) {
    ++sets;
    if (cx.write == 2) {
        uint64_t h = 0;
        for (int32_t k = 0; k < len; ++k) h += item_mix(cx.ids[suffix[k]]);
        sum.add_set(h, len, sup);
        return;
    }
    if (!cx.write) {
        atomicAdd(&cx.root_sets[root], 1ull);
        atomicAdd(&cx.root_items[root], (unsigned long long)len);
        return;
    }
    unsigned long long s = atomicAdd(cx.cnt_sets, 1ull);
    unsigned long long it = atomicAdd(cx.cnt_items, (unsigned long long)len);
    if (s >= cx.cap_sets || it + len > cx.cap_items) {
        atomicExch(cx.out_overflow, 1);
        return;
    }
    for (int32_t k = 0; k < len; ++k) cx.out_items[it + k] = suffix[k];
    cx.out_start[s] = int64_t(it);
    cx.out_len[s] = len;
    cx.out_sup[s] = sup;
}

// 4.5 Caminho único: todas as combinações não vazias dos L itens do caminho,
// com suporte do nó mais profundo escolhido. Em C.single os ids dos nós
// coincidem com a profundidade.
__device__ void emit_single_path(const MineCtx& cx, int32_t root, const int32_t* suffix, int32_t k, const TreeView& C,
                                 long long& sets, OutputSummary& sum, Shared& sh) {
    const int32_t L = C.n_nodes;
    if (L > 40) {  // 2^40 itemsets: não cabe em lugar nenhum
        if (threadIdx.x == 0) atomicExch(cx.error_flag, 1);
        return;
    }
    const unsigned long long total = (1ull << L) - 1;
    const unsigned long long total_items = total * k + (unsigned long long)L * (1ull << (L - 1));
    if (threadIdx.x == 0) sets += total;
    if (cx.write == 2) {
        // Cada thread percorre um trecho contíguo dos índices em
        // código de Gray (g = i ^ (i >> 1)); de i - 1 para i muda só o bit
        // ctz(i), e a soma dos item_mix muda de um item: O(1) por itemset em
        // vez de O(L). A ordem não importa para o resumo (soma comutativa).
        const unsigned long long chunk = (total + kBlock - 1) / kBlock;
        const unsigned long long lo = 1 + threadIdx.x * chunk;
        const unsigned long long hi = min(total, lo + chunk - 1);
        if (lo > hi) return;
        unsigned long long g = lo ^ (lo >> 1);
        uint64_t h = 0;
        for (int32_t j = 0; j < k; ++j) h += item_mix(cx.ids[suffix[j]]);
        for (unsigned long long m = g; m; m &= m - 1) h += item_mix(cx.ids[C.item[__ffsll(m) - 1]]);
        sum.add_set(h, k + __popcll(g), C.count[63 - __clzll(g)]);
        for (unsigned long long i = lo + 1; i <= hi; ++i) {
            const int32_t b = __ffsll(i) - 1;
            g ^= 1ull << b;
            const uint64_t x = item_mix(cx.ids[C.item[b]]);
            h = g >> b & 1 ? h + x : h - x;
            sum.add_set(h, k + __popcll(g), C.count[63 - __clzll(g)]);
        }
        return;
    }
    if (!cx.write) {
        if (threadIdx.x == 0) {
            atomicAdd(&cx.root_sets[root], total);
            atomicAdd(&cx.root_items[root], total_items);
        }
        return;
    }
    if (threadIdx.x == 0) {
        sh.u0 = atomicAdd(cx.cnt_sets, total);
        sh.u1 = atomicAdd(cx.cnt_items, total_items);
        if (sh.u0 + total > cx.cap_sets || sh.u1 + total_items > cx.cap_items) atomicExch(cx.out_overflow, 1);
    }
    __syncthreads();
    const unsigned long long s0 = sh.u0, i0 = sh.u1;
    __syncthreads();
    if (s0 + total > cx.cap_sets || i0 + total_items > cx.cap_items) return;
    for (unsigned long long mask = threadIdx.x + 1; mask <= total; mask += kBlock) {
        unsigned long long s = s0 + mask - 1;
        unsigned long long it = i0 + (mask - 1) * k + popcount_prefix(mask);
        cx.out_start[s] = int64_t(it);
        int32_t len = k + __popcll(mask);
        cx.out_len[s] = len;
        cx.out_sup[s] = C.count[63 - __clzll(mask)];
        for (int32_t j = 0; j < k; ++j) cx.out_items[it++] = suffix[j];
        for (unsigned long long m = mask; m; m &= m - 1) cx.out_items[it++] = C.item[__ffsll(m) - 1];
    }
}

// ---------------------------------------------------------------------------
// Fila global (Fase 5): vetor circular com head/tail atômicos e um número de
// sequência por posição (q_seq = posição + 1 quando a tarefa está publicada,
// 0 quando a posição está livre).

__device__ bool try_enqueue(const MineCtx& cx, const Task& t) {
    volatile unsigned long long* vtail = cx.q_tail;
    volatile unsigned long long* vhead = cx.q_head;
    for (int attempt = 0; attempt < 64; ++attempt) {
        unsigned long long tl = *vtail, hd = *vhead;
        if (tl - hd >= cx.q_cap) return false;  // 5.6 fila cheia
        if (atomicCAS(cx.q_tail, tl, tl + 1) != tl) continue;
        unsigned long long slot = tl % cx.q_cap;
        volatile unsigned long long* vseq = cx.q_seq + slot;
        while (*vseq != 0) __nanosleep(32);  // consumidor anterior ainda lendo
        cx.q_task[slot] = t;
        __threadfence();
        atomicExch(cx.q_seq + slot, tl + 1);
        return true;
    }
    return false;
}

__device__ bool try_dequeue(const MineCtx& cx, Task& out) {
    volatile unsigned long long* vtail = cx.q_tail;
    volatile unsigned long long* vhead = cx.q_head;
    while (true) {
        unsigned long long hd = *vhead, tl = *vtail;
        if (hd >= tl) return false;
        if (atomicCAS(cx.q_head, hd, hd + 1) != hd) continue;
        unsigned long long slot = hd % cx.q_cap;
        volatile unsigned long long* vseq = cx.q_seq + slot;
        while (*vseq != hd + 1) __nanosleep(32);  // produtor ainda escrevendo
        __threadfence();
        out = cx.q_task[slot];
        __threadfence();
        atomicExch(cx.q_seq + slot, 0ull);
        return true;
    }
}

// Pool da fila dinâmica: blocos de 2^c bytes (classe c), tirados
// da lista livre da classe ou, se ela estiver vazia, do fim do pool; uma
// tarefa kSubtree devolve o seu bloco ao terminar. Antes, o pool só crescia:
// com grain pequeno ele esgotava no começo e as árvores grandes do fim ficavam
// num bloco só. Cada lista é uma pilha sem trava; a cabeça guarda
// (marca << 40) | (deslocamento / 16 + 1), e a marca, incrementada a cada
// troca, evita o problema ABA. O próximo da pilha fica nos 8 primeiros bytes
// do bloco livre. Só a thread 0 chama.
constexpr int kPoolClasses = 48;
constexpr unsigned long long kPoolOffMask = (1ull << 40) - 1;

__host__ __device__ inline size_t pool_task_bytes(int32_t n_nodes, int32_t n_items, int32_t depth) {
    auto al = [](size_t n) { return (n * 4 + 15) & ~size_t(15); };
    return 5 * al(n_nodes) + al(n_items + 1) + 2 * al(n_items) + al(depth);
}

__device__ inline int pool_class(size_t bytes) { return max(8, 64 - __clzll((unsigned long long)bytes - 1)); }

__device__ unsigned long long task_pool_alloc(const MineCtx& cx, int c) {
    volatile unsigned long long* vhead = cx.pool_free + c;
    unsigned long long h = *vhead;
    while (h & kPoolOffMask) {
        const unsigned long long off = ((h & kPoolOffMask) - 1) << 4;
        const unsigned long long next = *(volatile unsigned long long*)(cx.pool + off);
        const unsigned long long prev = atomicCAS(cx.pool_free + c, h, (((h >> 40) + 1) << 40) | next);
        if (prev == h) return off;
        h = prev;
    }
    const unsigned long long sz = 1ull << c;
    const unsigned long long off = atomicAdd(cx.pool_used, sz);
    return off + sz <= cx.pool_bytes ? off : ~0ull;
}

__device__ void task_pool_free(const MineCtx& cx, int c, unsigned long long off) {
    volatile unsigned long long* vhead = cx.pool_free + c;
    unsigned long long h = *vhead;
    while (true) {
        *(volatile unsigned long long*)(cx.pool + off) = h & kPoolOffMask;
        __threadfence();
        const unsigned long long prev = atomicCAS(cx.pool_free + c, h, (((h >> 40) + 1) << 40) | ((off >> 4) + 1));
        if (prev == h) return;
        h = prev;
    }
}

// Copia a árvore C e o sufixo para o pool e enfileira. Devolve false se não houver
// espaço no pool ou na fila (o chamador processa localmente).
__device__ bool publish_subtree(const MineCtx& cx, const TreeView& C, const int32_t* suffix, int32_t depth,
                                int32_t root, Shared& sh) {
    const int32_t N = C.n_nodes, y = C.n_items;
    auto al = [](size_t n) { return (n * 4 + 15) & ~size_t(15); };
    if (threadIdx.x == 0) {
        // Com a fila abastecida, ninguém está ocioso esperando esta
        // árvore; publicar só gastaria cópia e pool.
        volatile unsigned long long *vtail = cx.q_tail, *vhead = cx.q_head;
        sh.u0 = *vtail - *vhead >= cx.q_low ? ~0ull : task_pool_alloc(cx, pool_class(pool_task_bytes(N, y, depth)));
    }
    __syncthreads();
    const unsigned long long off = sh.u0;
    __syncthreads();
    if (off == ~0ull) return false;
    char* p = cx.pool + off;
    auto take = [&](size_t n) {
        int32_t* r = reinterpret_cast<int32_t*>(p);
        p += al(n);
        return r;
    };
    TreeView D = C;
    D.item = take(N);
    D.count = take(N);
    D.parent = take(N);
    D.depth = take(N);
    D.hdr_nodes = take(N);
    D.hdr_off = take(y + 1);
    D.support = take(y);
    D.fitems = take(y);
    int32_t* suf = take(depth);
    for (int32_t i = threadIdx.x; i < N; i += kBlock) {
        D.item[i] = C.item[i];
        D.count[i] = C.count[i];
        D.parent[i] = C.parent[i];
        D.depth[i] = C.depth[i];
        D.hdr_nodes[i] = C.hdr_nodes[i];
    }
    for (int32_t i = threadIdx.x; i <= y; i += kBlock) D.hdr_off[i] = C.hdr_off[i];
    for (int32_t i = threadIdx.x; i < y; i += kBlock) D.support[i] = C.support[i];
    for (int32_t i = threadIdx.x; i < C.n_fitems; i += kBlock) D.fitems[i] = C.fitems[i];
    for (int32_t i = threadIdx.x; i < depth; i += kBlock) suf[i] = suffix[i];
    __syncthreads();
    if (threadIdx.x == 0) {
        __threadfence();
        Task t{D, suf, depth, root, kSubtree};
        atomicAdd(cx.pending, 1ull);  // 5.5: antes de publicar
        bool ok = try_enqueue(cx, t);
        if (ok) {
            atomicAdd(cx.n_enqueued, 1ull);
        } else {
            atomicAdd(cx.pending, ~0ull);  // desfaz o incremento
            task_pool_free(cx, pool_class(pool_task_bytes(N, y, depth)), off);
        }
        sh.i0 = ok;
    }
    __syncthreads();
    const bool ok = sh.i0;
    __syncthreads();
    return ok;
}

// ---------------------------------------------------------------------------
// Processamento de tarefas com pilha explícita (4.6).

struct BlockWork {
    long long sets = 0;  // significativo só na thread 0
    int tasks = 0;
    OutputSummary sum;   // write == 2: resumo dos itemsets emitidos por esta thread

    // Soma o resumo desta thread ao global (fim do kernel, todas as threads).
    __device__ void flush(const MineCtx& cx) const {
        if (cx.write != 2 || sum.n == 0) return;
        atomicAdd(&cx.summary[0], (unsigned long long)sum.n);
        atomicAdd(&cx.summary[1], (unsigned long long)sum.sum_sup);
        atomicAdd(&cx.summary[2], (unsigned long long)sum.hash);
    }
};

// --task-log: registra uma construção (fora de linha, para não pesar nos
// registradores do kernel quando o log está desligado).
__device__ void log_build(const MineCtx& cx, unsigned long long t_build, int32_t depth, bool built,
                                       const TreeView& C, int32_t root, int32_t y) {
    const unsigned long long k = atomicAdd(cx.tlog_n, 1ull);
    if (k >= cx.tlog_cap) return;
    unsigned long long* e = cx.tlog + k * kTaskLog;
    e[0] = t_build;
    e[1] = global_ns();
    e[2] = blockIdx.x;
    e[3] = (unsigned long long)depth;
    e[4] = built ? (unsigned long long)C.base_items : ~0ull;
    e[5] = built ? (unsigned long long)C.n_nodes : ~0ull;
    e[6] = (unsigned long long)root;
    e[7] = (unsigned long long)y;
}

// Expande o item y da árvore T (sufixo com depth itens já em suffix): emite
// suffix ∪ {y}, constrói a árvore condicional e decide o destino dela.
// Devolve true se um quadro novo foi empilhado. kHooks: versão com os ganchos de
// teste (force_ovf), lançada só quando eles estão ligados: a comparação no
// caminho quente deixava a estática ~1 % mais lenta.
template <bool kHooks>
__device__ bool expand(const MineCtx& cx, const TreeView& T, int32_t y, int32_t depth, int32_t root, int32_t* suffix,
                       Frame* frames, int32_t& n_frames, Arena& ar, int32_t* smem_hist, bool dynamic, BlockWork& bw,
                       Shared& sh) {
    if (threadIdx.x == 0) {
        suffix[depth] = y;
        emit_one(cx, root, suffix, depth + 1, T.support[y], bw.sets, bw.sum);
    }
    __syncthreads();
    const size_t mark = ar.bottom;
    TreeView C;
    ++bw.tasks;
    const unsigned long long t_build = cx.tlog ? global_ns() : 0;
    bool built = build_conditional(T, y, cx.minsup, ar, C, smem_hist, cx.hist_cap, sh);
    if (kHooks && cx.force_ovf == depth + 1 && built) {  // testes: estouro forçado (a árvore é descartada)
        ar.bottom = mark;
        built = false;
    }
    if (cx.tlog && threadIdx.x == 0) log_build(cx, t_build, depth + 1, built, C, root, y);
    if (!built) {
        // 4.8 Estouro: registra suffix ∪ {y} para o host.
        if (threadIdx.x == 0 && cx.write) {
            int k = atomicAdd(cx.ovf_count, 1);
            if (k < cx.max_ovf) {
                for (int32_t j = 0; j <= depth; ++j) cx.ovf_suffix[int64_t(k) * cx.max_depth + j] = suffix[j];
                cx.ovf_len[k] = depth + 1;
            } else {
                atomicExch(cx.error_flag, 2);
            }
        }
        __syncthreads();
        return false;
    }
    if (C.n_nodes == 0) {
        ar.bottom = mark;
        return false;
    }
    if (C.single) {
        emit_single_path(cx, root, suffix, depth + 1, C, bw.sets, bw.sum, sh);
        __syncthreads();
        ar.bottom = mark;
        return false;
    }
    // 5.3/5.4 Na dinâmica, árvores com base grande viram tarefas da fila.
    if (dynamic && C.base_items >= cx.grain && publish_subtree(cx, C, suffix, depth + 1, root, sh)) {
        ar.bottom = mark;
        return false;
    }
    if (threadIdx.x == 0) frames[n_frames] = Frame{C, 0, C.n_fitems, depth + 1, mark};
    ++n_frames;
    __syncthreads();
    return true;
}

// Tarefa kPrebuilt: o que expand faria com o item raiz depois de construir a
// árvore condicional, mas com a árvore já pronta e dividida por filho.
__device__ void start_prebuilt(const MineCtx& cx, const Task& task, int32_t* suffix, Frame* frames, int32_t& n_frames,
                               Arena& ar, BlockWork& bw, Shared& sh) {
    const int32_t y = cx.root.fitems[task.root], depth = cx.prefix_len;
    const TreeView& C = task.t;
    if (threadIdx.x == 0) {
        suffix[depth] = y;
        if (task.item < 0) emit_one(cx, task.root, suffix, depth + 1, cx.root.support[y], bw.sets, bw.sum);
    }
    __syncthreads();
    if (task.item < 0) {
        ++bw.tasks;
        if (C.n_nodes > 0 && C.single) {
            emit_single_path(cx, task.root, suffix, depth + 1, C, bw.sets, bw.sum, sh);
            __syncthreads();
        }
        return;
    }
    // Um quadro que expande só o filho task.item (sem outra chamada de expand
    // no kernel: cada uma, inline, custava registradores e derramava na pilha).
    if (threadIdx.x == 0) frames[0] = Frame{C, task.item, task.item + 1, depth + 1, ar.bottom};
    n_frames = 1;
    __syncthreads();
}

// Esvazia a pilha de quadros (busca em profundidade local).
template <bool kHooks>
__device__ void run_stack(const MineCtx& cx, int32_t root, int32_t* suffix, Frame* frames, int32_t n_frames,
                          Arena& ar, int32_t* smem_hist, bool dynamic, BlockWork& bw, Shared& sh) {
    int32_t iter = 0;
    while (n_frames > 0) {
        Frame& F = frames[n_frames - 1];
        const int32_t next = F.next;
        if (next >= F.stop) {
            ar.bottom = F.mark;
            --n_frames;
            __syncthreads();
            continue;
        }
        const TreeView t = F.t;
        const int32_t depth = F.depth;
        __syncthreads();
        // Saída estourada numa tentativa abortável: para também no
        // meio da tarefa (uma subárvore inteira num bloco só, com os outros
        // blocos já parados, serializava o resto: chess 0,35 2,9 s). A leitura
        // global fica a cada 64 quadros: a cada quadro, a latência dela deixava
        // a estática 2–3 % mais lenta, e a cada 8 ainda ~1 %.
        const bool check = cx.abort_ovf && (++iter & 63) == 0;
        if (threadIdx.x == 0) {
            F.next = next + 1;
            if (check) sh.i0 = *(volatile int*)cx.out_overflow;
        }
        __syncthreads();
        if (check && sh.i0) return;
        expand<kHooks>(cx, t, t.fitems[next], depth, root, suffix, frames, n_frames, ar, smem_hist, dynamic, bw, sh);
    }
}

// Reserva no fundo da arena a pilha de quadros e o sufixo, e copia o prefixo.
__device__ Arena open_arena(const MineCtx& cx, int slot, Frame*& frames, int32_t*& suffix) {
    Arena ar{cx.arenas + size_t(slot) * cx.arena_bytes, 0, cx.arena_bytes, false};
    frames = ar.push<Frame>(cx.max_depth + 1);
    suffix = ar.push<int32_t>(cx.max_depth + 1);
    for (int32_t i = threadIdx.x; i < cx.prefix_len; i += kBlock) suffix[i] = cx.prefix[i];
    __syncthreads();
    return ar;
}

// ---------------------------------------------------------------------------
// Fase 4: um bloco por item da árvore raiz.

template <bool kHooks>
__global__ void FPG_MINE_BOUNDS mine_static_kernel(MineCtx cx) {
    extern __shared__ int32_t smem_hist[];
    __shared__ Shared sh;
    const int32_t root = cx.root_lo + blockIdx.x;

    // Reserva uma arena livre (no máximo n_slots blocos residentes ao mesmo tempo).
    if (threadIdx.x == 0) {
        int s = blockIdx.x % cx.n_slots;
        while (atomicCAS(&cx.slot_lock[s], 0, 1) != 0) s = (s + 1) % cx.n_slots;
        sh.i1 = s;
        sh.i0 = cx.abort_ovf && *(volatile int*)cx.out_overflow;
    }
    __syncthreads();
    const int slot = sh.i1;
    const bool skip = sh.i0;
    const long long t0 = clock64();

    Frame* frames;
    int32_t* suffix;
    Arena ar = open_arena(cx, slot, frames, suffix);
    BlockWork bw;
    int32_t n_frames = 0;
    if (!skip) {
        expand<kHooks>(cx, cx.root, cx.root.fitems[root], cx.prefix_len, root, suffix, frames, n_frames, ar, smem_hist, false,
               bw, sh);
        run_stack<kHooks>(cx, root, suffix, frames, n_frames, ar, smem_hist, false, bw, sh);
    }
    bw.flush(cx);

    __syncthreads();
    if (threadIdx.x == 0) {
        long long dt = clock64() - t0;
        int b = blockIdx.x;
        cx.blk_cycles[b] = dt;
        cx.blk_busy[b] = dt;
        cx.blk_tasks[b] = bw.tasks;
        cx.blk_sets[b] = bw.sets;
        cx.blk_slot[b] = slot;
        __threadfence();
        atomicExch(&cx.slot_lock[slot], 0);
    }
}

// ---------------------------------------------------------------------------
// Fase 5: blocos persistentes consumindo a fila global.

template <bool kHooks>
__global__ void FPG_MINE_BOUNDS mine_dynamic_kernel(MineCtx cx) {
    extern __shared__ int32_t smem_hist[];
    __shared__ Shared sh;
    const int slot = blockIdx.x;
    const long long t0 = clock64();
    long long busy = 0;
    Frame* frames;
    int32_t* suffix;
    Arena ar = open_arena(cx, slot, frames, suffix);
    const size_t base_bottom = ar.bottom;
    BlockWork bw;
    while (true) {
        if (threadIdx.x == 0) {
            int state;
            if (cx.abort_ovf && *(volatile int*)cx.out_overflow) state = 2;
            else if (try_dequeue(cx, sh.task)) state = 1;
            else if (*(volatile unsigned long long*)cx.pending == 0) state = 2;
            else state = 0;
            sh.i0 = state;
        }
        __syncthreads();
        const int state = sh.i0;
        const Task task = sh.task;
        __syncthreads();
        if (state == 2) break;
        if (state == 0) {
            __nanosleep(256);
            continue;
        }
        const long long tb = clock64();
        ar.bottom = base_bottom;
        int32_t n_frames = 0;
        if (task.kind == kRootItem) {
            expand<kHooks>(cx, cx.root, cx.root.fitems[task.root], cx.prefix_len, task.root, suffix, frames, n_frames, ar,
                   smem_hist, true, bw, sh);
        } else if (task.kind == kPrebuilt) {
            start_prebuilt(cx, task, suffix, frames, n_frames, ar, bw, sh);
        } else {
            for (int32_t i = threadIdx.x; i < task.depth; i += kBlock) suffix[i] = task.suffix[i];
            const bool one = task.kind == kFrame;
            if (threadIdx.x == 0)
                frames[0] = Frame{task.t, one ? task.item : 0, one ? task.item + 1 : task.t.n_fitems, task.depth,
                                  ar.bottom};
            n_frames = 1;
            __syncthreads();
        }
        run_stack<kHooks>(cx, task.root, suffix, frames, n_frames, ar, smem_hist, true, bw, sh);
        busy += clock64() - tb;
        __syncthreads();
        if (threadIdx.x == 0) {
            // A árvore e o sufixo da tarefa voltam ao pool.
            if (task.kind == kSubtree)
                task_pool_free(cx, pool_class(pool_task_bytes(task.t.n_nodes, task.t.n_items, task.depth)),
                          (unsigned long long)(reinterpret_cast<const char*>(task.t.item) - cx.pool));
            __threadfence();
            atomicAdd(cx.pending, ~0ull);  // 5.5: tarefa concluída
        }
    }
    bw.flush(cx);
    if (threadIdx.x == 0) {
        cx.blk_cycles[slot] = clock64() - t0;
        cx.blk_busy[slot] = busy;
        cx.blk_tasks[slot] = bw.tasks;
        cx.blk_sets[slot] = bw.sets;
        cx.blk_slot[slot] = slot;
    }
}

// ---------------------------------------------------------------------------
// Projeção de uma tarefa estourada X a partir da base pré-processada (4.8):
// {t ∩ [0, min X) : t ⊇ X}, filtrada por frequência. Como as transações estão
// em ranks crescentes, os itens < min X formam um prefixo de cada transação.

__global__ void project_len_kernel(const int32_t* items, const int32_t* off, int32_t n, const int32_t* X, int32_t k,
                                   int32_t* plen, int32_t* hist) {
    int32_t lo = X[0];
    for (int32_t j = 1; j < k; ++j) lo = min(lo, X[j]);
    for (int64_t t = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; t < n; t += int64_t(gridDim.x) * blockDim.x) {
        const int32_t b = off[t], e = off[t + 1];
        bool all = true;
        for (int32_t j = 0; j < k && all; ++j) {  // busca binária de cada item de X
            int32_t a = b, z = e;
            while (a < z) {
                int32_t m = (a + z) >> 1;
                if (items[m] < X[j]) a = m + 1; else z = m;
            }
            all = a < e && items[a] == X[j];
        }
        int32_t len = 0;
        if (all)
            for (int32_t p = b; p < e && items[p] < lo; ++p) {
                atomicAdd(&hist[items[p]], 1);
                ++len;
            }
        plen[t] = len;
    }
}

__global__ void project_count_kernel(const int32_t* items, const int32_t* off, int32_t n, const int32_t* plen,
                                     const int32_t* hist, int32_t minsup, int32_t* flen) {
    for (int64_t t = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; t < n; t += int64_t(gridDim.x) * blockDim.x) {
        int32_t c = 0;
        for (int32_t p = off[t]; p < off[t] + plen[t]; ++p) c += hist[items[p]] >= minsup;
        flen[t] = c;
    }
}

__global__ void project_write_kernel(const int32_t* items, const int32_t* off, int32_t n, const int32_t* plen,
                                     const int32_t* hist, int32_t minsup, const int32_t* fpos, const int32_t* tpos,
                                     int32_t* out_items, int32_t* out_off) {
    for (int64_t t = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; t < n; t += int64_t(gridDim.x) * blockDim.x) {
        if (fpos[t + 1] == fpos[t]) continue;
        int32_t o = fpos[t];
        out_off[tpos[t]] = o;
        for (int32_t p = off[t]; p < off[t] + plen[t]; ++p)
            if (hist[items[p]] >= minsup) out_items[o++] = items[p];
    }
}

// Compacta a saída: o itemset s (itens em out_items[start[s] .. + len[s])) vai
// para packed[noff[s] - base ..]. Uma thread por itemset.
__global__ void gather_sets_kernel(const int32_t* out_items, const int64_t* start, const int32_t* len,
                                   const int64_t* noff, int64_t base, int64_t ns, int32_t* packed) {
    for (int64_t s = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; s < ns; s += int64_t(gridDim.x) * blockDim.x) {
        const int32_t* src = out_items + start[s];
        int32_t* dst = packed + (noff[s] - base);
        for (int32_t k = 0; k < len[s]; ++k) dst[k] = src[k];
    }
}

// Saída em qualquer ordem: tamanho em bytes da linha de cada itemset,
// "id1 id2 ... (suporte)\n", com os itens na ordem em que estão.
__device__ __forceinline__ int32_t n_digits(uint32_t x) {
    int32_t n = 1;
    while (x >= 10) x /= 10, ++n;
    return n;
}

__global__ void text_len_kernel(const int32_t* out_items, const int64_t* start, const int32_t* len,
                                const int32_t* sup, const int32_t* rank_to_id, int64_t ns, int64_t* tlen) {
    for (int64_t s = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; s < ns; s += int64_t(gridDim.x) * blockDim.x) {
        const int32_t* it = out_items + start[s];
        int64_t n = len[s] + 3;  // espaços entre os itens e antes de "(", "(", ")", "\n"
        for (int32_t k = 0; k < len[s]; ++k) n += n_digits(uint32_t(rank_to_id[it[k]]));
        tlen[s] = n + n_digits(uint32_t(sup[s]));
    }
}

__device__ __forceinline__ char* write_uint(char* p, uint32_t x) {
    const int32_t n = n_digits(x);
    for (int32_t k = n - 1; k >= 0; --k, x /= 10) p[k] = char('0' + x % 10);
    return p + n;
}

// Escreve a linha do itemset s em text[toff[s] ..]. Uma thread por itemset.
__global__ void text_write_kernel(const int32_t* out_items, const int64_t* start, const int32_t* len,
                                  const int32_t* sup, const int32_t* rank_to_id, int64_t ns, const int64_t* toff,
                                  char* text) {
    for (int64_t s = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; s < ns; s += int64_t(gridDim.x) * blockDim.x) {
        const int32_t* it = out_items + start[s];
        char* p = text + toff[s];
        for (int32_t k = 0; k < len[s]; ++k) {
            p = write_uint(p, uint32_t(rank_to_id[it[k]]));
            *p++ = ' ';
        }
        *p++ = '(';
        p = write_uint(p, uint32_t(sup[s]));
        *p++ = ')';
        *p = '\n';
    }
}

// Saída canônica: a mesma linha, com os ids em ordem
// crescente (seleção do menor ainda não usado; os itemsets são curtos). O
// tamanho é o mesmo de text_len_kernel, que não depende da ordem dos itens.
__global__ void canon_write_kernel(const int32_t* out_items, const int64_t* start, const int32_t* len,
                                   const int32_t* sup, const int32_t* rank_to_id, int64_t ns, const int64_t* toff,
                                   char* text) {
    for (int64_t s = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; s < ns; s += int64_t(gridDim.x) * blockDim.x) {
        const int32_t* it = out_items + start[s];
        const int32_t l = len[s];
        char* p = text + toff[s];
        int64_t last = -1;
        for (int32_t k = 0; k < l; ++k) {
            int64_t best = INT64_MAX;
            for (int32_t j = 0; j < l; ++j) {
                const int64_t v = rank_to_id[it[j]];
                if (v > last && v < best) best = v;
            }
            p = write_uint(p, uint32_t(best));
            *p++ = ' ';
            last = best;
        }
        *p++ = '(';
        p = write_uint(p, uint32_t(sup[s]));
        *p++ = ')';
        *p = '\n';
    }
}

// Chave da janela r de uma linha canônica para refine_sort (segment_sort.cuh):
// os bytes [16r, 16r + 16) como dois inteiros big-endian, com zeros depois do
// fim da linha. Como '\n' é menor que qualquer outro byte de uma linha, a
// ordem das chaves é a ordem de bytes das linhas (a de `LC_ALL=C sort`).
struct TextKey {
    const char* text;
    const int64_t* off;
    __device__ bool operator()(int32_t r, int32_t line, uint64_t& hi, uint64_t& lo) const {
        const int64_t b = off[line] + 16 * int64_t(r), e = off[line + 1];
        uint64_t h = 0, l = 0;
        for (int k = 0; k < 8; ++k) h = (h << 8) | (b + k < e ? uint8_t(text[b + k]) : 0);
        for (int k = 8; k < 16; ++k) l = (l << 8) | (b + k < e ? uint8_t(text[b + k]) : 0);
        hi = h;
        lo = l;
        return b + 16 < e;
    }
};

// Saída canônica pequena ordenada por um bloco só. A ordem é a de
// TextKey/refine_sort: bytes da linha (com o '\n'), zeros depois do fim. Com
// poucas linhas, as ~15 chamadas do Thrust/CUB do caminho geral (sequência,
// rodadas do radix, scan, gather) custavam ~0,3–0,7 ms fixos.
constexpr int kSmallSortMax = 4096;

__device__ __forceinline__ bool line_less(const char* t, const int64_t* off, int32_t a, int32_t b) {
    if (a < 0 || b < 0) return b < 0 && a >= 0;  // sentinelas (-1) no fim
    int64_t pa = off[a], pb = off[b];
    const int64_t ea = off[a + 1], eb = off[b + 1];
    while (true) {
        const int ca = pa < ea ? uint8_t(t[pa]) : 0, cb = pb < eb ? uint8_t(t[pb]) : 0;
        if (ca != cb) return ca < cb;
        if (pa >= ea && pb >= eb) return a < b;
        ++pa;
        ++pb;
    }
}

__global__ void __launch_bounds__(1024) small_text_sort_kernel(const char* text, const int64_t* off, int32_t n,
                                                               char* dst) {
    __shared__ int32_t idx[kSmallSortMax];
    __shared__ int32_t pos[kSmallSortMax];  // texto < 2^31 bytes (finish_text)
    int32_t P = 1;
    while (P < n) P <<= 1;
    for (int32_t i = threadIdx.x; i < P; i += blockDim.x) idx[i] = i < n ? i : -1;
    __syncthreads();
    // Bitônica (P potência de 2, sentinelas no fim).
    for (int32_t k = 2; k <= P; k <<= 1)
        for (int32_t j = k >> 1; j > 0; j >>= 1) {
            for (int32_t i = threadIdx.x; i < P; i += blockDim.x) {
                const int32_t l = i ^ j;
                if (l > i) {
                    const int32_t a = idx[i], b = idx[l];
                    const bool up = (i & k) == 0;
                    if (up ? line_less(text, off, b, a) : line_less(text, off, a, b)) {
                        idx[i] = b;
                        idx[l] = a;
                    }
                }
            }
            __syncthreads();
        }
    if (threadIdx.x == 0) {
        int32_t acc = 0;
        for (int32_t i = 0; i < n; ++i) {
            pos[i] = acc;
            acc += int32_t(off[idx[i] + 1] - off[idx[i]]);
        }
    }
    __syncthreads();
    for (int32_t i = threadIdx.x; i < n; i += blockDim.x) {
        const int64_t b = off[idx[i]], e = off[idx[i] + 1];
        for (int64_t k = b; k < e; ++k) dst[pos[i] + k - b] = text[k];
    }
}

// Copia a linha idx[i] para dst[noff[i] ..]. Uma thread por linha.
__global__ void gather_lines_kernel(const char* text, const int64_t* off, const int32_t* idx, int64_t n,
                                    const int64_t* noff, char* dst) {
    for (int64_t i = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; i < n; i += int64_t(gridDim.x) * blockDim.x) {
        const int64_t b = off[idx[i]], e = off[idx[i] + 1];
        char* d = dst + noff[i];
        for (int64_t k = b; k < e; ++k) d[k - b] = text[k];
    }
}

struct LineLen {
    const int64_t* off;
    __device__ int64_t operator()(int32_t line) const { return off[line + 1] - off[line]; }
};

struct ToInt64 {
    __device__ int64_t operator()(int32_t x) const { return int64_t(x); }
};

struct IsNonEmpty {
    __device__ int32_t operator()(int32_t x) const { return x > 0; }
};

DeviceCsr project(const DeviceCsr& db, const std::vector<int32_t>& X, int32_t minsup, int32_t& n_items) {
    n_items = *std::min_element(X.begin(), X.end());
    const int32_t n = db.n();
    dvec<int32_t> dX(X.begin(), X.end()), plen(n), hist(std::max(n_items, 1), 0), flen(n + 1),
        tpos(n + 1);
    const int grid = std::max(1, std::min(div_up(n, 256), 1 << 16));
    project_len_kernel<<<grid, 256>>>(raw(db.items), raw(db.offsets), n, raw(dX), int32_t(X.size()), raw(plen),
                                      raw(hist));
    CUDA_CHECK_KERNEL();
    project_count_kernel<<<grid, 256>>>(raw(db.items), raw(db.offsets), n, raw(plen), raw(hist), minsup, raw(flen));
    CUDA_CHECK_KERNEL();
    thrust::transform(exec(), flen.begin(), flen.begin() + n, tpos.begin(), IsNonEmpty{});
    flen[n] = 0;
    tpos[n] = 0;
    thrust::exclusive_scan(exec(), flen.begin(), flen.end(), flen.begin());
    thrust::exclusive_scan(exec(), tpos.begin(), tpos.end(), tpos.begin());
    const int32_t total = flen[n], n_out = tpos[n];
    DeviceCsr out;
    out.items.resize(total);
    out.offsets.resize(n_out + 1);
    out.offsets[n_out] = total;
    project_write_kernel<<<grid, 256>>>(raw(db.items), raw(db.offsets), n, raw(plen), raw(hist), minsup, raw(flen),
                                        raw(tpos), raw(out.items), raw(out.offsets));
    CUDA_CHECK_KERNEL();
    return out;
}

// ---------------------------------------------------------------------------
// Host

// Árvore raiz de uma execução (a global ou a projetada de uma tarefa estourada).
struct RootJob {
    DeviceTree tree;
    std::vector<int32_t> prefix;
};

// exclude: itens que não viram raízes do kernel (tratados à parte); sup_out
// recebe o suporte de cada item, se não for nulo.
// ---------------------------------------------------------------------------
// Árvores condicionais de primeiro nível das raízes gigantes,
// construídas juntas pela grade inteira (Miner::prebuild).

// Bases condicionais: para cada nó v da lista (do item raiz seg[j]), sobe pelos
// pais escrevendo os itens em buf e soma o contador de v no histograma da raiz.
// Nós de origem de cada raiz k (cabeçalho de hdr_nodes a partir de first[k])
// nas posições nb[k]..nb[k+1]-1, e seg = k.
__global__ void gather_roots_kernel(const int32_t* hdr_nodes, const int64_t* first, const int64_t* nb, int32_t K,
                                    int64_t m, int32_t* nodes, int32_t* seg) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < m; j += int64_t(gridDim.x) * blockDim.x) {
        int32_t lo = 0, hi = K - 1;  // última raiz com nb[k] <= j
        while (lo < hi) {
            const int32_t mid = (lo + hi + 1) / 2;
            if (nb[mid] <= j) lo = mid;
            else hi = mid - 1;
        }
        nodes[j] = hdr_nodes[first[lo] + (j - nb[lo])];
        seg[j] = lo;
    }
}

// Base filtrada (P2) das raízes candidatas estimada por amostragem
// sistemática dos nós do cabeçalho: a amostra j da raiz k é o nó
// first[k] + j * stride[k], j < ns[k] (so = offsets das amostras). Passada 1:
// histograma ponderado dos itens dos caminhos amostrados (hist[k * Y + x]),
// soma dos pesos (sw) e das profundidades (sd) da amostra. Passada 2: itens dos
// caminhos amostrados com contagem estimada (sup_y * hist / sw) >= minsup (sf).
// Com stride 1 (todos os nós), sup_y = sw e a estimativa P * sf / sd é exata.
__device__ __forceinline__ int32_t sample_root(const int64_t* so, int32_t K, int64_t j) {
    int32_t lo = 0, hi = K - 1;  // última raiz com so[k] <= j
    while (lo < hi) {
        const int32_t mid = (lo + hi + 1) / 2;
        if (so[mid] <= j) lo = mid;
        else hi = mid - 1;
    }
    return lo;
}

__global__ void sample_hist_kernel(const int32_t* hdr_nodes, const int64_t* first, const int64_t* stride,
                                   const int64_t* so, int32_t K, int64_t n, const int32_t* item,
                                   const int32_t* count, const int32_t* parent, const int32_t* depth, int32_t Y,
                                   int32_t* hist, unsigned long long* sw, unsigned long long* sd) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < n; j += int64_t(gridDim.x) * blockDim.x) {
        const int32_t k = sample_root(so, K, j);
        const int32_t v = hdr_nodes[first[k] + (j - so[k]) * stride[k]], w = count[v];
        atomicAdd(&sw[k], (unsigned long long)w);
        atomicAdd(&sd[k], (unsigned long long)depth[v]);
        for (int32_t u = parent[v]; u != -1; u = parent[u]) atomicAdd(&hist[int64_t(k) * Y + item[u]], w);
    }
}

__global__ void sample_filt_kernel(const int32_t* hdr_nodes, const int64_t* first, const int64_t* stride,
                                   const int64_t* so, int32_t K, int64_t n, const int32_t* item,
                                   const int32_t* parent, int32_t Y, const int32_t* hist,
                                   const unsigned long long* sw, const int64_t* supy, int32_t minsup,
                                   unsigned long long* sf) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < n; j += int64_t(gridDim.x) * blockDim.x) {
        const int32_t k = sample_root(so, K, j);
        const int32_t v = hdr_nodes[first[k] + (j - so[k]) * stride[k]];
        const unsigned long long lim = (unsigned long long)minsup * sw[k];
        unsigned long long c = 0;
        for (int32_t u = parent[v]; u != -1; u = parent[u])
            c += (unsigned long long)hist[int64_t(k) * Y + item[u]] * (unsigned long long)supy[k] >= lim;
        if (c) atomicAdd(&sf[k], c);
    }
}

// Cada bloco percorre um trecho contíguo de nós (seg crescente: poucas raízes
// por trecho) e, se o histograma dessas raízes couber, acumula em memória
// compartilhada antes de somar no global: com um histograma pequeno (Y itens
// por raiz) e centenas de milhões de itens, os atômicos globais disputavam as
// mesmas posições (110 ms por lote no webdocs 0,08).
constexpr int kPreSmem = 12 * 1024;  // inteiros do histograma em memória compartilhada

__global__ void pre_extract_kernel(const int32_t* nodes, const int32_t* seg, int64_t m, const int32_t* item,
                                   const int32_t* count, const int32_t* parent, const int32_t* depth,
                                   const int32_t* poff, int32_t Y, int32_t* buf, int32_t* cnt,
                                   const int32_t* start = nullptr) {
    __shared__ int32_t sh[kPreSmem];
    const int64_t chunk = (m + gridDim.x - 1) / gridDim.x;
    const int64_t lo = blockIdx.x * chunk, hi = min(m, lo + chunk);
    if (lo >= hi) return;
    const int32_t k0 = seg[lo];
    const int64_t span = int64_t(seg[hi - 1] - k0 + 1) * Y;
    const bool local = span <= kPreSmem;
    if (local)
        for (int64_t i = threadIdx.x; i < span; i += blockDim.x) sh[i] = 0;
    __syncthreads();
    for (int64_t j = lo + threadIdx.x; j < hi; j += blockDim.x) {
        const int32_t v = nodes[j], w = count[v], b = poff[j];
        int32_t* c = local ? sh + int64_t(seg[j] - k0) * Y : cnt + int64_t(seg[j]) * Y;
        for (int32_t u = start ? start[j] : parent[v]; u != -1; u = parent[u]) {
            buf[b + depth[u]] = item[u];
            atomicAdd(&c[item[u]], w);
        }
    }
    __syncthreads();
    if (local)
        for (int64_t i = threadIdx.x; i < span; i += blockDim.x)
            if (sh[i]) atomicAdd(&cnt[int64_t(k0) * Y + i], sh[i]);
}

// Base de um conjunto X a partir da árvore
// global, para cada nó v do maior item de X. O caminho de v contém X se, subindo,
// aparecem todos os outros itens de X (os ranks decrescem para cima); a base é
// o que fica acima do nó do menor item de X. start[j] = pai desse nó (onde a
// extração começa) e len[j] = profundidade dele (itens acima); 0 / -1 se o
// caminho não contém X. xs: itens de X em ordem decrescente, sem o maior.
__global__ void set_base_kernel(const int32_t* nodes, const int32_t* seg, int64_t m, const int32_t* item,
                                const int32_t* parent, const int32_t* depth, const int32_t* xs, const int32_t* xoff,
                                int32_t* start, int32_t* len) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < m; j += int64_t(gridDim.x) * blockDim.x) {
        const int32_t* x = xs + xoff[seg[j]];
        const int32_t nx = xoff[seg[j] + 1] - xoff[seg[j]];
        int32_t u = nodes[j], p = 0;
        while (p < nx) {
            u = parent[u];
            if (u == -1 || item[u] < x[p]) break;
            if (item[u] == x[p]) ++p;
        }
        const bool ok = p == nx;
        start[j] = ok ? parent[u] : -1;
        len[j] = ok ? depth[u] : 0;
    }
}

// Tamanho de cada caminho filtrado (marcador + itens frequentes; 0 se não sobra
// item frequente) e itens da base filtrada por raiz.
__global__ void pre_len_kernel(const int32_t* seg, int64_t m, const int32_t* poff, const int32_t* buf,
                               const int32_t* cnt, int32_t Y, int32_t minsup, int32_t* flen,
                               unsigned long long* base_items) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < m; j += int64_t(gridDim.x) * blockDim.x) {
        const int32_t* c = cnt + int64_t(seg[j]) * Y;
        int32_t k = 0;
        for (int32_t p = poff[j]; p < poff[j + 1]; ++p) k += c[buf[p]] >= minsup;
        flen[j] = k ? k + 1 : 0;
        if (k) atomicAdd(&base_items[seg[j]], (unsigned long long)k);
    }
}

// Caminho filtrado: marcador da raiz (seg < K) e os itens frequentes + K, em
// ordem crescente; peso = contador do nó.
__global__ void pre_write_kernel(const int32_t* nodes, const int32_t* seg, int64_t m, const int32_t* poff,
                                 const int32_t* buf, const int32_t* cnt, const int32_t* count, int32_t Y, int32_t K,
                                 int32_t minsup, const int32_t* flen, const int32_t* foff, const int32_t* fidx,
                                 int32_t* out, int32_t* w, int32_t* off) {
    for (int64_t j = blockIdx.x * int64_t(blockDim.x) + threadIdx.x; j < m; j += int64_t(gridDim.x) * blockDim.x) {
        if (!flen[j]) continue;
        const int32_t* c = cnt + int64_t(seg[j]) * Y;
        int32_t o = foff[j];
        out[o++] = seg[j];
        for (int32_t p = poff[j]; p < poff[j + 1]; ++p)
            if (c[buf[p]] >= minsup) out[o++] = buf[p] + K;
        w[fidx[j]] = count[nodes[j]];
        off[fidx[j]] = foff[j];
    }
}

struct IsPositive {
    __host__ __device__ int32_t operator()(int32_t x) const { return x > 0; }
};
struct IsZero {
    __host__ __device__ bool operator()(int32_t x) const { return x == 0; }
};

// Descrição de uma árvore pré-construída dentro do vetor único de dados.
struct PreLayout {
    int32_t base;                    // id do nó marcador na árvore conjunta
    int32_t n;                       // nós da árvore condicional
    int64_t item, count, parent, depth, hdr_nodes;  // deslocamentos no vetor de dados
};

// Nós da árvore conjunta (fora os marcadores) para as árvores condicionais:
// item - K, pai local (-1 sob o marcador), profundidade - 1; conta os nós por
// (raiz, item), soma as profundidades por (raiz, item) (a base de cada
// construção dentro da árvore, para dimensionar a arena) e acha a maior
// profundidade (caminho único: nós = maior profundidade + 1).
__global__ void pre_nodes_kernel(const int32_t* gitem, const int32_t* gcount, const int32_t* gparent,
                                 const int32_t* gdepth, int32_t N, const PreLayout* lay, int32_t nk, int32_t K,
                                 int32_t Y, int32_t* data, int32_t* hcount, unsigned long long* depth_sum,
                                 int32_t* depth_max) {
    // Item 4: todas as threads do warp iteram juntas (para a redução no warp).
    // A profundidade máxima de cada árvore era um atomicMax por nó no mesmo
    // endereço (~100 mil nós por árvore no T40I10D1M); os nós de uma árvore são
    // contíguos, então quase todo warp é de uma árvore só e faz um atômico.
    const int64_t stride = int64_t(gridDim.x) * blockDim.x;
    for (int64_t b = blockIdx.x * int64_t(blockDim.x); b < N; b += stride) {
        const int64_t v = b + threadIdx.x;
        const bool ok = v < N && gdepth[v] != 0;  // marcadores ficam de fora
        int32_t lo = -1, d = -1;
        if (ok) {
            lo = 0;
            int32_t hi = nk - 1;  // última árvore com base < v
            while (lo < hi) {
                const int32_t mid = (lo + hi + 1) / 2;
                if (lay[mid].base < v) lo = mid;
                else hi = mid - 1;
            }
            const PreLayout& L = lay[lo];
            const int32_t l = int32_t(v) - L.base - 1, it = gitem[v] - K;
            d = gdepth[v] - 1;
            data[L.item + l] = it;
            data[L.count + l] = gcount[v];
            data[L.parent + l] = gparent[v] == L.base ? -1 : gparent[v] - L.base - 1;
            data[L.depth + l] = d;
        }
        {
            // Histograma por (árvore, item) agregado entre as threads do warp com a
            // mesma chave (um atômico por chave distinta no warp).
            const int64_t key = ok ? int64_t(lo) * Y + (gitem[v] - K) : -1;
            const unsigned peers = __match_any_sync(0xffffffffu, (unsigned long long)key);
            const unsigned sd = __reduce_add_sync(peers, unsigned(ok ? d : 0));
            if (ok && (threadIdx.x & 31) == unsigned(__ffs(peers) - 1)) {
                atomicAdd(&hcount[key], __popc(peers));
                atomicAdd(&depth_sum[key], (unsigned long long)sd);
            }
        }
        // Árvore do warp: a da primeira thread válida.
        const unsigned vm = __ballot_sync(0xffffffffu, ok);
        const int32_t tq = vm ? __shfl_sync(0xffffffffu, lo, __ffs(vm) - 1) : -1;
        if (__all_sync(0xffffffffu, !ok || lo == tq)) {
            const int32_t m = __reduce_max_sync(0xffffffffu, d);
            if ((threadIdx.x & 31) == 0 && vm) atomicMax(&depth_max[tq], m);
        } else if (ok) {
            atomicMax(&depth_max[lo], d);
        }
    }
}

// Posiciona cada nó no cabeçalho da sua árvore (cursor = início do item). Item
// 4: um atômico por (árvore, item) distinto no warp; cada thread fica com a
// posição base mais o seu posto entre as de mesma chave (a ordem dentro de um
// cabeçalho é livre).
__global__ void pre_header_kernel(const int32_t* gitem, const int32_t* gdepth, int32_t N, const PreLayout* lay,
                                  int32_t nk, int32_t K, int32_t Y, int32_t* data, int32_t* cursor) {
    const int64_t stride = int64_t(gridDim.x) * blockDim.x;
    const unsigned lane = threadIdx.x & 31;
    for (int64_t b = blockIdx.x * int64_t(blockDim.x); b < N; b += stride) {
        const int64_t v = b + threadIdx.x;
        const bool ok = v < N && gdepth[v] != 0;
        int32_t lo = 0;
        int64_t key = -1;
        if (ok) {
            int32_t hi = nk - 1;
            while (lo < hi) {
                const int32_t mid = (lo + hi + 1) / 2;
                if (lay[mid].base < v) lo = mid;
                else hi = mid - 1;
            }
            key = int64_t(lo) * Y + gitem[v] - K;
        }
        const unsigned peers = __match_any_sync(0xffffffffu, (unsigned long long)key);
        const unsigned leader = __ffs(peers) - 1;
        int32_t pos = 0;
        if (ok && lane == leader) pos = atomicAdd(&cursor[key], __popc(peers));
        pos = __shfl_sync(0xffffffffu, pos, leader);
        if (ok) data[lay[lo].hdr_nodes + pos + __popc(peers & ((1u << lane) - 1))] = int32_t(v) - lay[lo].base - 1;
    }
}

TreeView make_view(DeviceTree& t, dvec<int32_t>& fitems, int32_t minsup, const std::vector<char>& exclude = {},
                   std::vector<int32_t>* sup_out = nullptr) {
    std::vector<int32_t> sup(t.n_items), f;
    thrust::copy(t.item_support.begin(), t.item_support.end(), sup.begin());
    for (int32_t i = t.n_items - 1; i >= 0; --i)
        if (sup[i] >= minsup && !(i < int32_t(exclude.size()) && exclude[i])) f.push_back(i);
    if (sup_out) *sup_out = sup;
    fitems.assign(f.begin(), f.end());
    TreeView v;
    v.n_nodes = t.n_nodes;
    v.n_items = t.n_items;
    v.n_fitems = int32_t(f.size());
    v.item = raw(t.item);
    v.count = raw(t.count);
    v.parent = raw(t.parent);
    v.depth = raw(t.depth);
    v.hdr_off = raw(t.header_offsets);
    v.hdr_nodes = raw(t.header_nodes);
    v.support = raw(t.item_support);
    v.fitems = raw(fitems);
    return v;
}

template <typename T>
T* dalloc(dvec<T>& v, size_t n) {
    v.assign(std::max<size_t>(n, 1), T(0));
    return raw(v);
}

// Garante capacidade para n elementos sem zerar (o conteúdo é sempre escrito
// antes de ser lido); só realoca quando precisa crescer.
template <typename T>
T* grow(dvec<T>& v, size_t n) {
    n = std::max<size_t>(n, 1);
    if (v.size() < n) {
        v.clear();
        v.shrink_to_fit();
        v.resize(n);
    }
    return raw(v);
}

// Saída formatada acumulada na GPU: um pedaço por passada de escrita, com o
// texto das linhas e os inícios das linhas (n + 1, a partir de 0).
struct TextChunks {
    std::vector<dvec<char>> text;
    std::vector<dvec<int64_t>> off;
};

// Texto pronto da saída, que fica na GPU até a escrita: write o
// copia em pedaços de 8 MB e grava cada um, sem trazer o texto inteiro para o
// host (um buffer novo do tamanho da saída custava as faltas de página: 3,2 GB
// a ~2,7 GB/s). Dois buffers pagináveis reaproveitados (~17 GB/s; com
// *pinned* seriam ~26 GB/s, mas reservá-los custa ~9 ms, e a cópia já fica
// escondida atrás do fwrite): uma thread auxiliar copia o pedaço i + 1
// enquanto a principal grava o pedaço i. Os buffers usam páginas grandes
// (huge_alloc): com páginas de 4 KB, as faltas da primeira cópia em cada um
// custavam ~5 ms (39 MB: 8,0 → 2,4 ms).
struct GpuText final : DeviceText {
    dvec<char> data;
    static constexpr size_t kPiece = size_t(8) << 20;

    size_t bytes() const override { return data.size(); }
    void fetch(char* dst) const override {
        if (!data.empty()) CUDA_CHECK(cudaMemcpy(dst, raw(data), data.size(), cudaMemcpyDeviceToHost));
    }
    void write(FILE* f) const override {
        const size_t n = data.size();
        const char* src = raw(data);
        const size_t pieces = (n + kPiece - 1) / kPiece;
        if (pieces <= 1) {
            std::unique_ptr<char[]> one(new char[n]);
            if (n) CUDA_CHECK(cudaMemcpy(one.get(), src, n, cudaMemcpyDeviceToHost));
            std::fwrite(one.get(), 1, n, f);
            return;
        }
        struct HugeBuf {
            char* p = static_cast<char*>(huge_alloc(kPiece));
            ~HugeBuf() { huge_free(p, kPiece); }
            char* get() const { return p; }
        } buf[2];
        std::mutex m;
        std::condition_variable cv;
        size_t copied = 0, written = 0;  // pedaços prontos e já gravados
        std::exception_ptr error;
        int dev = 0;
        CUDA_CHECK(cudaGetDevice(&dev));
        std::thread copier([&] {
            try {
                CUDA_CHECK(cudaSetDevice(dev));
                for (size_t i = 0; i < pieces; ++i) {
                    {
                        // O buffer do pedaço i é o do pedaço i − 2: espera ele ser gravado.
                        std::unique_lock<std::mutex> lk(m);
                        cv.wait(lk, [&] { return i < written + 2; });
                    }
                    const size_t o = i * kPiece;
                    CUDA_CHECK(cudaMemcpy(buf[i % 2].get(), src + o, std::min(kPiece, n - o), cudaMemcpyDeviceToHost));
                    std::lock_guard<std::mutex> lk(m);
                    copied = i + 1;
                    cv.notify_all();
                }
            } catch (...) {
                std::lock_guard<std::mutex> lk(m);
                error = std::current_exception();
                cv.notify_all();
            }
        });
        for (size_t i = 0; i < pieces; ++i) {
            {
                std::unique_lock<std::mutex> lk(m);
                cv.wait(lk, [&] { return copied > i || error; });
                if (error) break;
            }
            std::fwrite(buf[i % 2].get(), 1, std::min(kPiece, n - i * kPiece), f);
            std::lock_guard<std::mutex> lk(m);
            written = i + 1;
            cv.notify_all();
        }
        copier.join();
        if (error) std::rethrow_exception(error);
    }
};

// Junta os pedaços e, na saída canônica (sort), ordena todas as linhas pela
// ordem de bytes com refine_sort (rodadas de 16 bytes, segment_sort.cuh); o
// texto pronto fica na GPU, em out.device_text.
void finish_text(TextChunks& ch, ItemsetList& out, bool sort, int64_t small_lines) {
    int64_t n = 0, bytes = 0;
    for (size_t c = 0; c < ch.text.size(); ++c) {
        n += int64_t(ch.off[c].size()) - 1;
        bytes += int64_t(ch.text[c].size());
    }
    if (n == 0) return;
    if (n >= INT32_MAX) throw std::runtime_error("saída canônica com linhas demais para ordenar na GPU");
    dvec<char> text(bytes);
    dvec<int64_t> off(n + 1);
    int64_t ln = 0, bt = 0;
    for (size_t c = 0; c < ch.text.size(); ++c) {
        const int64_t cn = int64_t(ch.off[c].size()) - 1;
        thrust::copy(exec(), ch.text[c].begin(), ch.text[c].end(), text.begin() + bt);
        thrust::transform(exec(), ch.off[c].begin(), ch.off[c].end() - 1, off.begin() + ln,
                          thrust::placeholders::_1 + bt);
        ln += cn;
        bt += int64_t(ch.text[c].size());
        ch.text[c].clear();
        ch.text[c].shrink_to_fit();
        ch.off[c].clear();
        ch.off[c].shrink_to_fit();
    }
    off[n] = bytes;
    auto result = std::make_shared<GpuText>();
    out.n_text += uint64_t(n);
    out.text_sorted = sort;
    if (!sort) {
        result->data.swap(text);
        out.device_text = std::move(result);
        return;
    }

    if (n <= std::min<int64_t>(small_lines, kSmallSortMax) && bytes < INT32_MAX) {
        result->data.resize(bytes);
        small_text_sort_kernel<<<1, 1024>>>(raw(text), raw(off), int32_t(n), raw(result->data));
        CUDA_CHECK_KERNEL();
        out.device_text = std::move(result);
        return;
    }
    dvec<int32_t> idx(n);
    thrust::sequence(exec(), idx.begin(), idx.end());
    refine_sort(idx, n, TextKey{raw(text), raw(off)}, true, int(bytes / 16 + 2));

    dvec<int64_t> noff(n + 1);
    thrust::transform(exec(), idx.begin(), idx.end(), noff.begin(), LineLen{raw(off)});
    noff[n] = 0;
    thrust::exclusive_scan(exec(), noff.begin(), noff.end(), noff.begin(), int64_t(0));
    result->data.resize(bytes);
    const int grid = int(std::max<int64_t>(1, std::min<int64_t>((n + 255) / 256, int64_t(1) << 16)));
    gather_lines_kernel<<<grid, 256>>>(raw(text), raw(off), raw(idx), n, raw(noff), raw(result->data));
    CUDA_CHECK_KERNEL();
    out.device_text = std::move(result);
}

struct BlockRecord {
    int launch, block, slot, tasks;
    long long cycles, busy, sets;
};

// Memória de dispositivo sem inicialização (do memory pool, ver gpu.cuh).
struct DevBuf {
    char* p = nullptr;
    void alloc(size_t bytes) { p = static_cast<char*>(pool_alloc(bytes)); }
    void release() {
        pool_free(p);
        p = nullptr;
    }
    ~DevBuf() { pool_free(p); }
};

class Miner {
public:
    Miner(int32_t minsup, const MineOptions& opt, const DeviceCsr& pre_db, MineStats& stats, const DeviceTree& tree)
        : minsup_(minsup), opt_(opt), pre_db_(pre_db), stats_(stats) {
        const int32_t n_items = tree.n_items;
        dynamic_ = opt.mode == MineMode::Dynamic;
        int dev = 0, sms = 0;
        CUDA_CHECK(cudaGetDevice(&dev));
        CUDA_CHECK(cudaDeviceGetAttribute(&sms, cudaDevAttrMultiProcessorCount, dev));
        CUDA_CHECK(cudaDeviceGetAttribute(&clock_khz_, cudaDevAttrClockRate, dev));
        // Memória compartilhada dinâmica: histograma condicional (--smem-kb, padrão
        // 22 KB; MineOptions::smem_kb). Com 256 threads, quem limita a 2 blocos por
        // SM são os registradores (~120 por thread), não esta reserva.
        smem_bytes_ = size_t(std::max(1, opt.smem_kb)) * 1024;
        auto kern = dynamic_ ? mine_dynamic_kernel<false> : mine_static_kernel<false>;
        int per_sm = 0;
        CUDA_CHECK(cudaOccupancyMaxActiveBlocksPerMultiprocessor(&per_sm, kern, kBlock, smem_bytes_));
        n_slots_ = std::max(1, per_sm) * sms;
        if (opt.max_blocks > 0) n_slots_ = std::min(n_slots_, opt.max_blocks);
        size_t free_b = 0, total_b = 0;
        CUDA_CHECK(cudaMemGetInfo(&free_b, &total_b));
        // Máquina compartilhada: usamos no máximo ~35 % da memória livre para as
        // arenas e ~15 % para o pool da fila dinâmica.
        // Na estática, nunca há mais blocos ativos do que itens raiz.
        if (!dynamic_) n_slots_ = std::max(1, std::min(n_slots_, n_items));
        size_t arena_total = opt.arena_bytes ? opt.arena_bytes * n_slots_
                                             : std::min<size_t>(free_b * 35 / 100, size_t(6) << 30);
        arena_bytes_ = (arena_total / n_slots_) & ~size_t(255);
        // Dimensiona arenas e pool pela necessidade estimada da árvore, sem passar
        // dos limites acima. Reservar 6–9 GB custava 7–14 ms por execução, a maior
        // parte do tempo nas configurações pequenas. Uma estimativa curta não afeta
        // a corretude: a tarefa estoura e é refeita pela projeção (4.8).
        size_t task_need = 0, tree_sum = 0;
        estimate_needs(tree, task_need, tree_sum);
        // Um sufixo nunca é mais longo que o caminho mais longo da árvore (a maior
        // transação pré-processada), e isso vale também para as projeções de
        // tarefas que estouram: prefixo + caminho projetado cabem numa transação
        // original. A pilha de quadros e o sufixo ficam no fundo da arena e são
        // dimensionados por esse caminho, não pelo número de itens (com milhares
        // de itens frequentes, como no retail, n_items quadros ocupavam a arena
        // quase toda e milhares de tarefas estouravam).
        max_path_ = tree.n_nodes ? thrust::reduce(exec(), tree.depth.begin(), tree.depth.end(), int32_t(0),
                                                  thrust::maximum<int32_t>()) + 1
                                 : 0;
        const size_t stack_bytes = (size_t(max_path_) + 2) * (sizeof(Frame) + sizeof(int32_t)) + 64;
        // As raízes gigantes têm a árvore de primeiro nível construída
        // antes do kernel; a arena passa a ser dimensionada pelas outras raízes e
        // pela maior construção dentro das árvores pré-construídas.
        stack_bytes_ = stack_bytes;
        if (dynamic_ && opt.prebuild_min > 0 && opt.split_min == 0 && n_items > 0) {
            const std::vector<int32_t> ys = pick_prebuild(tree, n_items);
            stats_.p2_amostra = p2_;
            if (!ys.empty()) {
                GpuTimer tp;
                std::vector<size_t> needs;
                prebuild(tree, ys, needs);
                stats_.prebuild_ms = tp.ms();
                stats_.n_prebuilt = int64_t(ys.size());
                root_pre_.assign(n_items, 0);
                for (int32_t y : ys) root_pre_[y] = 1;
                task_need = opt_.need_floor;
                for (int32_t y = 0; y < n_items; ++y)
                    if (!pre_has_[y]) task_need = std::max(task_need, root_need_arena_[y]);
                for (size_t nd : needs) task_need = std::max(task_need, nd);
            }
        }
        if (!opt.task_log_path.empty()) write_root_stats(tree);
        // A pilha soma-se à área de trabalho (2x a maior construção condicional
        // de primeiro nível), sem passar do limite acima.
        if (!opt.arena_bytes) arena_bytes_ = std::min(arena_bytes_, (stack_bytes + 2 * task_need + 255) & ~size_t(255));
        arena_bytes_ = std::max(arena_bytes_, (stack_bytes + (size_t(16) << 10) + 255) & ~size_t(255));
        pool_bytes_ = dynamic_ ? (opt.pool_bytes ? opt.pool_bytes
                                                 : std::min<size_t>(std::min<size_t>(free_b * 15 / 100, size_t(3) << 30),
                                                                    std::max<size_t>(size_t(64) << 20, 4 * tree_sum)))
                               : 0;
        // Sem inicialização: cada arena e o pool são sempre escritos antes de lidos.
        // (Zerar 6–9 GB com device_vector::resize custava ~10–20 ms por execução.)
        arenas_.alloc(arena_bytes_ * n_slots_);
        slot_lock_.assign(n_slots_, 0);
        if (dynamic_) pool_.alloc(pool_bytes_);
        // Sem itens frequentes não há o que traduzir (e rank_to_id fica vazio).
        if (opt.no_output && n_items > 0 && opt.rank_to_id.empty())
            throw std::invalid_argument("no_output exige rank_to_id (o resumo usa os ids originais)");
        if (opt.out_text && n_items > 0 && opt.rank_to_id.empty())
            throw std::invalid_argument("out_text exige rank_to_id (o texto usa os ids originais)");
        if (!opt.rank_to_id.empty()) rank_to_id_.assign(opt.rank_to_id.begin(), opt.rank_to_id.end());
        // Grain auto = grain mínimo pequeno + publicação sob demanda
        // (só com menos de fila_demanda x blocos tarefas esperando na fila).
        grain_ = opt.grain >= 0 ? opt.grain : opt.grain_min;
        if (opt.grain < 0 && opt.fila_demanda > 0)
            q_low_ = std::max<unsigned long long>(1, (unsigned long long)(opt.fila_demanda * n_slots_));
        stats_.n_blocks = n_slots_;
        stats_.grain = grain_;
        stats_.peak_bytes = arena_bytes_ * n_slots_ + pool_bytes_;
    }

    // Raízes a pré-construir. Candidatas: base >=
    // prebuild_min. (1) Tempo (time_pick): o prefixo em ordem de base que
    // minimiza o tempo estimado (pré-construção + caminho crítico + reserva das
    // arenas). (2) Arena: das que não caberiam na maior arena possível pela
    // estimativa conservadora (build_need supõe P2 = P) e que o tempo não
    // escolheu, a base filtrada P2 é estimada por amostragem; são escolhidas as
    // de caminho filtrado médio longo (P2 / nós >= prebuild_lmin: árvore e
    // subárvore grandes) e as que estourariam mesmo com a árvore quase vazia.
    // As outras voltam ao modelo de tempo. A regra antiga (base >= soma das
    // bases / blocos, ou build_need > arena) pré-construía 115 raízes no kosarak
    // 0,005 (de ~2,5 ms cada, para um kernel de 2,6 ms) e 429 no T10I4D10M 0,001
    // (nenhuma estourava; árvores condicionais com ~0,4 % de P2 em nós).
    std::vector<int32_t> pick_prebuild(const DeviceTree& tree, int32_t n_items) {
        std::vector<char> pick(n_items, 0);
        p2_.clear();
        if (opt_.prebuild_rel <= 0) {
            for (int32_t y = 0; y < n_items; ++y) pick[y] = root_base_[y] >= opt_.prebuild_min;
        } else {
            std::vector<int32_t> big, arena_cand, cand;
            for (int32_t y = 0; y < n_items; ++y)
                if (root_base_[y] >= opt_.prebuild_min) big.push_back(y);
            // O modelo de tempo com todas as candidatas primeiro: as que ele já
            // escolhe não precisam da amostragem (~0,3 ms fixos; accidents 0,3).
            std::vector<char> by_time(n_items, 0);
            time_pick(big, by_time);
            for (int32_t y : big) {
                if (root_need_[y] + stack_bytes_ <= arena_bytes_) cand.push_back(y);
                else if (by_time[y]) pick[y] = 1;
                else arena_cand.push_back(y);
            }
            if (!arena_cand.empty()) {
                sample_p2(tree, arena_cand);
                for (int32_t y : arena_cand) {
                    const size_t m = size_t(root_off_[y + 1] - root_off_[y]);
                    // Caminho filtrado médio longo: árvore condicional e subárvore
                    // grandes (pré-construída mesmo se couber). Curto: a árvore fica
                    // quase vazia, e só estoura se nem o limite com N = 0 couber.
                    if (double(p2_[y]) >= opt_.prebuild_lmin * double(m) ||
                        short_need(m, size_t(root_base_[y]), size_t(p2_[y]), y) + stack_bytes_ > arena_bytes_)
                        pick[y] = 1;
                    else
                        cand.push_back(y);
                }
            }
            time_pick(cand, pick);
        }
        // Teto da soma das bases (índices de 32 bits na construção conjunta).
        std::vector<int32_t> ys;
        int64_t sum = 0;
        for (int32_t y = n_items - 1; y >= 0; --y)
            if (pick[y] && sum + root_base_[y] < (int64_t(1) << 30)) {
                ys.push_back(y);
                sum += root_base_[y];
            }
        std::reverse(ys.begin(), ys.end());
        return ys;
    }

    // Marca em pick o prefixo de cand (em ordem de base decrescente)
    // de menor tempo estimado, com as raízes já marcadas em pick como forçadas:
    // pré-construção (fixo + por item) + caminho crítico (a maior construção que
    // fica num bloco, ou a parte média por bloco do que fica no kernel) + reserva
    // das arenas.
    void time_pick(std::vector<int32_t> cand, std::vector<char>& pick) const {
        const int32_t n_items = int32_t(pick.size());
        std::sort(cand.begin(), cand.end(), [&](int32_t a, int32_t b) {
            return root_base_[a] != root_base_[b] ? root_base_[a] > root_base_[b] : a > b;
        });
        const size_t K = cand.size();
        std::vector<char> in_cand(n_items, 0);
        for (int32_t y : cand) in_cand[y] = 1;
        // Fora de cand e não escolhidas: maior base e maior necessidade.
        int64_t total = 0, forced = 0, out_base = 0;
        size_t out_need = 0;
        for (int32_t y = 0; y < n_items; ++y) {
            total += root_base_[y];
            if (pick[y]) {
                forced += root_base_[y];
            } else if (!in_cand[y]) {
                out_base = std::max(out_base, root_base_[y]);
                out_need = std::max(out_need, root_need_[y]);
            }
        }
        std::vector<size_t> suf_need(K + 1, out_need);  // maior necessidade de cand[k..] e de fora
        for (size_t k = K; k-- > 0;) suf_need[k] = std::max(suf_need[k + 1], root_need_[cand[k]]);
        const double cblk = kPreBlkNs * opt_.prebuild_rel * 1e-6;  // ms por item da base, num bloco
        size_t best_k = 0;
        double best = 0, sum = double(forced);
        for (size_t k = 0; k <= K; ++k) {
            const int64_t rest = std::max<int64_t>(out_base, k < K ? root_base_[cand[k]] : 0);
            const double crit = std::max(cblk * double(rest), cblk * (double(total) - sum) / n_slots_);
            // A reserva das arenas só encolhe se nenhuma raiz é forçada (senão a
            // arena é dimensionada pelas construções dentro das árvores prontas;
            // accidents 0,1: 3 raízes a mais por esse termo, 235 -> 252 ms).
            const double arena = forced > 0 ? 0
                               : double(std::min(arena_bytes_, stack_bytes_ + 2 * suf_need[k])) * n_slots_ /
                                     double(size_t(1) << 30) * kPreArenaMsPorGB;
            const double pre = forced > 0 || k > 0 ? kPreFixMs + kPreGridNs * 1e-6 * sum : 0;
            const double cost = pre + crit + arena;
            if (k == 0 || cost < best) {
                best = cost;
                best_k = k;
            }
            if (k < K) sum += double(root_base_[cand[k]]);
        }
        for (size_t k = 0; k < best_k; ++k) pick[cand[k]] = 1;
    }

    // Constantes do modelo de custo, das construções de primeiro
    // nível medidas com --task-log em 29 configurações.
    // Construção num bloco: 13–107 ns por item da base nas raízes grandes
    // (usamos o lado baixo: subestimar o ganho evita pré-construir à toa; as
    // escolhas não mudam de 13 a 40 ns); pré-construção pela grade: ~1,3 ms
    // fixos + ~0,2 ns por item; reserva das arenas: ~1 ms por GB.
    static constexpr double kPreBlkNs = 20.0, kPreGridNs = 0.2, kPreFixMs = 1.3, kPreArenaMsPorGB = 1.0;

    // Base filtrada (P2) estimada por amostragem das raízes ys, em
    // p2_[y]. Os nós de cada raiz são amostrados com passo fixo (~kAmostraItens
    // itens da base por raiz, ou passo opt_.prebuild_amostra), a frequência de
    // cada item na base é estimada pela razão de pesos na amostra e a base
    // filtrada é P * (itens frequentes na amostra) / (itens na amostra). A
    // amostra é dimensionada em itens, não em caminhos: com ~1024 caminhos de ~5
    // itens (T10I4D10M) os itens perto do limiar ficavam com poucas ocorrências
    // (P2 de uma raiz estimada em 34 % da real); com 16 mil itens o erro mediano
    // fica em 3–6 % e a amostragem custa ~0,8 ms nas 601 raízes do T40I10D1M.
    static constexpr int64_t kAmostraItens = 16384;
    void sample_p2(const DeviceTree& t, const std::vector<int32_t>& ys) {
        const int32_t Y = t.n_items;
        p2_.assign(Y, -1);
        std::vector<int32_t> sup(Y);
        thrust::copy(t.item_support.begin(), t.item_support.end(), sup.begin());
        auto grid = [](int64_t n) { return int(std::max<int64_t>(1, std::min<int64_t>((n + 255) / 256, 1 << 16))); };
        // Lotes de raízes com histograma (K x Y) de até 2^24 inteiros.
        const size_t per = std::max<size_t>(1, (size_t(1) << 24) / size_t(std::max(Y, 1)));
        for (size_t b0 = 0; b0 < ys.size(); b0 += per) {
            const int32_t K = int32_t(std::min(per, ys.size() - b0));
            std::vector<int64_t> first(K), stride(K), so(K + 1, 0), supy(K);
            for (int32_t k = 0; k < K; ++k) {
                const int32_t y = ys[b0 + k];
                const int64_t m = root_off_[y + 1] - root_off_[y];
                const int64_t st =
                    opt_.prebuild_amostra > 0 ? int64_t(opt_.prebuild_amostra) : std::max<int64_t>(1, root_base_[y] / kAmostraItens);
                first[k] = root_off_[y];
                stride[k] = st;
                so[k + 1] = so[k] + (m + st - 1) / st;
                supy[k] = sup[y];
            }
            const int64_t n = so[K];
            dvec<int64_t> dfirst(first.begin(), first.end()), dstride(stride.begin(), stride.end()),
                dso(so.begin(), so.end()), dsupy(supy.begin(), supy.end());
            dvec<int32_t> hist(int64_t(K) * Y, 0);
            dvec<unsigned long long> sw(K, 0), sd(K, 0), sf(K, 0);
            if (n) {
                sample_hist_kernel<<<grid(n), 256>>>(raw(t.header_nodes), raw(dfirst), raw(dstride), raw(dso), K, n,
                                                     raw(t.item), raw(t.count), raw(t.parent), raw(t.depth), Y,
                                                     raw(hist), raw(sw), raw(sd));
                CUDA_CHECK_KERNEL();
                sample_filt_kernel<<<grid(n), 256>>>(raw(t.header_nodes), raw(dfirst), raw(dstride), raw(dso), K, n,
                                                     raw(t.item), raw(t.parent), Y, raw(hist), raw(sw), raw(dsupy),
                                                     minsup_, raw(sf));
                CUDA_CHECK_KERNEL();
            }
            std::vector<unsigned long long> hd(K), hf(K);
            thrust::copy(sd.begin(), sd.end(), hd.begin());
            thrust::copy(sf.begin(), sf.end(), hf.begin());
            for (int32_t k = 0; k < K; ++k) {
                const int32_t y = ys[b0 + k];
                p2_[y] =
                    hd[k] ? int64_t(std::llround(double(root_base_[y]) * double(hf[k]) / double(hd[k]))) : 0;
            }
        }
    }

    // Memória de build_conditional com a base filtrada p2 conhecida e árvore
    // condicional quase vazia (N ~ 0, como no teste de falha antecipada): buffer
    // da extração (P), caminhos filtrados e cópia ordenada (2 P2), vetores por
    // caminho (n2 <= m) e cabeçalho (ver build_conditional).
    static size_t short_need(size_t m, size_t p, size_t p2, int32_t y) {
        const size_t lv = size_t(sparse_levels(int32_t(std::min<size_t>(std::max<size_t>(m, 1), INT32_MAX))));
        return 4 * (p + 2 * p2 + (12 + lv) * m + 4 * size_t(y)) + 64 * 16;
    }

    // Memória (bytes) de build_conditional com m nós do item na árvore e base de
    // p itens, para um item de rank y.
    static size_t build_need(size_t m, size_t p, int32_t y) {
        const size_t lv = size_t(sparse_levels(int32_t(std::min<size_t>(std::max<size_t>(m, 1), INT32_MAX))));
        return 4 * (9 * p + (13 + lv) * m + 5 * size_t(y)) + 64 * 16;
    }

    // Memória de build_conditional com m nós do item, base de p
    // itens e no máximo nb nós na árvore condicional. Pela contagem das reservas
    // de build_conditional: P + 2 P2 + 3 m + (9 + lv) n2 + 6 N + 4 y inteiros,
    // com P2 <= P, n2 <= m e N <= min(P2, nb). build_need é o caso nb = P (N <=
    // P2 <= P), ~4x conservador no accidents, onde a árvore condicional tem
    // N / P2 ~0,001–0,01.
    static size_t bounded_need(size_t m, size_t p, size_t nb, int32_t y) {
        const size_t lv = size_t(sparse_levels(int32_t(std::min<size_t>(std::max<size_t>(m, 1), INT32_MAX))));
        return 4 * (3 * p + (12 + lv) * m + 6 * std::min(p, nb) + 5 * size_t(y)) + 64 * 16;
    }

    // Constrói juntas, pela grade inteira, as árvores condicionais de
    // primeiro nível dos itens raiz ys (crescentes) da árvore global t. Cada
    // caminho da base condicional de ys[k] começa com o marcador k (os itens
    // reais viram rank + K), então uma única construção ponderada (build_tree)
    // dá uma árvore cujos filhos da raiz são os marcadores e cuja subárvore k é
    // a árvore condicional de ys[k], com ids de nó contíguos (a ordenação põe o
    // marcador primeiro). As subárvores são separadas em TreeViews em pre_data_.
    // Devolve em needs a memória da maior construção dentro de cada uma.
    // Com sets (estouros em lote), a árvore k é a de X = sets[k]
    // (itens crescentes) com prefixo X: os caminhos da árvore global t que
    // contêm X, cortados acima do menor item de X (o mesmo que projetar a base
    // pré-processada por X). Então ys[k] = menor item de X (os itens da árvore
    // são menores que ele), e as saídas (pre_view_, pre_has_, pre_cost_) são
    // indexadas por k em vez de por item.
    // Fonte da pré-construção: a árvore global (ou a de um job de estouro) ou,
    // nos estouros em lote, uma árvore pré-construída (TreeView), com o
    // cabeçalho também no host.
    struct SrcTree {
        int32_t n_items = 0;
        const int32_t *item = nullptr, *count = nullptr, *parent = nullptr, *depth = nullptr, *hdr_nodes = nullptr;
        std::vector<int32_t> hoff;
    };
    // Árvores pré-construídas: um vetor único de dados e uma TreeView por chave.
    struct PreOut {
        dvec<int32_t> data;
        std::vector<TreeView> view;
        std::vector<char> has;
        std::vector<std::vector<int64_t>> cost;  // base de cada filho (ordem de fitems)
    };

    void prebuild(const DeviceTree& t, const std::vector<int32_t>& ys, std::vector<size_t>& needs) {
        SrcTree src;
        src.n_items = t.n_items;
        src.item = raw(t.item);
        src.count = raw(t.count);
        src.parent = raw(t.parent);
        src.depth = raw(t.depth);
        src.hdr_nodes = raw(t.header_nodes);
        src.hoff = root_off_;
        PreOut po;
        prebuild_core(src, ys, needs, nullptr, po);
        pre_data_.swap(po.data);  // as TreeViews apontam para o armazenamento, que troca de dono
        pre_view_.swap(po.view);
        pre_has_.swap(po.has);
        pre_cost_.swap(po.cost);
    }

    // Com fits (estouros em lote), confere antes de reservar a extração e antes
    // da construção se a memória livre basta; se não, *fits = false e nada é
    // construído (o lote é dividido).
    void prebuild_core(const SrcTree& t, const std::vector<int32_t>& ys, std::vector<size_t>& needs,
                       const std::vector<std::vector<int32_t>>* sets, PreOut& po, bool* fits = nullptr) {
        const int32_t K = int32_t(ys.size()), Y = t.n_items;
        const std::vector<int32_t>& hoff = t.hoff;
        auto dp = [](const int32_t* q) { return thrust::device_pointer_cast(q); };
        std::vector<int32_t> src(ys);  // item cujos nós começam os caminhos
        if (sets)
            for (int32_t k = 0; k < K; ++k) src[k] = (*sets)[k].back();
        std::vector<int64_t> nb(K + 1, 0);
        for (int32_t k = 0; k < K; ++k) nb[k + 1] = nb[k] + (hoff[src[k] + 1] - hoff[src[k]]);
        const int64_t m = nb[K];
        auto grid = [](int64_t n) { return int(std::max<int64_t>(1, std::min<int64_t>((n + 255) / 256, 1 << 16))); };
        // Nós de cada raiz (cabeçalho da árvore global) e offsets das bases.
        dvec<int32_t> nodes(m), seg(m), poff(m + 1), start;
        if (m) {  // um lançamento só (um copy + fill por raiz custava ~10 µs cada: 5–6 ms com 400–600 raízes)
            std::vector<int64_t> first(K);
            for (int32_t k = 0; k < K; ++k) first[k] = hoff[src[k]];
            dvec<int64_t> dnb(nb.begin(), nb.end()), dfirst(first.begin(), first.end());
            gather_roots_kernel<<<grid(m), 256>>>(t.hdr_nodes, raw(dfirst), raw(dnb), K, m, raw(nodes), raw(seg));
            CUDA_CHECK_KERNEL();
        }
        poff[0] = 0;
        if (sets) {
            std::vector<int32_t> xs, xoff{0};
            for (const auto& X : *sets) {
                for (int32_t i = int32_t(X.size()) - 2; i >= 0; --i) xs.push_back(X[i]);
                xoff.push_back(int32_t(xs.size()));
            }
            if (xs.empty()) xs.push_back(0);
            dvec<int32_t> dxs(xs.begin(), xs.end()), dxoff(xoff.begin(), xoff.end()), len(std::max<int64_t>(m, 1));
            start.resize(std::max<int64_t>(m, 1));
            if (m) {
                set_base_kernel<<<grid(m), 256>>>(raw(nodes), raw(seg), m, t.item, t.parent, t.depth,
                                                  raw(dxs), raw(dxoff), raw(start), raw(len));
                CUDA_CHECK_KERNEL();
            }
            thrust::inclusive_scan(exec(), len.begin(), len.begin() + m, poff.begin() + 1);
        } else {
            thrust::inclusive_scan(exec(), thrust::make_permutation_iterator(dp(t.depth), nodes.begin()),
                                   thrust::make_permutation_iterator(dp(t.depth), nodes.end()), poff.begin() + 1);
        }
        const int32_t P = poff[m];
        if (fits && 4.0 * double(P) + 8.0 * double(K) * Y > 0.8 * double(avail_bytes())) {
            *fits = false;
            return;
        }
        dvec<int32_t> buf(std::max(P, 1)), cnt(int64_t(K) * Y, 0);
        pre_extract_kernel<<<grid(m), 256>>>(raw(nodes), raw(seg), m, t.item, t.count, t.parent,
                                             t.depth, raw(poff), Y, raw(buf), raw(cnt),
                                             sets ? raw(start) : nullptr);
        CUDA_CHECK_KERNEL();
        // Filtro por frequência na base de cada raiz e caminhos compactados.
        dvec<int32_t> flen(m), foff(m + 1), fidx(m + 1);
        dvec<unsigned long long> bitems(K, 0);
        pre_len_kernel<<<grid(m), 256>>>(raw(seg), m, raw(poff), raw(buf), raw(cnt), Y, minsup_, raw(flen),
                                         raw(bitems));
        CUDA_CHECK_KERNEL();
        foff[0] = 0;
        fidx[0] = 0;
        thrust::inclusive_scan(exec(), flen.begin(), flen.end(), foff.begin() + 1);
        thrust::inclusive_scan(exec(), thrust::make_transform_iterator(flen.begin(), IsPositive{}),
                               thrust::make_transform_iterator(flen.end(), IsPositive{}), fidx.begin() + 1);
        const int32_t n_paths = fidx[m], n_total = foff[m];
        // Construção ponderada: pico medido de 8 (webdocs, accidents: a árvore
        // comprime bem) a 33 bytes por item (T10I4D10M, T40I10D1M: quase um nó
        // por item), com caminhos, chaves, LCP e sparse table incluídos.
        if (fits && 34.0 * double(n_total) > 0.8 * double(avail_bytes())) {
            *fits = false;
            return;
        }
        DeviceTree G;
        if (n_paths > 0) {
            DeviceCsr db;
            db.items.resize(n_total);
            db.offsets.resize(n_paths + 1);
            dvec<int32_t> w(n_paths);
            pre_write_kernel<<<grid(m), 256>>>(raw(nodes), raw(seg), m, raw(poff), raw(buf), raw(cnt), t.count,
                                               Y, K, minsup_, raw(flen), raw(foff), raw(fidx), raw(db.items), raw(w),
                                               raw(db.offsets));
            CUDA_CHECK_KERNEL();
            db.offsets[n_paths] = n_total;
            buf.clear();
            buf.shrink_to_fit();
            StageTimes dummy("", "", 0);
            BuildOptions bo;
            bo.header = false;  // os cabeçalhos são montados por árvore (pre_header_kernel)
            G = build_tree(db, w, K + Y, bo, dummy);
        }
        // Marcadores (nós de profundidade 0), em ordem de id = ordem de k.
        dvec<int32_t> mk(K);
        const int32_t nm = G.n_nodes == 0 ? 0
                         : int32_t(thrust::copy_if(exec(), thrust::counting_iterator<int32_t>(0),
                                                   thrust::counting_iterator<int32_t>(G.n_nodes), G.depth.begin(),
                                                   mk.begin(), IsZero{}) -
                                   mk.begin());
        std::vector<int32_t> mid(nm), mitem(nm);
        if (nm) {
            thrust::copy(mk.begin(), mk.begin() + nm, mid.begin());
            thrust::copy(thrust::make_permutation_iterator(G.item.begin(), mk.begin()),
                         thrust::make_permutation_iterator(G.item.begin(), mk.begin() + nm), mitem.begin());
        }
        std::vector<int32_t> hcnt(size_t(K) * Y);
        thrust::copy(cnt.begin(), cnt.end(), hcnt.begin());
        std::vector<unsigned long long> hbase(K);
        thrust::copy(bitems.begin(), bitems.end(), hbase.begin());
        // Layout no vetor de dados: árvores com nós (marcador presente) e, para
        // todas as raízes, suporte e itens frequentes.
        std::vector<PreLayout> lay(nm);
        std::vector<int32_t> tree_of(K, -1);
        int64_t total = 0;
        for (int32_t q = 0; q < nm; ++q) {
            const int32_t n = (q + 1 < nm ? mid[q + 1] : G.n_nodes) - mid[q] - 1;
            PreLayout& L = lay[q];
            L.base = mid[q];
            L.n = n;
            L.item = total;
            L.count = total + n;
            L.parent = total + 2 * int64_t(n);
            L.depth = total + 3 * int64_t(n);
            L.hdr_nodes = total + 4 * int64_t(n);
            total += 5 * int64_t(n);
            tree_of[mitem[q]] = q;
        }
        std::vector<int64_t> tail(K);  // hdr_off (y + 1), support (y), fitems (y) de cada raiz
        for (int32_t k = 0; k < K; ++k) {
            tail[k] = total;
            total += 1 + 3 * int64_t(ys[k]);
        }
        po.data.resize(std::max<int64_t>(total, 1));
        dvec<PreLayout> dlay(lay.begin(), lay.end());
        dvec<int32_t> hc(int64_t(std::max(nm, 1)) * Y, 0), dmax(std::max(nm, 1), 0);
        dvec<unsigned long long> dsum(int64_t(std::max(nm, 1)) * Y, 0);
        if (nm) {
            pre_nodes_kernel<<<grid(G.n_nodes), 256>>>(raw(G.item), raw(G.count), raw(G.parent), raw(G.depth),
                                                       G.n_nodes, raw(dlay), nm, K, Y, raw(po.data), raw(hc),
                                                       raw(dsum), raw(dmax));
            CUDA_CHECK_KERNEL();
        }
        std::vector<int32_t> hhc(hc.size()), hmax(dmax.size());
        std::vector<unsigned long long> hsum(dsum.size());
        thrust::copy(hc.begin(), hc.end(), hhc.begin());
        thrust::copy(dmax.begin(), dmax.end(), hmax.begin());
        thrust::copy(dsum.begin(), dsum.end(), hsum.begin());
        // Cabeçalho, suporte e itens frequentes no host; cursor dos cabeçalhos.
        std::vector<int32_t> cursor(hc.size(), 0);
        const int32_t n_keys = sets ? K : Y;
        po.view.assign(n_keys, TreeView{});
        po.has.assign(n_keys, 0);
        po.cost.assign(n_keys, {});
        needs.assign(K, 0);
        const int64_t t0 = tail[0];
        std::vector<int32_t> host(total - t0, 0);
        for (int32_t k = 0; k < K; ++k) {
            const int32_t y = ys[k], q = tree_of[k];
            int32_t* hdr = host.data() + (tail[k] - t0);
            int32_t* sup = hdr + y + 1;
            int32_t* fit = sup + y;
            hdr[0] = 0;
            for (int32_t i = 0; i < y; ++i) {
                const int32_t c = q >= 0 ? hhc[int64_t(q) * Y + i] : 0;
                if (q >= 0) cursor[int64_t(q) * Y + i] = hdr[i];
                hdr[i + 1] = hdr[i] + c;
                const int32_t v = hcnt[int64_t(k) * Y + i];
                sup[i] = v >= minsup_ ? v : 0;
            }
            int32_t nf = 0;
            for (int32_t i = y - 1; i >= 0; --i)
                if (sup[i]) fit[nf++] = i;
            const int32_t key = sets ? k : y;
            TreeView& V = po.view[key];
            int32_t* d = raw(po.data);
            V.n_items = y;
            V.n_fitems = nf;
            V.base_items = int32_t(std::min<unsigned long long>(hbase[k], INT32_MAX));
            V.hdr_off = d + tail[k];
            V.support = d + tail[k] + y + 1;
            V.fitems = d + tail[k] + 2 * int64_t(y) + 1;
            if (q >= 0) {
                const PreLayout& L = lay[q];
                V.n_nodes = L.n;
                V.single = L.n == hmax[q] + 1;
                V.item = d + L.item;
                V.count = d + L.count;
                V.parent = d + L.parent;
                V.depth = d + L.depth;
                V.hdr_nodes = d + L.hdr_nodes;
                // A árvore condicional de i tem no máximo tantos nós
                // quantos os nós da árvore pronta com itens menores que i (cada nó
                // dela vem de um ancestral distinto de um nó de i).
                int64_t below = 0;  // nós da árvore pronta com item < i
                for (int32_t i = 0; i < y; ++i) {
                    const int64_t hi = hhc[int64_t(q) * Y + i];
                    if (sup[i])
                        needs[k] = std::max(needs[k], bounded_need(size_t(hi), size_t(hsum[int64_t(q) * Y + i]),
                                                                   size_t(below), i));
                    below += hi;
                }
                // Custo de cada filho (base da construção), na ordem de fitems.
                for (int32_t f = 0; f < nf; ++f) po.cost[key].push_back(int64_t(hsum[int64_t(q) * Y + fit[f]]));
            }
            po.has[key] = 1;
        }
        CUDA_CHECK(cudaMemcpy(raw(po.data) + t0, host.data(), host.size() * sizeof(int32_t),
                              cudaMemcpyHostToDevice));
        if (nm) {
            dvec<int32_t> dcur(cursor.begin(), cursor.end());
            pre_header_kernel<<<grid(G.n_nodes), 256>>>(raw(G.item), raw(G.depth), G.n_nodes, raw(dlay), nm, K, Y,
                                                        raw(po.data), raw(dcur));
            CUDA_CHECK_KERNEL();
        }
    }

    // Estimativa da memória de uma construção condicional de primeiro nível
    // (a maior de todas, já que as árvores mais fundas são subconjuntos) e da
    // soma dos tamanhos dessas árvores. Para o item y, com m nós e P = soma das
    // profundidades (itens da base): ~9P + (13 + log2 m)·m + 5y inteiros (ver
    // build_conditional), mais a árvore guardada (até 5P + 3y).
    void estimate_needs(const DeviceTree& t, size_t& task_need, size_t& tree_sum) {
        const int32_t n = t.n_items;
        task_need = opt_.need_floor;
        tree_sum = 0;
        if (n == 0 || t.n_nodes == 0) return;
        dvec<int32_t> d(t.n_nodes);
        thrust::gather(exec(), t.header_nodes.begin(), t.header_nodes.end(), t.depth.begin(), d.begin());
        dvec<int64_t> P(n);
        size_t bytes = 0;
        CUDA_CHECK(cub::DeviceSegmentedReduce::Sum(nullptr, bytes, raw(d), raw(P), n, raw(t.header_offsets),
                                                   raw(t.header_offsets) + 1));
        dvec<char> tmp(bytes);
        CUDA_CHECK(cub::DeviceSegmentedReduce::Sum(raw(tmp), bytes, raw(d), raw(P), n, raw(t.header_offsets),
                                                   raw(t.header_offsets) + 1));
        std::vector<int64_t> hp(n);
        std::vector<int32_t> off(n + 1);
        thrust::copy(P.begin(), P.end(), hp.begin());
        thrust::copy(t.header_offsets.begin(), t.header_offsets.end(), off.begin());
        root_base_ = hp;  // tamanho da base de cada item raiz (usado na divisão)
        root_off_ = off;
        root_need_.assign(n, 0);
        root_need_arena_.assign(n, 0);
        for (int32_t y = 0; y < n; ++y) {
            const size_t m = size_t(off[y + 1] - off[y]), p = size_t(hp[y]);
            const size_t need = build_need(m, p, y);
            root_need_[y] = need;
            // A arena usa o limite mais justo: os nós com item < y
            // da árvore são off[y] (cabeçalho agrupado por item crescente).
            root_need_arena_[y] = std::min(need, bounded_need(m, p, size_t(off[y]), y));
            task_need = std::max(task_need, root_need_arena_[y]);
            tree_sum += 4 * (5 * p + 3 * size_t(y));
        }
    }

    ItemsetList run(DeviceTree& global, StageTimes& times) {
        ItemsetList out;
        if (opt_.no_output) {  // o que for emitido no host (split_min) entra no mesmo resumo
            out.summary = &stats_.summary;
            out.summary_ids = opt_.rank_to_id.data();
        }
        std::vector<RootJob> jobs;
        jobs.push_back(RootJob{});
        bool first = true;
        while (!jobs.empty()) {
            RootJob job = std::move(jobs.back());
            jobs.pop_back();
            DeviceTree& tree = first ? global : job.tree;
            first = false;
            // Dinâmica: itens raiz da árvore global com base gigante (>= split_min)
            // não são construídos por um bloco só. Emitimos {y} e tratamos y como
            // uma tarefa estourada desde o início: base projetada na GPU, árvore
            // construída pela grade inteira e minerada por todos os blocos.
            std::vector<char> exclude;
            std::vector<std::vector<int32_t>> overflow;
            const bool global_job = &tree == &global;
            if (global_job && dynamic_ && opt_.split_min > 0)
                for (int32_t y = 0; y < int32_t(root_base_.size()); ++y)
                    if (root_base_[y] >= opt_.split_min) {
                        exclude.resize(root_base_.size(), 0);
                        exclude[y] = 1;
                    }
            dvec<int32_t> fitems;
            std::vector<int32_t> sup;
            TreeView view = make_view(tree, fitems, minsup_, exclude, &sup);
            for (int32_t y = 0; y < int32_t(exclude.size()); ++y)
                if (exclude[y] && sup[y] >= minsup_) {
                    out.add(&y, 1, sup[y]);
                    overflow.push_back({y});
                    ++stats_.n_split;
                }
            // A árvore projetada de um estouro tem as mesmas raízes
            // gigantes (no webdocs, construções de ~60–200 ms num bloco só, que
            // estouravam de novo); a mesma pré-construção vale para ela.
            if (!global_job) {
                pre_has_.clear();
                if (dynamic_ && opt_.prebuild_min > 0 && opt_.split_min == 0 && tree.n_items > 0) {
                    GpuTimer tp;
                    size_t tn = 0, ts = 0;
                    estimate_needs(tree, tn, ts);
                    const std::vector<int32_t> ys = pick_prebuild(tree, tree.n_items);
                    if (!ys.empty()) {
                        std::vector<size_t> needs;
                        prebuild(tree, ys, needs);
                        stats_.n_prebuilt_jobs += int64_t(ys.size());
                    }
                    const double ms = tp.ms();
                    times.add("mineracao_preconstrucao", ms);
                    times.add("mineracao", ms);
                }
            }
            std::vector<int32_t> root_items;
            if (!pre_has_.empty()) {
                root_items.resize(view.n_fitems);
                thrust::copy(fitems.begin(), fitems.begin() + view.n_fitems, root_items.begin());
                pre_items_ = &root_items;
            }
            if (view.n_fitems > 0) run_root(view, job.prefix, out, overflow, times);
            pre_items_ = nullptr;
            if (global_job && dynamic_ && opt_.ovf_batch) {
                std::vector<std::vector<int32_t>> serial;
                run_batches(global, std::move(overflow), out, times, serial);
                overflow.swap(serial);  // os que não cabem em lote seguem em série
            }
            for (auto& X : overflow) {
                // Constrói a árvore projetada de X com a rotina de dispositivo inteiro.
                GpuTimer t;
                int32_t n_items = 0;
                DeviceCsr proj = project(pre_db_, X, minsup_, n_items);
                StageTimes dummy("", "", 0);
                RootJob sub;
                sub.prefix = X;
                if (proj.n() > 0) {
                    sub.tree = build_tree(proj, {}, n_items, BuildOptions{}, dummy);
                    jobs.push_back(std::move(sub));
                }
                times.add("mineracao", t.ms());
            }
        }
        if (!opt_.block_stats_path.empty()) write_block_stats();
        if (!opt_.task_log_path.empty()) write_task_log();
        stats_.max_over_mean_block_time = imbalance();
        out.summary = nullptr;  // aponta para dados do Miner, que vai ser destruído
        out.summary_ids = nullptr;
        return out;
    }

private:
    // Os estouros em lote. Antes, cada conjunto estourado X virava,
    // em série, uma projeção sobre a base inteira, uma construção de grade e um
    // lançamento próprio (~10 ms fixos cada; 265 no webdocs 0,08). Agora as
    // árvores de todos os X de um lote são construídas juntas a partir da árvore
    // global (prebuild com sets) e mineradas num lançamento só, uma tarefa kFrame
    // por (X, filho); o que estoura nele forma o lote seguinte.
    // Os conjuntos que não cabem nem sozinhos voltam em serial (caminho em série).
    void run_batches(const DeviceTree& global, std::vector<std::vector<int32_t>> todo, ItemsetList& out,
                     StageTimes& times, std::vector<std::vector<int32_t>>& serial) {
        while (!todo.empty()) {
            for (auto& X : todo) std::sort(X.begin(), X.end());
            // Pedaço: extração (~8 bytes por item, ~128 por nó de origem) em 70 %
            // da memória disponível, no máximo 2^30 itens extraídos e
            // histogramas de até 2^26 posições. A construção conjunta é conferida
            // depois do filtro (prebuild_core); se não couber, o pedaço é dividido
            // (no T40I10D1M 0,0025 com estouros forçados, 2^30 itens não cabiam
            // ao lado das arenas e do pool).
            const double budget = 0.7 * double(avail_bytes());
            std::vector<std::vector<int32_t>> next;
            std::vector<std::pair<size_t, size_t>> pieces;  // [i, j) de todo
            for (size_t i = 0; i < todo.size();) {
                size_t j = i;
                int64_t sum = 0, hist = 0;
                double bytes = 0;
                while (j < todo.size()) {
                    int32_t y = 0;
                    int64_t nodes = 0;
                    const int64_t b = extract_bound(todo[j], y, nodes), h = int64_t(std::max(y, 1));
                    const double c = 8.0 * double(b) + 128.0 * double(nodes);
                    if (j > i && (sum + b >= (int64_t(1) << 30) || hist + h > (int64_t(1) << 26) || bytes + c > budget))
                        break;
                    sum += b;
                    hist += h;
                    bytes += c;
                    ++j;
                }
                pieces.push_back({i, j});
                i = j;
            }
            while (!pieces.empty()) {
                const auto [i, j] = pieces.back();
                pieces.pop_back();
                std::vector<std::vector<int32_t>> sets(todo.begin() + i, todo.begin() + j);
                if (run_batch(global, sets, out, next, times)) continue;
                if (j - i == 1) {
                    serial.push_back(todo[i]);
                    ++stats_.n_ovf_serial;
                } else {
                    const size_t mid = i + (j - i) / 2;
                    pieces.push_back({mid, j});
                    pieces.push_back({i, mid});
                }
            }
            todo.swap(next);
        }
    }

    // Memória que uma reserva nova pode usar: a livre no dispositivo mais a já
    // reservada pelo memory pool e não usada.
    size_t avail_bytes() const {
        size_t free_b = 0, total_b = 0;
        CUDA_CHECK(cudaMemGetInfo(&free_b, &total_b));
        int dev = 0;
        CUDA_CHECK(cudaGetDevice(&dev));
        cudaMemPool_t pool;
        CUDA_CHECK(cudaDeviceGetDefaultMemPool(&pool, dev));
        unsigned long long reserved = 0, used = 0;
        CUDA_CHECK(cudaMemPoolGetAttribute(pool, cudaMemPoolAttrReservedMemCurrent, &reserved));
        CUDA_CHECK(cudaMemPoolGetAttribute(pool, cudaMemPoolAttrUsedMemCurrent, &used));
        const size_t a = free_b + size_t(reserved > used ? reserved - used : 0);
        return opt_.batch_mem ? std::min(a, opt_.batch_mem) : a;
    }

    // Fonte da árvore do conjunto X (crescente): a árvore pré-construída da raiz
    // y = maior item de X, se houver (o conjunto passa a ser X sem y), ou -1 (a
    // árvore global).
    int32_t batch_source(const std::vector<int32_t>& X) const {
        const int32_t y = X.back();
        return X.size() > 1 && y < int32_t(pre_has_.size()) && pre_has_[y] ? y : -1;
    }
    // Limite dos itens extraídos para X; em y_items, os itens da fonte, e em
    // nodes, um limite dos nós de onde a extração parte.
    int64_t extract_bound(const std::vector<int32_t>& X, int32_t& y_items, int64_t& nodes) const {
        const int32_t y = batch_source(X);
        if (y >= 0) {  // cada caminho de C_y tem no máximo um nó do segundo maior item
            y_items = y;
            nodes = pre_view_[y].n_nodes;
            return std::max<int64_t>(pre_view_[y].base_items, 1);
        }
        y_items = int32_t(root_base_.size());
        nodes = root_off_[X.back() + 1] - root_off_[X.back()];
        return std::max<int64_t>(root_base_[X.back()], 1);
    }

    // Devolve false (sem minerar nada) se as árvores do lote não couberem.
    bool run_batch(const DeviceTree& global, const std::vector<std::vector<int32_t>>& sets, ItemsetList& out,
                   std::vector<std::vector<int32_t>>& overflow, StageTimes& times) {
        const int32_t K = int32_t(sets.size());
        GpuTimer tp;
        std::vector<int32_t> flat, off{0};
        std::map<int32_t, std::vector<int32_t>> groups;  // fonte -> índices dos conjuntos
        for (int32_t k = 0; k < K; ++k) {
            flat.insert(flat.end(), sets[k].begin(), sets[k].end());
            off.push_back(int32_t(flat.size()));
            groups[batch_source(sets[k])].push_back(k);
        }
        dvec<int32_t> dsuf(flat.begin(), flat.end());
        // As arenas e o pool da fila ficam ociosos entre os lançamentos: voltam
        // ao memory pool durante a construção do lote (sem devolver ao driver,
        // então realocar não custa reserva) e dão lugar a pedaços maiores.
        arenas_.release();
        pool_.release();
        auto restore = [&]() {
            arenas_.alloc(arena_bytes_ * n_slots_);
            if (dynamic_) pool_.alloc(pool_bytes_);
        };
        std::vector<PreOut> outs(groups.size());  // vivos até o fim do lançamento
        std::vector<std::pair<int64_t, Task>> kids;
        size_t g = 0;
        for (auto& [y, ks] : groups) {
            SrcTree src;
            std::vector<std::vector<int32_t>> sub;
            std::vector<int32_t> ys;
            if (y >= 0) {
                const TreeView& V = pre_view_[y];
                src.n_items = V.n_items;
                src.item = V.item;
                src.count = V.count;
                src.parent = V.parent;
                src.depth = V.depth;
                src.hdr_nodes = V.hdr_nodes;
                src.hoff.resize(V.n_items + 1);
                CUDA_CHECK(cudaMemcpy(src.hoff.data(), V.hdr_off, src.hoff.size() * sizeof(int32_t),
                                      cudaMemcpyDeviceToHost));
                for (int32_t k : ks) sub.emplace_back(sets[k].begin(), sets[k].end() - 1);
            } else {
                src.n_items = global.n_items;
                src.item = raw(global.item);
                src.count = raw(global.count);
                src.parent = raw(global.parent);
                src.depth = raw(global.depth);
                src.hdr_nodes = raw(global.header_nodes);
                src.hoff = root_off_;
                for (int32_t k : ks) sub.push_back(sets[k]);
            }
            for (const auto& X : sub) ys.push_back(X.front());
            std::vector<size_t> needs;
            PreOut& po = outs[g++];
            bool fits = true;
            if (src.n_items > 0 && (y < 0 || pre_view_[y].n_nodes > 0)) prebuild_core(src, ys, needs, &sub, po, &fits);
            if (!fits) {
                outs.clear();
                restore();
                const double ms = tp.ms();
                times.add("mineracao_preconstrucao", ms);
                times.add("mineracao", ms);
                return false;
            }
            for (size_t i = 0; i < ks.size(); ++i) {
                if (i >= po.has.size() || !po.has[i]) continue;
                const TreeView& C = po.view[i];
                if (C.n_nodes == 0) continue;
                const int32_t k = ks[i];
                int32_t* suf = raw(dsuf) + off[k];
                for (int32_t f = 0; f < C.n_fitems; ++f)
                    kids.push_back({po.cost[i][f], Task{C, suf, off[k + 1] - off[k], k, kFrame, f}});
            }
        }
        stats_.n_prebuilt_jobs += K;
        std::stable_sort(kids.begin(), kids.end(), [](const auto& a, const auto& b) { return a.first > b.first; });
        std::vector<Task> tasks;
        tasks.reserve(kids.size());
        for (auto& kt : kids) tasks.push_back(kt.second);
        restore();
        const double ms = tp.ms();
        times.add("mineracao_preconstrucao", ms);
        times.add("mineracao", ms);
        if (tasks.empty()) return true;
        ++stats_.n_ovf_batches;
        batch_ = &tasks;
        dvec<int32_t> dummy(1);
        MineCtx cx = base_ctx(TreeView{}, dummy, 0);
        cx.max_depth = max_path_ + 1;
        run_cx(cx, K, out, overflow, times);
        batch_ = nullptr;
        return true;
    }

    MineCtx base_ctx(const TreeView& view, const dvec<int32_t>& d_prefix, int32_t prefix_len) {
        MineCtx cx{};
        cx.root = view;
        cx.prefix = raw(d_prefix);
        cx.prefix_len = prefix_len;
        cx.max_depth = std::min(prefix_len + view.n_items, max_path_) + 1;
        cx.minsup = minsup_;
        cx.grain = grain_;
        cx.force_ovf = opt_.force_ovf_depth;
        cx.arenas = arenas_.p;
        cx.arena_bytes = arena_bytes_;
        cx.slot_lock = raw(slot_lock_);
        cx.n_slots = n_slots_;
        cx.hist_cap = int(smem_bytes_ / sizeof(int32_t));
        cx.pool = dynamic_ ? pool_.p : nullptr;
        cx.pool_bytes = pool_bytes_;
        cx.error_flag = dalloc(error_, 1);
        cx.max_ovf = 1 << 16;
        if (!opt_.task_log_path.empty()) {
            cx.tlog_cap = 1ull << 22;
            cx.tlog = dalloc(tlog_, cx.tlog_cap * kTaskLog);
            cx.tlog_n = dalloc(tlog_n_, 1);
        }
        return cx;
    }

    // Lança um kernel sobre as raízes [lo, hi) e devolve o tempo em ms.
    float launch(MineCtx& cx, int32_t lo, int32_t hi) {
        cx.root_lo = lo;
        cx.root_hi = hi;
        const int32_t n = hi - lo;
        int n_blocks = dynamic_ ? n_slots_ : n;
        cx.blk_cycles = dalloc(blk_cycles_, n_blocks);
        cx.blk_busy = dalloc(blk_busy_, n_blocks);
        cx.blk_tasks = dalloc(blk_tasks_, n_blocks);
        cx.blk_sets = dalloc(blk_sets_, n_blocks);
        cx.blk_slot = dalloc(blk_slot_, n_blocks);
        if (dynamic_) {
            // Fila inicial: uma tarefa por item raiz.
            unsigned long long cap = std::max<unsigned long long>(opt_.queue_capacity, 2ull * n);
            // Raízes pré-construídas (só na árvore global): uma tarefa
            // por filho, as de base maior primeiro, e uma que emite {y}; depois
            // as outras raízes.
            std::vector<Task> init;
            std::vector<std::pair<int64_t, Task>> kids;
            if (batch_) {  // lote de estouros: as tarefas kFrame dos conjuntos lo..hi-1
                for (const Task& t : *batch_)
                    if (t.root >= lo && t.root < hi) init.push_back(t);
            }
            for (int32_t i = 0; i < n && !batch_; ++i) {
                const int32_t y = pre_items_ ? (*pre_items_)[lo + i] : -1;
                if (y < 0 || !pre_has_[y]) continue;
                const TreeView& C = pre_view_[y];
                init.push_back(Task{C, nullptr, cx.prefix_len, lo + i, kPrebuilt, -1});
                if (C.n_nodes == 0 || C.single) continue;
                for (int32_t f = 0; f < C.n_fitems; ++f)
                    kids.push_back({pre_cost_[y][f], Task{C, nullptr, cx.prefix_len, lo + i, kPrebuilt, f}});
            }
            std::stable_sort(kids.begin(), kids.end(), [](const auto& a, const auto& b) { return a.first > b.first; });
            std::vector<Task> all;
            all.reserve(init.size() + kids.size() + n);
            for (auto& k : kids) all.push_back(k.second);
            all.insert(all.end(), init.begin(), init.end());
            for (int32_t i = 0; i < n && !batch_; ++i) {
                const int32_t y = pre_items_ ? (*pre_items_)[lo + i] : -1;
                if (y < 0 || !pre_has_[y]) all.push_back(Task{TreeView{}, nullptr, cx.prefix_len, lo + i, kRootItem, -1});
            }
            init.swap(all);
            const unsigned long long n_init = init.size();
            cap = std::max<unsigned long long>(cap, 2 * n_init);
            std::vector<unsigned long long> seq(cap, 0);
            for (unsigned long long i = 0; i < n_init; ++i) seq[i] = i + 1;
            q_task_.resize(cap * sizeof(Task));
            CUDA_CHECK(cudaMemcpy(raw(q_task_), init.data(), n_init * sizeof(Task), cudaMemcpyHostToDevice));
            q_seq_.assign(seq.begin(), seq.end());
            std::vector<unsigned long long> ctl = {0, n_init, n_init, 0, 0};
            ctl.resize(5 + kPoolClasses, 0);
            q_ctl_.assign(ctl.begin(), ctl.end());  // head, tail, pending, pool_used, enqueued, listas livres
            cx.q_task = reinterpret_cast<Task*>(raw(q_task_));
            cx.q_seq = raw(q_seq_);
            cx.q_cap = cap;
            cx.q_head = raw(q_ctl_);
            cx.q_tail = raw(q_ctl_) + 1;
            cx.q_low = q_low_;
            cx.pending = raw(q_ctl_) + 2;
            cx.pool_used = raw(q_ctl_) + 3;
            cx.n_enqueued = raw(q_ctl_) + 4;
            cx.pool_free = raw(q_ctl_) + 5;
        }
        if (cx.tlog) tlog_n_[0] = 0;
        GpuTimer t;
        if (cx.force_ovf) {  // ganchos de teste
            if (dynamic_) mine_dynamic_kernel<true><<<n_slots_, kBlock, smem_bytes_>>>(cx);
            else mine_static_kernel<true><<<n, kBlock, smem_bytes_>>>(cx);
        } else {
            if (dynamic_) mine_dynamic_kernel<false><<<n_slots_, kBlock, smem_bytes_>>>(cx);
            else mine_static_kernel<false><<<n, kBlock, smem_bytes_>>>(cx);
        }
        CUDA_CHECK_KERNEL();
        float ms = t.ms();
        if (cx.tlog) save_task_log(cx);
        MemTracker::sample();
        int err = error_[0];
        if (err) throw std::runtime_error(err == 1 ? "caminho único longo demais (> 40 itens)"
                                                   : "lista de estouro cheia");
        if (dynamic_ && cx.write) {  // contamos só a passada de escrita
            unsigned long long enq = q_ctl_[4];
            stats_.n_enqueued += (long long)enq;
        }
        return ms;
    }

    // Copia o log de tarefas desta execução do kernel (tempos relativos ao
    // primeiro início).
    void save_task_log(const MineCtx& cx) {
        const unsigned long long n = std::min<unsigned long long>(tlog_n_[0], cx.tlog_cap);
        std::vector<unsigned long long> h(n * kTaskLog);
        thrust::copy(tlog_.begin(), tlog_.begin() + int64_t(n * kTaskLog), h.begin());
        unsigned long long t0 = ~0ull;
        for (unsigned long long i = 0; i < n; ++i) t0 = std::min(t0, h[i * kTaskLog]);
        for (unsigned long long i = 0; i < n; ++i) {
            const unsigned long long* e = &h[i * kTaskLog];
            task_log_.push_back({double(launch_id_), (e[0] - t0) / 1e3, (e[1] - t0) / 1e3, double(e[2]), double(e[3]),
                                 e[4] == ~0ull ? -1.0 : double(e[4]), e[5] == ~0ull ? -1.0 : double(e[5]),
                                 double(e[6]), double(e[7])});
        }
        if (tlog_n_[0] > cx.tlog_cap) task_log_lost_ += tlog_n_[0] - cx.tlog_cap;
    }

    // --task-log: grandezas do cabeçalho de cada item raiz da árvore global
    // (modelo do tempo das construções de primeiro nível).
    void write_root_stats(const DeviceTree& t) const {
        std::vector<int32_t> sup(t.item_support.size());
        thrust::copy(t.item_support.begin(), t.item_support.end(), sup.begin());
        const std::string rp = opt_.task_log_path + ".raizes.csv";
        FILE* g = std::fopen(rp.c_str(), "w");
        if (!g) throw std::runtime_error("não foi possível abrir " + rp);
        std::fprintf(g, "raiz,nos,base,necessidade,preconstruida,arena_max,blocos,suporte,transacoes,minsup,p2_amostra\n");
        for (size_t y = 0; y < root_base_.size(); ++y)
            std::fprintf(g, "%zu,%d,%lld,%zu,%d,%zu,%d,%d,%d,%d,%lld\n", y, root_off_[y + 1] - root_off_[y], (long long)root_base_[y],
                         root_need_[y], y < root_pre_.size() ? int(root_pre_[y]) : 0, arena_bytes_ - stack_bytes_,
                         n_slots_, y < sup.size() ? sup[y] : 0, pre_db_.n(), minsup_,
                         (long long)(y < p2_.size() ? p2_[y] : -1));
        std::fclose(g);
    }

    void write_task_log() {
        FILE* f = std::fopen(opt_.task_log_path.c_str(), "w");
        if (!f) throw std::runtime_error("não foi possível abrir " + opt_.task_log_path);
        std::fprintf(f, "execucao,inicio_us,fim_us,bloco,profundidade,base,nos,raiz,item\n");
        for (auto& e : task_log_)
            std::fprintf(f, "%.0f,%.3f,%.3f,%.0f,%.0f,%.0f,%.0f,%.0f,%.0f\n", e[0], e[1], e[2], e[3], e[4], e[5], e[6],
                         e[7], e[8]);
        std::fclose(f);
        if (task_log_lost_) std::fprintf(stderr, "[task-log] %llu entradas perdidas\n", task_log_lost_);
    }

    void record_blocks(int n_blocks) {
        std::vector<long long> cyc(n_blocks), busy(n_blocks), sets(n_blocks);
        std::vector<int> tasks(n_blocks), slot(n_blocks);
        thrust::copy(blk_cycles_.begin(), blk_cycles_.begin() + n_blocks, cyc.begin());
        thrust::copy(blk_busy_.begin(), blk_busy_.begin() + n_blocks, busy.begin());
        thrust::copy(blk_sets_.begin(), blk_sets_.begin() + n_blocks, sets.begin());
        thrust::copy(blk_tasks_.begin(), blk_tasks_.begin() + n_blocks, tasks.begin());
        thrust::copy(blk_slot_.begin(), blk_slot_.begin() + n_blocks, slot.begin());
        for (int b = 0; b < n_blocks; ++b) {
            blocks_.push_back(BlockRecord{launch_id_, b, slot[b], tasks[b], cyc[b], busy[b], sets[b]});
            stats_.n_tasks += tasks[b];
        }
        ++launch_id_;
    }

    void run_root(const TreeView& view, const std::vector<int32_t>& prefix, ItemsetList& out,
                  std::vector<std::vector<int32_t>>& overflow, StageTimes& times) {
        dvec<int32_t> d_prefix(prefix.begin(), prefix.end());
        if (d_prefix.empty()) d_prefix.resize(1);
        MineCtx cx = base_ctx(view, d_prefix, int32_t(prefix.size()));
        run_cx(cx, view.n_fitems, out, overflow, times);
    }

    // Os lançamentos de uma execução (raízes 0..n_roots-1: itens raiz de cx.root,
    // ou os conjuntos de um lote de estouros), conforme o modo de saída.
    void run_cx(MineCtx cx, int32_t n_roots, ItemsetList& out, std::vector<std::vector<int32_t>>& overflow,
                StageTimes& times) {
        const unsigned long long budget_items = 256ull << 20, budget_sets = 64ull << 20;

        if (opt_.no_output) {
            run_summary_pass(cx, n_roots, overflow, times);
            return;
        }

        if (!opt_.two_pass) {
            // Passada única otimista. Os contadores globais continuam somando depois
            // que o buffer enche, então uma tentativa que estoura sai com o tamanho
            // exato da saída e faz o papel da passada de contagem.
            // Uma tentativa que estoura a capacidade é abortada (os
            // blocos param de pegar trabalho) e repetida com 8x a capacidade, até
            // o orçamento. Antes ela minerava até o fim só para contar o tamanho
            // exato, e a retentativa refazia tudo (chess 0,35: 144 de 296 ms;
            // T40I10D1M 0,0025: 748 ms); agora o desperdício fica em ~1/8 do
            // trabalho, e só as saídas grandes reservam buffers grandes (começar
            // com o orçamento custava ~3,4 ms a mais em toda base pequena).
            unsigned long long cs = opt_.out_cap_sets ? opt_.out_cap_sets : 4ull << 20;
            unsigned long long ci = opt_.out_cap_sets ? 4 * opt_.out_cap_sets : 24ull << 20;
            cx.abort_ovf = 1;
            const char* label = "mineracao_passada_unica";
            while (true) {
                unsigned long long ns = 0, ni = 0;
                if (run_pass(cx, 0, n_roots, cs, ci, label, out, overflow, times, ns, ni)) return;
                if (cs >= budget_sets && ci >= budget_items) break;
                // A tentativa abortada dá o comprimento médio dos itemsets (ni / ns):
                // a capacidade de itens acompanha a de itemsets. Sem isso, com
                // itemsets longos a segunda tentativa estourava pelos itens já perto
                // do fim (mushroom 0,02: 22,6 M itemsets de ~10 itens contra 192 M
                // itens de capacidade) e só a terceira passava.
                const double len = ns ? double(ni) / double(ns) : 0.0;
                cs = std::min(budget_sets, 8 * cs);
                ci = std::min(budget_items, std::max(8 * ci, (unsigned long long)(1.25 * len * double(cs))));
                label = "mineracao_passada_retentativa";
            }
            cx.abort_ovf = 0;
            // Saída maior que o orçamento: duas passadas com lotes por raiz.
        }

        // 4.7 Passada 1: só contagem, por raiz.
        cx.write = 0;
        cx.root_sets = dalloc(root_sets_, n_roots);
        cx.root_items = dalloc(root_items_, n_roots);
        const float p1 = launch(cx, 0, n_roots);
        times.add("mineracao_passada1", p1);
        times.add("mineracao", p1);
        std::vector<unsigned long long> rs(n_roots), ri(n_roots);
        thrust::copy(root_sets_.begin(), root_sets_.begin() + n_roots, rs.begin());
        thrust::copy(root_items_.begin(), root_items_.begin() + n_roots, ri.begin());

        // Passada 2 em lotes de raízes cuja saída cabe no orçamento.
        int32_t lo = 0;
        while (lo < n_roots) {
            int32_t hi = lo;
            unsigned long long s = 0, it = 0;
            while (hi < n_roots && (hi == lo || (s + rs[hi] <= budget_sets && it + ri[hi] <= budget_items))) {
                s += rs[hi];
                it += ri[hi];
                ++hi;
            }
            // A dinâmica pode estourar menos tarefas na passada 2 que na 1 (o destino
            // de cada filho depende do estado da fila); por isso há folga e nova
            // tentativa se o buffer encher.
            unsigned long long cs = s, ci = it, ns = 0, ni = 0;
            if (dynamic_) {
                cs += cs / 8 + 1024;
                ci += ci / 8 + 8192;
            }
            while (!run_pass(cx, lo, hi, cs, ci, "mineracao_passada2", out, overflow, times, ns, ni)) {
                cs = 2 * std::max(cs, ns);
                ci = 2 * std::max(ci, ni);
            }
            lo = hi;
        }
    }

    // Modo só-mineração: uma passada sobre todas as raízes que só acumula o resumo
    // da saída; as tarefas estouradas voltam ao host para a projeção, como na
    // passada de escrita.
    void run_summary_pass(MineCtx cx, int32_t n_roots, std::vector<std::vector<int32_t>>& overflow,
                          StageTimes& times) {
        cx.write = 2;
        cx.ids = raw(rank_to_id_);
        cx.summary = dalloc(summary_, 3);
        cx.ovf_count = dalloc(ovf_count_, 1);
        cx.ovf_suffix = grow(ovf_suffix_, size_t(cx.max_ovf) * cx.max_depth);
        cx.ovf_len = grow(ovf_len_, cx.max_ovf);
        const float ms = launch(cx, 0, n_roots);
        times.add("mineracao_resumo", ms);
        times.add("mineracao", ms);
        record_blocks(dynamic_ ? n_slots_ : n_roots);
        std::vector<unsigned long long> sm(3);
        thrust::copy(summary_.begin(), summary_.end(), sm.begin());
        OutputSummary part;
        part.n = sm[0];
        part.sum_sup = sm[1];
        part.hash = sm[2];
        stats_.summary.merge(part);
        stats_.n_itemsets_gpu += (long long)part.n;
        int n_ovf = ovf_count_[0];
        std::vector<int32_t> osuf(size_t(n_ovf) * cx.max_depth), olen(n_ovf);
        if (n_ovf) {
            CUDA_CHECK(cudaMemcpy(osuf.data(), raw(ovf_suffix_), osuf.size() * 4, cudaMemcpyDeviceToHost));
            CUDA_CHECK(cudaMemcpy(olen.data(), raw(ovf_len_), n_ovf * 4, cudaMemcpyDeviceToHost));
        }
        stats_.n_overflow_tasks += n_ovf;
        for (int k = 0; k < n_ovf; ++k)
            overflow.emplace_back(osuf.begin() + int64_t(k) * cx.max_depth,
                                  osuf.begin() + int64_t(k) * cx.max_depth + olen[k]);
    }

    // Passada de escrita sobre as raízes [lo, hi) com buffers de cap_s itemsets e
    // cap_i itens. Se couber, copia a saída e as tarefas estouradas para o host e
    // devolve true. Se o buffer encher, descarta tudo e devolve false, com o
    // tamanho total que a saída teria em need_s / need_i.
    bool run_pass(MineCtx cx, int32_t lo, int32_t hi, unsigned long long cap_s, unsigned long long cap_i,
                  const char* label, ItemsetList& out, std::vector<std::vector<int32_t>>& overflow,
                  StageTimes& times, unsigned long long& need_s, unsigned long long& need_i) {
        cx.write = 1;
        cx.cap_sets = cap_s;
        cx.cap_items = cap_i;
        cx.cnt_sets = dalloc(ctr_, 2);
        cx.cnt_items = cx.cnt_sets + 1;
        cx.out_items = grow(out_items_, cap_i);
        cx.out_start = grow(out_start_, cap_s);
        cx.out_len = grow(out_len_, cap_s);
        cx.out_sup = grow(out_sup_, cap_s);
        cx.out_overflow = dalloc(out_ovf_, 1);
        cx.ovf_count = dalloc(ovf_count_, 1);
        cx.ovf_suffix = grow(ovf_suffix_, size_t(cx.max_ovf) * cx.max_depth);
        cx.ovf_len = grow(ovf_len_, cx.max_ovf);
        const float ms = launch(cx, lo, hi);
        times.add(label, ms);
        times.add("mineracao", ms);
        need_s = ctr_[0];
        need_i = ctr_[1];
        if (out_ovf_[0] != 0) return false;
        record_blocks(dynamic_ ? n_slots_ : hi - lo);

        // Saída: compacta na GPU (scan dos tamanhos + gather) e copia direto para
        // o ItemsetList do host, sem montar itemset por itemset.
        GpuTimer t;
        const unsigned long long ns = need_s, ni = need_i;
        const int grid = std::max(1, std::min(div_up(int64_t(std::max(ns, 1ull)), 256), 1 << 16));
        if (ns && opt_.out_text) {
            // Qualquer ordem: formata as linhas na GPU (tamanhos, scan, escrita) e
            // copia só o texto.
            GpuTimer tf;
            dvec<int64_t> toff(ns + 1);
            text_len_kernel<<<grid, 256>>>(raw(out_items_), raw(out_start_), raw(out_len_), raw(out_sup_),
                                           raw(rank_to_id_), int64_t(ns), raw(toff));
            CUDA_CHECK_KERNEL();
            toff[ns] = 0;
            thrust::exclusive_scan(exec(), toff.begin(), toff.end(), toff.begin(), int64_t(0));
            const int64_t nb = toff[ns];
            dvec<char> text(nb);
            text_write_kernel<<<grid, 256>>>(raw(out_items_), raw(out_start_), raw(out_len_), raw(out_sup_),
                                             raw(rank_to_id_), int64_t(ns), raw(toff), raw(text));
            CUDA_CHECK_KERNEL();
            times.add("transferencia_d2h_formatacao", tf.ms());
            text_.text.push_back(std::move(text));
            text_.off.push_back(std::move(toff));
        } else if (ns && !rank_to_id_.empty()) {
            // Canônica: formata as linhas canônicas na GPU e guarda o pedaço lá;
            // a ordenação de todos os pedaços vem no fim (finish_text).
            GpuTimer tf;
            dvec<int64_t> toff(ns + 1);
            text_len_kernel<<<grid, 256>>>(raw(out_items_), raw(out_start_), raw(out_len_), raw(out_sup_),
                                           raw(rank_to_id_), int64_t(ns), raw(toff));
            CUDA_CHECK_KERNEL();
            toff[ns] = 0;
            thrust::exclusive_scan(exec(), toff.begin(), toff.end(), toff.begin(), int64_t(0));
            const int64_t nb = toff[ns];
            dvec<char> text(nb);
            canon_write_kernel<<<grid, 256>>>(raw(out_items_), raw(out_start_), raw(out_len_), raw(out_sup_),
                                              raw(rank_to_id_), int64_t(ns), raw(toff), raw(text));
            CUDA_CHECK_KERNEL();
            times.add("transferencia_d2h_formatacao", tf.ms());
            text_.text.push_back(std::move(text));
            text_.off.push_back(std::move(toff));
        } else if (ns) {
            // Sem rank_to_id (testes, ou sem --out): itemsets em ranks, sem ordem.
            const size_t base_items = out.items.size();
            const int64_t base_off = out.offsets.back();
            out.items.resize(base_items + ni);
            out.offsets.resize(out.offsets.size() + ns);
            out.support.resize(out.support.size() + ns);
            const int64_t* start = raw(out_start_);
            const int32_t* len = raw(out_len_);
            const int32_t* sup = raw(out_sup_);
            dvec<int64_t> noff(ns + 1);
            thrust::transform(exec(), thrust::device_pointer_cast(len), thrust::device_pointer_cast(len) + ns,
                              noff.begin(), ToInt64{});
            noff[ns] = 0;
            thrust::exclusive_scan(exec(), noff.begin(), noff.end(), noff.begin(), int64_t(base_off));
            dvec<int32_t> packed(std::max<unsigned long long>(ni, 1));
            gather_sets_kernel<<<grid, 256>>>(raw(out_items_), start, len, raw(noff), int64_t(base_off),
                                              int64_t(ns), raw(packed));
            CUDA_CHECK_KERNEL();
            if (ni)
                CUDA_CHECK(cudaMemcpy(out.items.data() + base_items, raw(packed), ni * 4, cudaMemcpyDeviceToHost));
            CUDA_CHECK(cudaMemcpy(out.offsets.data() + out.offsets.size() - ns, raw(noff) + 1, ns * 8,
                                  cudaMemcpyDeviceToHost));
            CUDA_CHECK(cudaMemcpy(out.support.data() + out.support.size() - ns, sup, ns * 4,
                                  cudaMemcpyDeviceToHost));
        }
        int n_ovf = ovf_count_[0];
        std::vector<int32_t> osuf(size_t(n_ovf) * cx.max_depth), olen(n_ovf);
        if (n_ovf) {
            CUDA_CHECK(cudaMemcpy(osuf.data(), raw(ovf_suffix_), osuf.size() * 4, cudaMemcpyDeviceToHost));
            CUDA_CHECK(cudaMemcpy(olen.data(), raw(ovf_len_), n_ovf * 4, cudaMemcpyDeviceToHost));
        }
        times.add("transferencia_d2h", t.ms());
        stats_.n_itemsets_gpu += (long long)ns;
        stats_.n_overflow_tasks += n_ovf;
        for (int k = 0; k < n_ovf; ++k)
            overflow.emplace_back(osuf.begin() + int64_t(k) * cx.max_depth,
                                  osuf.begin() + int64_t(k) * cx.max_depth + olen[k]);
        return true;
    }

    void write_block_stats() {
        FILE* f = std::fopen(opt_.block_stats_path.c_str(), "w");
        if (!f) return;
        std::fprintf(f, "mode,launch,block,slot,tasks,itemsets,cycles,busy_cycles,ms,busy_ms\n");
        for (auto& b : blocks_)
            std::fprintf(f, "%s,%d,%d,%d,%d,%lld,%lld,%lld,%.6f,%.6f\n", dynamic_ ? "dynamic" : "static", b.launch,
                         b.block, b.slot, b.tasks, b.sets, b.cycles, b.busy, b.cycles / double(clock_khz_),
                         b.busy / double(clock_khz_));
        std::fclose(f);
    }

    // Razão entre o tempo ocupado do bloco mais lento e o tempo médio (só a
    // primeira execução, que minera a árvore global).
    double imbalance() const {
        double mx = 0, sum = 0;
        int n = 0;
        for (auto& b : blocks_)
            if (b.launch == 0) {
                mx = std::max(mx, double(b.busy));
                sum += b.busy;
                ++n;
            }
        return n && sum > 0 ? mx / (sum / n) : 0;
    }

    int32_t minsup_;
    MineOptions opt_;
    const DeviceCsr& pre_db_;
    MineStats& stats_;
    bool dynamic_ = false;
    int clock_khz_ = 0;
    size_t smem_bytes_ = 0, arena_bytes_ = 0, pool_bytes_ = 0;
    int n_slots_ = 0;
    int grain_ = 0;         // grain usado (opt_.grain, ou grain_min com --grain auto)
    unsigned long long q_low_ = ~0ull;  // limite de publicação sob demanda (grain auto)
    int32_t max_path_ = 0;  // caminho mais longo da árvore global (limita o sufixo)
    size_t stack_bytes_ = 0;  // pilha de quadros e sufixo no fundo de cada arena
    DevBuf arenas_, pool_;
    dvec<char> q_task_;
    dvec<int> slot_lock_, error_, blk_tasks_, blk_slot_, out_ovf_, ovf_count_;
    dvec<unsigned long long> summary_;
    dvec<long long> blk_cycles_, blk_busy_, blk_sets_;
    dvec<unsigned long long> root_sets_, root_items_, ctr_, q_seq_, q_ctl_;
    dvec<int32_t> out_items_, out_len_, out_sup_, ovf_suffix_, ovf_len_;
    dvec<int64_t> out_start_;
    std::vector<BlockRecord> blocks_;
    dvec<unsigned long long> tlog_, tlog_n_;
    std::vector<std::array<double, 9>> task_log_;
    unsigned long long task_log_lost_ = 0;
    int launch_id_ = 0;
    std::vector<int64_t> root_base_;
    std::vector<int32_t> root_off_;    // cabeçalho da árvore global no host
    std::vector<size_t> root_need_;    // memória da construção de primeiro nível de cada item
    std::vector<size_t> root_need_arena_;  // o mesmo com o limite de nós (bounded_need), para dimensionar a arena
    std::vector<int64_t> p2_;          // base filtrada estimada por amostragem (sample_p2), -1 = não estimada
    std::vector<char> root_pre_;       // raízes pré-construídas (para o --task-log)
    // Árvores pré-construídas, por item raiz da árvore global.
    dvec<int32_t> pre_data_;
    std::vector<TreeView> pre_view_;
    std::vector<char> pre_has_;
    std::vector<std::vector<int64_t>> pre_cost_;  // base de cada filho (ordem de fitems), para ordenar a fila
    const std::vector<int32_t>* pre_items_ = nullptr;  // índice -> item raiz, na execução da árvore global
    const std::vector<Task>* batch_ = nullptr;          // tarefas kFrame do lote de estouros em execução

public:
    TextChunks text_;  // saída formatada por passada, juntada (e ordenada) no fim por finish_text

private:
    dvec<int32_t> rank_to_id_;
};

}  // namespace

ItemsetList mine(DeviceTree& tree, int32_t minsup, const MineOptions& opt, const DeviceCsr& pre_db, StageTimes& times,
                 MineStats& stats) {
    // A preparação (reserva de arenas, pool e travas) e a liberação no fim
    // também contam como mineração, na subetapa "mineracao_preparacao".
    GpuTimer prep;
    auto m = std::make_unique<Miner>(minsup, opt, pre_db, stats, tree);
    float setup = prep.ms();
    if (stats.n_prebuilt) times.add("mineracao_preconstrucao", stats.prebuild_ms);
    ItemsetList out = m->run(tree, times);
    TextChunks chunks = std::move(m->text_);
    prep.start();
    m.reset();
    setup += prep.ms();
    times.add("mineracao_preparacao", setup);
    times.add("mineracao", setup);
    if (!chunks.text.empty()) {
        // Depois de liberar as arenas: junta os pedaços e, na saída canônica,
        // ordena as linhas na GPU. O texto fica na GPU; a cópia para o host vem
        // na escrita, em pedaços sobrepostos ao fwrite (GpuText::write).
        GpuTimer ts;
        const bool sort = !opt.out_text;
        finish_text(chunks, out, sort, opt.small_sort_lines);
        const float ms = ts.ms();
        times.add(sort ? "transferencia_d2h_ordenacao" : "transferencia_d2h_juncao", ms);
        times.add("transferencia_d2h", ms);
    }
    return out;
}

}  // namespace gpu
}  // namespace fpg
