#pragma once
// Reimplementações de FP-Growth em GPU da literatura que não têm código
// público, feitas a partir da descrição dos artigos, para a comparação:
//
// - mine_jiang_gpu: PFP-growth de Jiang e Meng (ICEBE 2017, "A Parallel
//   FP-growth Algorithm Based on GPU"). Na CPU: FP-tree com ponteiro para o pai
//   e lista encadeada das folhas (PFP-tree), FP-array (item, índice do pai,
//   contador) montado subindo de cada folha até a raiz com uma tabela hash dos
//   nós já gravados (Algoritmo 1) e ElePos inicial (item, posição, contador),
//   uma entrada por nó. Na GPU, nível a nível, sem recursão: cada thread pega
//   uma entrada do ElePos e sobe pelos ancestrais gerando um candidato k+1 por
//   ancestral (Algoritmo 2); os candidatos são agrupados pelo identificador do
//   itemset e somados, os de suporte >= minsup são os frequentes k+1 e as
//   entradas deles formam o ElePos seguinte (Algoritmo 3). Termina quando o
//   ElePos fica vazio; os itemsets voltam para a CPU no fim.
//
// - mine_arour_gpu: gpuFP-growth+ de Arour e Belkahla (J. Computing and
//   Information Technology 22(3), 2014, "Frequent Pattern-growth Algorithm on
//   Multi-core CPU and GPU Processors"). Na CPU: contagem, FP-tree e FP-array
//   de Li e Liu (VLDB 2007): item array com o caminho de prefixo de cada nó em
//   posições contíguas e node array com (início no item array, contador,
//   tamanho do prefixo) de cada nó, organizado em listas, uma por item
//   frequente. Na GPU (o original é OpenCL), o kernel GenerateFreqItemsets: um
//   bloco (work-group) por lista, as threads de um bloco dividem os elementos da
//   lista; os novos itemsets saem da base condicional da lista, que vira um
//   novo node array projetado e um novo item array, guardados numa pilha em
//   memória global, até a lista projetada ficar vazia. A memória livre da GPU é
//   reservada de uma vez e repartida entre os blocos; o espaço de uma lista é
//   reaproveitado pela próxima.
//
// Os dois recebem a base pré-processada (ranks, itens em ordem de frequência
// decrescente) e devolvem itemsets em ranks. Contagem e pré-processamento são
// os da CPU (os dois artigos fazem essas etapas na CPU).

#include <cstdint>

#include "common/fimi.hpp"
#include "common/output.hpp"
#include "common/timer.hpp"
#include "seq/fpgrowth_seq.hpp"

namespace fpg {
namespace baselines {

struct LitStats {
    int64_t tree_nodes = 0;    // nós da FP-tree (sem a raiz)
    int64_t array_cells = 0;   // FP-array (Jiang) ou item array (Arour)
    int64_t candidates = 0;    // Jiang: candidatos gerados em todos os níveis
    int levels = 0;            // Jiang: níveis da busca em largura
    int64_t reruns = 0;        // Arour: listas refeitas com mais memória por bloco
    int launches = 0;          // lançamentos do kernel principal
    size_t gpu_bytes_peak = 0; // pico de memória da GPU (cudaMemGetInfo)
};

// Registram "construcao" (CPU), "transferencia_h2d", "mineracao" (GPU) e
// "transferencia_d2h" (cópia dos itemsets e montagem da lista no host).
// Erros de memória da GPU viram std::runtime_error("memória da GPU ...").
ItemsetList mine_jiang_gpu(const Csr& pre, const RankTable& ranks, int32_t minsup, StageTimes& times,
                           LitStats& st);
ItemsetList mine_arour_gpu(const Csr& pre, const RankTable& ranks, int32_t minsup, StageTimes& times,
                           LitStats& st);

}  // namespace baselines
}  // namespace fpg
