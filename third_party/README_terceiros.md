# FP-Growth em GPU de terceiros

Levantamento das implementações de FP-Growth em GPU (artigo, slides, pasta
`FP-GPU/` com três PDFs e um link, e busca no GitHub) e do que entrou na
comparação. A comparação roda na mesma GPU dos nossos resultados (RTX 4090 do
slot x16, `FPG_GPU_BUS`), na mesma campanha que a nossa versão dinâmica:
`scripts/bench_terceiros.sh` → `results/comparacao_gpu/`, relatório por
`scripts/relatorio_terceiros.py`.

| Trabalho | Código | Situação |
|---|---|---|
| GFPG-LLMA (Wu et al., IEEE BigData 2019) | `cofiiwu/GFPG-LLMA` (MIT) | **comparado** (`gpu_gfpg`), com a correção de uma corrida que torna a saída do original errada e não determinística; ver `gfpg/README.md` |
| fpgrowth-cuda (nusyislam, 2026, projeto de disciplina) | `nusyislam/fpgrowth-cuda` (MIT), commit `debe5dc` | **comparado** (`gpu_nusy`), sem alterações; `scripts/build_nusy.sh` |
| cuda-fp-growth (Frank Ye, 2016) — desenho de Wang e Yuan 2014 | `yhf8377/cuda-fp-growth` (Apache-2.0) | **não executável**: ver abaixo |
| Wang e Yuan 2014 (ICDMW) | não publicado | coberto em parte pelo cuda-fp-growth |
| Jiang e Meng 2017 (ICEBE), PFP-growth | não publicado | **reimplementado e comparado** (`gpu_jiang`, `src/baselines/jiang.cu`) |
| Arour e Belkahla 2014 (CIT), gpuFP-growth+ | não publicado | **reimplementado em CUDA e comparado** (`gpu_arour`, `src/baselines/arour.cu`) |
| CGMM (Vu e Alaghband 2015) | não publicado | FP-Growth na CPU, partes densas em bit vectors na GPU |
| jalatif/Massively_Parallel_FP_Tree (2014) | esboço | só um kernel de contagem e arquivo de entrada fixo; sem mineração |
| Quantum FP-Growth (Applied Soft Computing 186, 2026) | — | algoritmo quântico simulado em GPU; não é FIM exato em GPU |

## Diferenças de desenho

- **GFPG-LLMA**: leitura, contagem, pré-processamento e construção da FP-tree
  na CPU (fpgrowth 6.14 de Borgelt); mineração na GPU em largura, nível a nível,
  com tabelas de cabeçalho em hash e alocação coletiva por scan. Os itemsets
  ficam na GPU como bitmaps: não há transferência nem escrita da saída. A
  memória cresce com a largura do nível (falha por falta de memória ou de
  capacidade nos suportes baixos) e há limites fixos (2200 itens frequentes).
- **fpgrowth-cuda**: árvore e recursão na CPU; a GPU conta os itens e os
  suportes condicionais das árvores com ≥ 4096 nós; a mineração do primeiro
  nível é paralela com OpenMP (24 threads aqui). O próprio autor relata que a
  GPU não dá ganho ponta a ponta.
- **PFP-growth (Jiang e Meng)**, reimplementado: contagem, pré-processamento,
  FP-tree (com ponteiro para o pai e lista das folhas), FP-array (item, índice
  do pai, contador; montado subindo de cada folha com uma hash dos nós já
  gravados) e ElePos inicial (uma entrada por nó) na CPU. Na GPU, em largura:
  cada entrada (itemset k, nó, contador) sobe pelos ancestrais e gera um
  candidato k+1 por ancestral; os candidatos são somados por chave
  (itemset k, item) e as entradas dos frequentes formam o ElePos seguinte. A
  memória de um nível é a soma das profundidades das entradas: estoura a GPU
  em chess e kosarak nos suportes baixos, limitação que o artigo admite.
- **gpuFP-growth+ (Arour e Belkahla)**, reimplementado em CUDA (o original é
  OpenCL): contagem, pré-processamento, FP-tree e FP-array de Li e Liu na CPU
  (item array com o prefixo de cada nó em posições contíguas, sem repetir o
  prefixo de nós do mesmo caminho; node array com início, contador e tamanho,
  em listas por item). Na GPU, um bloco de 256 threads por lista; cada nível
  conta os itens dos prefixos, grava os novos itemsets e escreve o item array e
  as listas projetados numa pilha em memória global, em profundidade.
  Atribuição estática (um bloco por item), sem balanceamento.
- Nas duas reimplementações, onde o artigo deixa a escolha em aberto, ficamos
  com a mais rápida: hash perfeito (vetor) para os nós já gravados e agregação
  por ordenação + redução por chave no PFP-growth; histograma em memória
  compartilhada quando cabe e fatias de memória do tamanho da maior base
  condicional no gpuFP-growth+ (o artigo reserva toda a memória livre, o que
  numa GPU de 24 GB custa de 20 a 110 ms só para mapear; listas que estouram a
  fatia são refeitas com fatias maiores, `FPG_AROUR_SLICE_KB` força fatias
  pequenas para testar). `scripts/valida_literatura.sh` confere as duas contra
  o sequencial, byte a byte.
- **Nosso**: as quatro fases e a geração/ordenação da saída na GPU; árvore por
  ordenação + LCP + RMQ; DFS em blocos persistentes com fila global.

## cuda-fp-growth: por que não entra

Compilado (`nvcc -std=c++17 -arch=sm_89 -rdc=true -DCUDA_FORCE_CDP1_IF_SUPPORTED`,
`-include numeric`, `-DCATCH_CONFIG_NO_POSIX_SIGNALS` para o Catch antigo),
com os testes unitários do autor:

1. **Falha nos próprios testes** na RTX 4090: 31 de 384 verificações, de forma
   determinística e também com `-O0`. No exemplo de Han (5 transações) acha 17
   dos 18 padrões; os erros vêm das contagens da tabela de cabeçalho
   (`update_header_node` faz uma seção crítica à mão com `atomicCAS` e lê
   `ia_sizes` sem `volatile`).
2. **Nenhuma configuração cabe nos limites do desenho.** A árvore radix e a
   tabela de cabeçalho são construídas por **um único bloco** de
   `n_transações_distintas − 1` threads, com tudo em memória compartilhada e sem
   `cudaFuncSetAttribute` (48 KB). A tabela ocupa
   `8 + (12 + 12·ia)·ht` bytes (`ia` = suporte do item mais frequente, `ht` =
   itens frequentes). Nas 24 configurações do conjunto principal ela iria de
   712 KB (chess 0,8) a 8,9 GB (kosarak 0,001), e as transações distintas
   passam de 1024 em 20 delas; os conjuntos reduzido e grande são maiores
   ainda. Os lançamentos não verificam erro, então acima dos limites a saída
   seria lixo sem aviso.

Reimplementar a construção em vários blocos e a tabela em memória global seria
escrever outra implementação, e não comparar com esta.
