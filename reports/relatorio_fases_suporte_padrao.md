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
13. Comparação com a CPU: Borgelt e OpenMP
14. Comparação final: tudo junto
15. O que falta e o ganho que ainda é possível
16. Comparação com o relatório de suportes reduzidos
17. Reprodução

---

## 1. Resumo dos resultados

Na tabela, **speedup = tempo do sequencial / tempo da versão final em GPU** (mineração dinâmica, `grain` 64). Faixa e média geométrica sobre as 24 configurações (6 datasets × 4 suportes).

| Fase | Ideia final | Speedup mín. | Speedup mediano | Speedup máx. | Média geométrica |
| --- | --- | ---: | ---: | ---: | ---: |
| Contagem de suporte | histograma por bloco em memória compartilhada | 4,0× | 17× | 129× | 18× |
| Pré-processamento | scans + ordenação segmentada | 1,2× | 20× | 45× | 12× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,4× | 10× | 72× | 6,0× |
| Mineração | fila global dinâmica + blocos persistentes | 0,08× | 7,4× | 41× | 5,0× |
| **Núcleo** (as 4 fases acima) | — | **0,6×** | **9,8×** | **44×** | **8,6×** |
| Núcleo + transferências | — | 0,6× | 6,1× | 31× | 6,4× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,7×** | **1,9×** | **8,0×** | **2,3×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,20 s para 0,28 s (15×)**, e o tempo total cai de **7,04 s para 2,90 s (2,4×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,058 ms a 1.101 ms e o tempo total sequencial de 4,95 ms a 1.883 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 6,5×–72× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,4×–0,9×) nas 7 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 20 das 24 configurações. Perde nas 4 em que a mineração sequencial inteira leva no máximo 3,13 ms (chess 0,8, mushroom 0,3, accidents 0,8, accidents 0,6). A fila dinâmica só faz diferença onde há carga grande e desigual: até 27× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 11 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,5–7,3 ms (seção 11).
- **Ponta a ponta:** 0,7×–8,0×. A GPU fica mais lenta que a CPU em 2 configurações (chess 0,8, mushroom 0,3), todas com tempo sequencial total de no máximo 6 ms.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 133–177 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

**Corretude.** A saída é canônica (itens em ordem crescente, linhas ordenadas), então comparar duas saídas é um `cmp`.

- O sequencial é idêntico ao `fpgrowth` 6.21 de Christian Borgelt em 12 casos e às saídas calculadas à mão em 5 datasets minúsculos.
- Toda execução do benchmark teve o hash da saída comparado com o do sequencial: 840 execuções principais mais 180 de `grain`, **nenhuma inválida**.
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
| chess (0,6) | 0,950 (1 %) | 0,046 (0 %) | 0,731 (1 %) | 0,969 (1 %) | 48,4 (48 %) | 51,4 (50 %) | 102 |
| mushroom (0,1) | 1,20 (1 %) | 0,075 (0 %) | 0,998 (1 %) | 1,60 (1 %) | 44,7 (25 %) | 128 (73 %) | 177 |
| accidents (0,4) | 81,1 (27 %) | 4,48 (1 %) | 74,0 (25 %) | 76,4 (25 %) | 57,9 (19 %) | 6,33 (2 %) | 301 |
| T10I4D100K (0,002) | 8,37 (7 %) | 0,419 (0 %) | 8,48 (7 %) | 51,0 (42 %) | 51,3 (42 %) | 1,48 (1 %) | 122 |
| retail (0,002) | 9,28 (17 %) | 0,386 (1 %) | 5,99 (11 %) | 21,3 (39 %) | 17,3 (32 %) | 0,348 (1 %) | 54,3 |
| kosarak (0,002) | 149 (20 %) | 4,26 (1 %) | 55,5 (7 %) | 176 (23 %) | 370 (48 %) | 6,49 (1 %) | 764 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–58 % do total.
- **Construção:** 0 %–49 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–62 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–80 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,954–1,20 ms em chess e mushroom, 8,31–9,35 ms em T10I4D100K e retail, 82 ms em accidents e 149 ms em kosarak.

**Ideias de melhoria:** nenhuma implementada; a leitura é idêntica nas três versões. Ela chega a 62 % do tempo sequencial e a uma fração ainda maior do tempo da GPU (seção 14). Opções futuras: parsing paralelo com os 12 núcleos (ganho ideal ~12×) ou parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,46 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,075 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,46 | 1,89 | 0,036 | 53× | 124× |
| T10I4D100K | 1,01 M | 0,420 | 0,169 | 0,016 | 11× | 27× |
| retail | 908,6 k | 0,390 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,23 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,122 ms, muito mais que o kernel, e o speedup da fase vai de 4,0× a 129× (média geométrica 18×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,294 / 0,839 | 0,235 / 0,231 | 1,2× / 3,6× |
| mushroom | 0,3 / 0,05 | 0,732 / 0,953 | 0,222 / 0,231 | 3,3× / 4,1× |
| accidents | 0,8 / 0,3 | 30,8 / 75,8 | 1,37 / 1,67 | 22× / 45× |
| T10I4D100K | 0,01 / 0,001 | 7,93 / 8,43 | 0,343 / 0,344 | 23× / 25× |
| retail | 0,01 / 0,001 | 3,23 / 7,11 | 0,314 / 0,366 | 10× / 19× |
| kosarak | 0,01 / 0,001 | 35,9 / 64,7 | 1,82 / 2,15 | 20× / 30× |

Faixa: 1,2×–45×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,092 | 5,3 GB/s |
| mushroom | 0,8 MB | 0,120 | 6,5 GB/s |
| accidents | 47,4 MB | 2,56 | 18,5 GB/s |
| T10I4D100K | 4,4 MB | 0,288 | 15,4 GB/s |
| retail | 4,0 MB | 0,267 | 14,9 GB/s |
| kosarak | 36,0 MB | 1,97 | 18,3 GB/s |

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
| chess | 0,8 | 720 | 0,290 | 0,822 | 0,4× | 0,610 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0049 | 0,110 | 74 % | 1,4× |
| chess | 0,5 | 15,7 k | 1,08 | 1,23 | 0,9× | 0,991 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0050 | 0,0050 | 0,133 | 81 % | 4,6× |
| mushroom | 0,3 | 1,9 k | 0,699 | 1,67 | 0,4× | 1,46 | 0,015 | 0,015 | 0,029 | 0,032 | 0,0051 | 0,0051 | 0,115 | 87 % | 3,2× |
| mushroom | 0,05 | 22,3 k | 2,26 | 1,89 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,139 | 87 % | 9,4× |
| accidents | 0,8 | 608 | 12,9 | 2,63 | 4,9× | 2,35 | 0,019 | 0,018 | 0,030 | 0,081 | 0,0071 | 0,0072 | 0,114 | 90 % | 47× |
| accidents | 0,3 | 528,0 k | 100,0 | 5,07 | 20× | 4,67 | 0,060 | 0,017 | 0,059 | 0,076 | 0,014 | 0,012 | 0,163 | 92 % | 247× |
| T10I4D100K | 0,01 | 515,1 k | 29,8 | 1,02 | 29× | 0,647 | 0,014 | 0,016 | 0,059 | 0,043 | 0,013 | 0,011 | 0,221 | 63 % | 79× |
| T10I4D100K | 0,001 | 711,0 k | 51,5 | 1,14 | 45× | 0,707 | 0,015 | 0,016 | 0,076 | 0,045 | 0,016 | 0,014 | 0,240 | 62 % | 120× |
| retail | 0,01 | 31,0 k | 2,28 | 1,01 | 2,3× | 0,753 | 0,013 | 0,016 | 0,029 | 0,044 | 0,0060 | 0,0052 | 0,142 | 75 % | 8,9× |
| retail | 0,001 | 433,4 k | 24,7 | 1,15 | 21× | 0,827 | 0,014 | 0,016 | 0,060 | 0,044 | 0,012 | 0,011 | 0,165 | 72 % | 76× |
| kosarak | 0,01 | 294,5 k | 39,2 | 3,06 | 13× | 2,61 | 0,024 | 0,019 | 0,049 | 0,170 | 0,013 | 0,011 | 0,167 | 85 % | 86× |
| kosarak | 0,001 | 2,90 M | 301 | 4,20 | 72× | 3,02 | 0,025 | 0,020 | 0,416 | 0,174 | 0,093 | 0,097 | 0,348 | 72 % | 256× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 6,5×–72× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 13× com 294,5 k nós a 72× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,4×–7,3×. A GPU perde em 7 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1): a construção sequencial leva 0,290–1,60 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–93 % do tempo da fase. Sem ela, o resto seria 1,4×–256× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,097 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 187× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 7 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,058 ms a 1.101 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,72 | 6,86 | **0,3×** | 4,4 |
| chess | 0,5 | 1,27 M | 237 | 469 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,413 | 1,25 | **0,3×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 246 | 246 | **1,0×** | 10,7 |
| accidents | 0,8 | 149 | 0,058 | 0,661 | **0,09×** | 2,2 |
| accidents | 0,3 | 149,5 k | 144 | 99,7 | 1,4× | 3,4 |
| T10I4D100K | 0,01 | 385 | 22,2 | 1,13 | 20× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 66,6 | 3,02 | 22× | 7,5 |
| retail | 0,01 | 159 | 0,768 | 0,568 | 1,4× | 2,0 |
| retail | 0,001 | 7,6 k | 31,8 | 1,30 | 25× | 6,3 |
| kosarak | 0,01 | 383 | 18,4 | 2,97 | 6,2× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.101 | 528 | 2,1× | 131,7 |

A estática é **mais lenta que a CPU em 9 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,05, accidents 0,8, accidents 0,6), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 1,4× a 28×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 132).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,6 | 34 | 133 | 22,4 | 2 % |
| mushroom | 0,1 | 56 | 21,9 | 3,55 | 4 % |
| accidents | 0,4 | 30 | 19,9 | 9,45 | 6 % |
| T10I4D100K | 0,002 | 741 | 2,08 | 0,204 | 28 % |
| retail | 0,002 | 956 | 0,168 | 0,049 | 100 % |
| kosarak | 0,002 | 568 | 37,7 | 2,35 | 14 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 1,72 | 6,86 | 1,83 | 0,9× | 3,8× | 4,4 → 9,47 | 50 |
| chess | 0,5 | 237 | 469 | 17,3 | 14× | 27× | 5,4 → 1,08 | 4.190 |
| mushroom | 0,3 | 0,413 | 1,25 | 1,13 | 0,4× | 1,1× | 5,1 → 26,94 | 23 |
| mushroom | 0,05 | 246 | 246 | 22,3 | 11× | 11× | 10,7 → 2,79 | 5.066 |
| accidents | 0,8 | 0,058 | 0,661 | 0,680 | 0,08× | 1,0× | 2,2 → 49,65 | 5 |
| accidents | 0,3 | 144 | 99,7 | 47,5 | 3,0× | 2,1× | 3,4 → 9,86 | 2.917 |
| T10I4D100K | 0,01 | 22,2 | 1,13 | 1,28 | 17× | 0,9× | 2,4 → 1,60 | 1 |
| T10I4D100K | 0,001 | 66,6 | 3,02 | 2,57 | 26× | 1,2× | 7,5 → 1,43 | 1.054 |
| retail | 0,01 | 0,768 | 0,568 | 0,706 | 1,1× | 0,8× | 2,0 → 7,23 | 17 |
| retail | 0,001 | 31,8 | 1,30 | 1,76 | 18× | 0,7× | 6,3 → 1,65 | 1.096 |
| kosarak | 0,01 | 18,4 | 2,97 | 5,29 | 3,5× | 0,6× | 2,7 → 12,31 | 39 |
| kosarak | 0,001 | 1.101 | 528 | 27,0 | 41× | 20× | 131,7 → 1,02 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 20 das 24 configurações (0,08×–41×, média geométrica 5,0×) e 0,5×–27× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (chess 0,8, mushroom 0,3, accidents 0,8, accidents 0,6): a mineração sequencial leva 0,058–3,13 ms e a dinâmica 0,680–6,91 ms, dos quais 0,538–4,43 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 11 configurações (accidents 0,8, accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–1,0×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 27×, kosarak 0,001 20× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 50): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,6 | 2 % | 77 % |
| mushroom | 0,1 | 4 % | 12 % |
| accidents | 0,4 | 6 % | 6 % |
| T10I4D100K | 0,002 | 28 % | 61 % |
| retail | 0,002 | 100 % | 57 % |
| kosarak | 0,002 | 14 % | 59 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 125 | 7,18 | **4,90** | 5,68 | 26,8 | 127 | 129 | 26× | 1,2× |
| mushroom | 0,1 | 22,5 | 2,27 | **2,21** | 8,10 | 12,3 | 23,2 | 23,4 | 10× | 3,7× |
| accidents | 0,4 | 21,8 | 25,9 | **25,5** | 30,1 | 26,8 | 25,8 | 25,6 | 0,9× | 1,2× |
| T10I4D100K | 0,002 | 2,81 | 2,21 | **1,94** | 2,19 | 3,54 | 3,49 | 3,29 | 1,5× | 1,1× |
| retail | 0,002 | 0,951 | **1,12** | 1,12 | 1,13 | 1,22 | 1,14 | 1,16 | 0,9× | 1,0× |
| kosarak | 0,002 | 40,8 | 14,5 | **14,4** | 14,6 | 14,9 | 28,5 | 42,1 | 2,8× | 1,0× |

O melhor grain fica entre 0 e 16. O padrão 64 fica a até 3,7× do melhor (mushroom 0,1; a causa não foi investigada); nos outros datasets fica a no máximo 1,2×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak).

### 9.5 Otimizações de custo fixo

Com os suportes padrão, o que fazia a GPU perder nas configurações pequenas eram custos fixos, não o trabalho (a tabela de efeito abaixo é sempre a do conjunto padrão). Quatro mudanças atacaram esses custos:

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
| chess | 0,8 | 2,84 → 0,822 | 9,19 → 1,83 | 13,4 → 2,90 | 18,4 → 7,44 |
| chess | 0,5 | 3,70 → 1,30 | 36,7 → 17,3 | 42,0 → 18,8 | 866 → 289 |
| mushroom | 0,3 | 3,06 → 1,68 | 8,30 → 1,13 | 12,8 → 3,05 | 16,1 → 7,41 |
| mushroom | 0,05 | 3,49 → 2,02 | 32,4 → 22,3 | 37,4 → 24,6 | 2.267 → 867 |
| accidents | 0,8 | 5,21 → 2,63 | 7,48 → 0,680 | 15,4 → 4,72 | 104 → 94,5 |
| accidents | 0,3 | 7,84 → 5,07 | 90,0 → 47,5 | 101 → 54,2 | 259 → 169 |
| T10I4D100K | 0,01 | 2,90 → 1,07 | 9,42 → 1,28 | 13,3 → 2,71 | 25,1 → 14,0 |
| T10I4D100K | 0,001 | 3,10 → 1,13 | 13,3 → 2,57 | 17,4 → 4,07 | 38,2 → 17,3 |
| retail | 0,01 | 1,51 → 1,01 | 7,71 → 0,706 | 10,9 → 2,06 | 23,5 → 13,9 |
| retail | 0,001 | 2,12 → 1,15 | 11,6 → 1,76 | 15,5 → 3,30 | 30,7 → 15,7 |
| kosarak | 0,01 | 6,16 → 3,06 | 10,9 → 5,29 | 20,4 → 10,3 | 184 → 167 |
| kosarak | 0,001 | 8,23 → 4,20 | 54,1 → 27,0 | 65,3 → 33,5 | 702 → 385 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,5×–5,8× mais rápido (média geométrica 3,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,5–7,3 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 22,0 | 320 | 245 |
| mushroom | 0,05 | 3,76 M | 64,7 | 997 | 774 |
| accidents | 0,3 | 149,5 k | 2,36 | 30,2 | 24,1 |
| T10I4D100K | 0,001 | 27,5 k | 0,355 | 3,98 | 3,47 |
| retail | 0,001 | 7,6 k | 0,290 | 0,713 | 1,66 |
| kosarak | 0,001 | 759,4 k | 12,6 | 259 | 184 |

Com os suportes padrão, a maior saída tem 3,76 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,05: 997 de 1.247 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 7,44 | 0,742 | 0,838 |
| chess | 0,5 | 863 | 22,0 | 289 | 1,51 | 1,90 |
| mushroom | 0,3 | 26,7 | 18,7 | 7,41 | 0,617 | 0,954 |
| mushroom | 0,05 | 2.250 | 34,0 | 867 | 0,999 | 2,21 |
| accidents | 0,8 | 116 | 21,4 | 94,5 | 0,538 | 0,765 |
| accidents | 0,3 | 266 | 22,6 | 169 | 7,31 | 0,745 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 14,0 | 0,985 | 1,07 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 17,3 | 1,14 | 0,987 |
| retail | 0,01 | 33,2 | 18,3 | 13,9 | 0,631 | 0,962 |
| retail | 0,001 | 40,5 | 22,1 | 15,7 | 0,963 | 1,03 |
| kosarak | 0,01 | 192 | 21,6 | 167 | 3,15 | 1,54 |
| kosarak | 0,001 | 708 | 31,8 | 385 | 6,15 | 1,82 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,5–7,3 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,7–2,2 ms. O tempo total da dinâmica caiu até 1.383 ms por execução (mediana 27 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 2.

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
| chess | 0,8 | 2,35 | 2,90 | 3,20 | 91,7 | Sequencial | 1,1× |
| chess | 0,7 | 11,4 | 3,72 | 10,4 | 96,2 | FP dinâmica | 2,8× |
| chess | 0,6 | 50,2 | 6,66 | 53,7 | 128 | FP dinâmica | 8,1× |
| chess | 0,5 | 239 | 18,8 | 363 | 302 | FP dinâmica | 16× |
| mushroom | 0,3 | 1,92 | 3,05 | 2,83 | 30,6 | Sequencial | 0,9× |
| mushroom | 0,2 | 6,86 | 6,43 | 11,4 | 36,0 | FP dinâmica | 1,8× |
| mushroom | 0,1 | 47,3 | 10,3 | 126 | 129 | FP dinâmica | 12× |
| mushroom | 0,05 | 249 | 24,6 | 1.244 | 722 | FP dinâmica | 29× |
| accidents | 0,8 | 48,2 | 4,72 | 38,4 | 40,2 | FP dinâmica | 8,1× |
| accidents | 0,6 | 96,3 | 12,7 | 66,4 | 64,1 | FP dinâmica | 5,1× |
| accidents | 0,4 | 213 | 32,7 | 90,8 | 91,2 | FP dinâmica | 2,8× |
| accidents | 0,3 | 324 | 54,2 | 121 | 122 | FP dinâmica | 2,2× |
| T10I4D100K | 0,01 | 60,4 | 2,71 | 12,3 | 17,3 | FP dinâmica | 4,5× |
| T10I4D100K | 0,005 | 90,3 | 3,00 | 14,9 | 20,8 | FP dinâmica | 5,0× |
| T10I4D100K | 0,002 | 111 | 3,70 | 19,6 | 26,3 | FP dinâmica | 5,3× |
| T10I4D100K | 0,001 | 127 | 4,07 | 25,2 | 30,3 | FP dinâmica | 6,2× |
| retail | 0,01 | 6,66 | 2,06 | 4,66 | 9,99 | FP dinâmica | 2,3× |
| retail | 0,005 | 15,1 | 2,18 | 6,44 | 11,4 | FP dinâmica | 3,0× |
| retail | 0,002 | 45,0 | 2,63 | 20,8 | 27,6 | FP dinâmica | 7,9× |
| retail | 0,001 | 64,0 | 3,30 | 80,5 | 81,2 | FP dinâmica | 24× |
| kosarak | 0,01 | 97,6 | 10,3 | 46,8 | 49,5 | FP dinâmica | 4,5× |
| kosarak | 0,005 | 216 | 11,7 | 60,5 | 64,3 | FP dinâmica | 5,2× |
| kosarak | 0,002 | 606 | 20,4 | 121 | 158 | FP dinâmica | 5,9× |
| kosarak | 0,001 | 1.471 | 33,5 | 529 | 837 | FP dinâmica | 16× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 5,98 | 7,44 | 7,04 | 97,7 | Sequencial |
| chess | 0,7 | 21,7 | 14,5 | 21,4 | 111 | FP dinâmica |
| chess | 0,6 | 102 | 53,6 | 110 | 191 | FP dinâmica |
| chess | 0,5 | 560 | 289 | 740 | 736 | FP dinâmica |
| mushroom | 0,3 | 4,95 | 7,41 | 6,07 | 34,1 | Sequencial |
| mushroom | 0,2 | 19,1 | 19,1 | 24,5 | 50,6 | FP dinâmica |
| mushroom | 0,1 | 177 | 126 | 278 | 283 | FP dinâmica |
| mushroom | 0,05 | 1.247 | 867 | 2.540 | 2.112 | FP dinâmica |
| accidents | 0,8 | 132 | 94,5 | 127 | 123 | FP dinâmica |
| accidents | 0,6 | 179 | 103 | 154 | 146 | FP dinâmica |
| accidents | 0,4 | 301 | 127 | 184 | 177 | FP dinâmica |
| accidents | 0,3 | 436 | 169 | 238 | 232 | FP dinâmica |
| T10I4D100K | 0,01 | 68,7 | 14,0 | 22,5 | 26,4 | FP dinâmica |
| T10I4D100K | 0,005 | 98,5 | 14,4 | 25,0 | 30,3 | FP dinâmica |
| T10I4D100K | 0,002 | 122 | 15,7 | 30,8 | 37,2 | FP dinâmica |
| T10I4D100K | 0,001 | 139 | 17,3 | 38,1 | 42,8 | FP dinâmica |
| retail | 0,01 | 17,5 | 13,9 | 15,9 | 19,8 | FP dinâmica |
| retail | 0,005 | 26,0 | 14,1 | 18,1 | 21,3 | FP dinâmica |
| retail | 0,002 | 54,3 | 14,8 | 31,9 | 38,3 | FP dinâmica |
| retail | 0,001 | 74,3 | 15,7 | 93,9 | 93,5 | FP dinâmica |
| kosarak | 0,01 | 246 | 167 | 202 | 199 | FP dinâmica |
| kosarak | 0,005 | 365 | 169 | 216 | 215 | FP dinâmica |
| kosarak | 0,002 | 764 | 183 | 287 | 322 | FP dinâmica |
| kosarak | 0,001 | 1.883 | 385 | 897 | 1.241 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 22 configurações: chess 0,7, chess 0,6, chess 0,5, mushroom 0,2, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Sequencial** é a mais rápida em 2 configurações: chess 0,8, mushroom 0,3.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 23 das 24 configurações (até 29×) e mais lento em 1 (até 1,1× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 1,1×–16×; mushroom 0,9×–29×; accidents 2,2×–8,1×; T10I4D100K 4,5×–6,2×; retail 2,3×–24×; kosarak 4,5×–16×.

**Leitura (tempo total).** Sequencial vence em 2; FP dinâmica vence em 22.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 5,98 | 2,54 | 7,12 | 7,44 | 0,8× | 0,3× | 1,0× |
| chess | 0,7 | 21,7 | 5,39 | 20,0 | 14,5 | 1,5× | 0,4× | 1,4× |
| chess | 0,6 | 102 | 13,0 | 74,9 | 53,6 | 1,9× | 0,2× | 1,4× |
| chess | 0,5 | 560 | 44,0 | 396 | 289 | 1,9× | 0,2× | 1,4× |
| mushroom | 0,3 | 4,95 | 4,07 | 24,9 | 7,41 | 0,7× | 0,5× | 3,4× |
| mushroom | 0,2 | 19,1 | 7,08 | 23,6 | 19,1 | 1,0× | 0,4× | 1,2× |
| mushroom | 0,1 | 177 | 17,0 | 160 | 126 | 1,4× | 0,1× | 1,3× |
| mushroom | 0,05 | 1.247 | 82,4 | 1.122 | 867 | 1,4× | 0,10× | 1,3× |
| accidents | 0,8 | 132 | 247 | 126 | 94,5 | 1,4× | 2,6× | 1,3× |
| accidents | 0,6 | 179 | 299 | 146 | 103 | 1,7× | 2,9× | 1,4× |
| accidents | 0,4 | 301 | 392 | 215 | 127 | 2,4× | 3,1× | 1,7× |
| accidents | 0,3 | 436 | 442 | 253 | 169 | 2,6× | 2,6× | 1,5× |
| T10I4D100K | 0,01 | 68,7 | 59,1 | 48,8 | 14,0 | 4,9× | 4,2× | 3,5× |
| T10I4D100K | 0,005 | 98,5 | 72,6 | 73,6 | 14,4 | 6,8× | 5,0× | 5,1× |
| T10I4D100K | 0,002 | 122 | 90,3 | 82,0 | 15,7 | 7,8× | 5,8× | 5,2× |
| T10I4D100K | 0,001 | 139 | 105 | 89,1 | 17,3 | 8,0× | 6,0× | 5,1× |
| retail | 0,01 | 17,5 | 39,1 | 16,8 | 13,9 | 1,3× | 2,8× | 1,2× |
| retail | 0,005 | 26,0 | 45,6 | 25,6 | 14,1 | 1,8× | 3,2× | 1,8× |
| retail | 0,002 | 54,3 | 56,6 | 56,9 | 14,8 | 3,7× | 3,8× | 3,9× |
| retail | 0,001 | 74,3 | 77,1 | 61,8 | 15,7 | 4,7× | 4,9× | 3,9× |
| kosarak | 0,01 | 246 | 419 | 215 | 167 | 1,5× | 2,5× | 1,3× |
| kosarak | 0,005 | 365 | 523 | 257 | 169 | 2,2× | 3,1× | 1,5× |
| kosarak | 0,002 | 764 | 981 | 393 | 183 | 4,2× | 5,4× | 2,1× |
| kosarak | 0,001 | 1.883 | 1.598 | 840 | 385 | 4,9× | 4,2× | 2,2× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 0,7× | 1,9× | 8,0× | 2,3× | 2 de 24 |
| Borgelt | 0,10× | 2,9× | 6,0× | 1,5× | 8 de 24 |
| OpenMP | 1,0× | 1,5× | 5,2× | 2,0× | 1 de 24 |

A CPU mais rápida em cada configuração: Sequencial em 1; Borgelt em 9; OpenMP em 14.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 2,35 | 2,41 | 2,90 | 1,0× | 0,8× |
| chess | 0,7 | 11,4 | 6,17 | 3,72 | 1,9× | 1,7× |
| chess | 0,6 | 50,2 | 19,4 | 6,66 | 2,6× | 2,9× |
| chess | 0,5 | 239 | 70,9 | 18,8 | 3,4× | 3,8× |
| mushroom | 0,3 | 1,92 | 13,8 | 3,05 | 0,1× | 4,5× |
| mushroom | 0,2 | 6,86 | 6,52 | 6,43 | 1,1× | 1,0× |
| mushroom | 0,1 | 47,3 | 25,5 | 10,3 | 1,9× | 2,5× |
| mushroom | 0,05 | 249 | 125 | 24,6 | 2,0× | 5,1× |
| accidents | 0,8 | 48,2 | 41,3 | 4,72 | 1,2× | 8,8× |
| accidents | 0,6 | 96,3 | 60,5 | 12,7 | 1,6× | 4,8× |
| accidents | 0,4 | 213 | 124 | 32,7 | 1,7× | 3,8× |
| accidents | 0,3 | 324 | 137 | 54,2 | 2,4× | 2,5× |
| T10I4D100K | 0,01 | 60,4 | 37,4 | 2,71 | 1,6× | 14× |
| T10I4D100K | 0,005 | 90,3 | 60,6 | 3,00 | 1,5× | 20× |
| T10I4D100K | 0,002 | 111 | 69,4 | 3,70 | 1,6× | 19× |
| T10I4D100K | 0,001 | 127 | 64,8 | 4,07 | 2,0× | 16× |
| retail | 0,01 | 6,66 | 5,17 | 2,06 | 1,3× | 2,5× |
| retail | 0,005 | 15,1 | 13,6 | 2,18 | 1,1× | 6,2× |
| retail | 0,002 | 45,0 | 39,9 | 2,63 | 1,1× | 15× |
| retail | 0,001 | 64,0 | 48,1 | 3,30 | 1,3× | 15× |
| kosarak | 0,01 | 97,6 | 64,3 | 10,3 | 1,5× | 6,2× |
| kosarak | 0,005 | 216 | 105 | 11,7 | 2,0× | 9,0× |
| kosarak | 0,002 | 606 | 229 | 20,4 | 2,6× | 11× |
| kosarak | 0,001 | 1.471 | 417 | 33,5 | 3,5× | 12× |

No núcleo, a GPU dinâmica fica 0,8×–20× em relação ao OpenMP (média geométrica 5,6×); o OpenMP sozinho fica 1,5× mais rápido que o sequencial (média geométrica).

**Escalabilidade do OpenMP** (mineração, suporte intermediário, speedup sobre 1 thread; figura `fig_i_threads.png`):

| Dataset | minsup | 1 thr. | 2 thr. | 4 thr. | 8 thr. | 12 thr. | 24 thr. | carga média da máquina |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 1,0× | 1,7× | 2,8× | 3,3× | 3,5× | 2,8× | 2,3 |
| mushroom | 0,1 | 1,0× | 1,5× | 2,1× | 2,5× | 2,6× | 2,1× | 2,1 |
| accidents | 0,4 | 1,0× | 2,0× | 3,6× | 6,1× | 7,5× | 3,5× | 1,8 |
| T10I4D100K | 0,002 | 1,0× | 1,9× | 3,5× | 6,2× | 8,4× | 11× | 3,7 |
| retail | 0,002 | 1,0× | 1,9× | 3,2× | 5,3× | 6,9× | 2,3× | 3,9 |
| kosarak | 0,002 | 1,0× | 2,0× | 3,9× | 7,3× | 10,0× | 16× | 3,6 |

---

## 14. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 14.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,8 | 4,0× | 1,2× | 0,4× | 0,9× | 2,35 → 2,90 | **0,8×** | 0,7× | 5,98 → 7,44 | **0,8×** | 1,6× |
| chess | 0,7 | 4,1× | 1,7× | 0,4× | 4,3× | 11,4 → 3,72 | **3,1×** | 2,4× | 21,7 → 14,5 | **1,5×** | 2,0× |
| chess | 0,6 | 4,1× | 3,2× | 0,8× | 9,3× | 50,2 → 6,66 | **7,5×** | 4,5× | 102 → 53,6 | **1,9×** | 1,9× |
| chess | 0,5 | 4,1× | 3,6× | 0,8× | 14× | 239 → 18,8 | **13×** | 5,8× | 560 → 289 | **1,9×** | 1,7× |
| mushroom | 0,3 | 6,1× | 3,3× | 0,4× | 0,4× | 1,92 → 3,05 | **0,6×** | 0,6× | 4,95 → 7,41 | **0,7×** | 1,7× |
| mushroom | 0,2 | 6,1× | 4,0× | 0,7× | 1,1× | 6,86 → 6,43 | **1,1×** | 0,9× | 19,1 → 19,1 | **1,0×** | 1,6× |
| mushroom | 0,1 | 6,1× | 4,3× | 0,8× | 5,5× | 47,3 → 10,3 | **4,6×** | 2,4× | 177 → 126 | **1,4×** | 1,4× |
| mushroom | 0,05 | 6,1× | 4,1× | 1,1× | 11× | 249 → 24,6 | **10×** | 2,8× | 1.247 → 867 | **1,4×** | 1,2× |
| accidents | 0,8 | 113× | 22× | 4,9× | 0,08× | 48,2 → 4,72 | **10×** | 6,5× | 132 → 94,5 | **1,4×** | 1,6× |
| accidents | 0,6 | 92× | 37× | 7,8× | 0,5× | 96,3 → 12,7 | **7,6×** | 6,2× | 179 → 103 | **1,7×** | 2,1× |
| accidents | 0,4 | 129× | 45× | 15× | 2,2× | 213 → 32,7 | **6,5×** | 6,0× | 301 → 127 | **2,4×** | 3,4× |
| accidents | 0,3 | 129× | 45× | 20× | 3,0× | 324 → 54,2 | **6,0×** | 5,5× | 436 → 169 | **2,6×** | 3,9× |
| T10I4D100K | 0,01 | 22× | 23× | 28× | 17× | 60,4 → 2,71 | **22×** | 19× | 68,7 → 14,0 | **4,9×** | 8,3× |
| T10I4D100K | 0,005 | 21× | 25× | 44× | 21× | 90,3 → 3,00 | **30×** | 26× | 98,5 → 14,4 | **6,8×** | 11× |
| T10I4D100K | 0,002 | 22× | 25× | 45× | 23× | 111 → 3,70 | **30×** | 26× | 122 → 15,7 | **7,8×** | 12× |
| T10I4D100K | 0,001 | 22× | 25× | 45× | 26× | 127 → 4,07 | **31×** | 27× | 139 → 17,3 | **8,0×** | 11× |
| retail | 0,01 | 13× | 10× | 2,3× | 1,1× | 6,66 → 2,06 | **3,2×** | 2,7× | 17,5 → 13,9 | **1,3×** | 1,6× |
| retail | 0,005 | 14× | 13× | 6,5× | 4,8× | 15,1 → 2,18 | **6,9×** | 5,8× | 26,0 → 14,1 | **1,8×** | 2,4× |
| retail | 0,002 | 13× | 17× | 19× | 15× | 45,0 → 2,63 | **17×** | 14× | 54,3 → 14,8 | **3,7×** | 5,6× |
| retail | 0,001 | 13× | 19× | 22× | 18× | 64,0 → 3,30 | **19×** | 17× | 74,3 → 15,7 | **4,7×** | 7,4× |
| kosarak | 0,01 | 34× | 20× | 13× | 3,5× | 97,6 → 10,3 | **9,5×** | 7,9× | 246 → 167 | **1,5×** | 1,6× |
| kosarak | 0,005 | 37× | 22× | 23× | 15× | 216 → 11,7 | **18×** | 16× | 365 → 169 | **2,2×** | 2,4× |
| kosarak | 0,002 | 37× | 28× | 48× | 25× | 606 → 20,4 | **30×** | 26× | 764 → 183 | **4,2×** | 4,9× |
| kosarak | 0,001 | 36× | 30× | 72× | 41× | 1.471 → 33,5 | **44×** | 31× | 1.883 → 385 | **4,9×** | 4,6× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 4,0× | 17× | 129× | 18× |
| Pré-processamento | 1,2× | 20× | 45× | 12× |
| Construção | 0,4× | 10× | 72× | 6,0× |
| Mineração | 0,08× | 7,4× | 41× | 5,0× |
| **Núcleo** | 0,6× | 9,8× | 44× | 8,6× |
| Núcleo + transferências | 0,6× | 6,1× | 31× | 6,4× |
| **Total ponta a ponta** | 0,7× | 1,9× | 8,0× | 2,3× |
| Teto de Amdahl (núcleo = 0) | 1,2× | 2,2× | 12× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,200 | 7,042 |
| GPU estática | 1,690 | 4,297 |
| **GPU dinâmica (final)** | 0,280 | 2,901 |
| Speedup final | **15×** | **2,4×** |

Do total somado da GPU dinâmica, 0,03 s (1 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 2 % | 0 % | 12 % | 8 % | 76 % | 2 % | 53,6 ms |
| mushroom 0,1 | 1 % | 0 % | 8 % | 8 % | 82 % | 1 % | 126 ms |
| accidents 0,4 | 67 % | 2 % | 26 % | 0 % | 4 % | 1 % | 127 ms |
| T10I4D100K 0,002 | 52 % | 2 % | 24 % | 2 % | 14 % | 6 % | 15,7 ms |
| retail 0,002 | 62 % | 2 % | 18 % | 2 % | 10 % | 7 % | 14,8 ms |
| kosarak 0,002 | 83 % | 1 % | 11 % | 0 % | 4 % | 1 % | 183 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,5–7,3 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing paralelo ou na GPU | leitura | leitura é a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes reduzidos

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes padrão | Suportes reduzidos |
| --- | ---: | ---: |
| Contagem de suporte | 18× | 18× |
| Pré-processamento | 12× | 15× |
| Construção da FP-tree | 6,0× | 14× |
| Mineração | 5,0× | 15× |
| Núcleo | 8,6× | 16× |
| Ponta a ponta | 2,3× | 2,9× |
| Configurações em que a mineração dinâmica perde da CPU | 4 | 0 |
| Configurações em que a GPU perde ponta a ponta | 2 | 0 |

A diferença entre os dois relatórios é o tamanho do problema. Com suportes reduzidos, quase todas as configurações têm trabalho de sobra e a GPU vence em praticamente tudo. Com os suportes padrão, várias configurações são pequenas demais: a GPU ainda vence nos esparsos e onde há muitos itemsets, mas perde onde o problema inteiro leva poucos milissegundos, por causa de custos fixos (lançamentos, alocações, duas passadas). Um deles, a preparação da mineração, ficava fora das etapas medidas até a correção da seção 11; a correção vale para os dois conjuntos.

---

## 17. Reprodução

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j
./scripts/download_data.sh
FPG_SET=common PY=/caminho/python3 ./scripts/run_all.sh
FPG_SET=common python3 scripts/relatorio_fases.py results/tmp/rp.md
```

| Arquivo | Conteúdo |
| --- | --- |
| `results/raw.csv` | tempo de cada etapa de cada execução (suportes padrão) |
| `results/runs.csv` | itemsets, nós, estouros, tarefas, desbalanceamento, memória e barramento PCI |
| `results/grain.csv` | experimento de granularidade |
| `results/blocks/*.csv` | tempo, tarefas e itemsets de cada bloco |
| `results/micro/` | limites de hardware, kernels de contagem isolados, estatísticas por configuração |
| `results/low_support/` | o mesmo para os suportes reduzidos (`FPG_SET=low`) |
| `results/pre_fix/` | medições anteriores à correção da preparação da mineração |

---

## Apêndice A — Tempo sequencial por fase (todas as configurações)

ms (% do total).

| Dataset | minsup | Leitura | Contagem | Pré-proc. | Construção | Mineração | Escrita | Total |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 0,969 (16 %) | 0,046 (1 %) | 0,294 (5 %) | 0,290 (5 %) | 1,72 (29 %) | 2,66 (45 %) | 5,98 |
| chess | 0,7 | 0,954 (4 %) | 0,046 (0 %) | 0,399 (2 %) | 0,452 (2 %) | 10,5 (49 %) | 9,68 (45 %) | 21,7 |
| chess | 0,6 | 0,950 (1 %) | 0,046 (0 %) | 0,731 (1 %) | 0,969 (1 %) | 48,4 (48 %) | 51,4 (50 %) | 102 |
| chess | 0,5 | 0,954 (0 %) | 0,046 (0 %) | 0,839 (0 %) | 1,08 (0 %) | 237 (42 %) | 320 (57 %) | 560 |
| mushroom | 0,3 | 1,20 (24 %) | 0,075 (2 %) | 0,732 (15 %) | 0,699 (14 %) | 0,413 (8 %) | 1,80 (36 %) | 4,95 |
| mushroom | 0,2 | 1,21 (6 %) | 0,074 (0 %) | 0,915 (5 %) | 1,28 (7 %) | 4,59 (24 %) | 10,9 (57 %) | 19,1 |
| mushroom | 0,1 | 1,20 (1 %) | 0,075 (0 %) | 0,998 (1 %) | 1,60 (1 %) | 44,7 (25 %) | 128 (73 %) | 177 |
| mushroom | 0,05 | 1,17 (0 %) | 0,074 (0 %) | 0,953 (0 %) | 2,26 (0 %) | 246 (20 %) | 997 (80 %) | 1.247 |
| accidents | 0,8 | 81,9 (62 %) | 4,45 (3 %) | 30,8 (23 %) | 12,9 (10 %) | 0,058 (0 %) | 1,51 (1 %) | 132 |
| accidents | 0,6 | 83,0 (46 %) | 4,45 (2 %) | 56,2 (31 %) | 32,5 (18 %) | 3,13 (2 %) | 1,78 (1 %) | 179 |
| accidents | 0,4 | 81,1 (27 %) | 4,48 (1 %) | 74,0 (25 %) | 76,4 (25 %) | 57,9 (19 %) | 6,33 (2 %) | 301 |
| accidents | 0,3 | 81,3 (19 %) | 4,48 (1 %) | 75,8 (17 %) | 100,0 (23 %) | 144 (33 %) | 30,2 (7 %) | 436 |
| T10I4D100K | 0,01 | 8,08 (12 %) | 0,422 (1 %) | 7,93 (12 %) | 29,8 (43 %) | 22,2 (32 %) | 0,220 (0 %) | 68,7 |
| T10I4D100K | 0,005 | 8,33 (8 %) | 0,406 (0 %) | 8,50 (9 %) | 48,5 (49 %) | 32,9 (33 %) | 0,289 (0 %) | 98,5 |
| T10I4D100K | 0,002 | 8,37 (7 %) | 0,419 (0 %) | 8,48 (7 %) | 51,0 (42 %) | 51,3 (42 %) | 1,48 (1 %) | 122 |
| T10I4D100K | 0,001 | 8,30 (6 %) | 0,421 (0 %) | 8,43 (6 %) | 51,5 (37 %) | 66,6 (48 %) | 3,98 (3 %) | 139 |
| retail | 0,01 | 9,31 (53 %) | 0,384 (2 %) | 3,23 (18 %) | 2,28 (13 %) | 0,768 (4 %) | 1,45 (8 %) | 17,5 |
| retail | 0,005 | 9,42 (36 %) | 0,396 (2 %) | 4,13 (16 %) | 6,81 (26 %) | 3,81 (15 %) | 1,55 (6 %) | 26,0 |
| retail | 0,002 | 9,28 (17 %) | 0,386 (1 %) | 5,99 (11 %) | 21,3 (39 %) | 17,3 (32 %) | 0,348 (1 %) | 54,3 |
| retail | 0,001 | 9,38 (13 %) | 0,394 (1 %) | 7,11 (10 %) | 24,7 (33 %) | 31,8 (43 %) | 0,713 (1 %) | 74,3 |
| kosarak | 0,01 | 150 (61 %) | 4,14 (2 %) | 35,9 (15 %) | 39,2 (16 %) | 18,4 (8 %) | 0,178 (0 %) | 246 |
| kosarak | 0,005 | 149 (41 %) | 4,35 (1 %) | 41,6 (11 %) | 75,7 (21 %) | 94,0 (26 %) | 0,355 (0 %) | 365 |
| kosarak | 0,002 | 149 (20 %) | 4,26 (1 %) | 55,5 (7 %) | 176 (23 %) | 370 (48 %) | 6,49 (1 %) | 764 |
| kosarak | 0,001 | 149 (8 %) | 4,20 (0 %) | 64,7 (3 %) | 301 (16 %) | 1.101 (58 %) | 259 (14 %) | 1.883 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,290 | 0,822 | 0,4× | 0,610 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0049 | 0,110 | 74 % | 1,4× |
| chess | 0,7 | 2,2 k | 0,452 | 1,01 | 0,4× | 0,794 | 0,015 | 0,015 | 0,030 | 0,031 | 0,0051 | 0,0050 | 0,111 | 79 % | 2,1× |
| chess | 0,6 | 10,8 k | 0,969 | 1,19 | 0,8× | 0,954 | 0,016 | 0,015 | 0,031 | 0,030 | 0,0049 | 0,0051 | 0,133 | 80 % | 4,1× |
| chess | 0,5 | 15,7 k | 1,08 | 1,23 | 0,9× | 0,991 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0050 | 0,0050 | 0,133 | 81 % | 4,6× |
| mushroom | 0,3 | 1,9 k | 0,699 | 1,67 | 0,4× | 1,46 | 0,015 | 0,015 | 0,029 | 0,032 | 0,0051 | 0,0051 | 0,115 | 87 % | 3,2× |
| mushroom | 0,2 | 6,5 k | 1,28 | 1,91 | 0,7× | 1,67 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0051 | 0,142 | 87 % | 5,2× |
| mushroom | 0,1 | 14,3 k | 1,60 | 2,00 | 0,8× | 1,75 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0051 | 0,144 | 88 % | 6,5× |
| mushroom | 0,05 | 22,3 k | 2,26 | 1,89 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,139 | 87 % | 9,4× |
| accidents | 0,8 | 608 | 12,9 | 2,63 | 4,9× | 2,35 | 0,019 | 0,018 | 0,030 | 0,081 | 0,0071 | 0,0072 | 0,114 | 90 % | 47× |
| accidents | 0,6 | 41,6 k | 32,5 | 4,45 | 7,3× | 4,12 | 0,029 | 0,018 | 0,033 | 0,080 | 0,0070 | 0,0072 | 0,152 | 93 % | 101× |
| accidents | 0,4 | 409,7 k | 76,4 | 5,01 | 15× | 4,62 | 0,055 | 0,018 | 0,052 | 0,077 | 0,013 | 0,012 | 0,159 | 92 % | 199× |
| accidents | 0,3 | 528,0 k | 100,0 | 5,07 | 20× | 4,67 | 0,060 | 0,017 | 0,059 | 0,076 | 0,014 | 0,012 | 0,163 | 92 % | 247× |
| T10I4D100K | 0,01 | 515,1 k | 29,8 | 1,02 | 29× | 0,647 | 0,014 | 0,016 | 0,059 | 0,043 | 0,013 | 0,011 | 0,221 | 63 % | 79× |
| T10I4D100K | 0,005 | 646,1 k | 48,5 | 1,11 | 44× | 0,695 | 0,015 | 0,016 | 0,071 | 0,045 | 0,015 | 0,014 | 0,234 | 63 % | 117× |
| T10I4D100K | 0,002 | 703,4 k | 51,0 | 1,12 | 46× | 0,705 | 0,014 | 0,016 | 0,075 | 0,045 | 0,016 | 0,014 | 0,234 | 63 % | 123× |
| T10I4D100K | 0,001 | 711,0 k | 51,5 | 1,14 | 45× | 0,707 | 0,015 | 0,016 | 0,076 | 0,045 | 0,016 | 0,014 | 0,240 | 62 % | 120× |
| retail | 0,01 | 31,0 k | 2,28 | 1,01 | 2,3× | 0,753 | 0,013 | 0,016 | 0,029 | 0,044 | 0,0060 | 0,0052 | 0,142 | 75 % | 8,9× |
| retail | 0,005 | 106,3 k | 6,81 | 1,05 | 6,5× | 0,781 | 0,014 | 0,016 | 0,033 | 0,043 | 0,0065 | 0,0060 | 0,142 | 74 % | 25× |
| retail | 0,002 | 292,5 k | 21,3 | 1,12 | 19× | 0,819 | 0,014 | 0,016 | 0,047 | 0,044 | 0,0092 | 0,0089 | 0,159 | 73 % | 71× |
| retail | 0,001 | 433,4 k | 24,7 | 1,15 | 21× | 0,827 | 0,014 | 0,016 | 0,060 | 0,044 | 0,012 | 0,011 | 0,165 | 72 % | 76× |
| kosarak | 0,01 | 294,5 k | 39,2 | 3,06 | 13× | 2,61 | 0,024 | 0,019 | 0,049 | 0,170 | 0,013 | 0,011 | 0,167 | 85 % | 86× |
| kosarak | 0,005 | 857,7 k | 75,7 | 3,33 | 23× | 2,77 | 0,025 | 0,019 | 0,103 | 0,173 | 0,026 | 0,021 | 0,187 | 83 % | 136× |
| kosarak | 0,002 | 1,99 M | 176 | 3,88 | 45× | 3,05 | 0,025 | 0,019 | 0,242 | 0,176 | 0,058 | 0,049 | 0,259 | 79 % | 212× |
| kosarak | 0,001 | 2,90 M | 301 | 4,20 | 72× | 3,02 | 0,025 | 0,020 | 0,416 | 0,174 | 0,093 | 0,097 | 0,348 | 72 % | 256× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,72 | 6,86 | 0,3× | 1,83 | 0,9× | 3,8× | 1 | 1 | 4,4 | 9,47 | 50 |
| chess | 0,7 | 48,7 k | 10,5 | 27,7 | 0,4× | 2,48 | 4,3× | 11× | 1 | 1 | 4,2 | 2,62 | 243 |
| chess | 0,6 | 254,9 k | 48,4 | 125 | 0,4× | 5,23 | 9,3× | 24× | 1 | 1 | 6,0 | 1,28 | 1.043 |
| chess | 0,5 | 1,27 M | 237 | 469 | 0,5× | 17,3 | 14× | 27× | 1 | 1 | 5,4 | 1,08 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,413 | 1,25 | 0,3× | 1,13 | 0,4× | 1,1× | 1 | 1 | 5,1 | 26,94 | 23 |
| mushroom | 0,2 | 53,6 k | 4,59 | 6,36 | 0,7× | 4,27 | 1,1× | 1,5× | 1 | 1 | 9,3 | 30,63 | 71 |
| mushroom | 0,1 | 574,4 k | 44,7 | 22,5 | 2,0× | 8,05 | 5,5× | 2,8× | 1 | 1 | 6,2 | 8,60 | 473 |
| mushroom | 0,05 | 3,76 M | 246 | 246 | 1,0× | 22,3 | 11× | 11× | 2 | 2 | 10,7 | 2,79 | 5.066 |
| accidents | 0,8 | 149 | 0,058 | 0,661 | 0,09× | 0,680 | 0,08× | 1,0× | 1 | 1 | 2,2 | 49,65 | 5 |
| accidents | 0,6 | 2,1 k | 3,13 | 3,45 | 0,9× | 6,91 | 0,5× | 0,5× | 1 | 1 | 3,5 | 39,52 | 52 |
| accidents | 0,4 | 32,5 k | 57,9 | 21,8 | 2,7× | 26,0 | 2,2× | 0,8× | 1 | 1 | 2,1 | 16,61 | 685 |
| accidents | 0,3 | 149,5 k | 144 | 99,7 | 1,4× | 47,5 | 3,0× | 2,1× | 1 | 1 | 3,4 | 9,86 | 2.917 |
| T10I4D100K | 0,01 | 385 | 22,2 | 1,13 | 20× | 1,28 | 17× | 0,9× | 1 | 1 | 2,4 | 1,60 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 32,9 | 1,16 | 28× | 1,53 | 21× | 0,8× | 1 | 1 | 3,3 | 1,41 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 51,3 | 2,81 | 18× | 2,21 | 23× | 1,3× | 1 | 1 | 10,2 | 1,64 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 66,6 | 3,02 | 22× | 2,57 | 26× | 1,2× | 1 | 1 | 7,5 | 1,43 | 1.054 |
| retail | 0,01 | 159 | 0,768 | 0,568 | 1,4× | 0,706 | 1,1× | 0,8× | 1 | 1 | 2,0 | 7,23 | 17 |
| retail | 0,005 | 580 | 3,81 | 0,653 | 5,8× | 0,795 | 4,8× | 0,8× | 1 | 1 | 1,8 | 2,90 | 86 |
| retail | 0,002 | 2,7 k | 17,3 | 0,951 | 18× | 1,13 | 15× | 0,8× | 1 | 1 | 3,5 | 1,69 | 403 |
| retail | 0,001 | 7,6 k | 31,8 | 1,30 | 25× | 1,76 | 18× | 0,7× | 1 | 1 | 6,3 | 1,65 | 1.096 |
| kosarak | 0,01 | 383 | 18,4 | 2,97 | 6,2× | 5,29 | 3,5× | 0,6× | 1 | 1 | 2,7 | 12,31 | 39 |
| kosarak | 0,005 | 1,6 k | 94,0 | 4,37 | 22× | 6,40 | 15× | 0,7× | 1 | 1 | 1,9 | 3,29 | 126 |
| kosarak | 0,002 | 39,5 k | 370 | 40,8 | 9,1× | 14,6 | 25× | 2,8× | 1 | 1 | 16,1 | 1,63 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.101 | 528 | 2,1× | 27,0 | 41× | 20× | 1 | 1 | 131,7 | 1,02 | 21.462 |
