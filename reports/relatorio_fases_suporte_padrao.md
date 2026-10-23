# FP-Growth em GPU: relatório detalhado por fase — suportes padrão

Esta é uma cópia de `reports/relatorio_fases.md` refeita com os **suportes mínimos mais usados com estes datasets na literatura FIMI** (os da tabela do plano original), em vez dos suportes reduzidos escolhidos para que o sequencial levasse de 0,17 s a 80 s. As descrições das implementações são as mesmas; todos os números, tabelas e leituras foram recalculados a partir de `results/` por `scripts/relatorio_fases.py`. A comparação com o relatório original mostra como as conclusões dependem do tamanho do problema.

Para cada fase, o relatório mostra:

- como ela é implementada originalmente (versão sequencial em CPU) e quanto tempo leva;
- as ideias que testamos para acelerá-la, na ordem em que foram tentadas;
- o desempenho de cada ideia, os detalhes de implementação e por que cada mecanismo foi escolhido.

No fim, compara a versão final com a original, com o speedup de cada fase e o speedup total.

Todos os números vêm dos CSVs em `results/`, medidos numa única RTX 4090: a do slot PCIe x16, barramento `0000:01:00.0`. Valores em milissegundos são medianas de 5 execuções, depois de 1 de aquecimento descartada.

---

## Sumário

1. Resumo dos resultados
2. Ambiente, dados e método
3. O algoritmo e onde o tempo está na versão original
4. Fase 1 — Leitura
5. Fase 2 — Contagem de suporte
6. Fase 3 — Pré-processamento
7. Transferência CPU → GPU
8. Fase 4 — Construção da FP-tree
9. Fase 5 — Mineração
10. Fase 6 — Retorno e escrita da saída
11. Custo fixo fora das etapas medidas
12. Comparação com Apriori e Eclat em GPU
13. Comparação final: tudo junto
14. O que falta e o ganho que ainda é possível
15. Comparação com o relatório de suportes reduzidos
16. Reprodução

---

## 1. Resumo dos resultados

Na tabela, **speedup = tempo do sequencial / tempo da versão final em GPU** (mineração dinâmica, `grain` 64). Faixa e média geométrica sobre as 24 configurações (6 datasets × 4 suportes).

| Fase | Ideia final | Speedup mín. | Speedup mediano | Speedup máx. | Média geométrica |
| --- | --- | ---: | ---: | ---: | ---: |
| Contagem de suporte | histograma por bloco em memória compartilhada | 3,9× | 17× | 122× | 18× |
| Pré-processamento | scans + ordenação segmentada | 1,3× | 20× | 46× | 12× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,4× | 9,6× | 73× | 6,0× |
| Mineração | fila global dinâmica + blocos persistentes | 0,08× | 7,2× | 42× | 5,0× |
| **Núcleo** (as 4 fases acima) | — | **0,6×** | **9,8×** | **45×** | **8,6×** |
| Núcleo + transferências | — | 0,6× | 6,2× | 32× | 6,6× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,7×** | **1,8×** | **7,6×** | **2,1×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,29 s para 0,28 s (15×)**, e o tempo total cai de **7,18 s para 3,66 s (2,0×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,055 ms a 1.135 ms e o tempo total sequencial de 5,12 ms a 1.929 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 6,6×–73× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,4×–0,9×) nas 7 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 21 das 24 configurações. Perde nas 3 em que a mineração sequencial inteira leva no máximo 3,15 ms (mushroom 0,3, accidents 0,8, accidents 0,6). A fila dinâmica só faz diferença onde há carga grande e desigual: até 27× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 11 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,5–7,2 ms (seção 11).
- **Ponta a ponta:** 0,7×–7,6×. A GPU fica mais lenta que a CPU em 3 configurações (chess 0,8, mushroom 0,3, mushroom 0,2), todas com tempo sequencial total de no máximo 19 ms.

---

## 2. Ambiente, dados e método

**Hardware.** NVIDIA RTX 4090: 128 SMs, 24 GB e banda de pico de 1008 GB/s; medimos 920 GB/s numa cópia D2D. Ela fica num slot PCIe Gen4 x16 (26,6 GB/s com memória *pinned*, 24,2 GB/s *pageable*). CPU AMD Ryzen 9 7900 (12 núcleos), 60 GB de RAM, CUDA 12.4, g++ 13, `-O3`.

A máquina tem uma segunda RTX 4090 num link x4 (6,4 GB/s). Ela não foi usada. Cada execução registra o barramento PCI, e os scripts falham se alguma tiver rodado em outra placa.

**Datasets.** Seis bases do repositório FIMI, obtidas de um espelho da Wayback Machine porque o site original está fora do ar.

| Dataset | Tipo | Transações | Itens distintos | Tam. médio | Tam. máx. | Suportes avaliados |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | denso, pequeno | 3.196 | 75 | 37,0 | 37 | 0,8 · 0,7 · 0,6 · 0,5 |
| mushroom | denso, pequeno | 8.124 | 119 | 23,0 | 23 | 0,3 · 0,2 · 0,1 · 0,05 |
| accidents | denso, grande | 340.183 | 468 | 33,8 | 51 | 0,8 · 0,6 · 0,4 · 0,3 |
| T10I4D100K | esparso, sintético | 100.000 | 870 | 10,1 | 29 | 0,01 · 0,005 · 0,002 · 0,001 |
| retail | esparso, real | 88.162 | 16.470 | 10,3 | 76 | 0,01 · 0,005 · 0,002 · 0,001 |
| kosarak | esparso, grande | 990.002 | 41.270 | 8,1 | 2.497 | 0,01 · 0,005 · 0,002 · 0,001 |

Os suportes são os mais usados com estes datasets na literatura FIMI (a tabela do plano original). O conjunto com suportes reduzidos está descrito em `reports/relatorio_fases.md` (números anteriores à correção da seção 11); suas medições serão refeitas em `results/low_support/` (TODO 1.1).

**O que cada configuração produz** (maior suporte → menor suporte):

| Dataset | Itens frequentes | Nós da FP-tree | Itemsets frequentes |
| --- | ---: | ---: | ---: |
| chess | 19 → 37 | 720 → 15,7 k | 8,2 k → 1,27 M |
| mushroom | 28 → 73 | 1,9 k → 22,3 k | 2,7 k → 3,76 M |
| accidents | 11 → 32 | 608 → 528,0 k | 149 → 149,5 k |
| T10I4D100K | 375 → 797 | 515,1 k → 711,0 k | 385 → 27,5 k |
| retail | 70 → 2.117 | 31,0 k → 433,4 k | 159 → 7,6 k |
| kosarak | 54 → 1.259 | 294,5 k → 2,90 M | 383 → 759,4 k |

Comparado ao conjunto reduzido, as saídas são de 10× a 1.000× menores (no máximo 3,76 M itemsets) e várias árvores são pequenas: o regime em que custos fixos da GPU importam.

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 132–182 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

**Corretude.** A saída é canônica (itens em ordem crescente, linhas ordenadas), então comparar duas saídas é um `cmp`.

- O sequencial é idêntico ao `fpgrowth` 6.21 de Christian Borgelt em 12 casos e às saídas calculadas à mão em 5 datasets minúsculos.
- Toda execução do benchmark teve o hash da saída comparado com o do sequencial: 600 execuções principais mais 180 de `grain`, **nenhuma inválida**.
- A suíte `tests` tem 535 verificações; a versão dinâmica rodou 420 vezes seguidas sem travar.

---

## 3. O algoritmo e onde o tempo está na versão original

O FP-Growth tem quatro passos algorítmicos, que aqui ficam entre uma leitura e uma escrita:

```
 leitura ─► contagem ─► pré-processamento ─► construção da FP-tree ─► mineração ─► escrita
  (CPU)       (1)              (2)                    (3)                 (4)        (CPU)
              └──────────────── núcleo do algoritmo (vai para a GPU) ────────┘
```

1. **Contagem:** suporte de cada item.
2. **Pré-processamento:** descarta itens infrequentes, renumera os frequentes por suporte decrescente (o *rank*) e ordena cada transação.
3. **Construção:** insere as transações numa árvore de prefixos com contadores (a FP-tree) e numa tabela de cabeçalho que liga todos os nós de cada item.
4. **Mineração:** para cada item `y`, do menos para o mais frequente, emite `S ∪ {y}`, extrai a *base condicional*, constrói a árvore condicional e repete a mineração nela; árvores que são um caminho único têm todas as combinações emitidas diretamente.

As transações ficam em formato **CSR**: um vetor `items[]` com os ids de todas as transações em sequência e um vetor `offsets[]` de tamanho n+1.

**Tempo da versão original por fase** (sequencial, suporte intermediário, ms e % do total):

| Dataset (minsup) | Leitura | Contagem | Pré-proc. | Construção | Mineração | Escrita | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess (0,6) | 0,940 (1 %) | 0,045 (0 %) | 0,727 (1 %) | 0,970 (1 %) | 49,0 (47 %) | 51,7 (50 %) | 104 |
| mushroom (0,1) | 1,18 (1 %) | 0,072 (0 %) | 0,977 (1 %) | 1,62 (1 %) | 45,5 (25 %) | 130 (72 %) | 180 |
| accidents (0,4) | 82,0 (27 %) | 4,46 (1 %) | 74,3 (25 %) | 77,4 (26 %) | 57,9 (19 %) | 6,48 (2 %) | 303 |
| T10I4D100K (0,002) | 8,12 (7 %) | 0,407 (0 %) | 8,42 (7 %) | 51,3 (42 %) | 50,8 (42 %) | 1,46 (1 %) | 121 |
| retail (0,002) | 9,12 (16 %) | 0,391 (1 %) | 6,02 (11 %) | 21,9 (39 %) | 17,6 (31 %) | 0,351 (1 %) | 56,2 |
| kosarak (0,002) | 149 (19 %) | 4,27 (1 %) | 55,8 (7 %) | 181 (23 %) | 392 (50 %) | 6,59 (1 %) | 789 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–59 % do total.
- **Construção:** 0 %–49 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–62 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–80 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,959–1,21 ms em chess e mushroom, 8,28–9,14 ms em T10I4D100K e retail, 83 ms em accidents e 149 ms em kosarak.

**Ideias de melhoria:** nenhuma implementada; a leitura é idêntica nas três versões. Com os suportes padrão ela pesa bem mais que no conjunto reduzido: até 62 % do tempo sequencial e uma fração ainda maior do tempo da GPU (seção 13). Opções futuras: parsing paralelo com os 12 núcleos (ganho ideal ~12×) ou parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,47 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,7× |
| mushroom | 186,9 k | 0,073 | 0,044 | 0,012 | 3,6× | 6,0× |
| accidents | 11,50 M | 4,47 | 1,89 | 0,036 | 53× | 124× |
| T10I4D100K | 1,01 M | 0,413 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,393 | 0,087 | 0,022 | 3,9× | 18× |
| kosarak | 8,02 M | 4,33 | 1,08 | 0,173 | 6,2× | 25× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,123 ms, muito mais que o kernel, e o speedup da fase vai de 3,9× a 122× (média geométrica 18×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,296 / 0,832 | 0,232 / 0,232 | 1,3× / 3,6× |
| mushroom | 0,3 / 0,05 | 0,738 / 0,990 | 0,225 / 0,234 | 3,3× / 4,2× |
| accidents | 0,8 / 0,3 | 32,5 / 77,2 | 1,38 / 1,66 | 24× / 46× |
| T10I4D100K | 0,01 / 0,001 | 8,00 / 8,39 | 0,344 / 0,347 | 23× / 24× |
| retail | 0,01 / 0,001 | 3,32 / 7,45 | 0,317 / 0,369 | 10× / 20× |
| kosarak | 0,01 / 0,001 | 34,8 / 65,1 | 1,84 / 2,13 | 19× / 31× |

Faixa: 1,3×–46×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,091 | 5,3 GB/s |
| mushroom | 0,8 MB | 0,119 | 6,6 GB/s |
| accidents | 47,4 MB | 2,65 | 17,9 GB/s |
| T10I4D100K | 4,4 MB | 0,288 | 15,4 GB/s |
| retail | 4,0 MB | 0,267 | 14,9 GB/s |
| kosarak | 36,0 MB | 1,97 | 18,2 GB/s |

Nos datasets pequenos o tempo é dominado pela alocação dos vetores na GPU, não pela cópia. Melhoria possível, não implementada: memória *pinned* e cópia sobreposta à contagem.

---

## 8. Fase 4 — Construção da FP-tree

### 8.1 Implementação original

FP-tree clássica com nós em vetores e índices no lugar de ponteiros; busca de filho por tabela hash (pai, item); lista ligada por item na tabela de cabeçalho.

### 8.2–8.4 Ideias implementadas

1. **Nós como prefixos distintos:** ordenação lexicográfica das transações (`thrust::sort` com comparador), LCP com a transação anterior, `exclusive_scan` de `len − LCP` para os ids dos nós (em pré-ordem), escrita de item, profundidade e transação criadora.
2. **Pais e contadores sem atômicos:** *previous smaller value* e *next smaller or equal* sobre o LCP, respondidos por busca binária numa sparse table de mínimos.
3. **Tabela de cabeçalho por ordenação:** `stable_sort_by_key` por item, `lower_bound` e `reduce_by_key`.

(Detalhes, alternativas descartadas e o exemplo de Han, Pei e Yin: seção 8 de `relatorio_fases.md`.)

### 8.5 Desempenho da construção

Mediana, ms (maior e menor suporte de cada dataset; todas as configurações no apêndice B):

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,294 | 0,809 | 0,4× | 0,598 | 0,015 | 0,015 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,110 | 74 % | 1,4× |
| chess | 0,5 | 15,7 k | 1,07 | 1,23 | 0,9× | 0,988 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,136 | 81 % | 4,5× |
| mushroom | 0,3 | 1,9 k | 0,707 | 1,69 | 0,4× | 1,47 | 0,015 | 0,015 | 0,029 | 0,032 | 0,0058 | 0,0051 | 0,115 | 87 % | 3,2× |
| mushroom | 0,05 | 22,3 k | 2,27 | 1,89 | 1,2× | 1,65 | 0,015 | 0,015 | 0,029 | 0,030 | 0,0051 | 0,0048 | 0,138 | 87 % | 9,4× |
| accidents | 0,8 | 608 | 12,9 | 2,64 | 4,9× | 2,37 | 0,019 | 0,018 | 0,031 | 0,080 | 0,0072 | 0,0071 | 0,115 | 89 % | 47× |
| accidents | 0,3 | 528,0 k | 101 | 5,07 | 20× | 4,66 | 0,060 | 0,018 | 0,059 | 0,076 | 0,014 | 0,012 | 0,166 | 92 % | 249× |
| T10I4D100K | 0,01 | 515,1 k | 32,0 | 1,07 | 30× | 0,683 | 0,014 | 0,016 | 0,061 | 0,046 | 0,013 | 0,012 | 0,226 | 64 % | 82× |
| T10I4D100K | 0,001 | 711,0 k | 52,7 | 1,14 | 46× | 0,711 | 0,015 | 0,016 | 0,076 | 0,046 | 0,016 | 0,015 | 0,234 | 63 % | 124× |
| retail | 0,01 | 31,0 k | 2,43 | 1,02 | 2,4× | 0,763 | 0,014 | 0,016 | 0,030 | 0,044 | 0,0061 | 0,0058 | 0,139 | 75 % | 9,5× |
| retail | 0,001 | 433,4 k | 25,2 | 1,16 | 22× | 0,831 | 0,014 | 0,016 | 0,061 | 0,044 | 0,012 | 0,011 | 0,163 | 72 % | 77× |
| kosarak | 0,01 | 294,5 k | 35,5 | 3,08 | 12× | 2,62 | 0,024 | 0,019 | 0,050 | 0,171 | 0,013 | 0,011 | 0,169 | 85 % | 77× |
| kosarak | 0,001 | 2,90 M | 306 | 4,20 | 73× | 3,01 | 0,026 | 0,020 | 0,413 | 0,176 | 0,093 | 0,097 | 0,350 | 72 % | 258× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 6,6×–73× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 12× com 294,5 k nós a 73× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,4×–7,2×. A GPU perde em 7 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1): a construção sequencial leva 0,294–1,62 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 63 %–93 % do tempo da fase. Sem ela, o resto seria 1,4×–258× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,097 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 189× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 7 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,055 ms a 1.135 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,74 | 6,83 | **0,3×** | 4,4 |
| chess | 0,5 | 1,27 M | 235 | 467 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,422 | 1,39 | **0,3×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 249 | 245 | 1,0× | 10,7 |
| accidents | 0,8 | 149 | 0,055 | 0,645 | **0,08×** | 2,2 |
| accidents | 0,3 | 149,5 k | 146 | 99,1 | 1,5× | 3,4 |
| T10I4D100K | 0,01 | 385 | 23,2 | 0,981 | 24× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 68,6 | 2,97 | 23× | 7,4 |
| retail | 0,01 | 159 | 0,796 | 0,554 | 1,4× | 2,0 |
| retail | 0,001 | 7,6 k | 32,2 | 1,24 | 26× | 6,2 |
| kosarak | 0,01 | 383 | 18,8 | 2,96 | 6,3× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.135 | 528 | 2,2× | 132,2 |

A estática é **mais lenta que a CPU em 8 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 1,4× a 30×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 132).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,6 | 34 | 134 | 22,4 | 2 % |
| mushroom | 0,1 | 56 | 21,9 | 3,54 | 4 % |
| accidents | 0,4 | 30 | 20,0 | 9,47 | 6 % |
| T10I4D100K | 0,002 | 741 | 2,06 | 0,205 | 29 % |
| retail | 0,002 | 956 | 0,187 | 0,049 | 98 % |
| kosarak | 0,002 | 568 | 37,5 | 2,34 | 14 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 1,74 | 6,83 | 1,69 | 1,0× | 4,0× | 4,4 → 9,41 | 50 |
| chess | 0,5 | 235 | 467 | 17,4 | 14× | 27× | 5,4 → 1,09 | 4.190 |
| mushroom | 0,3 | 0,422 | 1,39 | 1,10 | 0,4× | 1,3× | 5,1 → 26,81 | 23 |
| mushroom | 0,05 | 249 | 245 | 22,4 | 11× | 11× | 10,7 → 2,81 | 5.066 |
| accidents | 0,8 | 0,055 | 0,645 | 0,682 | 0,08× | 0,9× | 2,2 → 49,49 | 5 |
| accidents | 0,3 | 146 | 99,1 | 48,0 | 3,0× | 2,1× | 3,4 → 10,06 | 2.917 |
| T10I4D100K | 0,01 | 23,2 | 0,981 | 1,24 | 19× | 0,8× | 2,4 → 1,66 | 1 |
| T10I4D100K | 0,001 | 68,6 | 2,97 | 2,55 | 27× | 1,2× | 7,4 → 1,42 | 1.054 |
| retail | 0,01 | 0,796 | 0,554 | 0,669 | 1,2× | 0,8× | 2,0 → 6,98 | 17 |
| retail | 0,001 | 32,2 | 1,24 | 1,84 | 17× | 0,7× | 6,2 → 1,62 | 1.096 |
| kosarak | 0,01 | 18,8 | 2,96 | 5,01 | 3,7× | 0,6× | 2,7 → 11,60 | 39 |
| kosarak | 0,001 | 1.135 | 528 | 26,9 | 42× | 20× | 132,2 → 1,01 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 21 das 24 configurações (0,08×–42×, média geométrica 5,0×) e 0,5×–27× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (mushroom 0,3, accidents 0,8, accidents 0,6): a mineração sequencial leva 0,055–3,15 ms e a dinâmica 0,682–6,84 ms, dos quais 0,543–4,38 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 11 configurações (accidents 0,8, accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–0,9×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 27×, kosarak 0,001 20× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 49): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,6 | 2 % | 79 % |
| mushroom | 0,1 | 4 % | 12 % |
| accidents | 0,4 | 6 % | 6 % |
| T10I4D100K | 0,002 | 29 % | 62 % |
| retail | 0,002 | 98 % | 57 % |
| kosarak | 0,002 | 14 % | 62 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 125 | 7,40 | **4,90** | 5,52 | 27,0 | 126 | 129 | 25× | 1,1× |
| mushroom | 0,1 | 22,5 | **2,21** | 2,29 | 8,25 | 12,4 | 23,3 | 23,3 | 10× | 3,7× |
| accidents | 0,4 | 22,3 | 26,2 | 29,8 | **25,6** | 25,6 | 25,9 | 25,7 | 0,9× | 1,0× |
| T10I4D100K | 0,002 | 2,81 | 2,12 | **1,91** | 2,18 | 3,52 | 3,51 | 3,29 | 1,5× | 1,1× |
| retail | 0,002 | 0,918 | 1,19 | 1,13 | 1,22 | 1,12 | 1,21 | **1,10** | 0,8× | 1,1× |
| kosarak | 0,002 | 40,5 | 14,7 | 14,5 | 15,0 | **14,4** | 28,2 | 42,1 | 2,8× | 1,0× |

O melhor grain fica entre 0 e 4096. O padrão 64 fica a até 3,7× do melhor (mushroom 0,1; a causa não foi investigada); nos outros datasets fica a no máximo 1,1×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak).

### 9.5 Otimizações de custo fixo

Com os suportes padrão, o que fazia a GPU perder nas configurações pequenas eram custos fixos, não o trabalho. Quatro mudanças atacaram esses custos:

| Mudança | Antes | Depois | Por quê |
| --- | --- | --- | --- |
| Arenas e pool dimensionados pela necessidade | 6–9 GB fixos reservados a cada execução | o host estima a memória da maior construção condicional (soma das profundidades dos nós de cada item) e reserva 2× isso por arena; na estática, no máximo uma arena por item raiz | reservar memória custa ~1 ms por dezena de MB; uma estimativa curta só gera estouro, que é tratado (4.8) |
| Passada única otimista | sempre duas passadas (contagem + escrita) | uma passada já escrevendo num buffer de 4 M itemsets; se estourar, os contadores dão o tamanho exato e uma retentativa usa esse tamanho; saídas maiores que o orçamento caem no esquema por lotes | a passada de contagem custava ~47 % da mineração |
| Memory pool do CUDA | cada vetor e temporário do Thrust/CUB fazia `cudaMalloc`/`cudaFree` | `cudaMallocAsync` no pool padrão com limiar de liberação máximo, inicializado junto do contexto | alocar/liberar custa ~80 µs (blocos pequenos) a ~1 ms (dezenas de MB) contra ~1 µs no pool |
| Ordenação de bloco para poucas transações | `thrust::sort` com comparador para qualquer n | até 16 K transações, um único bloco ordena (o merge sort de bloco da mineração) | evita os lançamentos e temporários do merge sort do Thrust |

Com a passada única, 23 das 24 configurações mineram em uma passada; as outras (mushroom 0,05) têm saída maior que o buffer otimista e usam a retentativa.

Efeito, GPU dinâmica (ms, mediana; "antes" = rodada anterior às quatro mudanças):

| Dataset | minsup | Construção antes → depois | Mineração antes → depois | Núcleo antes → depois | Total antes → depois |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,8 | 2,84 → 0,826 | 9,19 → 1,69 | 13,4 → 2,76 | 18,4 → 7,54 |
| chess | 0,5 | 3,70 → 1,30 | 36,7 → 17,4 | 42,0 → 18,9 | 866 → 506 |
| mushroom | 0,3 | 3,06 → 1,68 | 8,30 → 1,10 | 12,8 → 3,02 | 16,1 → 7,34 |
| mushroom | 0,05 | 3,49 → 2,01 | 32,4 → 22,4 | 37,4 → 24,6 | 2.267 → 1.202 |
| accidents | 0,8 | 5,21 → 2,64 | 7,48 → 0,682 | 15,4 → 4,74 | 104 → 94,4 |
| accidents | 0,3 | 7,84 → 5,07 | 90,0 → 48,0 | 101 → 54,8 | 259 → 183 |
| T10I4D100K | 0,01 | 2,90 → 1,07 | 9,42 → 1,24 | 13,3 → 2,68 | 25,1 → 13,7 |
| T10I4D100K | 0,001 | 3,10 → 1,14 | 13,3 → 2,55 | 17,4 → 4,06 | 38,2 → 18,7 |
| retail | 0,01 | 1,51 → 1,01 | 7,71 → 0,669 | 10,9 → 2,03 | 23,5 → 14,0 |
| retail | 0,001 | 2,12 → 1,15 | 11,6 → 1,84 | 15,5 → 3,39 | 30,7 → 16,9 |
| kosarak | 0,01 | 6,16 → 3,08 | 10,9 → 5,01 | 20,4 → 10,1 | 184 → 167 |
| kosarak | 0,001 | 8,23 → 4,19 | 54,1 → 26,9 | 65,3 → 33,3 | 702 → 501 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,5×–5,7× mais rápido (média geométrica 3,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,5–7,2 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 21,5 | 326 | 463 |
| mushroom | 0,05 | 3,76 M | 66,3 | 1.007 | 1.104 |
| accidents | 0,3 | 149,5 k | 2,17 | 30,5 | 36,5 |
| T10I4D100K | 0,001 | 27,5 k | 0,131 | 4,01 | 4,59 |
| retail | 0,001 | 7,6 k | 0,098 | 0,718 | 1,87 |
| kosarak | 0,001 | 759,4 k | 12,5 | 269 | 300 |

Com os suportes padrão a saída é pequena (até 3,76 M itemsets), e a escrita só domina chess e mushroom nos menores suportes (mushroom 0,05: 1.007 de 1.264 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com os suportes padrão apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 7,54 | 0,571 | 0,878 |
| chess | 0,5 | 863 | 22,0 | 506 | 1,61 | 2,10 |
| mushroom | 0,3 | 26,7 | 18,7 | 7,34 | 0,589 | 0,998 |
| mushroom | 0,05 | 2.250 | 34,0 | 1.202 | 1,09 | 5,22 |
| accidents | 0,8 | 116 | 21,4 | 94,4 | 0,543 | 0,838 |
| accidents | 0,3 | 266 | 22,6 | 183 | 7,18 | 0,808 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 13,7 | 0,954 | 1,12 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 18,7 | 1,12 | 1,55 |
| retail | 0,01 | 33,2 | 18,3 | 14,0 | 0,598 | 1,04 |
| retail | 0,001 | 40,5 | 22,1 | 16,9 | 1,04 | 2,11 |
| kosarak | 0,01 | 192 | 21,6 | 167 | 3,09 | 1,03 |
| kosarak | 0,001 | 708 | 31,8 | 501 | 6,14 | 0,257 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,5–7,2 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,3–5,2 ms. O tempo total da dinâmica caiu até 1.048 ms por execução (mediana 26 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 3.

---

## 12. Comparação com Apriori e Eclat em GPU

Para saber se o FP-Growth é a escolha certa em GPU, comparamos com as duas famílias clássicas de mineração em GPU, ambas com representação vertical em bitset. Não há código público dos trabalhos originais; as duas implementações são nossas, seguindo os artigos, em `src/baselines/vertical.cu`. Usam o mesmo leitor, a mesma contagem, os mesmos ranks e a mesma saída canônica, e rodam na mesma GPU.

| | Apriori GPU (estilo GPApriori, Zhang et al. 2011) | Eclat GPU (estilo Frontier Expansion, Zhang et al. 2013) |
| --- | --- | --- |
| Dados na GPU | um bitset por item frequente (bit t = transação t contém o item) | pool de bitsets: itens e itemsets intermediários |
| Candidatos | gerados nível a nível na CPU, por junção de itemsets com o mesmo prefixo + poda de Apriori | classes de equivalência numa pilha na CPU; desempilha classes até juntar ε candidatos (ε = blocos residentes) |
| Suporte | "interseção completa": AND dos k bitsets do candidato | AND de dois bitsets já no pool; o resultado fica no pool para os filhos |
| Kernel | um bloco de 256 threads por candidato, uma palavra por thread, popcount e redução em shared | igual |
| Custo típico | memória baixa; refaz k ANDs por candidato | um AND por candidato, mas muitos lançamentos pequenos e cópias de ida e volta |

Pré-processamento e contagem dos dois rodam na CPU (como nos artigos), e a conversão para bitsets entra no pré-processamento. Por isso a comparação justa é pelo **núcleo** (contagem + pré-processamento + construção + mineração) e pelo **tempo total**. As saídas dos dois foram comparadas com a do sequencial em todas as execuções.

**Núcleo, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido | FP dinâmica vs. melhor baseline |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 2,37 | 2,76 | 3,26 | 94,2 | Sequencial | 1,2× |
| chess | 0,7 | 11,1 | 3,77 | 10,4 | 98,1 | FP dinâmica | 2,8× |
| chess | 0,6 | 50,8 | 7,15 | 54,4 | 130 | FP dinâmica | 7,6× |
| chess | 0,5 | 237 | 18,9 | 378 | 306 | FP dinâmica | 16× |
| mushroom | 0,3 | 1,94 | 3,02 | 2,83 | 31,0 | Sequencial | 0,9× |
| mushroom | 0,2 | 6,47 | 6,43 | 11,4 | 37,2 | FP dinâmica | 1,8× |
| mushroom | 0,1 | 48,2 | 10,3 | 128 | 133 | FP dinâmica | 12× |
| mushroom | 0,05 | 253 | 24,6 | 1.313 | 729 | FP dinâmica | 30× |
| accidents | 0,8 | 50,0 | 4,74 | 38,6 | 41,1 | FP dinâmica | 8,1× |
| accidents | 0,6 | 95,2 | 12,6 | 67,1 | 64,6 | FP dinâmica | 5,1× |
| accidents | 0,4 | 214 | 32,3 | 91,4 | 92,2 | FP dinâmica | 2,8× |
| accidents | 0,3 | 329 | 54,8 | 122 | 121 | FP dinâmica | 2,2× |
| T10I4D100K | 0,01 | 63,6 | 2,68 | 12,2 | 17,4 | FP dinâmica | 4,6× |
| T10I4D100K | 0,005 | 91,5 | 3,08 | 15,2 | 21,0 | FP dinâmica | 4,9× |
| T10I4D100K | 0,002 | 111 | 3,78 | 19,8 | 26,8 | FP dinâmica | 5,2× |
| T10I4D100K | 0,001 | 130 | 4,06 | 25,8 | 30,4 | FP dinâmica | 6,4× |
| retail | 0,01 | 6,94 | 2,03 | 4,71 | 10,1 | FP dinâmica | 2,3× |
| retail | 0,005 | 15,2 | 2,15 | 6,43 | 11,5 | FP dinâmica | 3,0× |
| retail | 0,002 | 45,9 | 2,73 | 20,9 | 27,8 | FP dinâmica | 7,6× |
| retail | 0,001 | 65,2 | 3,39 | 80,8 | 81,1 | FP dinâmica | 24× |
| kosarak | 0,01 | 93,3 | 10,1 | 47,6 | 50,3 | FP dinâmica | 4,7× |
| kosarak | 0,005 | 221 | 11,9 | 60,7 | 65,2 | FP dinâmica | 5,1× |
| kosarak | 0,002 | 633 | 20,5 | 122 | 160 | FP dinâmica | 6,0× |
| kosarak | 0,001 | 1.510 | 33,3 | 530 | 838 | FP dinâmica | 16× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 6,07 | 7,54 | 7,15 | 100 | Sequencial |
| chess | 0,7 | 21,7 | 17,5 | 21,3 | 113 | FP dinâmica |
| chess | 0,6 | 104 | 77,5 | 111 | 192 | FP dinâmica |
| chess | 0,5 | 567 | 506 | 760 | 741 | FP dinâmica |
| mushroom | 0,3 | 5,12 | 7,34 | 6,22 | 34,5 | Sequencial |
| mushroom | 0,2 | 18,7 | 21,2 | 24,3 | 51,3 | Sequencial |
| mushroom | 0,1 | 180 | 162 | 281 | 285 | FP dinâmica |
| mushroom | 0,05 | 1.264 | 1.202 | 2.598 | 2.089 | FP dinâmica |
| accidents | 0,8 | 136 | 94,4 | 127 | 122 | FP dinâmica |
| accidents | 0,6 | 179 | 103 | 155 | 147 | FP dinâmica |
| accidents | 0,4 | 303 | 129 | 185 | 179 | FP dinâmica |
| accidents | 0,3 | 442 | 183 | 241 | 232 | FP dinâmica |
| T10I4D100K | 0,01 | 72,3 | 13,7 | 22,5 | 26,9 | FP dinâmica |
| T10I4D100K | 0,005 | 100 | 14,4 | 25,5 | 30,8 | FP dinâmica |
| T10I4D100K | 0,002 | 121 | 16,3 | 31,1 | 37,7 | FP dinâmica |
| T10I4D100K | 0,001 | 142 | 18,7 | 38,5 | 42,5 | FP dinâmica |
| retail | 0,01 | 17,8 | 14,0 | 16,2 | 19,9 | FP dinâmica |
| retail | 0,005 | 26,1 | 14,1 | 18,0 | 21,6 | FP dinâmica |
| retail | 0,002 | 56,2 | 15,3 | 31,8 | 38,7 | FP dinâmica |
| retail | 0,001 | 75,8 | 16,9 | 94,6 | 93,7 | FP dinâmica |
| kosarak | 0,01 | 246 | 167 | 203 | 201 | FP dinâmica |
| kosarak | 0,005 | 373 | 169 | 216 | 216 | FP dinâmica |
| kosarak | 0,002 | 789 | 186 | 290 | 325 | FP dinâmica |
| kosarak | 0,001 | 1.929 | 501 | 898 | 1.238 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 22 configurações: chess 0,7, chess 0,6, chess 0,5, mushroom 0,2, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Sequencial** é a mais rápida em 2 configurações: chess 0,8, mushroom 0,3.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 23 das 24 configurações (até 30×) e mais lento em 1 (até 1,1× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 1,2×–16×; mushroom 0,9×–30×; accidents 2,2×–8,1×; T10I4D100K 4,6×–6,4×; retail 2,3×–24×; kosarak 4,7×–16×.

**Leitura (tempo total).** Sequencial vence em 3; FP dinâmica vence em 21.

---

## 13. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 13.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,8 | 3,9× | 1,3× | 0,4× | 1,0× | 2,37 → 2,76 | **0,9×** | 0,8× | 6,07 → 7,54 | **0,8×** | 1,6× |
| chess | 0,7 | 4,1× | 1,7× | 0,4× | 4,1× | 11,1 → 3,77 | **3,0×** | 2,5× | 21,7 → 17,5 | **1,2×** | 2,0× |
| chess | 0,6 | 4,0× | 3,1× | 0,8× | 8,7× | 50,8 → 7,15 | **7,1×** | 4,4× | 104 → 77,5 | **1,3×** | 2,0× |
| chess | 0,5 | 4,1× | 3,6× | 0,8× | 14× | 237 → 18,9 | **13×** | 5,9× | 567 → 506 | **1,1×** | 1,7× |
| mushroom | 0,3 | 6,3× | 3,3× | 0,4× | 0,4× | 1,94 → 3,02 | **0,6×** | 0,6× | 5,12 → 7,34 | **0,7×** | 1,7× |
| mushroom | 0,2 | 6,1× | 3,9× | 0,6× | 1,0× | 6,47 → 6,43 | **1,0×** | 0,9× | 18,7 → 21,2 | **0,9×** | 1,5× |
| mushroom | 0,1 | 5,8× | 4,2× | 0,8× | 5,7× | 48,2 → 10,3 | **4,7×** | 2,4× | 180 → 162 | **1,1×** | 1,4× |
| mushroom | 0,05 | 5,9× | 4,2× | 1,1× | 11× | 253 → 24,6 | **10×** | 2,8× | 1.264 → 1.202 | **1,1×** | 1,3× |
| accidents | 0,8 | 122× | 24× | 4,9× | 0,08× | 50,0 → 4,74 | **11×** | 6,7× | 136 → 94,4 | **1,4×** | 1,6× |
| accidents | 0,6 | 116× | 36× | 7,8× | 0,5× | 95,2 → 12,6 | **7,6×** | 6,2× | 179 → 103 | **1,7×** | 2,1× |
| accidents | 0,4 | 100× | 45× | 16× | 2,3× | 214 → 32,3 | **6,6×** | 6,1× | 303 → 129 | **2,3×** | 3,4× |
| accidents | 0,3 | 119× | 46× | 20× | 3,0× | 329 → 54,8 | **6,0×** | 5,5× | 442 → 183 | **2,4×** | 3,8× |
| T10I4D100K | 0,01 | 22× | 23× | 30× | 19× | 63,6 → 2,68 | **24×** | 21× | 72,3 → 13,7 | **5,3×** | 8,5× |
| T10I4D100K | 0,005 | 21× | 23× | 44× | 21× | 91,5 → 3,08 | **30×** | 27× | 100 → 14,4 | **7,0×** | 12× |
| T10I4D100K | 0,002 | 22× | 24× | 45× | 22× | 111 → 3,78 | **29×** | 27× | 121 → 16,3 | **7,4×** | 13× |
| T10I4D100K | 0,001 | 21× | 24× | 46× | 27× | 130 → 4,06 | **32×** | 29× | 142 → 18,7 | **7,6×** | 12× |
| retail | 0,01 | 14× | 10× | 2,4× | 1,2× | 6,94 → 2,03 | **3,4×** | 2,9× | 17,8 → 14,0 | **1,3×** | 1,7× |
| retail | 0,005 | 14× | 13× | 6,6× | 4,9× | 15,2 → 2,15 | **7,0×** | 6,1× | 26,1 → 14,1 | **1,8×** | 2,4× |
| retail | 0,002 | 13× | 17× | 20× | 14× | 45,9 → 2,73 | **17×** | 15× | 56,2 → 15,3 | **3,7×** | 5,9× |
| retail | 0,001 | 14× | 20× | 22× | 17× | 65,2 → 3,39 | **19×** | 17× | 75,8 → 16,9 | **4,5×** | 7,6× |
| kosarak | 0,01 | 35× | 19× | 12× | 3,7× | 93,3 → 10,1 | **9,3×** | 7,7× | 246 → 167 | **1,5×** | 1,6× |
| kosarak | 0,005 | 40× | 22× | 23× | 15× | 221 → 11,9 | **19×** | 16× | 373 → 169 | **2,2×** | 2,5× |
| kosarak | 0,002 | 37× | 29× | 49× | 27× | 633 → 20,5 | **31×** | 28× | 789 → 186 | **4,2×** | 5,1× |
| kosarak | 0,001 | 38× | 31× | 73× | 42× | 1.510 → 33,3 | **45×** | 32× | 1.929 → 501 | **3,9×** | 4,6× |

### 13.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 3,9× | 17× | 122× | 18× |
| Pré-processamento | 1,3× | 20× | 46× | 12× |
| Construção | 0,4× | 9,6× | 73× | 6,0× |
| Mineração | 0,08× | 7,2× | 42× | 5,0× |
| **Núcleo** | 0,6× | 9,8× | 45× | 8,6× |
| Núcleo + transferências | 0,6× | 6,2× | 32× | 6,6× |
| **Total ponta a ponta** | 0,7× | 1,8× | 7,6× | 2,1× |
| Teto de Amdahl (núcleo = 0) | 1,3× | 2,3× | 13× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,285 | 7,176 |
| GPU estática | 1,686 | 4,984 |
| **GPU dinâmica (final)** | 0,281 | 3,657 |
| Speedup final | **15×** | **2,0×** |

Do total somado da GPU dinâmica, 0,03 s (1 %) ficam fora das etapas medidas.

### 13.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 1 % | 0 % | 9 % | 6 % | 82 % | 1 % | 77,5 ms |
| mushroom 0,1 | 1 % | 0 % | 6 % | 6 % | 86 % | 1 % | 162 ms |
| accidents 0,4 | 65 % | 2 % | 25 % | 0 % | 6 % | 2 % | 129 ms |
| T10I4D100K 0,002 | 50 % | 2 % | 23 % | 1 % | 17 % | 7 % | 16,3 ms |
| retail 0,002 | 60 % | 2 % | 18 % | 0 % | 10 % | 10 % | 15,3 ms |
| kosarak 0,002 | 82 % | 1 % | 11 % | 0 % | 5 % | 1 % | 186 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 14. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,5–7,2 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing paralelo ou na GPU | leitura | leitura é a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 15. Comparação com o relatório de suportes reduzidos

**Pendente:** as medições do conjunto reduzido com a versão corrigida ainda não foram refeitas (TODO 1.1). Os números de `reports/relatorio_fases.md` são anteriores à correção da seção 11.

A diferença entre os dois relatórios é o tamanho do problema. Com suportes reduzidos, quase todas as configurações têm trabalho de sobra e a GPU vence em praticamente tudo. Com os suportes padrão, várias configurações são pequenas demais: a GPU ainda vence nos esparsos e onde há muitos itemsets, mas perde onde o problema inteiro leva poucos milissegundos, por causa de custos fixos (lançamentos, alocações, duas passadas). Um deles, a preparação da mineração, ficava fora das etapas medidas até a correção da seção 11; a correção vale para os dois conjuntos.

---

## 16. Reprodução

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j
./scripts/download_data.sh
FPG_SET=common PY=/caminho/python3 ./scripts/run_all.sh
FPG_SET=common python3 scripts/relatorio_fases.py reports/relatorio_fases_suporte_padrao.md
```

| Arquivo | Conteúdo |
| --- | --- |
| `results/raw.csv` | tempo de cada etapa de cada execução (suportes padrão) |
| `results/runs.csv` | itemsets, nós, estouros, tarefas, desbalanceamento, memória e barramento PCI |
| `results/grain.csv` | experimento de granularidade |
| `results/blocks/*.csv` | tempo, tarefas e itemsets de cada bloco |
| `results/micro/` | limites de hardware, kernels de contagem isolados, estatísticas por configuração |
| `results/low_support/` | o mesmo para os suportes reduzidos (`FPG_SET=low`; a refazer, TODO 1.1) |
| `results/pre_fix/` | medições anteriores à correção da preparação da mineração |

---

## Apêndice A — Tempo sequencial por fase (todas as configurações)

ms (% do total).

| Dataset | minsup | Leitura | Contagem | Pré-proc. | Construção | Mineração | Escrita | Total |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 0,974 (16 %) | 0,046 (1 %) | 0,296 (5 %) | 0,294 (5 %) | 1,74 (29 %) | 2,73 (45 %) | 6,07 |
| chess | 0,7 | 0,959 (4 %) | 0,046 (0 %) | 0,393 (2 %) | 0,450 (2 %) | 10,3 (47 %) | 9,70 (45 %) | 21,7 |
| chess | 0,6 | 0,940 (1 %) | 0,045 (0 %) | 0,727 (1 %) | 0,970 (1 %) | 49,0 (47 %) | 51,7 (50 %) | 104 |
| chess | 0,5 | 0,959 (0 %) | 0,046 (0 %) | 0,832 (0 %) | 1,07 (0 %) | 235 (41 %) | 326 (57 %) | 567 |
| mushroom | 0,3 | 1,22 (24 %) | 0,075 (1 %) | 0,738 (14 %) | 0,707 (14 %) | 0,422 (8 %) | 1,85 (36 %) | 5,12 |
| mushroom | 0,2 | 1,21 (6 %) | 0,073 (0 %) | 0,911 (5 %) | 1,14 (6 %) | 4,34 (23 %) | 11,0 (59 %) | 18,7 |
| mushroom | 0,1 | 1,18 (1 %) | 0,072 (0 %) | 0,977 (1 %) | 1,62 (1 %) | 45,5 (25 %) | 130 (72 %) | 180 |
| mushroom | 0,05 | 1,21 (0 %) | 0,073 (0 %) | 0,990 (0 %) | 2,27 (0 %) | 249 (20 %) | 1.007 (80 %) | 1.264 |
| accidents | 0,8 | 84,1 (62 %) | 4,47 (3 %) | 32,5 (24 %) | 12,9 (10 %) | 0,055 (0 %) | 1,60 (1 %) | 136 |
| accidents | 0,6 | 82,3 (46 %) | 4,49 (3 %) | 55,1 (31 %) | 32,4 (18 %) | 3,15 (2 %) | 1,82 (1 %) | 179 |
| accidents | 0,4 | 82,0 (27 %) | 4,46 (1 %) | 74,3 (25 %) | 77,4 (26 %) | 57,9 (19 %) | 6,48 (2 %) | 303 |
| accidents | 0,3 | 84,7 (19 %) | 4,48 (1 %) | 77,2 (17 %) | 101 (23 %) | 146 (33 %) | 30,5 (7 %) | 442 |
| T10I4D100K | 0,01 | 8,31 (11 %) | 0,424 (1 %) | 8,00 (11 %) | 32,0 (44 %) | 23,2 (32 %) | 0,227 (0 %) | 72,3 |
| T10I4D100K | 0,005 | 8,29 (8 %) | 0,407 (0 %) | 8,04 (8 %) | 49,5 (49 %) | 33,6 (33 %) | 0,289 (0 %) | 100 |
| T10I4D100K | 0,002 | 8,12 (7 %) | 0,407 (0 %) | 8,42 (7 %) | 51,3 (42 %) | 50,8 (42 %) | 1,46 (1 %) | 121 |
| T10I4D100K | 0,001 | 8,27 (6 %) | 0,419 (0 %) | 8,39 (6 %) | 52,7 (37 %) | 68,6 (48 %) | 4,01 (3 %) | 142 |
| retail | 0,01 | 9,15 (51 %) | 0,395 (2 %) | 3,32 (19 %) | 2,43 (14 %) | 0,796 (4 %) | 1,55 (9 %) | 17,8 |
| retail | 0,005 | 9,13 (35 %) | 0,387 (1 %) | 4,14 (16 %) | 6,93 (27 %) | 3,73 (14 %) | 1,61 (6 %) | 26,1 |
| retail | 0,002 | 9,12 (16 %) | 0,391 (1 %) | 6,02 (11 %) | 21,9 (39 %) | 17,6 (31 %) | 0,351 (1 %) | 56,2 |
| retail | 0,001 | 9,30 (12 %) | 0,401 (1 %) | 7,45 (10 %) | 25,2 (33 %) | 32,2 (42 %) | 0,718 (1 %) | 75,8 |
| kosarak | 0,01 | 149 (61 %) | 4,26 (2 %) | 34,8 (14 %) | 35,5 (14 %) | 18,8 (8 %) | 0,186 (0 %) | 246 |
| kosarak | 0,005 | 150 (40 %) | 4,52 (1 %) | 42,0 (11 %) | 78,2 (21 %) | 96,3 (26 %) | 0,344 (0 %) | 373 |
| kosarak | 0,002 | 149 (19 %) | 4,27 (1 %) | 55,8 (7 %) | 181 (23 %) | 392 (50 %) | 6,59 (1 %) | 789 |
| kosarak | 0,001 | 150 (8 %) | 4,40 (0 %) | 65,1 (3 %) | 306 (16 %) | 1.135 (59 %) | 269 (14 %) | 1.929 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,294 | 0,809 | 0,4× | 0,598 | 0,015 | 0,015 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,110 | 74 % | 1,4× |
| chess | 0,7 | 2,2 k | 0,450 | 1,01 | 0,4× | 0,796 | 0,015 | 0,019 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,111 | 79 % | 2,1× |
| chess | 0,6 | 10,8 k | 0,970 | 1,19 | 0,8× | 0,962 | 0,016 | 0,015 | 0,031 | 0,030 | 0,0051 | 0,0051 | 0,134 | 81 % | 4,2× |
| chess | 0,5 | 15,7 k | 1,07 | 1,23 | 0,9× | 0,988 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,136 | 81 % | 4,5× |
| mushroom | 0,3 | 1,9 k | 0,707 | 1,69 | 0,4× | 1,47 | 0,015 | 0,015 | 0,029 | 0,032 | 0,0058 | 0,0051 | 0,115 | 87 % | 3,2× |
| mushroom | 0,2 | 6,5 k | 1,14 | 1,92 | 0,6× | 1,67 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0058 | 0,0051 | 0,141 | 87 % | 4,6× |
| mushroom | 0,1 | 14,3 k | 1,62 | 2,00 | 0,8× | 1,75 | 0,016 | 0,015 | 0,030 | 0,033 | 0,0059 | 0,0051 | 0,142 | 87 % | 6,5× |
| mushroom | 0,05 | 22,3 k | 2,27 | 1,89 | 1,2× | 1,65 | 0,015 | 0,015 | 0,029 | 0,030 | 0,0051 | 0,0048 | 0,138 | 87 % | 9,4× |
| accidents | 0,8 | 608 | 12,9 | 2,64 | 4,9× | 2,37 | 0,019 | 0,018 | 0,031 | 0,080 | 0,0072 | 0,0071 | 0,115 | 89 % | 47× |
| accidents | 0,6 | 41,6 k | 32,4 | 4,48 | 7,2× | 4,15 | 0,029 | 0,018 | 0,033 | 0,081 | 0,0072 | 0,0072 | 0,154 | 93 % | 98× |
| accidents | 0,4 | 409,7 k | 77,4 | 5,09 | 15× | 4,70 | 0,056 | 0,018 | 0,053 | 0,078 | 0,013 | 0,012 | 0,161 | 92 % | 199× |
| accidents | 0,3 | 528,0 k | 101 | 5,07 | 20× | 4,66 | 0,060 | 0,018 | 0,059 | 0,076 | 0,014 | 0,012 | 0,166 | 92 % | 249× |
| T10I4D100K | 0,01 | 515,1 k | 32,0 | 1,07 | 30× | 0,683 | 0,014 | 0,016 | 0,061 | 0,046 | 0,013 | 0,012 | 0,226 | 64 % | 82× |
| T10I4D100K | 0,005 | 646,1 k | 49,5 | 1,12 | 44× | 0,699 | 0,015 | 0,016 | 0,072 | 0,045 | 0,015 | 0,014 | 0,234 | 63 % | 119× |
| T10I4D100K | 0,002 | 703,4 k | 51,3 | 1,13 | 45× | 0,716 | 0,015 | 0,016 | 0,076 | 0,045 | 0,016 | 0,014 | 0,233 | 63 % | 123× |
| T10I4D100K | 0,001 | 711,0 k | 52,7 | 1,14 | 46× | 0,711 | 0,015 | 0,016 | 0,076 | 0,046 | 0,016 | 0,015 | 0,234 | 63 % | 124× |
| retail | 0,01 | 31,0 k | 2,43 | 1,02 | 2,4× | 0,763 | 0,014 | 0,016 | 0,030 | 0,044 | 0,0061 | 0,0058 | 0,139 | 75 % | 9,5× |
| retail | 0,005 | 106,3 k | 6,93 | 1,05 | 6,6× | 0,782 | 0,014 | 0,016 | 0,033 | 0,044 | 0,0061 | 0,0060 | 0,143 | 75 % | 26× |
| retail | 0,002 | 292,5 k | 21,9 | 1,12 | 20× | 0,822 | 0,014 | 0,016 | 0,047 | 0,044 | 0,010 | 0,0082 | 0,160 | 73 % | 73× |
| retail | 0,001 | 433,4 k | 25,2 | 1,16 | 22× | 0,831 | 0,014 | 0,016 | 0,061 | 0,044 | 0,012 | 0,011 | 0,163 | 72 % | 77× |
| kosarak | 0,01 | 294,5 k | 35,5 | 3,08 | 12× | 2,62 | 0,024 | 0,019 | 0,050 | 0,171 | 0,013 | 0,011 | 0,169 | 85 % | 77× |
| kosarak | 0,005 | 857,7 k | 78,2 | 3,34 | 23× | 2,78 | 0,025 | 0,019 | 0,104 | 0,174 | 0,027 | 0,021 | 0,185 | 83 % | 141× |
| kosarak | 0,002 | 1,99 M | 181 | 3,90 | 46× | 3,06 | 0,026 | 0,020 | 0,252 | 0,175 | 0,058 | 0,049 | 0,258 | 79 % | 217× |
| kosarak | 0,001 | 2,90 M | 306 | 4,20 | 73× | 3,01 | 0,026 | 0,020 | 0,413 | 0,176 | 0,093 | 0,097 | 0,350 | 72 % | 258× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,74 | 6,83 | 0,3× | 1,69 | 1,0× | 4,0× | 1 | 1 | 4,4 | 9,41 | 50 |
| chess | 0,7 | 48,7 k | 10,3 | 27,7 | 0,4× | 2,51 | 4,1× | 11× | 1 | 1 | 4,2 | 2,67 | 243 |
| chess | 0,6 | 254,9 k | 49,0 | 125 | 0,4× | 5,64 | 8,7× | 22× | 1 | 1 | 6,0 | 1,32 | 1.043 |
| chess | 0,5 | 1,27 M | 235 | 467 | 0,5× | 17,4 | 14× | 27× | 1 | 1 | 5,4 | 1,09 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,422 | 1,39 | 0,3× | 1,10 | 0,4× | 1,3× | 1 | 1 | 5,1 | 26,81 | 23 |
| mushroom | 0,2 | 53,6 k | 4,34 | 6,36 | 0,7× | 4,26 | 1,0× | 1,5× | 1 | 1 | 9,3 | 30,62 | 71 |
| mushroom | 0,1 | 574,4 k | 45,5 | 22,5 | 2,0× | 8,02 | 5,7× | 2,8× | 1 | 1 | 6,2 | 8,58 | 473 |
| mushroom | 0,05 | 3,76 M | 249 | 245 | 1,0× | 22,4 | 11× | 11× | 2 | 2 | 10,7 | 2,81 | 5.066 |
| accidents | 0,8 | 149 | 0,055 | 0,645 | 0,08× | 0,682 | 0,08× | 0,9× | 1 | 1 | 2,2 | 49,49 | 5 |
| accidents | 0,6 | 2,1 k | 3,15 | 3,50 | 0,9× | 6,84 | 0,5× | 0,5× | 1 | 1 | 3,6 | 39,96 | 52 |
| accidents | 0,4 | 32,5 k | 57,9 | 22,3 | 2,6× | 25,6 | 2,3× | 0,9× | 1 | 1 | 2,1 | 16,61 | 685 |
| accidents | 0,3 | 149,5 k | 146 | 99,1 | 1,5× | 48,0 | 3,0× | 2,1× | 1 | 1 | 3,4 | 10,06 | 2.917 |
| T10I4D100K | 0,01 | 385 | 23,2 | 0,981 | 24× | 1,24 | 19× | 0,8× | 1 | 1 | 2,4 | 1,66 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 33,6 | 1,13 | 30× | 1,60 | 21× | 0,7× | 1 | 1 | 3,2 | 1,46 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 50,8 | 2,81 | 18× | 2,28 | 22× | 1,2× | 1 | 1 | 10,2 | 1,60 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 68,6 | 2,97 | 23× | 2,55 | 27× | 1,2× | 1 | 1 | 7,4 | 1,42 | 1.054 |
| retail | 0,01 | 159 | 0,796 | 0,554 | 1,4× | 0,669 | 1,2× | 0,8× | 1 | 1 | 2,0 | 6,98 | 17 |
| retail | 0,005 | 580 | 3,73 | 0,692 | 5,4× | 0,766 | 4,9× | 0,9× | 1 | 1 | 1,8 | 3,08 | 86 |
| retail | 0,002 | 2,7 k | 17,6 | 0,918 | 19× | 1,22 | 14× | 0,8× | 1 | 1 | 3,7 | 1,68 | 403 |
| retail | 0,001 | 7,6 k | 32,2 | 1,24 | 26× | 1,84 | 17× | 0,7× | 1 | 1 | 6,2 | 1,62 | 1.096 |
| kosarak | 0,01 | 383 | 18,8 | 2,96 | 6,3× | 5,01 | 3,7× | 0,6× | 1 | 1 | 2,7 | 11,60 | 39 |
| kosarak | 0,005 | 1,6 k | 96,3 | 4,37 | 22× | 6,57 | 15× | 0,7× | 1 | 1 | 1,9 | 3,34 | 126 |
| kosarak | 0,002 | 39,5 k | 392 | 40,5 | 9,7× | 14,8 | 27× | 2,7× | 1 | 1 | 16,0 | 1,63 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.135 | 528 | 2,2× | 26,9 | 42× | 20× | 1 | 1 | 132,2 | 1,01 | 21.462 |
