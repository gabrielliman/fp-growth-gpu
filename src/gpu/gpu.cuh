#pragma once
// Estruturas e interfaces do FP-Growth em GPU.

#include <cstdint>
#include <string>
#include <vector>

#include <thrust/device_allocator.h>
#include <thrust/device_vector.h>
#include <thrust/execution_policy.h>

#include "common/cuda_check.cuh"
#include "common/fimi.hpp"
#include "common/output.hpp"
#include "common/timer.hpp"

namespace fpg {
namespace gpu {

// ---------------------------------------------------------------------------
// Memória: toda alocação de dispositivo do FP-Growth em GPU passa pelo memory
// pool padrão do CUDA (cudaMallocAsync na stream padrão), com limiar de
// liberação máximo. Assim a memória liberada volta ao pool e é reaproveitada
// pela próxima alocação em ~1 µs, em vez de custar um cudaMalloc/cudaFree
// (~80 µs para blocos pequenos, ~1 ms para dezenas de MB) a cada vetor ou
// temporário do Thrust/CUB.

inline void init_memory_pool() {
    static bool done = false;
    if (done) return;
    int dev = 0;
    CUDA_CHECK(cudaGetDevice(&dev));
    cudaMemPool_t pool;
    CUDA_CHECK(cudaDeviceGetDefaultMemPool(&pool, dev));
    unsigned long long threshold = ~0ull;
    CUDA_CHECK(cudaMemPoolSetAttribute(pool, cudaMemPoolAttrReleaseThreshold, &threshold));
    done = true;
}

inline void* pool_alloc(size_t bytes) {
    init_memory_pool();
    void* p = nullptr;
    CUDA_CHECK(cudaMallocAsync(&p, bytes ? bytes : 1, 0));
    return p;
}
inline void pool_free(void* p) {
    if (p) CUDA_CHECK(cudaFreeAsync(p, 0));
}

template <typename T>
struct PoolAllocator : thrust::device_allocator<T> {
    using value_type = T;
    using pointer = thrust::device_ptr<T>;
    template <typename U>
    struct rebind {
        using other = PoolAllocator<U>;
    };
    PoolAllocator() = default;
    template <typename U>
    PoolAllocator(const PoolAllocator<U>&) {}
    pointer allocate(size_t n) { return pointer(static_cast<T*>(pool_alloc(n * sizeof(T)))); }
    void deallocate(pointer p, size_t) { pool_free(thrust::raw_pointer_cast(p)); }
};

// Vetor de dispositivo usado em todo o código da GPU.
template <typename T>
using dvec = thrust::device_vector<T, PoolAllocator<T>>;

// Alocador de temporários dos algoritmos do Thrust (sort, scan...).
struct TempAllocator {
    using value_type = char;
    char* allocate(std::ptrdiff_t n) { return static_cast<char*>(pool_alloc(size_t(n))); }
    void deallocate(char* p, size_t) { pool_free(p); }
};

// Política de execução do Thrust com temporários do pool.
inline auto exec() {
    static TempAllocator alloc;
    return thrust::cuda::par(alloc);
}

template <typename T, typename A>
T* raw(thrust::device_vector<T, A>& v) {
    return thrust::raw_pointer_cast(v.data());
}
template <typename T, typename A>
const T* raw(const thrust::device_vector<T, A>& v) {
    return thrust::raw_pointer_cast(v.data());
}

inline int div_up(int64_t a, int64_t b) { return static_cast<int>((a + b - 1) / b); }

// Cronômetro com cudaEvent na stream padrão.
class GpuTimer {
public:
    GpuTimer() {
        CUDA_CHECK(cudaEventCreate(&a_));
        CUDA_CHECK(cudaEventCreate(&b_));
        start();
    }
    ~GpuTimer() {
        cudaEventDestroy(a_);
        cudaEventDestroy(b_);
    }
    void start() { CUDA_CHECK(cudaEventRecord(a_)); }
    float ms() {
        CUDA_CHECK(cudaEventRecord(b_));
        CUDA_CHECK(cudaEventSynchronize(b_));
        float t = 0;
        CUDA_CHECK(cudaEventElapsedTime(&t, a_, b_));
        return t;
    }

private:
    cudaEvent_t a_, b_;
};

// Pico de memória da GPU usada pelo processo, estimado pela menor memória livre
// observada em relação à memória livre no início. Numa GPU compartilhada,
// alocações de outros processos no mesmo intervalo entram como ruído.
struct MemTracker {
    static size_t& baseline() { static size_t b = 0; return b; }
    static size_t& min_free() { static size_t m = SIZE_MAX; return m; }
    static void init() {
        size_t f = 0, t = 0;
        CUDA_CHECK(cudaMemGetInfo(&f, &t));
        baseline() = f;
        min_free() = f;
    }
    static void sample() {
        size_t f = 0, t = 0;
        CUDA_CHECK(cudaMemGetInfo(&f, &t));
        if (f < min_free()) min_free() = f;
    }
    static size_t peak() { return baseline() > min_free() ? baseline() - min_free() : 0; }
};

// Base em CSR na GPU.
struct DeviceCsr {
    dvec<int32_t> items;
    dvec<int32_t> offsets;
    int32_t n() const { return static_cast<int32_t>(offsets.size()) - 1; }
};

// ---------------------------------------------------------------------------
// Fase 2: contagem e pré-processamento

// Auto: v2 quando os ids cabem em até kMaxSharedRanges faixas do histograma em
// memória compartilhada, v1 acima disso (o v2 relê a base uma vez por faixa).
enum class CountKernel { V1, V2, Auto };

struct Preprocessed {
    DeviceCsr db;                       // transações filtradas, em ranks, ordenadas
    dvec<int32_t> rank_support;
    std::vector<int32_t> rank_to_id;    // cópia no host, para a saída
    std::vector<int32_t> h_support;     // suporte por id (cópia no host, para depuração)
    int32_t n_frequent = 0;
};

// Copia a base para a GPU (2.1). Registra "transferencia_h2d".
DeviceCsr upload(const Csr& db, StageTimes& times);

// Lê o arquivo FIMI direto para a GPU: cada thread da leitura
// paralela copia a sua parte para a GPU assim que termina de interpretá-la,
// enquanto as outras ainda interpretam, e a base é montada na GPU (cópias D2D
// e scan dos tamanhos), sem juntar as partes no host. Registra "leitura"
// (interpretação + cópias das partes) e "transferencia_h2d" (montagem na
// GPU). Mesmo resultado de upload(read_fimi(path)).
DeviceCsr read_upload(const std::string& path, StageTimes& times, int threads = 0,
                      size_t min_chunk = size_t(1) << 20);

// Contagem de suporte por id (2.2 / 2.3). Retorna o vetor de suportes na GPU.
dvec<int32_t> count_support(const DeviceCsr& db, int32_t max_id, CountKernel kernel);

// Maior id de item da base (-1 se vazia), por redução na GPU.
int32_t max_item(const DeviceCsr& db);

// Pré-processamento completo (2.2–2.7). Registra "contagem" e "preprocessamento".
Preprocessed preprocess(const DeviceCsr& db, int32_t max_id, int32_t minsup, CountKernel kernel,
                        StageTimes& times);

Csr download(const DeviceCsr& db);

// ---------------------------------------------------------------------------
// Fase 3: FP-tree linearizada

struct DeviceTree {
    dvec<int32_t> item, count, parent, depth;
    dvec<int32_t> header_nodes;    // ids de nó agrupados por item
    dvec<int32_t> header_offsets;  // n_items + 1
    dvec<int32_t> item_support;    // suporte total por item
    int32_t n_nodes = 0;
    int32_t n_items = 0;
};

// Ordenação lexicográfica das transações na construção: Merge =
// merge sort com comparador (um bloco só até 16 k transações, Thrust acima);
// Radix = radix sort por chaves de 64 bits com vários ranks, em rodadas só
// para as transações que empatam (refine_sort, segment_sort.cuh); Auto escolhe.
enum class BuildSort { Auto, Merge, Radix };

struct BuildOptions {
    BuildSort sort = BuildSort::Auto;
    bool cross_check = false;   // 3.7: confere contadores com reduce_by_key
    // 3.8: monta a tabela de cabeçalho e o suporte por item. A pré-construção
    // (Miner::prebuild_core) não usa os da árvore conjunta: monta um cabeçalho
    // por árvore separada (item 4: o stable_sort de dezenas de milhões de nós
    // custava ~20 ms no T40I10D1M 0,01).
    bool header = true;
};

struct BuildStats {
    size_t peak_bytes = 0;      // memória temporária máxima estimada da construção
    bool counts_match = true;   // resultado da verificação cruzada 3.7
};

// Constrói a FP-tree da base pré-processada. weights pode ser vazio (peso 1).
// Registra as subetapas "construcao_sort", "construcao_lcp", "construcao_scan",
// "construcao_nos", "construcao_pais", "construcao_contadores",
// "construcao_cabecalho" e o total "construcao".
DeviceTree build_tree(DeviceCsr& db, const dvec<int32_t>& weights, int32_t n_items,
                      const BuildOptions& opt, StageTimes& times, BuildStats* stats = nullptr);

// Copia os vetores da árvore para o host (depuração / validação).
void download_tree(const DeviceTree& t, std::vector<int32_t>& item, std::vector<int32_t>& count,
                   std::vector<int32_t>& parent);

// ---------------------------------------------------------------------------
// Fases 4 e 5: mineração

enum class MineMode { Static, Dynamic };

struct MineOptions {
    MineMode mode = MineMode::Static;
    // Limiar de granularidade (itens da base) da versão dinâmica: árvores
    // condicionais com base >= grain viram tarefas da fila. kGrainAuto (etapa
    // 4.3) usa grain_min e só publica quando a fila tem menos de
    // fila_demanda x blocos tarefas esperando (publicação sob demanda): com
    // grain fixo pequeno, a fila e o pool (que nunca é devolvido) enchiam de
    // árvores pequenas e as grandes, vindas depois, ficavam num bloco só.
    static constexpr int kGrainAuto = -1;
    int grain = kGrainAuto;
    int grain_min = 16;
    double fila_demanda = 2.0;        // 0 = sem limite (só grain_min)
    size_t arena_bytes = 0;           // bytes por arena de bloco (0 = automático)
    size_t pool_bytes = 0;            // bytes do pool global de tarefas (0 = automático)
    int queue_capacity = 1 << 16;
    bool two_pass = false;            // força a saída em duas passadas (contagem + escrita)
    // Capacidade inicial da passada única em itemsets (itens: 4x); 0 = 4 M / 24 M.
    // Só para testes (força tentativas abortadas e o crescimento da capacidade).
    unsigned long long out_cap_sets = 0;
    // Dinâmica: raízes com base >= split_min vão para a rotina de grade inteira.
    // Desligado por padrão (0): testado em accidents, piorou 1,5–2x, porque as
    // construções gigantes já rodam em paralelo, cada uma num bloco.
    int64_t split_min = 0;
    // Dinâmica: itens raiz com base (soma das profundidades dos seus
    // nós na árvore global) >= prebuild_min podem ter a árvore condicional de
    // primeiro nível construída antes do kernel, todas juntas, pela grade
    // inteira, e entram na fila como tarefas prontas (uma por filho). Entre
    // elas, são escolhidas as que estourariam a maior arena possível,
    // pela base filtrada estimada por amostragem, e o prefixo (em ordem de base)
    // das outras que minimiza o tempo estimado: custo da pré-construção + caminho
    // crítico (a maior construção que fica num bloco só) + reserva das arenas.
    // prebuild_min = 0 desliga; prebuild_rel = 0 pega todas >= prebuild_min
    // (testes); prebuild_rel > 0 multiplica o custo por item da construção num
    // bloco no modelo (1 = padrão).
    // Padrões medidos: abaixo de ~60 mil a pré-construção
    // (~1 ms fixo) custa mais do que tira do caminho crítico (chess).
    int64_t prebuild_min = 60000;
    double prebuild_rel = 1.0;
    // Passo da amostragem dos nós de cada raiz na estimativa da base filtrada;
    // 0 = automático (~16 mil itens da base por raiz). 1 = todos os nós:
    // a estimativa é exata (testes).
    int prebuild_amostra = 0;
    // Candidata pela arena que cabe pela base filtrada amostrada continua
    // pré-construída se o caminho filtrado médio (P2 / nós da raiz) tem pelo
    // menos prebuild_lmin itens: caminhos longos dão árvore condicional e
    // subárvore grandes (T40I10D1M 0,0025: ~14 itens, N/P2 ~0,7, subárvores de
    // até 1 s), caminhos curtos se repetem e a árvore fica quase vazia
    // (T10I4D10M 0,001: ~2,3 itens, N/P2 ~0,004).
    double prebuild_lmin = 4.0;
    int max_blocks = 0;               // limita os blocos (arenas) da mineração; 0 = máximo residente
    // Memória compartilhada dinâmica por bloco da mineração (histograma condicional),
    // em KB. Com 256 threads cabem 2 blocos por SM de qualquer forma (registradores);
    // com 2 x 22 KB o driver escolhe a divisão de 64 KB de memória compartilhada por
    // SM em vez da de 100 KB, o que deixa ~64 KB de L1 em vez de ~28 KB, e a
    // mineração fica 5,5% mais rápida em média (bench.py ocupacao,
    // results/*/ocupacao.csv). Era 40 KB nos resultados do artigo.
    int smem_kb = 22;
    // Dinâmica: estouros tratados em lote (árvores de todos os conjuntos
    // estourados de um lançamento construídas juntas a partir da árvore global e
    // mineradas num lançamento só); false = um job por estouro, em série.
    bool ovf_batch = true;
    // Só para testes: toda construção condicional com sufixo deste tamanho estoura
    // (força estouros de conjuntos com vários itens, em vários níveis); 0 = nunca.
    int force_ovf_depth = 0;
    // Só para testes: teto da memória que os estouros em lote consideram disponível
    // (força a divisão dos lotes e a volta ao caminho em série); 0 = sem teto.
    size_t batch_mem = 0;
    // Piso da necessidade de memória de uma construção no dimensionamento da
    // arena (64 KB). Só para testes: com 0, a arena fica no limite calculado
    // (bounded_need), e uma subestimação vira estouro.
    size_t need_floor = size_t(64) << 10;
    // Saídas canônicas com até tantas linhas (no máximo 4096) são
    // ordenadas por um kernel de um bloco só, no lugar do caminho geral. Só
    // para testes: 0 força o caminho geral.
    int64_t small_sort_lines = 4096;
    std::string block_stats_path;     // CSV com instrumentação por bloco
    std::string task_log_path;        // CSV com cada árvore condicional construída (--task-log)
    // Se não vazio (rank -> id original), a saída é ordenada na GPU pela chave
    // da linha canônica antes da cópia, para a escrita no host receber os
    // itemsets quase em ordem.
    std::vector<int32_t> rank_to_id;
    // Modo só-mineração: nenhum itemset é escrito nem copiado; a mineração
    // acumula na GPU o resumo da saída (summary.hpp) em MineStats::summary.
    // Exige rank_to_id (o hash usa os ids originais).
    bool no_output = false;
    // Saída em qualquer ordem (--out-order=any): sem a ordenação pela chave; a
    // GPU formata as linhas ("id1 id2 ... (suporte)\n", itens na ordem da busca)
    // e copia o texto pronto para ItemsetList::text. Exige rank_to_id.
    bool out_text = false;
};

struct MineStats {
    int64_t n_itemsets_gpu = 0;
    int64_t n_overflow_tasks = 0;
    int64_t n_split = 0;              // raízes divididas pela rotina de grade (split_min)
    int64_t n_prebuilt = 0;           // raízes com a árvore de primeiro nível pré-construída (prebuild_min)
    int64_t n_prebuilt_jobs = 0;      // o mesmo nas árvores projetadas dos estouros
    int64_t n_ovf_batches = 0;        // lançamentos de estouros em lote
    int64_t n_ovf_serial = 0;         // conjuntos estourados que não couberam em lote (em série)
    double prebuild_ms = 0;           // tempo da pré-construção (dentro de mineracao_preparacao)
    // Base filtrada estimada por amostragem de cada item raiz da
    // árvore global (-1 = não estimada: a raiz não era candidata pela arena).
    std::vector<int64_t> p2_amostra;
    int64_t n_tasks = 0;
    int64_t n_enqueued = 0;
    int n_blocks = 0;
    int grain = 0;                    // grain usado (o escolhido, com --grain auto)
    size_t peak_bytes = 0;
    double max_over_mean_block_time = 0;
    OutputSummary summary;            // no_output: resumo da saída
};

// Minera todos os itemsets frequentes. Itens da saída em ranks.
// pre_db é a base pré-processada na GPU, usada para projetar as tarefas que
// estouram a arena de um bloco. Registra "mineracao" (com as subetapas
// "mineracao_preparacao", "mineracao_passada_unica", "mineracao_passada_retentativa",
// "mineracao_passada1" e "mineracao_passada2", conforme o caminho) e "transferencia_d2h".
// Com opt.out_text, a saída vem formatada em ItemsetList::text (a formatação na
// GPU é a subetapa "transferencia_d2h_formatacao", dentro de "transferencia_d2h").
// Com opt.no_output, a saída fica vazia e o resumo vai para stats.summary
// (subetapa "mineracao_resumo", sem transferência D2H dos itemsets).
ItemsetList mine(DeviceTree& tree, int32_t minsup, const MineOptions& opt, const DeviceCsr& pre_db,
                 StageTimes& times, MineStats& stats);

}  // namespace gpu
}  // namespace fpg
