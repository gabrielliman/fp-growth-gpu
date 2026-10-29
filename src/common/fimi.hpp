#pragma once
// Leitura de arquivos FIMI para o formato CSR.

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <utility>
#include <vector>

namespace fpg {

void* huge_alloc(size_t bytes);
void huge_free(void* p, size_t bytes) noexcept;

// Alocador que não zera os elementos em resize(): a leitura paralela escreve
// cada posição uma vez, e o zeramento serial (com as faltas de página) custava
// mais que a interpretação em paralelo (webdocs: 441 ms de 1,4 GB).
template <class T>
struct DefaultInitAllocator : std::allocator<T> {
    template <class U>
    struct rebind {
        using other = DefaultInitAllocator<U>;
    };
    DefaultInitAllocator() = default;
    template <class U>
    DefaultInitAllocator(const DefaultInitAllocator<U>&) noexcept {}
    // Vetores grandes vêm direto do mmap com páginas enormes (THP em modo
    // madvise): a primeira escrita, feita em paralelo, tem 512× menos faltas de
    // página.
    static constexpr size_t kHugeBytes = size_t(32) << 20;
    T* allocate(size_t n) {
        if (n * sizeof(T) < kHugeBytes) return std::allocator<T>::allocate(n);
        return static_cast<T*>(huge_alloc(n * sizeof(T)));
    }
    void deallocate(T* p, size_t n) noexcept {
        if (n * sizeof(T) < kHugeBytes) return std::allocator<T>::deallocate(p, n);
        huge_free(p, n * sizeof(T));
    }
    template <class U>
    void construct(U* p) noexcept {
        ::new (static_cast<void*>(p)) U;
    }
    template <class U, class... Args>
    void construct(U* p, Args&&... args) {
        ::new (static_cast<void*>(p)) U(std::forward<Args>(args)...);
    }
};
using ItemVec = std::vector<int32_t, DefaultInitAllocator<int32_t>>;

// Base de transações em CSR: os itens da transação t estão em
// items[offsets[t] .. offsets[t+1]).
struct Csr {
    ItemVec items;
    std::vector<int32_t> offsets{0};

    int32_t n_transactions() const { return static_cast<int32_t>(offsets.size()) - 1; }
    int32_t len(int32_t t) const { return offsets[t + 1] - offsets[t]; }
};

struct DatasetStats {
    int64_t n_transactions = 0;
    int64_t n_distinct_items = 0;
    int64_t total_items = 0;
    int64_t max_len = 0;
    int32_t max_item_id = -1;
    double avg_len() const { return n_transactions ? double(total_items) / n_transactions : 0.0; }
};

// Lê um arquivo FIMI (uma transação por linha, inteiros não negativos separados
// por espaço). Itens repetidos dentro de uma transação são removidos.
// Linhas vazias viram transações vazias (contam no total de transações).
//
// Leitura paralela (etapa 3.1 do plano): o arquivo é mapeado (mmap) e dividido
// em pedaços de pelo menos min_chunk bytes, interpretados cada um numa thread;
// cada thread fica com as linhas que começam no seu pedaço, e as partes são
// juntadas em paralelo com um prefix sum dos tamanhos. threads = 0 usa FPG_READ_THREADS ou,
// sem ela, todas as threads da máquina. Resultado e erros idênticos aos de
// read_fimi_seq.
Csr read_fimi(const std::string& path, int threads = 0, size_t min_chunk = size_t(1) << 20);

// Partes da leitura paralela, sem juntar: parte t = linhas que começam no
// pedaço t do arquivo (itens já sem duplicatas e tamanho de cada transação).
// Para quem consome as partes sem precisar da base inteira no host (fpg_gpu
// copia cada parte para a GPU). on_part(t, parte), se dado, é chamado pela
// thread que interpretou a parte t, logo depois de interpretá-la, enquanto as
// outras ainda trabalham; uma exceção nele vale como erro da leitura.
struct FimiPart {
    ItemVec items;
    std::vector<int32_t> lens;
};
std::vector<FimiPart> read_fimi_parts(const std::string& path, int threads = 0, size_t min_chunk = size_t(1) << 20,
                                      const std::function<void(int, const FimiPart&)>& on_part = {});

// Versão sequencial original, mantida como referência dos testes.
Csr read_fimi_seq(const std::string& path);

// Número de threads que read_fimi usa com threads = 0.
int read_threads();

DatasetStats compute_stats(const Csr& db);

// Converte o suporte relativo em contagem absoluta: ceil(minsup * n).
// O epsilon evita que erros de arredondamento (ex.: 0.01 * 100000) subam uma unidade.
int32_t minsup_count(double minsup, int64_t n_transactions);

// Nome do dataset a partir do caminho (basename sem extensão).
std::string dataset_name(const std::string& path);

}  // namespace fpg
