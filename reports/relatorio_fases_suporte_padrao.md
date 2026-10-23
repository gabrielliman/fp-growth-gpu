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
| Contagem de suporte | histograma por bloco em memória compartilhada | 0,06× | 1,3× | 73× | 1,3× |
| Pré-processamento | scans + ordenação segmentada | 0,6× | 7,8× | 34× | 5,3× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,1× | 5,1× | 38× | 2,9× |
| Mineração | fila global dinâmica + blocos persistentes | 0,01× | 2,0× | 21× | 1,3× |
| **Núcleo** (as 4 fases acima) | — | **0,1×** | **4,0×** | **23×** | **2,8×** |
| Núcleo + transferências | — | 0,1× | 3,0× | 15× | 2,2× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,3×** | **1,4×** | **4,0×** | **1,5×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,30 s para 0,64 s (6,7×)**, e o tempo total cai de **9,03 s para 5,86 s (1,5×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,057 ms a 1.148 ms e o tempo total sequencial de 4,33 ms a 2.317 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, duas passadas) pesam tanto quanto o trabalho.
- **Construção:** ganha 3,0×–38× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,1×–0,9×) nas 8 configurações de chess e mushroom, cujas árvores têm até 22,3 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 16 das 24 configurações. Perde nas 8 em que a mineração sequencial inteira leva no máximo 9,97 ms (chess 0,8, chess 0,7, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6, retail 0,01, retail 0,005). A fila dinâmica só faz diferença onde há carga grande e desigual: até 24× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 14 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 7,0–13,6 ms (seção 11).
- **Ponta a ponta:** 0,3×–4,0×. A GPU fica mais lenta que a CPU em 6 configurações (chess 0,8, chess 0,7, mushroom 0,3, mushroom 0,2, mushroom 0,1, retail 0,01), todas com tempo sequencial total de no máximo 318 ms.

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
| chess (0,6) | 0,922 (1 %) | 0,047 (0 %) | 0,720 (0 %) | 1,000 (1 %) | 47,7 (30 %) | 109 (68 %) | 160 |
| mushroom (0,1) | 1,27 (0 %) | 0,076 (0 %) | 1,01 (0 %) | 1,69 (1 %) | 45,7 (14 %) | 268 (84 %) | 318 |
| accidents (0,4) | 81,5 (26 %) | 4,50 (1 %) | 72,4 (23 %) | 80,1 (26 %) | 58,7 (19 %) | 10,8 (3 %) | 312 |
| T10I4D100K (0,002) | 8,57 (7 %) | 0,407 (0 %) | 8,11 (7 %) | 52,6 (42 %) | 51,7 (42 %) | 3,45 (3 %) | 124 |
| retail (0,002) | 9,50 (16 %) | 0,411 (1 %) | 6,12 (11 %) | 23,1 (40 %) | 18,2 (31 %) | 0,681 (1 %) | 58,0 |
| kosarak (0,002) | 154 (19 %) | 4,34 (1 %) | 55,9 (7 %) | 183 (23 %) | 386 (48 %) | 12,8 (2 %) | 799 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–54 % do total.
- **Construção:** 0 %–49 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–63 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–89 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,932–1,22 ms em chess e mushroom, 8,69–9,60 ms em T10I4D100K e retail, 82 ms em accidents e 154 ms em kosarak.

**Ideias de melhoria:** nenhuma implementada; a leitura é idêntica nas três versões. Com os suportes padrão ela pesa bem mais que no conjunto reduzido: até 63 % do tempo sequencial e uma fração ainda maior do tempo da GPU (seção 13). Opções futuras: parsing paralelo com os 12 núcleos (ganho ideal ~12×) ou parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,047 ms (chess) a 4,49 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,047 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,075 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,49 | 1,89 | 0,036 | 53× | 125× |
| T10I4D100K | 1,01 M | 0,417 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,400 | 0,087 | 0,022 | 3,9× | 18× |
| kosarak | 8,02 M | 4,33 | 1,08 | 0,173 | 6,2× | 25× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,022–0,977 ms, muito mais que o kernel, e o speedup da fase vai de 0,06× a 73× (média geométrica 1,3×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,350 / 0,835 | 0,591 / 0,829 | 0,6× / 1,0× |
| mushroom | 0,3 / 0,05 | 0,683 / 0,969 | 0,690 / 0,753 | 1,0× / 1,3× |
| accidents | 0,8 / 0,3 | 31,7 / 74,1 | 1,93 / 2,19 | 16× / 34× |
| T10I4D100K | 0,01 / 0,001 | 7,92 / 8,52 | 0,980 / 0,984 | 8,1× / 8,7× |
| retail | 0,01 / 0,001 | 3,36 / 7,67 | 0,921 / 1,00 | 3,6× / 7,7× |
| kosarak | 0,01 / 0,001 | 34,5 / 64,4 | 2,33 / 2,76 | 15× / 23× |

Faixa: 0,6×–34×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,939 | 0,5 GB/s |
| mushroom | 0,8 MB | 0,899 | 0,9 GB/s |
| accidents | 47,4 MB | 3,26 | 14,5 GB/s |
| T10I4D100K | 4,4 MB | 1,10 | 4,0 GB/s |
| retail | 4,0 MB | 1,09 | 3,7 GB/s |
| kosarak | 36,0 MB | 3,04 | 11,9 GB/s |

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
| chess | 0,8 | 720 | 0,353 | 2,85 | 0,1× | 2,50 | 0,021 | 0,017 | 0,043 | 0,037 | 0,015 | 0,014 | 0,201 | 88 % | 1,0× |
| chess | 0,5 | 15,7 k | 1,10 | 2,51 | 0,4× | 2,07 | 0,025 | 0,017 | 0,044 | 0,036 | 0,017 | 0,016 | 0,269 | 82 % | 2,5× |
| mushroom | 0,3 | 1,9 k | 0,705 | 3,10 | 0,2× | 2,73 | 0,025 | 0,019 | 0,043 | 0,038 | 0,016 | 0,015 | 0,209 | 88 % | 1,9× |
| mushroom | 0,05 | 22,3 k | 2,38 | 2,76 | 0,9× | 2,14 | 0,024 | 0,018 | 0,050 | 0,039 | 0,017 | 0,014 | 0,281 | 78 % | 3,8× |
| accidents | 0,8 | 608 | 13,2 | 5,29 | 2,5× | 4,73 | 0,108 | 0,022 | 0,043 | 0,121 | 0,018 | 0,017 | 0,215 | 89 % | 24× |
| accidents | 0,3 | 528,0 k | 102 | 8,90 | 12× | 7,54 | 0,159 | 0,023 | 0,284 | 0,135 | 0,025 | 0,022 | 0,705 | 85 % | 75× |
| T10I4D100K | 0,01 | 515,1 k | 29,7 | 2,96 | 10× | 1,85 | 0,024 | 0,019 | 0,277 | 0,113 | 0,022 | 0,021 | 0,631 | 62 % | 27× |
| T10I4D100K | 0,001 | 711,0 k | 57,1 | 3,07 | 19× | 1,91 | 0,026 | 0,019 | 0,306 | 0,099 | 0,027 | 0,024 | 0,711 | 62 % | 49× |
| retail | 0,01 | 31,0 k | 2,44 | 1,36 | 1,8× | 0,864 | 0,021 | 0,018 | 0,046 | 0,100 | 0,016 | 0,015 | 0,270 | 63 % | 4,9× |
| retail | 0,001 | 433,4 k | 27,1 | 3,04 | 8,9× | 1,96 | 0,024 | 0,021 | 0,272 | 0,106 | 0,021 | 0,021 | 0,615 | 64 % | 25× |
| kosarak | 0,01 | 294,5 k | 35,2 | 6,10 | 5,8× | 4,83 | 0,126 | 0,024 | 0,231 | 0,232 | 0,025 | 0,020 | 0,617 | 79 % | 28× |
| kosarak | 0,001 | 2,90 M | 309 | 8,22 | 38× | 5,59 | 0,129 | 0,026 | 0,644 | 0,260 | 0,105 | 0,108 | 1,31 | 68 % | 117× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 3,0×–38× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 5,8× com 294,5 k nós a 38× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,1×–4,5×. A GPU perde em 8 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1, mushroom 0,05): a construção sequencial leva 0,353–2,38 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 60 %–91 % do tempo da fase. Sem ela, o resto seria 1,0×–117× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,108 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 101× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 8 configurações em que hoje perde; a exceção é chess 0,8 (de 0,1× para 0,8×).

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,057 ms a 1.148 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em duas passadas e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 2,14 | 15,1 | **0,1×** | 4,4 |
| chess | 0,5 | 1,27 M | 234 | 881 | **0,3×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,420 | 5,17 | **0,08×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 249 | 258 | **1,0×** | 10,7 |
| accidents | 0,8 | 149 | 0,057 | 3,83 | **0,01×** | 2,3 |
| accidents | 0,3 | 149,5 k | 146 | 187 | **0,8×** | 3,4 |
| T10I4D100K | 0,01 | 385 | 21,9 | 5,80 | 3,8× | 2,3 |
| T10I4D100K | 0,001 | 27,5 k | 69,3 | 9,88 | 7,0× | 7,5 |
| retail | 0,01 | 159 | 0,810 | 4,11 | **0,2×** | 2,2 |
| retail | 0,001 | 7,6 k | 31,7 | 7,13 | 4,5× | 5,9 |
| kosarak | 0,01 | 383 | 18,6 | 7,36 | 2,5× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.148 | 1.003 | 1,1× | 131,9 |

A estática é **mais lenta que a CPU em 12 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,3, retail 0,01, retail 0,005), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,2× a 11×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 132).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,6 | 34 | 134 | 22,5 | 2 % |
| mushroom | 0,1 | 56 | 22,0 | 3,54 | 4 % |
| accidents | 0,4 | 30 | 19,9 | 9,47 | 6 % |
| T10I4D100K | 0,002 | 741 | 2,07 | 0,207 | 29 % |
| retail | 0,002 | 956 | 0,168 | 0,052 | 100 % |
| kosarak | 0,002 | 568 | 37,9 | 2,38 | 14 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 2,14 | 15,1 | 9,19 | 0,2× | 1,6× | 4,4 → 9,33 | 50 |
| chess | 0,5 | 234 | 881 | 36,7 | 6,4× | 24× | 5,4 → 1,08 | 4.190 |
| mushroom | 0,3 | 0,420 | 5,17 | 8,30 | 0,05× | 0,6× | 5,1 → 27,06 | 23 |
| mushroom | 0,05 | 249 | 258 | 32,4 | 7,7× | 8,0× | 10,7 → 2,86 | 2.533 |
| accidents | 0,8 | 0,057 | 3,83 | 7,48 | 0,01× | 0,5× | 2,3 → 52,20 | 5 |
| accidents | 0,3 | 146 | 187 | 90,0 | 1,6× | 2,1× | 3,4 → 10,30 | 2.917 |
| T10I4D100K | 0,01 | 21,9 | 5,80 | 9,42 | 2,3× | 0,6× | 2,3 → 1,61 | 1 |
| T10I4D100K | 0,001 | 69,3 | 9,88 | 13,3 | 5,2× | 0,7× | 7,5 → 1,41 | 1.054 |
| retail | 0,01 | 0,810 | 4,11 | 7,71 | 0,1× | 0,5× | 2,2 → 7,61 | 17 |
| retail | 0,001 | 31,7 | 7,13 | 11,6 | 2,7× | 0,6× | 5,9 → 1,57 | 1.096 |
| kosarak | 0,01 | 18,6 | 7,36 | 10,9 | 1,7× | 0,7× | 2,7 → 12,01 | 39 |
| kosarak | 0,001 | 1.148 | 1.003 | 54,1 | 21× | 19× | 131,9 → 1,01 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 16 das 24 configurações (0,01×–21×, média geométrica 1,3×) e 0,5×–24× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (chess 0,8, chess 0,7, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6, retail 0,01, retail 0,005): a mineração sequencial leva 0,057–9,97 ms e a dinâmica 7,48–14,0 ms: são duas passadas, cada uma com lançamento, sincronização e cópia de contadores, e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 14 configurações (mushroom 0,3, accidents 0,8, accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–0,9×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 24×, kosarak 0,001 19× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 52): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,6 | 2 % | 81 % |
| mushroom | 0,1 | 4 % | 11 % |
| accidents | 0,4 | 6 % | 6 % |
| T10I4D100K | 0,002 | 29 % | 61 % |
| retail | 0,002 | 100 % | 61 % |
| kosarak | 0,002 | 14 % | 68 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 239 | 19,2 | **14,0** | 15,4 | 52,4 | 246 | 251 | 17× | 1,1× |
| mushroom | 0,1 | 42,3 | **10,3** | 10,3 | 20,8 | 28,0 | 46,7 | 46,8 | 4,1× | 2,0× |
| accidents | 0,4 | 40,8 | **44,8** | 44,8 | 46,6 | 46,4 | 45,4 | 45,0 | 0,9× | 1,0× |
| T10I4D100K | 0,002 | 9,60 | 12,0 | **11,7** | 12,2 | 14,6 | 14,6 | 14,3 | 0,8× | 1,0× |
| retail | 0,002 | 6,44 | **10,5** | 10,9 | 11,1 | 10,6 | 11,0 | 11,0 | 0,6× | 1,0× |
| kosarak | 0,002 | 73,4 | **26,5** | 26,9 | 27,4 | 26,7 | 52,8 | 78,7 | 2,8× | 1,0× |

O melhor grain fica entre 0 e 16. O padrão 64 fica a até 2,0× do melhor (mushroom 0,1; a causa não foi investigada); nos outros datasets fica a no máximo 1,1×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak).

### 9.5 Limites e o que ainda falta na mineração

- **Duas passadas:** a passada 1 é 1 %–47 % do tempo de mineração. Nas configurações minúsculas o custo fixo de cada passada é o que impede a GPU de ganhar; uma passada única com buffers otimistas daria até 2×.
- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** reservar e liberar 6–9 GB de arenas e pool ainda custa 7,0–13,6 ms por execução (seção 11); dimensionar pela necessidade reduziria esse custo nas configurações pequenas.

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

Escrita idêntica nas três versões (tradução rank → id, ordenação dos itens, formatação e ordenação das linhas, em uma thread). D2H + montagem do CSR de itemsets no host, medidos juntos.

| Dataset | minsup | Itemsets | D2H + montagem, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 54,8 | 661 | 758 |
| mushroom | 0,05 | 3,76 M | 150 | 2.063 | 2.069 |
| accidents | 0,3 | 149,5 k | 5,22 | 56,2 | 58,5 |
| T10I4D100K | 0,001 | 27,5 k | 0,435 | 7,18 | 8,09 |
| retail | 0,001 | 7,6 k | 0,083 | 1,83 | 1,85 |
| kosarak | 0,001 | 759,4 k | 30,2 | 461 | 439 |

Com os suportes padrão a saída é pequena (até 3,76 M itemsets), e a escrita só domina chess e mushroom nos menores suportes (mushroom 0,05: 2.063 de 2.317 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com os suportes padrão apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 18,4 | 7,22 | 0,323 |
| chess | 0,5 | 863 | 22,0 | 866 | 8,93 | 9,56 |
| mushroom | 0,3 | 26,7 | 18,7 | 16,1 | 7,40 | 0,380 |
| mushroom | 0,05 | 2.250 | 34,0 | 2.267 | 11,6 | 7,35 |
| accidents | 0,8 | 116 | 21,4 | 104 | 7,22 | 3,25 |
| accidents | 0,3 | 266 | 22,6 | 259 | 7,64 | 8,06 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 25,1 | 8,87 | 1,70 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 38,2 | 10,7 | 2,25 |
| retail | 0,01 | 33,2 | 18,3 | 23,5 | 7,57 | 1,39 |
| retail | 0,001 | 40,5 | 22,1 | 30,7 | 10,1 | 2,24 |
| kosarak | 0,01 | 192 | 21,6 | 184 | 6,99 | 4,06 |
| kosarak | 0,001 | 708 | 31,8 | 702 | 13,6 | 9,34 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 7,0–13,6 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,3–9,6 ms. O tempo total da dinâmica caiu até 12 ms por execução (mediana 9 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 6.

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
| chess | 0,8 | 2,90 | 13,4 | 3,37 | 90,5 | Sequencial | 0,3× |
| chess | 0,7 | 10,9 | 14,4 | 10,3 | 95,8 | Apriori GPU | 0,7× |
| chess | 0,6 | 49,5 | 20,2 | 55,5 | 126 | FP dinâmica | 2,7× |
| chess | 0,5 | 236 | 42,0 | 365 | 301 | FP dinâmica | 7,2× |
| mushroom | 0,3 | 1,88 | 12,8 | 2,80 | 30,0 | Sequencial | 0,2× |
| mushroom | 0,2 | 6,46 | 18,0 | 11,5 | 37,2 | Sequencial | 0,6× |
| mushroom | 0,1 | 48,4 | 24,9 | 126 | 127 | FP dinâmica | 5,0× |
| mushroom | 0,05 | 253 | 37,4 | 1.540 | 730 | FP dinâmica | 20× |
| accidents | 0,8 | 49,4 | 15,4 | 39,0 | 40,3 | FP dinâmica | 2,5× |
| accidents | 0,6 | 92,5 | 21,8 | 64,1 | 67,0 | FP dinâmica | 2,9× |
| accidents | 0,4 | 216 | 57,0 | 89,3 | 94,3 | FP dinâmica | 1,6× |
| accidents | 0,3 | 327 | 101 | 120 | 125 | FP dinâmica | 1,2× |
| T10I4D100K | 0,01 | 59,9 | 13,3 | 12,3 | 17,7 | Apriori GPU | 0,9× |
| T10I4D100K | 0,005 | 90,5 | 15,3 | 15,4 | 21,3 | FP dinâmica | 1,0× |
| T10I4D100K | 0,002 | 113 | 17,2 | 20,4 | 27,0 | FP dinâmica | 1,2× |
| T10I4D100K | 0,001 | 135 | 17,4 | 26,4 | 31,1 | FP dinâmica | 1,5× |
| retail | 0,01 | 7,00 | 10,9 | 4,83 | 10,2 | Apriori GPU | 0,4× |
| retail | 0,005 | 15,6 | 12,2 | 6,62 | 11,7 | Apriori GPU | 0,5× |
| retail | 0,002 | 47,9 | 15,4 | 20,7 | 27,7 | FP dinâmica | 1,3× |
| retail | 0,001 | 66,9 | 15,5 | 78,6 | 81,4 | FP dinâmica | 5,1× |
| kosarak | 0,01 | 92,7 | 20,4 | 48,7 | 50,9 | FP dinâmica | 2,4× |
| kosarak | 0,005 | 221 | 22,9 | 61,3 | 65,4 | FP dinâmica | 2,7× |
| kosarak | 0,002 | 629 | 36,7 | 122 | 161 | FP dinâmica | 3,3× |
| kosarak | 0,001 | 1.525 | 65,3 | 521 | 842 | FP dinâmica | 8,0× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 7,67 | 18,4 | 7,30 | 97,7 | Apriori GPU |
| chess | 0,7 | 29,5 | 36,8 | 29,1 | 119 | Apriori GPU |
| chess | 0,6 | 160 | 145 | 165 | 240 | FP dinâmica |
| chess | 0,5 | 899 | 866 | 1.096 | 1.122 | FP dinâmica |
| mushroom | 0,3 | 4,33 | 16,1 | 5,17 | 33,6 | Sequencial |
| mushroom | 0,2 | 31,3 | 43,6 | 34,1 | 61,6 | Sequencial |
| mushroom | 0,1 | 318 | 319 | 432 | 428 | Sequencial |
| mushroom | 0,05 | 2.317 | 2.267 | 3.972 | 3.244 | FP dinâmica |
| accidents | 0,8 | 133 | 104 | 118 | 121 | FP dinâmica |
| accidents | 0,6 | 174 | 113 | 144 | 150 | FP dinâmica |
| accidents | 0,4 | 312 | 158 | 180 | 188 | FP dinâmica |
| accidents | 0,3 | 465 | 259 | 257 | 263 | Apriori GPU |
| T10I4D100K | 0,01 | 69,8 | 25,1 | 21,4 | 27,8 | Apriori GPU |
| T10I4D100K | 0,005 | 99,2 | 27,0 | 25,0 | 31,8 | Apriori GPU |
| T10I4D100K | 0,002 | 124 | 32,9 | 33,3 | 40,3 | FP dinâmica |
| T10I4D100K | 0,001 | 152 | 38,2 | 43,4 | 48,5 | FP dinâmica |
| retail | 0,01 | 17,1 | 23,5 | 14,2 | 20,4 | Apriori GPU |
| retail | 0,005 | 25,6 | 24,5 | 16,4 | 22,5 | Apriori GPU |
| retail | 0,002 | 58,0 | 28,4 | 31,3 | 39,0 | FP dinâmica |
| retail | 0,001 | 78,0 | 30,7 | 92,2 | 95,7 | FP dinâmica |
| kosarak | 0,01 | 247 | 184 | 199 | 205 | FP dinâmica |
| kosarak | 0,005 | 377 | 187 | 212 | 221 | FP dinâmica |
| kosarak | 0,002 | 799 | 216 | 291 | 334 | FP dinâmica |
| kosarak | 0,001 | 2.137 | 702 | 1.047 | 1.435 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 17 configurações: chess 0,6, chess 0,5, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Apriori GPU** é a mais rápida em 4 configurações: chess 0,7, T10I4D100K 0,01, retail 0,01, retail 0,005.
- **Sequencial** é a mais rápida em 3 configurações: chess 0,8, mushroom 0,3, mushroom 0,2.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 17 das 24 configurações (até 20×) e mais lento em 7 (até 4,6× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 0,3×–7,2×; mushroom 0,2×–20×; accidents 1,2×–2,9×; T10I4D100K 0,9×–1,5×; retail 0,4×–5,1×; kosarak 2,4×–8,0×.

**Leitura (tempo total).** Apriori GPU vence em 7; FP dinâmica vence em 14; Sequencial vence em 3.

---

## 13. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 13.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,8 | 0,07× | 0,6× | 0,1× | 0,2× | 2,90 → 13,4 | **0,2×** | 0,2× | 7,67 → 18,4 | **0,4×** | 1,6× |
| chess | 0,7 | 2,1× | 0,6× | 0,1× | 0,9× | 10,9 → 14,4 | **0,8×** | 0,6× | 29,5 → 36,8 | **0,8×** | 1,6× |
| chess | 0,6 | 0,06× | 1,2× | 0,3× | 3,1× | 49,5 → 20,2 | **2,4×** | 1,6× | 160 → 145 | **1,1×** | 1,5× |
| chess | 0,5 | 0,06× | 1,0× | 0,3× | 6,4× | 236 → 42,0 | **5,6×** | 2,4× | 899 → 866 | **1,0×** | 1,4× |
| mushroom | 0,3 | 0,1× | 1,0× | 0,2× | 0,05× | 1,88 → 12,8 | **0,1×** | 0,1× | 4,33 → 16,1 | **0,3×** | 1,8× |
| mushroom | 0,2 | 0,1× | 1,3× | 0,5× | 0,3× | 6,46 → 18,0 | **0,4×** | 0,3× | 31,3 → 43,6 | **0,7×** | 1,3× |
| mushroom | 0,1 | 3,1× | 1,3× | 0,5× | 2,2× | 48,4 → 24,9 | **1,9×** | 1,0× | 318 → 319 | **1,0×** | 1,2× |
| mushroom | 0,05 | 0,10× | 1,3× | 0,7× | 7,7× | 253 → 37,4 | **6,8×** | 1,3× | 2.317 → 2.267 | **1,0×** | 1,1× |
| accidents | 0,8 | 5,8× | 16× | 2,5× | 0,01× | 49,4 → 15,4 | **3,2×** | 2,6× | 133 → 104 | **1,3×** | 1,6× |
| accidents | 0,6 | 73× | 25× | 4,5× | 0,3× | 92,5 → 21,8 | **4,2×** | 3,7× | 174 → 113 | **1,5×** | 2,2× |
| accidents | 0,4 | 6,2× | 34× | 9,2× | 1,3× | 216 → 57,0 | **3,8×** | 3,5× | 312 → 158 | **2,0×** | 3,4× |
| accidents | 0,3 | 5,3× | 34× | 13× | 1,6× | 327 → 101 | **3,2×** | 3,0× | 465 → 259 | **1,8×** | 3,3× |
| T10I4D100K | 0,01 | 14× | 8,1× | 10× | 2,3× | 59,9 → 13,3 | **4,5×** | 4,2× | 69,8 → 25,1 | **2,8×** | 7,8× |
| T10I4D100K | 0,005 | 0,6× | 7,9× | 16× | 3,2× | 90,5 → 15,3 | **5,9×** | 5,5× | 99,2 → 27,0 | **3,7×** | 12× |
| T10I4D100K | 0,002 | 0,6× | 7,9× | 17× | 4,2× | 113 → 17,2 | **6,6×** | 6,1× | 124 → 32,9 | **3,8×** | 10× |
| T10I4D100K | 0,001 | 14× | 8,7× | 18× | 5,2× | 135 → 17,4 | **7,8×** | 7,1× | 152 → 38,2 | **4,0×** | 9,5× |
| retail | 0,01 | 0,6× | 3,6× | 1,6× | 0,1× | 7,00 → 10,9 | **0,6×** | 0,6× | 17,1 → 23,5 | **0,7×** | 1,7× |
| retail | 0,005 | 0,5× | 4,4× | 2,8× | 0,5× | 15,6 → 12,2 | **1,3×** | 1,2× | 25,6 → 24,5 | **1,0×** | 2,6× |
| retail | 0,002 | 0,6× | 6,1× | 7,6× | 1,7× | 47,9 → 15,4 | **3,1×** | 2,9× | 58,0 → 28,4 | **2,0×** | 5,7× |
| retail | 0,001 | 0,6× | 7,7× | 13× | 2,7× | 66,9 → 15,5 | **4,3×** | 4,0× | 78,0 → 30,7 | **2,5×** | 6,8× |
| kosarak | 0,01 | 4,5× | 15× | 5,7× | 1,7× | 92,7 → 20,4 | **4,6×** | 4,0× | 247 → 184 | **1,3×** | 1,6× |
| kosarak | 0,005 | 4,4× | 18× | 12× | 7,4× | 221 → 22,9 | **9,7×** | 8,5× | 377 → 187 | **2,0×** | 2,4× |
| kosarak | 0,002 | 4,4× | 22× | 29× | 14× | 629 → 36,7 | **17×** | 15× | 799 → 216 | **3,7×** | 4,8× |
| kosarak | 0,001 | 22× | 23× | 38× | 21× | 1.525 → 65,3 | **23×** | 15× | 2.137 → 702 | **3,0×** | 3,5× |

### 13.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 0,06× | 1,3× | 73× | 1,3× |
| Pré-processamento | 0,6× | 7,8× | 34× | 5,3× |
| Construção | 0,1× | 5,1× | 38× | 2,9× |
| Mineração | 0,01× | 2,0× | 21× | 1,3× |
| **Núcleo** | 0,1× | 4,0× | 23× | 2,8× |
| Núcleo + transferências | 0,1× | 3,0× | 15× | 2,2× |
| **Total ponta a ponta** | 0,3× | 1,4× | 4,0× | 1,5× |
| Teto de Amdahl (núcleo = 0) | 1,1× | 2,3× | 12× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,298 | 9,035 |
| GPU estática | 3,040 | 8,220 |
| **GPU dinâmica (final)** | 0,640 | 5,865 |
| Speedup final | **6,7×** | **1,5×** |

Do total somado da GPU dinâmica, 0,08 s (1 %) ficam fora das etapas medidas.

### 13.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H + montagem | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 1 % | 1 % | 14 % | 6 % | 77 % | 2 % | 145 ms |
| mushroom 0,1 | 0 % | 0 % | 8 % | 7 % | 84 % | 1 % | 319 ms |
| accidents 0,4 | 52 % | 2 % | 36 % | 1 % | 7 % | 2 % | 158 ms |
| T10I4D100K 0,002 | 27 % | 4 % | 52 % | 0 % | 12 % | 5 % | 32,9 ms |
| retail 0,002 | 33 % | 3 % | 54 % | 0 % | 3 % | 6 % | 28,4 ms |
| kosarak 0,002 | 72 % | 1 % | 17 % | 0 % | 6 % | 3 % | 216 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 14. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Dimensionar arenas e pool pela necessidade (hoje 6–9 GB fixos) | mineração | a preparação ainda custa 7,0–13,6 ms por execução, só em `cudaMalloc`/`cudaFree` |
| 2 | Passada única na mineração | mineração | até 2× na mineração; decisivo nas configurações minúsculas |
| 3 | Parsing paralelo ou na GPU | leitura | leitura é a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido + alocador com cache | construção | elimina a derrota nas árvores pequenas |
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
| chess | 0,8 | 1,11 (14 %) | 0,056 (1 %) | 0,350 (5 %) | 0,353 (5 %) | 2,14 (28 %) | 3,67 (48 %) | 7,67 |
| chess | 0,7 | 0,938 (3 %) | 0,046 (0 %) | 0,374 (1 %) | 0,462 (2 %) | 9,97 (34 %) | 17,7 (60 %) | 29,5 |
| chess | 0,6 | 0,922 (1 %) | 0,047 (0 %) | 0,720 (0 %) | 1,000 (1 %) | 47,7 (30 %) | 109 (68 %) | 160 |
| chess | 0,5 | 0,927 (0 %) | 0,047 (0 %) | 0,835 (0 %) | 1,10 (0 %) | 234 (26 %) | 661 (73 %) | 899 |
| mushroom | 0,3 | 1,21 (28 %) | 0,075 (2 %) | 0,683 (16 %) | 0,705 (16 %) | 0,420 (10 %) | 1,21 (28 %) | 4,33 |
| mushroom | 0,2 | 1,20 (4 %) | 0,075 (0 %) | 0,903 (3 %) | 1,18 (4 %) | 4,30 (14 %) | 23,6 (75 %) | 31,3 |
| mushroom | 0,1 | 1,27 (0 %) | 0,076 (0 %) | 1,01 (0 %) | 1,69 (1 %) | 45,7 (14 %) | 268 (84 %) | 318 |
| mushroom | 0,05 | 1,24 (0 %) | 0,075 (0 %) | 0,969 (0 %) | 2,38 (0 %) | 249 (11 %) | 2.063 (89 %) | 2.317 |
| accidents | 0,8 | 83,7 (63 %) | 4,50 (3 %) | 31,7 (24 %) | 13,2 (10 %) | 0,057 (0 %) | 0,423 (0 %) | 133 |
| accidents | 0,6 | 80,2 (46 %) | 4,49 (3 %) | 52,5 (30 %) | 32,3 (19 %) | 3,17 (2 %) | 0,944 (1 %) | 174 |
| accidents | 0,4 | 81,5 (26 %) | 4,50 (1 %) | 72,4 (23 %) | 80,1 (26 %) | 58,7 (19 %) | 10,8 (3 %) | 312 |
| accidents | 0,3 | 82,9 (18 %) | 4,48 (1 %) | 74,1 (16 %) | 102 (22 %) | 146 (32 %) | 56,2 (12 %) | 465 |
| T10I4D100K | 0,01 | 8,82 (13 %) | 0,425 (1 %) | 7,92 (11 %) | 29,7 (43 %) | 21,9 (31 %) | 0,169 (0 %) | 69,8 |
| T10I4D100K | 0,005 | 8,28 (8 %) | 0,410 (0 %) | 7,90 (8 %) | 48,7 (49 %) | 33,5 (34 %) | 0,318 (0 %) | 99,2 |
| T10I4D100K | 0,002 | 8,57 (7 %) | 0,407 (0 %) | 8,11 (7 %) | 52,6 (42 %) | 51,7 (42 %) | 3,45 (3 %) | 124 |
| T10I4D100K | 0,001 | 8,80 (6 %) | 0,429 (0 %) | 8,52 (6 %) | 57,1 (38 %) | 69,3 (46 %) | 7,18 (5 %) | 152 |
| retail | 0,01 | 9,57 (56 %) | 0,401 (2 %) | 3,36 (20 %) | 2,44 (14 %) | 0,810 (5 %) | 0,374 (2 %) | 17,1 |
| retail | 0,005 | 9,62 (38 %) | 0,397 (2 %) | 4,18 (16 %) | 7,10 (28 %) | 3,93 (15 %) | 0,178 (1 %) | 25,6 |
| retail | 0,002 | 9,50 (16 %) | 0,411 (1 %) | 6,12 (11 %) | 23,1 (40 %) | 18,2 (31 %) | 0,681 (1 %) | 58,0 |
| retail | 0,001 | 9,71 (12 %) | 0,399 (1 %) | 7,67 (10 %) | 27,1 (35 %) | 31,7 (41 %) | 1,83 (2 %) | 78,0 |
| kosarak | 0,01 | 153 (62 %) | 4,38 (2 %) | 34,5 (14 %) | 35,2 (14 %) | 18,6 (8 %) | 0,200 (0 %) | 247 |
| kosarak | 0,005 | 154 (41 %) | 4,27 (1 %) | 43,4 (12 %) | 78,4 (21 %) | 95,2 (25 %) | 0,493 (0 %) | 377 |
| kosarak | 0,002 | 154 (19 %) | 4,34 (1 %) | 55,9 (7 %) | 183 (23 %) | 386 (48 %) | 12,8 (2 %) | 799 |
| kosarak | 0,001 | 153 (7 %) | 4,32 (0 %) | 64,4 (3 %) | 309 (14 %) | 1.148 (54 %) | 461 (22 %) | 2.137 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,353 | 2,85 | 0,1× | 2,50 | 0,021 | 0,017 | 0,043 | 0,037 | 0,015 | 0,014 | 0,201 | 88 % | 1,0× |
| chess | 0,7 | 2,2 k | 0,462 | 3,12 | 0,1× | 2,76 | 0,022 | 0,017 | 0,042 | 0,036 | 0,016 | 0,021 | 0,203 | 89 % | 1,3× |
| chess | 0,6 | 10,8 k | 1,000 | 3,47 | 0,3× | 3,04 | 0,026 | 0,018 | 0,046 | 0,037 | 0,017 | 0,018 | 0,276 | 88 % | 2,3× |
| chess | 0,5 | 15,7 k | 1,10 | 2,51 | 0,4× | 2,07 | 0,025 | 0,017 | 0,044 | 0,036 | 0,017 | 0,016 | 0,269 | 82 % | 2,5× |
| mushroom | 0,3 | 1,9 k | 0,705 | 3,10 | 0,2× | 2,73 | 0,025 | 0,019 | 0,043 | 0,038 | 0,016 | 0,015 | 0,209 | 88 % | 1,9× |
| mushroom | 0,2 | 6,5 k | 1,18 | 3,29 | 0,4× | 2,88 | 0,022 | 0,018 | 0,044 | 0,043 | 0,017 | 0,015 | 0,263 | 87 % | 2,9× |
| mushroom | 0,1 | 14,3 k | 1,69 | 3,35 | 0,5× | 2,93 | 0,024 | 0,018 | 0,042 | 0,038 | 0,015 | 0,015 | 0,267 | 87 % | 4,0× |
| mushroom | 0,05 | 22,3 k | 2,38 | 2,76 | 0,9× | 2,14 | 0,024 | 0,018 | 0,050 | 0,039 | 0,017 | 0,014 | 0,281 | 78 % | 3,8× |
| accidents | 0,8 | 608 | 13,2 | 5,29 | 2,5× | 4,73 | 0,108 | 0,022 | 0,043 | 0,121 | 0,018 | 0,017 | 0,215 | 89 % | 24× |
| accidents | 0,6 | 41,6 k | 32,3 | 7,20 | 4,5× | 6,54 | 0,124 | 0,023 | 0,046 | 0,127 | 0,019 | 0,017 | 0,294 | 91 % | 49× |
| accidents | 0,4 | 409,7 k | 80,1 | 8,66 | 9,2× | 7,43 | 0,147 | 0,023 | 0,262 | 0,135 | 0,025 | 0,021 | 0,621 | 86 % | 65× |
| accidents | 0,3 | 528,0 k | 102 | 8,90 | 12× | 7,54 | 0,159 | 0,023 | 0,284 | 0,135 | 0,025 | 0,022 | 0,705 | 85 % | 75× |
| T10I4D100K | 0,01 | 515,1 k | 29,7 | 2,96 | 10× | 1,85 | 0,024 | 0,019 | 0,277 | 0,113 | 0,022 | 0,021 | 0,631 | 62 % | 27× |
| T10I4D100K | 0,005 | 646,1 k | 48,7 | 3,00 | 16× | 1,80 | 0,023 | 0,019 | 0,309 | 0,102 | 0,024 | 0,022 | 0,703 | 60 % | 41× |
| T10I4D100K | 0,002 | 703,4 k | 52,6 | 3,12 | 17× | 1,90 | 0,024 | 0,019 | 0,309 | 0,096 | 0,026 | 0,023 | 0,713 | 61 % | 43× |
| T10I4D100K | 0,001 | 711,0 k | 57,1 | 3,07 | 19× | 1,91 | 0,026 | 0,019 | 0,306 | 0,099 | 0,027 | 0,024 | 0,711 | 62 % | 49× |
| retail | 0,01 | 31,0 k | 2,44 | 1,36 | 1,8× | 0,864 | 0,021 | 0,018 | 0,046 | 0,100 | 0,016 | 0,015 | 0,270 | 63 % | 4,9× |
| retail | 0,005 | 106,3 k | 7,10 | 2,40 | 3,0× | 1,82 | 0,023 | 0,019 | 0,102 | 0,093 | 0,017 | 0,015 | 0,326 | 76 % | 12× |
| retail | 0,002 | 292,5 k | 23,1 | 3,12 | 7,4× | 2,00 | 0,026 | 0,019 | 0,273 | 0,115 | 0,020 | 0,018 | 0,630 | 64 % | 21× |
| retail | 0,001 | 433,4 k | 27,1 | 3,04 | 8,9× | 1,96 | 0,024 | 0,021 | 0,272 | 0,106 | 0,021 | 0,021 | 0,615 | 64 % | 25× |
| kosarak | 0,01 | 294,5 k | 35,2 | 6,10 | 5,8× | 4,83 | 0,126 | 0,024 | 0,231 | 0,232 | 0,025 | 0,020 | 0,617 | 79 % | 28× |
| kosarak | 0,005 | 857,7 k | 78,4 | 5,53 | 14× | 3,99 | 0,129 | 0,024 | 0,318 | 0,244 | 0,039 | 0,031 | 0,750 | 72 % | 51× |
| kosarak | 0,002 | 1,99 M | 183 | 6,42 | 28× | 4,38 | 0,129 | 0,024 | 0,459 | 0,244 | 0,069 | 0,058 | 1,03 | 68 % | 89× |
| kosarak | 0,001 | 2,90 M | 309 | 8,22 | 38× | 5,59 | 0,129 | 0,026 | 0,644 | 0,260 | 0,105 | 0,108 | 1,31 | 68 % | 117× |

## Apêndice C — Mineração (todas as configurações)

ms; "P1" = fração do tempo na passada de contagem.

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | P1 est. | P1 din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 2,14 | 15,1 | 0,1× | 9,19 | 0,2× | 1,6× | 36 % | 10 % | 4,4 | 9,33 | 50 |
| chess | 0,7 | 48,7 k | 9,97 | 51,8 | 0,2× | 10,7 | 0,9× | 4,8× | 44 % | 15 % | 4,2 | 2,63 | 243 |
| chess | 0,6 | 254,9 k | 47,7 | 239 | 0,2× | 15,5 | 3,1× | 15× | 46 % | 24 % | 6,0 | 1,34 | 1.043 |
| chess | 0,5 | 1,27 M | 234 | 881 | 0,3× | 36,7 | 6,4× | 24× | 46 % | 36 % | 5,4 | 1,08 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,420 | 5,17 | 0,08× | 8,30 | 0,05× | 0,6× | 13 % | 5 % | 5,1 | 27,06 | 23 |
| mushroom | 0,2 | 53,6 k | 4,30 | 14,1 | 0,3× | 14,0 | 0,3× | 1,0× | 34 % | 20 % | 9,3 | 30,93 | 71 |
| mushroom | 0,1 | 574,4 k | 45,7 | 42,3 | 1,1× | 20,8 | 2,2× | 2,0× | 42 % | 28 % | 6,2 | 8,81 | 473 |
| mushroom | 0,05 | 3,76 M | 249 | 258 | 1,0× | 32,4 | 7,7× | 8,0× | 45 % | 29 % | 10,7 | 2,86 | 2.533 |
| accidents | 0,8 | 149 | 0,057 | 3,83 | 0,01× | 7,48 | 0,01× | 0,5× | 3 % | 2 % | 2,3 | 52,20 | 5 |
| accidents | 0,6 | 2,1 k | 3,17 | 8,72 | 0,4× | 12,4 | 0,3× | 0,7× | 29 % | 20 % | 3,5 | 40,29 | 52 |
| accidents | 0,4 | 32,5 k | 58,7 | 40,8 | 1,4× | 45,4 | 1,3× | 0,9× | 45 % | 42 % | 2,1 | 17,02 | 685 |
| accidents | 0,3 | 149,5 k | 146 | 187 | 0,8× | 90,0 | 1,6× | 2,1× | 47 % | 45 % | 3,4 | 10,30 | 2.917 |
| T10I4D100K | 0,01 | 385 | 21,9 | 5,80 | 3,8× | 9,42 | 2,3× | 0,6× | 4 % | 3 % | 2,3 | 1,61 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 33,5 | 6,61 | 5,1× | 10,6 | 3,2× | 0,6× | 6 % | 4 % | 3,1 | 1,42 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 51,7 | 9,60 | 5,4× | 12,4 | 4,2× | 0,8× | 18 % | 8 % | 10,1 | 1,60 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 69,3 | 9,88 | 7,0× | 13,3 | 5,2× | 0,7× | 19 % | 9 % | 7,5 | 1,41 | 1.054 |
| retail | 0,01 | 159 | 0,810 | 4,11 | 0,2× | 7,71 | 0,1× | 0,5× | 1 % | 1 % | 2,2 | 7,61 | 17 |
| retail | 0,005 | 580 | 3,93 | 4,81 | 0,8× | 8,00 | 0,5× | 0,6× | 2 % | 1 % | 1,8 | 2,79 | 86 |
| retail | 0,002 | 2,7 k | 18,2 | 6,44 | 2,8× | 10,6 | 1,7× | 0,6× | 5 % | 3 % | 3,6 | 1,65 | 403 |
| retail | 0,001 | 7,6 k | 31,7 | 7,13 | 4,5× | 11,6 | 2,7× | 0,6× | 8 % | 6 % | 5,9 | 1,57 | 1.096 |
| kosarak | 0,01 | 383 | 18,6 | 7,36 | 2,5× | 10,9 | 1,7× | 0,7× | 24 % | 17 % | 2,7 | 12,01 | 39 |
| kosarak | 0,005 | 1,6 k | 95,2 | 8,74 | 11× | 12,9 | 7,4× | 0,7× | 25 % | 20 % | 1,9 | 3,18 | 126 |
| kosarak | 0,002 | 39,5 k | 386 | 73,4 | 5,3× | 26,7 | 14× | 2,7× | 44 % | 31 % | 15,9 | 1,70 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.148 | 1.003 | 1,1× | 54,1 | 21× | 19× | 47 % | 36 % | 131,9 | 1,01 | 21.462 |
