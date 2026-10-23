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
| Contagem de suporte | histograma por bloco em memória compartilhada | 0,06× | 1,5× | 70× | 1,4× |
| Pré-processamento | scans + ordenação segmentada | 0,5× | 12× | 38× | 6,9× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,2× | 6,9× | 55× | 3,7× |
| Mineração | fila global dinâmica + blocos persistentes | 0,04× | 6,5× | 42× | 4,0× |
| **Núcleo** (as 4 fases acima) | — | **0,3×** | **7,0×** | **42×** | **5,9×** |
| Núcleo + transferências | — | 0,3× | 4,9× | 24× | 3,9× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,5×** | **1,6×** | **6,0×** | **1,8×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,28 s para 0,35 s (12×)**, e o tempo total cai de **8,96 s para 5,48 s (1,6×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,054 ms a 1.149 ms e o tempo total sequencial de 4,43 ms a 2.270 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 3,0×–55× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,1×–0,7×) nas 8 configurações de chess e mushroom, cujas árvores têm até 22,3 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 18 das 24 configurações. Perde nas 6 em que a mineração sequencial inteira leva no máximo 4,46 ms (chess 0,8, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6, retail 0,01). A fila dinâmica só faz diferença onde há carga grande e desigual: até 26× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 11 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 1,1–8,1 ms (seção 11).
- **Ponta a ponta:** 0,5×–6,0×. A GPU fica mais lenta que a CPU em 3 configurações (chess 0,8, mushroom 0,3, mushroom 0,2), todas com tempo sequencial total de no máximo 29 ms.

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
| chess (0,6) | 0,924 (1 %) | 0,045 (0 %) | 0,689 (0 %) | 0,970 (1 %) | 48,0 (31 %) | 104 (67 %) | 154 |
| mushroom (0,1) | 1,20 (0 %) | 0,075 (0 %) | 0,990 (0 %) | 1,66 (1 %) | 45,8 (14 %) | 268 (84 %) | 318 |
| accidents (0,4) | 81,3 (26 %) | 4,51 (1 %) | 72,7 (24 %) | 78,8 (26 %) | 58,2 (19 %) | 10,6 (3 %) | 307 |
| T10I4D100K (0,002) | 8,36 (7 %) | 0,406 (0 %) | 8,40 (7 %) | 52,0 (42 %) | 51,8 (42 %) | 3,36 (3 %) | 124 |
| retail (0,002) | 9,66 (17 %) | 0,384 (1 %) | 5,98 (11 %) | 21,8 (39 %) | 17,6 (31 %) | 0,722 (1 %) | 56,6 |
| kosarak (0,002) | 152 (19 %) | 4,37 (1 %) | 55,4 (7 %) | 184 (23 %) | 390 (49 %) | 12,7 (2 %) | 799 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–54 % do total.
- **Construção:** 0 %–50 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–63 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–89 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,944–1,25 ms em chess e mushroom, 8,52–9,65 ms em T10I4D100K e retail, 81 ms em accidents e 153 ms em kosarak.

**Ideias de melhoria:** nenhuma implementada; a leitura é idêntica nas três versões. Com os suportes padrão ela pesa bem mais que no conjunto reduzido: até 63 % do tempo sequencial e uma fração ainda maior do tempo da GPU (seção 13). Opções futuras: parsing paralelo com os 12 núcleos (ganho ideal ~12×) ou parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,49 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,075 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,49 | 1,89 | 0,036 | 53× | 125× |
| T10I4D100K | 1,01 M | 0,412 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,390 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,33 | 1,08 | 0,173 | 6,2× | 25× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,018–0,922 ms, muito mais que o kernel, e o speedup da fase vai de 0,06× a 70× (média geométrica 1,4×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,286 / 0,807 | 0,523 / 0,531 | 0,5× / 1,5× |
| mushroom | 0,3 / 0,05 | 0,677 / 0,966 | 0,524 / 0,520 | 1,3× / 1,9× |
| accidents | 0,8 / 0,3 | 30,5 / 74,0 | 1,68 / 1,94 | 18× / 38× |
| T10I4D100K | 0,01 / 0,001 | 7,90 / 8,09 | 0,611 / 0,616 | 13× / 13× |
| retail | 0,01 / 0,001 | 3,33 / 7,09 | 0,580 / 0,640 | 5,7× / 11× |
| kosarak | 0,01 / 0,001 | 35,0 / 64,9 | 2,09 / 2,48 | 17× / 26× |

Faixa: 0,5×–38×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,864 | 0,6 GB/s |
| mushroom | 0,8 MB | 0,831 | 0,9 GB/s |
| accidents | 47,4 MB | 3,14 | 15,1 GB/s |
| T10I4D100K | 4,4 MB | 0,940 | 4,7 GB/s |
| retail | 4,0 MB | 1,14 | 3,5 GB/s |
| kosarak | 36,0 MB | 2,96 | 12,2 GB/s |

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
| chess | 0,8 | 720 | 0,293 | 2,06 | 0,1× | 1,72 | 0,021 | 0,017 | 0,037 | 0,035 | 0,016 | 0,021 | 0,194 | 83 % | 0,9× |
| chess | 0,5 | 15,7 k | 1,06 | 2,52 | 0,4× | 2,11 | 0,023 | 0,016 | 0,041 | 0,035 | 0,019 | 0,021 | 0,256 | 84 % | 2,6× |
| mushroom | 0,3 | 1,9 k | 0,700 | 2,98 | 0,2× | 2,62 | 0,022 | 0,016 | 0,037 | 0,037 | 0,018 | 0,021 | 0,204 | 88 % | 1,9× |
| mushroom | 0,05 | 22,3 k | 2,35 | 3,31 | 0,7× | 2,89 | 0,022 | 0,017 | 0,039 | 0,038 | 0,017 | 0,021 | 0,265 | 87 % | 5,6× |
| accidents | 0,8 | 608 | 13,1 | 4,01 | 3,3× | 3,60 | 0,025 | 0,019 | 0,043 | 0,084 | 0,017 | 0,016 | 0,203 | 90 % | 32× |
| accidents | 0,3 | 528,0 k | 103 | 6,43 | 16× | 5,88 | 0,066 | 0,018 | 0,069 | 0,081 | 0,025 | 0,023 | 0,281 | 91 % | 188× |
| T10I4D100K | 0,01 | 515,1 k | 28,8 | 2,29 | 13× | 1,74 | 0,021 | 0,017 | 0,072 | 0,052 | 0,025 | 0,021 | 0,344 | 76 % | 52× |
| T10I4D100K | 0,001 | 711,0 k | 51,8 | 1,44 | 36× | 0,856 | 0,021 | 0,017 | 0,084 | 0,056 | 0,026 | 0,024 | 0,354 | 60 % | 89× |
| retail | 0,01 | 31,0 k | 2,42 | 2,23 | 1,1× | 1,82 | 0,020 | 0,017 | 0,036 | 0,049 | 0,016 | 0,015 | 0,254 | 81 % | 5,9× |
| retail | 0,001 | 433,4 k | 24,7 | 2,33 | 11× | 1,85 | 0,021 | 0,017 | 0,070 | 0,055 | 0,023 | 0,021 | 0,277 | 80 % | 52× |
| kosarak | 0,01 | 294,5 k | 35,9 | 3,42 | 10× | 2,77 | 0,031 | 0,020 | 0,061 | 0,183 | 0,024 | 0,021 | 0,289 | 81 % | 55× |
| kosarak | 0,001 | 2,90 M | 308 | 5,55 | 55× | 4,22 | 0,032 | 0,020 | 0,414 | 0,180 | 0,104 | 0,108 | 0,463 | 76 % | 231× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 3,0×–55× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 10× com 294,5 k nós a 55× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,1×–5,5×. A GPU perde em 8 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1, mushroom 0,05): a construção sequencial leva 0,293–2,35 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 60 %–92 % do tempo da fase. Sem ela, o resto seria 0,9×–231× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,108 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 174× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 8 configurações em que hoje perde; a exceção é chess 0,8 (de 0,1× para 0,7×).

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,054 ms a 1.149 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,74 | 7,54 | **0,2×** | 4,4 |
| chess | 0,5 | 1,27 M | 236 | 469 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,413 | 1,81 | **0,2×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 248 | 257 | **1,0×** | 10,7 |
| accidents | 0,8 | 149 | 0,054 | 1,27 | **0,04×** | 2,2 |
| accidents | 0,3 | 149,5 k | 145 | 99,7 | 1,5× | 3,4 |
| T10I4D100K | 0,01 | 385 | 22,0 | 1,24 | 18× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 67,8 | 3,69 | 18× | 7,6 |
| retail | 0,01 | 159 | 0,811 | 1,17 | **0,7×** | 2,0 |
| retail | 0,001 | 7,6 k | 32,0 | 1,85 | 17× | 6,3 |
| kosarak | 0,01 | 383 | 18,7 | 3,57 | 5,2× | 2,6 |
| kosarak | 0,001 | 759,4 k | 1.149 | 528 | 2,2× | 132,0 |

A estática é **mais lenta que a CPU em 10 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,05, accidents 0,8, accidents 0,6, retail 0,01), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,7× a 25×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 132).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,6 | 34 | 134 | 22,4 | 2 % |
| mushroom | 0,1 | 56 | 22,0 | 3,55 | 4 % |
| accidents | 0,4 | 30 | 19,9 | 9,48 | 6 % |
| T10I4D100K | 0,002 | 741 | 2,06 | 0,205 | 29 % |
| retail | 0,002 | 956 | 0,192 | 0,049 | 96 % |
| kosarak | 0,002 | 568 | 37,6 | 2,33 | 14 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 1,74 | 7,54 | 2,38 | 0,7× | 3,2× | 4,4 → 9,29 | 50 |
| chess | 0,5 | 236 | 469 | 18,0 | 13× | 26× | 5,4 → 1,09 | 4.190 |
| mushroom | 0,3 | 0,413 | 1,81 | 1,74 | 0,2× | 1,0× | 5,1 → 26,98 | 23 |
| mushroom | 0,05 | 248 | 257 | 23,2 | 11× | 11× | 10,7 → 2,88 | 5.066 |
| accidents | 0,8 | 0,054 | 1,27 | 1,27 | 0,04× | 1,0× | 2,2 → 49,85 | 5 |
| accidents | 0,3 | 145 | 99,7 | 53,2 | 2,7× | 1,9× | 3,4 → 10,79 | 2.917 |
| T10I4D100K | 0,01 | 22,0 | 1,24 | 1,93 | 11× | 0,6× | 2,4 → 1,66 | 1 |
| T10I4D100K | 0,001 | 67,8 | 3,69 | 3,21 | 21× | 1,2× | 7,6 → 1,41 | 1.054 |
| retail | 0,01 | 0,811 | 1,17 | 1,31 | 0,6× | 0,9× | 2,0 → 7,28 | 17 |
| retail | 0,001 | 32,0 | 1,85 | 2,37 | 13× | 0,8× | 6,3 → 1,59 | 1.096 |
| kosarak | 0,01 | 18,7 | 3,57 | 5,68 | 3,3× | 0,6× | 2,6 → 11,59 | 39 |
| kosarak | 0,001 | 1.149 | 528 | 27,5 | 42× | 19× | 132,0 → 1,01 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 18 das 24 configurações (0,04×–42×, média geométrica 4,0×) e 0,5×–26× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (chess 0,8, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6, retail 0,01): a mineração sequencial leva 0,054–4,46 ms e a dinâmica 1,27–7,74 ms, dos quais 1,14–5,30 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 11 configurações (accidents 0,8, accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–1,0×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 26×, kosarak 0,001 19× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 50): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,6 | 2 % | 74 % |
| mushroom | 0,1 | 4 % | 11 % |
| accidents | 0,4 | 6 % | 6 % |
| T10I4D100K | 0,002 | 29 % | 62 % |
| retail | 0,002 | 96 % | 59 % |
| kosarak | 0,002 | 14 % | 67 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 126 | 8,02 | **5,54** | 6,15 | 27,0 | 128 | 128 | 23× | 1,1× |
| mushroom | 0,1 | 23,1 | 2,87 | **2,58** | 8,80 | 13,0 | 24,0 | 23,9 | 9,0× | 3,4× |
| accidents | 0,4 | 23,4 | **26,3** | 26,6 | 26,3 | 26,5 | 26,5 | 26,7 | 0,9× | 1,0× |
| T10I4D100K | 0,002 | 3,42 | 2,81 | **2,58** | 2,84 | 4,24 | 4,16 | 3,93 | 1,3× | 1,1× |
| retail | 0,002 | 1,46 | 1,82 | 1,74 | 1,81 | 1,75 | **1,46** | 1,61 | 1,0× | 1,2× |
| kosarak | 0,002 | 38,7 | **15,2** | 15,5 | 15,2 | 15,5 | 29,3 | 42,4 | 2,5× | 1,0× |

O melhor grain fica entre 0 e 1024. O padrão 64 fica a até 3,4× do melhor (mushroom 0,1; a causa não foi investigada); nos outros datasets fica a no máximo 1,2×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak).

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
| chess | 0,8 | 2,84 → 0,982 | 9,19 → 2,38 | 13,4 → 4,67 | 18,4 → 10,9 |
| chess | 0,5 | 3,70 → 2,55 | 36,7 → 18,0 | 42,0 → 21,9 | 866 → 833 |
| mushroom | 0,3 | 3,06 → 2,94 | 8,30 → 1,74 | 12,8 → 6,00 | 16,1 → 9,38 |
| mushroom | 0,05 | 3,49 → 3,28 | 32,4 → 23,2 | 37,4 → 27,7 | 2.267 → 2.226 |
| accidents | 0,8 | 5,21 → 4,01 | 7,48 → 1,27 | 15,4 → 7,03 | 104 → 96,5 |
| accidents | 0,3 | 7,84 → 5,39 | 90,0 → 53,2 | 101 → 61,3 | 259 → 214 |
| T10I4D100K | 0,01 | 2,90 → 2,33 | 9,42 → 1,93 | 13,3 → 4,90 | 25,1 → 15,9 |
| T10I4D100K | 0,001 | 3,10 → 2,38 | 13,3 → 3,21 | 17,4 → 6,89 | 38,2 → 25,6 |
| retail | 0,01 | 1,51 → 2,24 | 7,71 → 1,31 | 10,9 → 4,84 | 23,5 → 15,8 |
| retail | 0,001 | 2,12 → 1,46 | 11,6 → 2,37 | 15,5 → 5,17 | 30,7 → 20,0 |
| kosarak | 0,01 | 6,16 → 4,45 | 10,9 → 5,68 | 20,4 → 13,1 | 184 → 169 |
| kosarak | 0,001 | 8,23 → 5,60 | 54,1 → 27,5 | 65,3 → 36,5 | 702 → 663 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,3×–3,4× mais rápido (média geométrica 2,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 1,1–8,1 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

Escrita idêntica nas três versões (tradução rank → id, ordenação dos itens, formatação e ordenação das linhas, em uma thread). D2H + montagem do CSR de itemsets no host, medidos juntos.

| Dataset | minsup | Itemsets | D2H + montagem, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 55,7 | 657 | 750 |
| mushroom | 0,05 | 3,76 M | 160 | 2.012 | 2.024 |
| accidents | 0,3 | 149,5 k | 5,41 | 56,8 | 58,3 |
| T10I4D100K | 0,001 | 27,5 k | 0,591 | 7,04 | 7,97 |
| retail | 0,001 | 7,6 k | 0,071 | 1,72 | 2,06 |
| kosarak | 0,001 | 759,4 k | 30,1 | 460 | 440 |

Com os suportes padrão a saída é pequena (até 3,76 M itemsets), e a escrita só domina chess e mushroom nos menores suportes (mushroom 0,05: 2.012 de 2.270 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com os suportes padrão apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 10,9 | 1,26 | 1,20 |
| chess | 0,5 | 863 | 22,0 | 833 | 2,23 | 3,16 |
| mushroom | 0,3 | 26,7 | 18,7 | 9,38 | 1,22 | 0,187 |
| mushroom | 0,05 | 2.250 | 34,0 | 2.226 | 1,56 | 12,7 |
| accidents | 0,8 | 116 | 21,4 | 96,5 | 1,14 | 1,33 |
| accidents | 0,3 | 266 | 22,6 | 214 | 8,11 | 1,12 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 15,9 | 1,64 | 1,32 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 25,6 | 1,77 | 0,914 |
| retail | 0,01 | 33,2 | 18,3 | 15,8 | 1,24 | 0,445 |
| retail | 0,001 | 40,5 | 22,1 | 20,0 | 1,58 | 2,37 |
| kosarak | 0,01 | 192 | 21,6 | 169 | 3,77 | 0,269 |
| kosarak | 0,001 | 708 | 31,8 | 663 | 6,77 | 1,64 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 1,1–8,1 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,2–12,7 ms. O tempo total da dinâmica caiu até 52 ms por execução (mediana 20 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 3.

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
| chess | 0,8 | 2,37 | 4,67 | 3,42 | 93,5 | Sequencial | 0,7× |
| chess | 0,7 | 11,1 | 6,69 | 10,7 | 99,2 | FP dinâmica | 1,6× |
| chess | 0,6 | 49,7 | 9,18 | 55,3 | 131 | FP dinâmica | 6,0× |
| chess | 0,5 | 237 | 21,9 | 366 | 307 | FP dinâmica | 14× |
| mushroom | 0,3 | 1,86 | 6,00 | 2,88 | 30,9 | Sequencial | 0,5× |
| mushroom | 0,2 | 6,63 | 8,71 | 11,6 | 37,2 | Sequencial | 1,3× |
| mushroom | 0,1 | 48,5 | 12,4 | 132 | 132 | FP dinâmica | 11× |
| mushroom | 0,05 | 251 | 27,7 | 1.301 | 731 | FP dinâmica | 26× |
| accidents | 0,8 | 48,1 | 7,03 | 38,4 | 40,7 | FP dinâmica | 5,5× |
| accidents | 0,6 | 92,9 | 15,2 | 63,4 | 66,3 | FP dinâmica | 4,2× |
| accidents | 0,4 | 214 | 35,6 | 89,4 | 94,1 | FP dinâmica | 2,5× |
| accidents | 0,3 | 326 | 61,3 | 120 | 125 | FP dinâmica | 2,0× |
| T10I4D100K | 0,01 | 59,2 | 4,90 | 12,2 | 17,7 | FP dinâmica | 2,5× |
| T10I4D100K | 0,005 | 92,1 | 5,37 | 15,3 | 21,2 | FP dinâmica | 2,8× |
| T10I4D100K | 0,002 | 113 | 5,94 | 20,3 | 26,9 | FP dinâmica | 3,4× |
| T10I4D100K | 0,001 | 128 | 6,89 | 25,7 | 30,7 | FP dinâmica | 3,7× |
| retail | 0,01 | 6,96 | 4,84 | 4,84 | 10,1 | Apriori GPU | 1,0× |
| retail | 0,005 | 15,0 | 4,94 | 6,60 | 11,4 | FP dinâmica | 1,3× |
| retail | 0,002 | 45,8 | 4,58 | 21,2 | 28,0 | FP dinâmica | 4,6× |
| retail | 0,001 | 64,1 | 5,17 | 80,9 | 81,3 | FP dinâmica | 16× |
| kosarak | 0,01 | 93,8 | 13,1 | 48,0 | 50,2 | FP dinâmica | 3,7× |
| kosarak | 0,005 | 218 | 14,7 | 61,6 | 66,1 | FP dinâmica | 4,2× |
| kosarak | 0,002 | 633 | 22,7 | 121 | 159 | FP dinâmica | 5,3× |
| kosarak | 0,001 | 1.526 | 36,5 | 523 | 844 | FP dinâmica | 14× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 6,41 | 10,9 | 7,39 | 102 | Sequencial |
| chess | 0,7 | 30,5 | 28,5 | 28,9 | 122 | FP dinâmica |
| chess | 0,6 | 154 | 132 | 161 | 247 | FP dinâmica |
| chess | 0,5 | 900 | 833 | 1.094 | 1.109 | FP dinâmica |
| mushroom | 0,3 | 4,43 | 9,38 | 5,44 | 34,6 | Sequencial |
| mushroom | 0,2 | 29,5 | 33,4 | 33,7 | 61,3 | Sequencial |
| mushroom | 0,1 | 318 | 306 | 438 | 433 | FP dinâmica |
| mushroom | 0,05 | 2.270 | 2.226 | 3.682 | 3.208 | FP dinâmica |
| accidents | 0,8 | 129 | 96,5 | 118 | 122 | FP dinâmica |
| accidents | 0,6 | 175 | 106 | 145 | 150 | FP dinâmica |
| accidents | 0,4 | 307 | 137 | 180 | 186 | FP dinâmica |
| accidents | 0,3 | 463 | 214 | 256 | 264 | FP dinâmica |
| T10I4D100K | 0,01 | 67,7 | 15,9 | 21,4 | 27,2 | FP dinâmica |
| T10I4D100K | 0,005 | 101 | 16,8 | 24,6 | 31,1 | FP dinâmica |
| T10I4D100K | 0,002 | 124 | 21,6 | 32,9 | 40,2 | FP dinâmica |
| T10I4D100K | 0,001 | 144 | 25,6 | 42,5 | 48,0 | FP dinâmica |
| retail | 0,01 | 16,8 | 15,8 | 14,4 | 20,3 | Apriori GPU |
| retail | 0,005 | 24,9 | 16,2 | 16,2 | 21,8 | Apriori GPU |
| retail | 0,002 | 56,6 | 18,0 | 32,0 | 39,5 | FP dinâmica |
| retail | 0,001 | 75,5 | 20,0 | 94,8 | 96,2 | FP dinâmica |
| kosarak | 0,01 | 249 | 169 | 198 | 204 | FP dinâmica |
| kosarak | 0,005 | 371 | 171 | 213 | 221 | FP dinâmica |
| kosarak | 0,002 | 799 | 194 | 290 | 333 | FP dinâmica |
| kosarak | 0,001 | 2.138 | 663 | 1.050 | 1.437 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 20 configurações: chess 0,7, chess 0,6, chess 0,5, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Apriori GPU** é a mais rápida em 1 configurações: retail 0,01.
- **Sequencial** é a mais rápida em 3 configurações: chess 0,8, mushroom 0,3, mushroom 0,2.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 21 das 24 configurações (até 26×) e mais lento em 3 (até 2,1× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 0,7×–14×; mushroom 0,5×–26×; accidents 2,0×–5,5×; T10I4D100K 2,5×–3,7×; retail 1,0×–16×; kosarak 3,7×–14×.

**Leitura (tempo total).** Sequencial vence em 3; FP dinâmica vence em 19; Apriori GPU vence em 2.

---

## 13. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 13.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,8 | 0,06× | 0,5× | 0,3× | 0,7× | 2,37 → 4,67 | **0,5×** | 0,4× | 6,41 → 10,9 | **0,6×** | 1,6× |
| chess | 0,7 | 0,06× | 0,7× | 0,2× | 3,2× | 11,1 → 6,69 | **1,7×** | 1,2× | 30,5 → 28,5 | **1,1×** | 1,6× |
| chess | 0,6 | 2,5× | 1,3× | 0,4× | 7,8× | 49,7 → 9,18 | **5,4×** | 2,5× | 154 → 132 | **1,2×** | 1,5× |
| chess | 0,5 | 0,06× | 1,5× | 0,4× | 13× | 237 → 21,9 | **11×** | 3,0× | 900 → 833 | **1,1×** | 1,4× |
| mushroom | 0,3 | 0,09× | 1,3× | 0,2× | 0,2× | 1,86 → 6,00 | **0,3×** | 0,3× | 4,43 → 9,38 | **0,5×** | 1,8× |
| mushroom | 0,2 | 3,6× | 1,7× | 0,4× | 0,9× | 6,63 → 8,71 | **0,8×** | 0,6× | 29,5 → 33,4 | **0,9×** | 1,3× |
| mushroom | 0,1 | 0,09× | 1,9× | 0,7× | 5,2× | 48,5 → 12,4 | **3,9×** | 1,3× | 318 → 306 | **1,0×** | 1,2× |
| mushroom | 0,05 | 0,10× | 1,9× | 0,7× | 11× | 251 → 27,7 | **9,0×** | 1,3× | 2.270 → 2.226 | **1,0×** | 1,1× |
| accidents | 0,8 | 68× | 18× | 3,3× | 0,04× | 48,1 → 7,03 | **6,9×** | 4,8× | 129 → 96,5 | **1,3×** | 1,6× |
| accidents | 0,6 | 70× | 29× | 5,8× | 0,4× | 92,9 → 15,2 | **6,1×** | 5,0× | 175 → 106 | **1,7×** | 2,1× |
| accidents | 0,4 | 6,1× | 37× | 12× | 2,2× | 214 → 35,6 | **6,0×** | 5,4× | 307 → 137 | **2,2×** | 3,3× |
| accidents | 0,3 | 5,5× | 38× | 19× | 2,7× | 326 → 61,3 | **5,3×** | 4,7× | 463 → 214 | **2,2×** | 3,3× |
| T10I4D100K | 0,01 | 14× | 13× | 12× | 11× | 59,2 → 4,90 | **12×** | 10× | 67,7 → 15,9 | **4,3×** | 7,8× |
| T10I4D100K | 0,005 | 0,6× | 13× | 21× | 20× | 92,1 → 5,37 | **17×** | 15× | 101 → 16,8 | **6,0×** | 11× |
| T10I4D100K | 0,002 | 14× | 14× | 22× | 18× | 113 → 5,94 | **19×** | 16× | 124 → 21,6 | **5,7×** | 11× |
| T10I4D100K | 0,001 | 0,6× | 13× | 22× | 21× | 128 → 6,89 | **19×** | 15× | 144 → 25,6 | **5,6×** | 9,2× |
| retail | 0,01 | 0,6× | 5,7× | 1,1× | 0,6× | 6,96 → 4,84 | **1,4×** | 1,2× | 16,8 → 15,8 | **1,1×** | 1,7× |
| retail | 0,005 | 0,6× | 6,9× | 3,0× | 2,8× | 15,0 → 4,94 | **3,0×** | 2,5× | 24,9 → 16,2 | **1,5×** | 2,6× |
| retail | 0,002 | 0,5× | 9,4× | 15× | 9,7× | 45,8 → 4,58 | **10,0×** | 7,7× | 56,6 → 18,0 | **3,1×** | 5,4× |
| retail | 0,001 | 0,6× | 11× | 17× | 13× | 64,1 → 5,17 | **12×** | 10,0× | 75,5 → 20,0 | **3,8×** | 6,6× |
| kosarak | 0,01 | 4,7× | 17× | 8,1× | 3,3× | 93,8 → 13,1 | **7,1×** | 5,8× | 249 → 169 | **1,5×** | 1,6× |
| kosarak | 0,005 | 4,7× | 19× | 16× | 14× | 218 → 14,7 | **15×** | 12× | 371 → 171 | **2,2×** | 2,4× |
| kosarak | 0,002 | 35× | 24× | 36× | 26× | 633 → 22,7 | **28×** | 24× | 799 → 194 | **4,1×** | 4,8× |
| kosarak | 0,001 | 4,7× | 26× | 55× | 42× | 1.526 → 36,5 | **42×** | 22× | 2.138 → 663 | **3,2×** | 3,5× |

### 13.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 0,06× | 1,5× | 70× | 1,4× |
| Pré-processamento | 0,5× | 12× | 38× | 6,9× |
| Construção | 0,2× | 6,9× | 55× | 3,7× |
| Mineração | 0,04× | 6,5× | 42× | 4,0× |
| **Núcleo** | 0,3× | 7,0× | 42× | 5,9× |
| Núcleo + transferências | 0,3× | 4,9× | 24× | 3,9× |
| **Total ponta a ponta** | 0,5× | 1,6× | 6,0× | 1,8× |
| Teto de Amdahl (núcleo = 0) | 1,1× | 2,3× | 11× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,285 | 8,955 |
| GPU estática | 1,757 | 6,829 |
| **GPU dinâmica (final)** | 0,346 | 5,480 |
| Speedup final | **12×** | **1,6×** |

Do total somado da GPU dinâmica, 0,04 s (1 %) ficam fora das etapas medidas.

### 13.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H + montagem | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 1 % | 1 % | 7 % | 7 % | 83 % | 1 % | 132 ms |
| mushroom 0,1 | 0 % | 0 % | 4 % | 8 % | 86 % | 1 % | 306 ms |
| accidents 0,4 | 62 % | 2 % | 26 % | 1 % | 8 % | 0 % | 137 ms |
| T10I4D100K 0,002 | 42 % | 5 % | 28 % | 1 % | 18 % | 7 % | 21,6 ms |
| retail 0,002 | 52 % | 7 % | 26 % | 0 % | 5 % | 9 % | 18,0 ms |
| kosarak 0,002 | 78 % | 2 % | 12 % | 1 % | 7 % | 1 % | 194 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 14. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 1,1–8,1 ms por execução, a maior parte nas configurações pequenas |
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
| chess | 0,8 | 0,939 (15 %) | 0,046 (1 %) | 0,286 (4 %) | 0,293 (5 %) | 1,74 (27 %) | 3,11 (48 %) | 6,41 |
| chess | 0,7 | 0,963 (3 %) | 0,046 (0 %) | 0,380 (1 %) | 0,455 (1 %) | 10,2 (33 %) | 18,0 (59 %) | 30,5 |
| chess | 0,6 | 0,924 (1 %) | 0,045 (0 %) | 0,689 (0 %) | 0,970 (1 %) | 48,0 (31 %) | 104 (67 %) | 154 |
| chess | 0,5 | 0,948 (0 %) | 0,046 (0 %) | 0,807 (0 %) | 1,06 (0 %) | 236 (26 %) | 657 (73 %) | 900 |
| mushroom | 0,3 | 1,27 (29 %) | 0,074 (2 %) | 0,677 (15 %) | 0,700 (16 %) | 0,413 (9 %) | 1,25 (28 %) | 4,43 |
| mushroom | 0,2 | 1,26 (4 %) | 0,075 (0 %) | 0,907 (3 %) | 1,19 (4 %) | 4,46 (15 %) | 21,2 (72 %) | 29,5 |
| mushroom | 0,1 | 1,20 (0 %) | 0,075 (0 %) | 0,990 (0 %) | 1,66 (1 %) | 45,8 (14 %) | 268 (84 %) | 318 |
| mushroom | 0,05 | 1,24 (0 %) | 0,074 (0 %) | 0,966 (0 %) | 2,35 (0 %) | 248 (11 %) | 2.012 (89 %) | 2.270 |
| accidents | 0,8 | 80,7 (63 %) | 4,48 (3 %) | 30,5 (24 %) | 13,1 (10 %) | 0,054 (0 %) | 0,428 (0 %) | 129 |
| accidents | 0,6 | 80,7 (46 %) | 4,51 (3 %) | 52,8 (30 %) | 32,4 (19 %) | 3,16 (2 %) | 0,922 (1 %) | 175 |
| accidents | 0,4 | 81,3 (26 %) | 4,51 (1 %) | 72,7 (24 %) | 78,8 (26 %) | 58,2 (19 %) | 10,6 (3 %) | 307 |
| accidents | 0,3 | 81,9 (18 %) | 4,47 (1 %) | 74,0 (16 %) | 103 (22 %) | 145 (31 %) | 56,8 (12 %) | 463 |
| T10I4D100K | 0,01 | 8,45 (12 %) | 0,424 (1 %) | 7,90 (12 %) | 28,8 (43 %) | 22,0 (33 %) | 0,177 (0 %) | 67,7 |
| T10I4D100K | 0,005 | 8,66 (9 %) | 0,417 (0 %) | 8,13 (8 %) | 50,6 (50 %) | 32,9 (33 %) | 0,321 (0 %) | 101 |
| T10I4D100K | 0,002 | 8,36 (7 %) | 0,406 (0 %) | 8,40 (7 %) | 52,0 (42 %) | 51,8 (42 %) | 3,36 (3 %) | 124 |
| T10I4D100K | 0,001 | 8,59 (6 %) | 0,407 (0 %) | 8,09 (6 %) | 51,8 (36 %) | 67,8 (47 %) | 7,04 (5 %) | 144 |
| retail | 0,01 | 9,64 (57 %) | 0,395 (2 %) | 3,33 (20 %) | 2,42 (14 %) | 0,811 (5 %) | 0,381 (2 %) | 16,8 |
| retail | 0,005 | 9,54 (38 %) | 0,391 (2 %) | 4,00 (16 %) | 6,75 (27 %) | 3,86 (16 %) | 0,187 (1 %) | 24,9 |
| retail | 0,002 | 9,66 (17 %) | 0,384 (1 %) | 5,98 (11 %) | 21,8 (39 %) | 17,6 (31 %) | 0,722 (1 %) | 56,6 |
| retail | 0,001 | 9,76 (13 %) | 0,389 (1 %) | 7,09 (9 %) | 24,7 (33 %) | 32,0 (42 %) | 1,72 (2 %) | 75,5 |
| kosarak | 0,01 | 155 (62 %) | 4,32 (2 %) | 35,0 (14 %) | 35,9 (14 %) | 18,7 (7 %) | 0,190 (0 %) | 249 |
| kosarak | 0,005 | 152 (41 %) | 4,28 (1 %) | 41,7 (11 %) | 77,5 (21 %) | 94,8 (26 %) | 0,490 (0 %) | 371 |
| kosarak | 0,002 | 152 (19 %) | 4,37 (1 %) | 55,4 (7 %) | 184 (23 %) | 390 (49 %) | 12,7 (2 %) | 799 |
| kosarak | 0,001 | 153 (7 %) | 4,33 (0 %) | 64,9 (3 %) | 308 (14 %) | 1.149 (54 %) | 460 (22 %) | 2.138 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,293 | 2,06 | 0,1× | 1,72 | 0,021 | 0,017 | 0,037 | 0,035 | 0,016 | 0,021 | 0,194 | 83 % | 0,9× |
| chess | 0,7 | 2,2 k | 0,455 | 2,28 | 0,2× | 1,92 | 0,021 | 0,016 | 0,038 | 0,036 | 0,016 | 0,021 | 0,196 | 84 % | 1,3× |
| chess | 0,6 | 10,8 k | 0,970 | 2,44 | 0,4× | 2,03 | 0,022 | 0,016 | 0,041 | 0,036 | 0,016 | 0,021 | 0,253 | 83 % | 2,4× |
| chess | 0,5 | 15,7 k | 1,06 | 2,52 | 0,4× | 2,11 | 0,023 | 0,016 | 0,041 | 0,035 | 0,019 | 0,021 | 0,256 | 84 % | 2,6× |
| mushroom | 0,3 | 1,9 k | 0,700 | 2,98 | 0,2× | 2,62 | 0,022 | 0,016 | 0,037 | 0,037 | 0,018 | 0,021 | 0,204 | 88 % | 1,9× |
| mushroom | 0,2 | 6,5 k | 1,19 | 2,12 | 0,6× | 1,70 | 0,020 | 0,016 | 0,038 | 0,036 | 0,017 | 0,021 | 0,263 | 80 % | 2,8× |
| mushroom | 0,1 | 14,3 k | 1,66 | 3,29 | 0,5× | 2,85 | 0,022 | 0,017 | 0,040 | 0,036 | 0,016 | 0,021 | 0,266 | 87 % | 3,8× |
| mushroom | 0,05 | 22,3 k | 2,35 | 3,31 | 0,7× | 2,89 | 0,022 | 0,017 | 0,039 | 0,038 | 0,017 | 0,021 | 0,265 | 87 % | 5,6× |
| accidents | 0,8 | 608 | 13,1 | 4,01 | 3,3× | 3,60 | 0,025 | 0,019 | 0,043 | 0,084 | 0,017 | 0,016 | 0,203 | 90 % | 32× |
| accidents | 0,6 | 41,6 k | 32,4 | 5,86 | 5,5× | 5,36 | 0,035 | 0,019 | 0,042 | 0,085 | 0,019 | 0,017 | 0,280 | 91 % | 65× |
| accidents | 0,4 | 409,7 k | 78,8 | 6,72 | 12× | 6,16 | 0,062 | 0,019 | 0,064 | 0,084 | 0,028 | 0,023 | 0,286 | 92 % | 140× |
| accidents | 0,3 | 528,0 k | 103 | 6,43 | 16× | 5,88 | 0,066 | 0,018 | 0,069 | 0,081 | 0,025 | 0,023 | 0,281 | 91 % | 188× |
| T10I4D100K | 0,01 | 515,1 k | 28,8 | 2,29 | 13× | 1,74 | 0,021 | 0,017 | 0,072 | 0,052 | 0,025 | 0,021 | 0,344 | 76 % | 52× |
| T10I4D100K | 0,005 | 646,1 k | 50,6 | 2,34 | 22× | 1,76 | 0,021 | 0,017 | 0,082 | 0,050 | 0,027 | 0,024 | 0,362 | 75 % | 88× |
| T10I4D100K | 0,002 | 703,4 k | 52,0 | 2,43 | 21× | 1,84 | 0,019 | 0,018 | 0,086 | 0,056 | 0,027 | 0,024 | 0,355 | 76 % | 87× |
| T10I4D100K | 0,001 | 711,0 k | 51,8 | 1,44 | 36× | 0,856 | 0,021 | 0,017 | 0,084 | 0,056 | 0,026 | 0,024 | 0,354 | 60 % | 89× |
| retail | 0,01 | 31,0 k | 2,42 | 2,23 | 1,1× | 1,82 | 0,020 | 0,017 | 0,036 | 0,049 | 0,016 | 0,015 | 0,254 | 81 % | 5,9× |
| retail | 0,005 | 106,3 k | 6,75 | 2,28 | 3,0× | 1,84 | 0,019 | 0,018 | 0,044 | 0,049 | 0,017 | 0,015 | 0,259 | 81 % | 15× |
| retail | 0,002 | 292,5 k | 21,8 | 2,36 | 9,2× | 1,90 | 0,020 | 0,018 | 0,054 | 0,050 | 0,019 | 0,018 | 0,271 | 81 % | 48× |
| retail | 0,001 | 433,4 k | 24,7 | 2,33 | 11× | 1,85 | 0,021 | 0,017 | 0,070 | 0,055 | 0,023 | 0,021 | 0,277 | 80 % | 52× |
| kosarak | 0,01 | 294,5 k | 35,9 | 3,42 | 10× | 2,77 | 0,031 | 0,020 | 0,061 | 0,183 | 0,024 | 0,021 | 0,289 | 81 % | 55× |
| kosarak | 0,005 | 857,7 k | 77,5 | 3,68 | 21× | 2,94 | 0,032 | 0,021 | 0,112 | 0,189 | 0,037 | 0,033 | 0,304 | 80 % | 105× |
| kosarak | 0,002 | 1,99 M | 184 | 5,04 | 36× | 4,08 | 0,030 | 0,020 | 0,252 | 0,179 | 0,068 | 0,057 | 0,358 | 81 % | 190× |
| kosarak | 0,001 | 2,90 M | 308 | 5,55 | 55× | 4,22 | 0,032 | 0,020 | 0,414 | 0,180 | 0,104 | 0,108 | 0,463 | 76 % | 231× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,74 | 7,54 | 0,2× | 2,38 | 0,7× | 3,2× | 1 | 1 | 4,4 | 9,29 | 50 |
| chess | 0,7 | 48,7 k | 10,2 | 27,9 | 0,4× | 3,15 | 3,2× | 8,9× | 1 | 1 | 4,2 | 2,68 | 243 |
| chess | 0,6 | 254,9 k | 48,0 | 126 | 0,4× | 6,13 | 7,8× | 21× | 1 | 1 | 6,0 | 1,31 | 1.043 |
| chess | 0,5 | 1,27 M | 236 | 469 | 0,5× | 18,0 | 13× | 26× | 1 | 1 | 5,4 | 1,09 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,413 | 1,81 | 0,2× | 1,74 | 0,2× | 1,0× | 1 | 1 | 5,1 | 26,98 | 23 |
| mushroom | 0,2 | 53,6 k | 4,46 | 6,96 | 0,6× | 4,90 | 0,9× | 1,4× | 1 | 1 | 9,3 | 30,73 | 71 |
| mushroom | 0,1 | 574,4 k | 45,8 | 23,1 | 2,0× | 8,81 | 5,2× | 2,6× | 1 | 1 | 6,2 | 8,70 | 473 |
| mushroom | 0,05 | 3,76 M | 248 | 257 | 1,0× | 23,2 | 11× | 11× | 2 | 2 | 10,7 | 2,88 | 5.066 |
| accidents | 0,8 | 149 | 0,054 | 1,27 | 0,04× | 1,27 | 0,04× | 1,0× | 1 | 1 | 2,2 | 49,85 | 5 |
| accidents | 0,6 | 2,1 k | 3,16 | 4,08 | 0,8× | 7,74 | 0,4× | 0,5× | 1 | 1 | 3,6 | 39,81 | 52 |
| accidents | 0,4 | 32,5 k | 58,2 | 23,4 | 2,5× | 26,5 | 2,2× | 0,9× | 1 | 1 | 2,1 | 16,74 | 685 |
| accidents | 0,3 | 149,5 k | 145 | 99,7 | 1,5× | 53,2 | 2,7× | 1,9× | 1 | 1 | 3,4 | 10,79 | 2.917 |
| T10I4D100K | 0,01 | 385 | 22,0 | 1,24 | 18× | 1,93 | 11× | 0,6× | 1 | 1 | 2,4 | 1,66 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 32,9 | 1,30 | 25× | 1,68 | 20× | 0,8× | 1 | 1 | 3,0 | 1,48 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 51,8 | 3,42 | 15× | 2,94 | 18× | 1,2× | 1 | 1 | 10,2 | 1,61 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 67,8 | 3,69 | 18× | 3,21 | 21× | 1,2× | 1 | 1 | 7,6 | 1,41 | 1.054 |
| retail | 0,01 | 159 | 0,811 | 1,17 | 0,7× | 1,31 | 0,6× | 0,9× | 1 | 1 | 2,0 | 7,28 | 17 |
| retail | 0,005 | 580 | 3,86 | 1,34 | 2,9× | 1,40 | 2,8× | 1,0× | 1 | 1 | 1,8 | 2,82 | 86 |
| retail | 0,002 | 2,7 k | 17,6 | 1,46 | 12× | 1,82 | 9,7× | 0,8× | 1 | 1 | 3,7 | 1,84 | 403 |
| retail | 0,001 | 7,6 k | 32,0 | 1,85 | 17× | 2,37 | 13× | 0,8× | 1 | 1 | 6,3 | 1,59 | 1.096 |
| kosarak | 0,01 | 383 | 18,7 | 3,57 | 5,2× | 5,68 | 3,3× | 0,6× | 1 | 1 | 2,6 | 11,59 | 39 |
| kosarak | 0,005 | 1,6 k | 94,8 | 5,03 | 19× | 6,88 | 14× | 0,7× | 1 | 1 | 1,9 | 3,08 | 126 |
| kosarak | 0,002 | 39,5 k | 390 | 38,7 | 10× | 15,2 | 26× | 2,5× | 1 | 1 | 16,1 | 1,61 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.149 | 528 | 2,2× | 27,5 | 42× | 19× | 1 | 1 | 132,0 | 1,01 | 21.462 |
