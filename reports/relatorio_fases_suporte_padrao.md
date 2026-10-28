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
| Contagem de suporte | histograma por bloco em memória compartilhada | 3,8× | 17× | 129× | 17× |
| Pré-processamento | scans + ordenação segmentada | 1,3× | 19× | 46× | 12× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,4× | 9,5× | 72× | 6,0× |
| Mineração | fila global dinâmica + blocos persistentes | 0,09× | 7,4× | 42× | 5,0× |
| **Núcleo** (as 4 fases acima) | — | **0,6×** | **9,6×** | **45×** | **8,5×** |
| Núcleo + transferências | — | 0,6× | 6,1× | 31× | 6,4× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,7×** | **2,0×** | **8,1×** | **2,3×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,26 s para 0,29 s (15×)**, e o tempo total cai de **7,19 s para 2,91 s (2,5×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,058 ms a 1.138 ms e o tempo total sequencial de 5,14 ms a 1.947 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 6,6×–73× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,4×–0,9×) nas 7 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 20 das 24 configurações. Perde nas 4 em que a mineração sequencial inteira leva no máximo 4,41 ms (mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6). A fila dinâmica só faz diferença onde há carga grande e desigual: até 26× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 10 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,5–7,2 ms (seção 11).
- **Ponta a ponta:** 0,7×–8,1×. A GPU fica mais lenta que a CPU em 3 configurações (chess 0,8, mushroom 0,3, mushroom 0,2), todas com tempo sequencial total de no máximo 19 ms.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 133–176 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,6) | 0,981 (1 %) | 0,045 (0 %) | 0,713 (1 %) | 0,967 (1 %) | 47,9 (47 %) | 51,7 (51 %) | 102 |
| mushroom (0,1) | 1,32 (1 %) | 0,074 (0 %) | 0,995 (1 %) | 1,67 (1 %) | 48,6 (27 %) | 129 (71 %) | 182 |
| accidents (0,4) | 88,5 (28 %) | 4,49 (1 %) | 75,5 (24 %) | 76,7 (25 %) | 59,4 (19 %) | 6,42 (2 %) | 312 |
| T10I4D100K (0,002) | 8,72 (7 %) | 0,401 (0 %) | 8,20 (7 %) | 50,8 (41 %) | 53,2 (43 %) | 1,48 (1 %) | 123 |
| retail (0,002) | 9,57 (17 %) | 0,381 (1 %) | 5,77 (10 %) | 21,5 (39 %) | 17,9 (32 %) | 0,350 (1 %) | 55,3 |
| kosarak (0,002) | 153 (20 %) | 4,22 (1 %) | 56,1 (7 %) | 177 (23 %) | 377 (49 %) | 6,46 (1 %) | 776 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–58 % do total.
- **Construção:** 0 %–48 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–64 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–79 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 1,03–1,32 ms em chess e mushroom, 8,93–9,70 ms em T10I4D100K e retail, 88 ms em accidents e 155 ms em kosarak.

**Ideias de melhoria:** nenhuma implementada; a leitura é idêntica nas três versões. Ela chega a 64 % do tempo sequencial e a uma fração ainda maior do tempo da GPU (seção 14). Opções futuras: parsing paralelo com os 12 núcleos (ganho ideal ~12×) ou parsing na GPU com um scan sobre os separadores.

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
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,47 | 1,89 | 0,036 | 53× | 124× |
| T10I4D100K | 1,01 M | 0,407 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,381 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,21 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,122 ms, muito mais que o kernel, e o speedup da fase vai de 3,8× a 129× (média geométrica 17×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,301 / 0,829 | 0,231 / 0,236 | 1,3× / 3,5× |
| mushroom | 0,3 / 0,05 | 0,735 / 0,966 | 0,226 / 0,235 | 3,2× / 4,1× |
| accidents | 0,8 / 0,3 | 30,6 / 76,7 | 1,37 / 1,66 | 22× / 46× |
| T10I4D100K | 0,01 / 0,001 | 7,98 / 8,52 | 0,343 / 0,344 | 23× / 25× |
| retail | 0,01 / 0,001 | 3,20 / 7,03 | 0,315 / 0,368 | 10× / 19× |
| kosarak | 0,01 / 0,001 | 34,0 / 65,1 | 1,83 / 2,13 | 19× / 31× |

Faixa: 1,3×–46×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,092 | 5,3 GB/s |
| mushroom | 0,8 MB | 0,119 | 6,6 GB/s |
| accidents | 47,4 MB | 2,61 | 18,2 GB/s |
| T10I4D100K | 4,4 MB | 0,287 | 15,5 GB/s |
| retail | 4,0 MB | 0,260 | 15,3 GB/s |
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
| chess | 0,8 | 720 | 0,295 | 0,823 | 0,4× | 0,612 | 0,015 | 0,015 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,111 | 74 % | 1,4× |
| chess | 0,5 | 15,7 k | 1,07 | 1,22 | 0,9× | 0,984 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0045 | 0,136 | 80 % | 4,4× |
| mushroom | 0,3 | 1,9 k | 0,707 | 1,68 | 0,4× | 1,46 | 0,015 | 0,015 | 0,029 | 0,032 | 0,0060 | 0,0051 | 0,117 | 87 % | 3,3× |
| mushroom | 0,05 | 22,3 k | 2,35 | 1,88 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,140 | 87 % | 9,9× |
| accidents | 0,8 | 608 | 12,9 | 2,64 | 4,9× | 2,36 | 0,019 | 0,018 | 0,030 | 0,080 | 0,0070 | 0,0070 | 0,115 | 90 % | 47× |
| accidents | 0,3 | 528,0 k | 97,2 | 5,06 | 19× | 4,66 | 0,059 | 0,017 | 0,059 | 0,076 | 0,014 | 0,012 | 0,162 | 92 % | 242× |
| T10I4D100K | 0,01 | 515,1 k | 28,1 | 1,08 | 26× | 0,689 | 0,014 | 0,016 | 0,061 | 0,046 | 0,013 | 0,012 | 0,227 | 64 % | 72× |
| T10I4D100K | 0,001 | 711,0 k | 50,5 | 1,13 | 44× | 0,707 | 0,014 | 0,016 | 0,076 | 0,046 | 0,017 | 0,014 | 0,241 | 62 % | 118× |
| retail | 0,01 | 31,0 k | 2,32 | 1,01 | 2,3× | 0,755 | 0,014 | 0,016 | 0,029 | 0,044 | 0,0061 | 0,0054 | 0,140 | 75 % | 9,0× |
| retail | 0,001 | 433,4 k | 25,5 | 1,16 | 22× | 0,833 | 0,014 | 0,017 | 0,060 | 0,044 | 0,012 | 0,011 | 0,164 | 72 % | 78× |
| kosarak | 0,01 | 294,5 k | 34,2 | 3,07 | 11× | 2,62 | 0,024 | 0,020 | 0,049 | 0,171 | 0,013 | 0,011 | 0,165 | 85 % | 75× |
| kosarak | 0,001 | 2,90 M | 304 | 4,19 | 73× | 3,02 | 0,025 | 0,020 | 0,408 | 0,175 | 0,093 | 0,097 | 0,346 | 72 % | 260× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 6,6×–73× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 11× com 294,5 k nós a 73× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,4×–7,3×. A GPU perde em 7 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1): a construção sequencial leva 0,295–1,67 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–93 % do tempo da fase. Sem ela, o resto seria 1,4×–260× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,097 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 190× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 7 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,058 ms a 1.138 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,79 | 6,86 | **0,3×** | 4,4 |
| chess | 0,5 | 1,27 M | 238 | 457 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,423 | 1,24 | **0,3×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 256 | 239 | 1,1× | 10,7 |
| accidents | 0,8 | 149 | 0,058 | 0,678 | **0,09×** | 2,2 |
| accidents | 0,3 | 149,5 k | 149 | 97,1 | 1,5× | 3,4 |
| T10I4D100K | 0,01 | 385 | 21,5 | 1,01 | 21× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 69,3 | 2,96 | 23× | 7,5 |
| retail | 0,01 | 159 | 0,772 | 0,580 | 1,3× | 2,0 |
| retail | 0,001 | 7,6 k | 32,5 | 1,25 | 26× | 6,1 |
| kosarak | 0,01 | 383 | 18,6 | 2,95 | 6,3× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.138 | 522 | 2,2× | 134,5 |

A estática é **mais lenta que a CPU em 8 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 1,3× a 28×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 134).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,6 | 34 | 131 | 21,9 | 2 % |
| mushroom | 0,1 | 56 | 21,4 | 3,47 | 4 % |
| accidents | 0,4 | 30 | 19,7 | 9,30 | 6 % |
| T10I4D100K | 0,002 | 741 | 2,05 | 0,202 | 28 % |
| retail | 0,002 | 956 | 0,175 | 0,049 | 100 % |
| kosarak | 0,002 | 568 | 37,3 | 2,26 | 13 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 1,79 | 6,86 | 1,75 | 1,0× | 3,9× | 4,4 → 9,26 | 50 |
| chess | 0,5 | 238 | 457 | 17,3 | 14× | 26× | 5,4 → 1,08 | 4.190 |
| mushroom | 0,3 | 0,423 | 1,24 | 1,13 | 0,4× | 1,1× | 5,1 → 26,86 | 23 |
| mushroom | 0,05 | 256 | 239 | 22,0 | 12× | 11× | 10,7 → 2,76 | 5.066 |
| accidents | 0,8 | 0,058 | 0,678 | 0,676 | 0,09× | 1,0× | 2,2 → 49,85 | 5 |
| accidents | 0,3 | 149 | 97,1 | 53,0 | 2,8× | 1,8× | 3,4 → 11,22 | 2.917 |
| T10I4D100K | 0,01 | 21,5 | 1,01 | 1,28 | 17× | 0,8× | 2,4 → 1,65 | 1 |
| T10I4D100K | 0,001 | 69,3 | 2,96 | 2,58 | 27× | 1,1× | 7,5 → 1,43 | 1.054 |
| retail | 0,01 | 0,772 | 0,580 | 0,709 | 1,1× | 0,8× | 2,0 → 7,16 | 17 |
| retail | 0,001 | 32,5 | 1,25 | 1,76 | 18× | 0,7× | 6,1 → 1,63 | 1.096 |
| kosarak | 0,01 | 18,6 | 2,95 | 5,05 | 3,7× | 0,6× | 2,7 → 11,71 | 39 |
| kosarak | 0,001 | 1.138 | 522 | 26,8 | 42× | 19× | 134,5 → 1,01 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 20 das 24 configurações (0,09×–42×, média geométrica 5,0×) e 0,5×–26× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6): a mineração sequencial leva 0,058–4,41 ms e a dinâmica 0,676–6,83 ms, dos quais 0,533–4,40 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 10 configurações (accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–0,8×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 26×, kosarak 0,001 19× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 50): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,6 | 2 % | 74 % |
| mushroom | 0,1 | 4 % | 11 % |
| accidents | 0,4 | 6 % | 5 % |
| T10I4D100K | 0,002 | 28 % | 63 % |
| retail | 0,002 | 100 % | 57 % |
| kosarak | 0,002 | 13 % | 64 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 127 | 7,46 | **5,03** | 5,58 | 26,6 | 126 | 128 | 25× | 1,1× |
| mushroom | 0,1 | 22,0 | 2,23 | **2,21** | 8,14 | 12,3 | 22,9 | 22,8 | 9,9× | 3,7× |
| accidents | 0,4 | 21,5 | **25,5** | 25,5 | 25,5 | 25,8 | 26,4 | 26,7 | 0,8× | 1,0× |
| T10I4D100K | 0,002 | 2,81 | 2,08 | **1,91** | 2,20 | 3,52 | 3,51 | 3,31 | 1,5× | 1,2× |
| retail | 0,002 | 0,942 | **1,12** | 1,12 | 1,15 | 1,13 | 1,13 | 1,13 | 0,8× | 1,0× |
| kosarak | 0,002 | 40,4 | 14,6 | **14,5** | 15,0 | 14,6 | 28,3 | 41,7 | 2,8× | 1,0× |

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
| chess | 0,8 | 2,84 → 0,826 | 9,19 → 1,75 | 13,4 → 2,82 | 18,4 → 7,28 |
| chess | 0,5 | 3,70 → 1,30 | 36,7 → 17,3 | 42,0 → 18,8 | 866 → 286 |
| mushroom | 0,3 | 3,06 → 1,68 | 8,30 → 1,13 | 12,8 → 3,05 | 16,1 → 7,45 |
| mushroom | 0,05 | 3,49 → 2,02 | 32,4 → 22,0 | 37,4 → 24,2 | 2.267 → 873 |
| accidents | 0,8 | 5,21 → 2,63 | 7,48 → 0,676 | 15,4 → 4,72 | 104 → 95,8 |
| accidents | 0,3 | 7,84 → 5,07 | 90,0 → 53,0 | 101 → 59,7 | 259 → 173 |
| T10I4D100K | 0,01 | 2,90 → 1,07 | 9,42 → 1,28 | 13,3 → 2,72 | 25,1 → 14,0 |
| T10I4D100K | 0,001 | 3,10 → 1,13 | 13,3 → 2,58 | 17,4 → 4,07 | 38,2 → 17,5 |
| retail | 0,01 | 1,51 → 1,01 | 7,71 → 0,709 | 10,9 → 2,06 | 23,5 → 14,0 |
| retail | 0,001 | 2,12 → 1,16 | 11,6 → 1,76 | 15,5 → 3,31 | 30,7 → 15,8 |
| kosarak | 0,01 | 6,16 → 3,07 | 10,9 → 5,05 | 20,4 → 10,1 | 184 → 166 |
| kosarak | 0,001 | 8,23 → 4,20 | 54,1 → 26,8 | 65,3 → 33,3 | 702 → 384 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,5×–5,9× mais rápido (média geométrica 3,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,5–7,2 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 21,5 | 321 | 243 |
| mushroom | 0,05 | 3,76 M | 66,6 | 995 | 781 |
| accidents | 0,3 | 149,5 k | 2,34 | 30,2 | 23,8 |
| T10I4D100K | 0,001 | 27,5 k | 0,352 | 4,04 | 3,53 |
| retail | 0,001 | 7,6 k | 0,289 | 0,735 | 1,66 |
| kosarak | 0,001 | 759,4 k | 13,0 | 279 | 182 |

Com os suportes padrão, a maior saída tem 3,76 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,05: 995 de 1.257 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 7,28 | 0,671 | 0,733 |
| chess | 0,5 | 863 | 22,0 | 286 | 1,49 | 1,14 |
| mushroom | 0,3 | 26,7 | 18,7 | 7,45 | 0,615 | 0,964 |
| mushroom | 0,05 | 2.250 | 34,0 | 873 | 0,969 | -0,134 |
| accidents | 0,8 | 116 | 21,4 | 95,8 | 0,533 | 0,839 |
| accidents | 0,3 | 266 | 22,6 | 173 | 7,20 | 0,106 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 14,0 | 0,992 | 0,982 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 17,5 | 1,15 | 0,872 |
| retail | 0,01 | 33,2 | 18,3 | 14,0 | 0,638 | 0,964 |
| retail | 0,001 | 40,5 | 22,1 | 15,8 | 0,964 | 1,10 |
| kosarak | 0,01 | 192 | 21,6 | 166 | 3,10 | 0,855 |
| kosarak | 0,001 | 708 | 31,8 | 384 | 6,17 | 1,67 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,5–7,2 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é -0,1–3,0 ms. O tempo total da dinâmica caiu até 1.377 ms por execução (mediana 27 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 3.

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
| chess | 0,8 | 2,44 | 2,82 | 3,29 | 86,9 | Sequencial | 1,2× |
| chess | 0,7 | 11,1 | 3,77 | 10,5 | 92,2 | FP dinâmica | 2,8× |
| chess | 0,6 | 49,7 | 6,89 | 54,3 | 124 | FP dinâmica | 7,9× |
| chess | 0,5 | 240 | 18,8 | 368 | 301 | FP dinâmica | 16× |
| mushroom | 0,3 | 1,94 | 3,05 | 2,80 | 29,4 | Sequencial | 0,9× |
| mushroom | 0,2 | 6,53 | 6,58 | 11,5 | 35,5 | Sequencial | 1,7× |
| mushroom | 0,1 | 51,4 | 10,3 | 127 | 129 | FP dinâmica | 12× |
| mushroom | 0,05 | 260 | 24,2 | 1.253 | 731 | FP dinâmica | 30× |
| accidents | 0,8 | 48,0 | 4,72 | 37,5 | 40,7 | FP dinâmica | 7,9× |
| accidents | 0,6 | 94,1 | 12,6 | 64,0 | 68,4 | FP dinâmica | 5,1× |
| accidents | 0,4 | 216 | 33,2 | 90,0 | 92,7 | FP dinâmica | 2,7× |
| accidents | 0,3 | 327 | 59,7 | 122 | 124 | FP dinâmica | 2,0× |
| T10I4D100K | 0,01 | 58,0 | 2,72 | 12,1 | 17,6 | FP dinâmica | 4,4× |
| T10I4D100K | 0,005 | 89,6 | 3,00 | 15,0 | 21,3 | FP dinâmica | 5,0× |
| T10I4D100K | 0,002 | 113 | 3,69 | 19,8 | 26,4 | FP dinâmica | 5,3× |
| T10I4D100K | 0,001 | 129 | 4,07 | 25,5 | 30,5 | FP dinâmica | 6,3× |
| retail | 0,01 | 6,66 | 2,06 | 4,69 | 9,78 | FP dinâmica | 2,3× |
| retail | 0,005 | 15,3 | 2,21 | 6,44 | 11,3 | FP dinâmica | 2,9× |
| retail | 0,002 | 45,6 | 2,63 | 20,7 | 28,1 | FP dinâmica | 7,9× |
| retail | 0,001 | 65,4 | 3,31 | 80,6 | 81,8 | FP dinâmica | 24× |
| kosarak | 0,01 | 91,0 | 10,1 | 46,6 | 49,9 | FP dinâmica | 4,6× |
| kosarak | 0,005 | 218 | 11,9 | 59,9 | 65,1 | FP dinâmica | 5,0× |
| kosarak | 0,002 | 615 | 20,3 | 120 | 159 | FP dinâmica | 5,9× |
| kosarak | 0,001 | 1.511 | 33,3 | 528 | 839 | FP dinâmica | 16× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 6,30 | 7,28 | 7,18 | 93,0 | Sequencial |
| chess | 0,7 | 21,8 | 14,5 | 21,8 | 106 | FP dinâmica |
| chess | 0,6 | 102 | 54,0 | 113 | 185 | FP dinâmica |
| chess | 0,5 | 564 | 286 | 760 | 729 | FP dinâmica |
| mushroom | 0,3 | 5,14 | 7,45 | 6,03 | 32,9 | Sequencial |
| mushroom | 0,2 | 18,8 | 19,1 | 25,1 | 49,7 | Sequencial |
| mushroom | 0,1 | 182 | 128 | 288 | 281 | FP dinâmica |
| mushroom | 0,05 | 1.257 | 873 | 2.599 | 2.094 | FP dinâmica |
| accidents | 0,8 | 138 | 95,8 | 120 | 126 | FP dinâmica |
| accidents | 0,6 | 185 | 102 | 146 | 154 | FP dinâmica |
| accidents | 0,4 | 312 | 128 | 178 | 183 | FP dinâmica |
| accidents | 0,3 | 446 | 173 | 236 | 238 | FP dinâmica |
| T10I4D100K | 0,01 | 67,0 | 14,0 | 22,0 | 26,9 | FP dinâmica |
| T10I4D100K | 0,005 | 99,7 | 14,4 | 24,8 | 30,8 | FP dinâmica |
| T10I4D100K | 0,002 | 123 | 15,9 | 30,6 | 37,5 | FP dinâmica |
| T10I4D100K | 0,001 | 142 | 17,5 | 37,8 | 43,1 | FP dinâmica |
| retail | 0,01 | 17,7 | 14,0 | 15,3 | 19,7 | FP dinâmica |
| retail | 0,005 | 27,4 | 14,2 | 17,3 | 21,3 | FP dinâmica |
| retail | 0,002 | 55,3 | 14,7 | 31,2 | 38,8 | FP dinâmica |
| retail | 0,001 | 76,8 | 15,8 | 93,4 | 94,4 | FP dinâmica |
| kosarak | 0,01 | 247 | 166 | 197 | 202 | FP dinâmica |
| kosarak | 0,005 | 375 | 168 | 211 | 218 | FP dinâmica |
| kosarak | 0,002 | 776 | 183 | 283 | 324 | FP dinâmica |
| kosarak | 0,001 | 1.947 | 384 | 915 | 1.237 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 21 configurações: chess 0,7, chess 0,6, chess 0,5, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Sequencial** é a mais rápida em 3 configurações: chess 0,8, mushroom 0,3, mushroom 0,2.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 23 das 24 configurações (até 30×) e mais lento em 1 (até 1,1× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 1,2×–16×; mushroom 0,9×–30×; accidents 2,0×–7,9×; T10I4D100K 4,4×–6,3×; retail 2,3×–24×; kosarak 4,6×–16×.

**Leitura (tempo total).** Sequencial vence em 3; FP dinâmica vence em 21.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 6,30 | 3,06 | 7,36 | 7,28 | 0,9× | 0,4× | 1,0× |
| chess | 0,7 | 21,8 | 5,42 | 26,3 | 14,5 | 1,5× | 0,4× | 1,8× |
| chess | 0,6 | 102 | 13,1 | 79,8 | 54,0 | 1,9× | 0,2× | 1,5× |
| chess | 0,5 | 564 | 44,2 | 399 | 286 | 2,0× | 0,2× | 1,4× |
| mushroom | 0,3 | 5,14 | 4,80 | 6,72 | 7,45 | 0,7× | 0,6× | 0,9× |
| mushroom | 0,2 | 18,8 | 7,09 | 21,6 | 19,1 | 1,0× | 0,4× | 1,1× |
| mushroom | 0,1 | 182 | 18,1 | 177 | 128 | 1,4× | 0,1× | 1,4× |
| mushroom | 0,05 | 1.257 | 82,5 | 1.131 | 873 | 1,4× | 0,09× | 1,3× |
| accidents | 0,8 | 138 | 249 | 134 | 95,8 | 1,4× | 2,6× | 1,4× |
| accidents | 0,6 | 185 | 303 | 152 | 102 | 1,8× | 3,0× | 1,5× |
| accidents | 0,4 | 312 | 393 | 230 | 128 | 2,4× | 3,1× | 1,8× |
| accidents | 0,3 | 446 | 445 | 271 | 173 | 2,6× | 2,6× | 1,6× |
| T10I4D100K | 0,01 | 67,0 | 57,5 | 56,6 | 14,0 | 4,8× | 4,1× | 4,1× |
| T10I4D100K | 0,005 | 99,7 | 73,2 | 76,1 | 14,4 | 6,9× | 5,1× | 5,3× |
| T10I4D100K | 0,002 | 123 | 89,7 | 80,1 | 15,9 | 7,7× | 5,6× | 5,0× |
| T10I4D100K | 0,001 | 142 | 107 | 88,4 | 17,5 | 8,1× | 6,1× | 5,1× |
| retail | 0,01 | 17,7 | 37,9 | 19,2 | 14,0 | 1,3× | 2,7× | 1,4× |
| retail | 0,005 | 27,4 | 42,7 | 30,3 | 14,2 | 1,9× | 3,0× | 2,1× |
| retail | 0,002 | 55,3 | 58,7 | 37,6 | 14,7 | 3,8× | 4,0× | 2,6× |
| retail | 0,001 | 76,8 | 77,8 | 51,7 | 15,8 | 4,9× | 4,9× | 3,3× |
| kosarak | 0,01 | 247 | 422 | 226 | 166 | 1,5× | 2,5× | 1,4× |
| kosarak | 0,005 | 375 | 527 | 268 | 168 | 2,2× | 3,1× | 1,6× |
| kosarak | 0,002 | 776 | 966 | 391 | 183 | 4,2× | 5,3× | 2,1× |
| kosarak | 0,001 | 1.947 | 1.602 | 842 | 384 | 5,1× | 4,2× | 2,2× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 0,7× | 2,0× | 8,1× | 2,3× | 3 de 24 |
| Borgelt | 0,09× | 2,8× | 6,1× | 1,5× | 8 de 24 |
| OpenMP | 0,9× | 1,6× | 5,3× | 1,9× | 1 de 24 |

A CPU mais rápida em cada configuração: Sequencial em 2; Borgelt em 9; OpenMP em 13.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 2,44 | 2,44 | 2,82 | 1,0× | 0,9× |
| chess | 0,7 | 11,1 | 12,7 | 3,77 | 0,9× | 3,4× |
| chess | 0,6 | 49,7 | 22,5 | 6,89 | 2,2× | 3,3× |
| chess | 0,5 | 240 | 70,7 | 18,8 | 3,4× | 3,7× |
| mushroom | 0,3 | 1,94 | 2,57 | 3,05 | 0,8× | 0,8× |
| mushroom | 0,2 | 6,53 | 5,60 | 6,58 | 1,2× | 0,9× |
| mushroom | 0,1 | 51,4 | 43,4 | 10,3 | 1,2× | 4,2× |
| mushroom | 0,05 | 260 | 128 | 24,2 | 2,0× | 5,3× |
| accidents | 0,8 | 48,0 | 35,2 | 4,72 | 1,4× | 7,5× |
| accidents | 0,6 | 94,1 | 61,3 | 12,6 | 1,5× | 4,9× |
| accidents | 0,4 | 216 | 131 | 33,2 | 1,7× | 3,9× |
| accidents | 0,3 | 327 | 148 | 59,7 | 2,2× | 2,5× |
| T10I4D100K | 0,01 | 58,0 | 42,9 | 2,72 | 1,4× | 16× |
| T10I4D100K | 0,005 | 89,6 | 62,6 | 3,00 | 1,4× | 21× |
| T10I4D100K | 0,002 | 113 | 67,2 | 3,69 | 1,7× | 18× |
| T10I4D100K | 0,001 | 129 | 70,5 | 4,07 | 1,8× | 17× |
| retail | 0,01 | 6,66 | 5,67 | 2,06 | 1,2× | 2,8× |
| retail | 0,005 | 15,3 | 17,7 | 2,21 | 0,9× | 8,0× |
| retail | 0,002 | 45,6 | 27,1 | 2,63 | 1,7× | 10× |
| retail | 0,001 | 65,4 | 40,6 | 3,31 | 1,6× | 12× |
| kosarak | 0,01 | 91,0 | 69,1 | 10,1 | 1,3× | 6,9× |
| kosarak | 0,005 | 218 | 114 | 11,9 | 1,9× | 9,6× |
| kosarak | 0,002 | 615 | 220 | 20,3 | 2,8× | 11× |
| kosarak | 0,001 | 1.511 | 424 | 33,3 | 3,6× | 13× |

No núcleo, a GPU dinâmica fica 0,8×–21× em relação ao OpenMP (média geométrica 5,5×); o OpenMP sozinho fica 1,6× mais rápido que o sequencial (média geométrica).

**Escalabilidade do OpenMP** (mineração, suporte intermediário, speedup sobre 1 thread; figura `fig_i_threads.png`):

| Dataset | minsup | 1 thr. | 2 thr. | 4 thr. | 8 thr. | 12 thr. | 24 thr. | carga média da máquina |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,6 | 1,0× | 1,6× | 2,7× | 3,4× | 3,4× | 2,9× | 0,9 |
| mushroom | 0,1 | 1,0× | 1,5× | 2,2× | 2,6× | 2,6× | 2,1× | 0,9 |
| accidents | 0,4 | 1,0× | 1,9× | 3,6× | 6,3× | 7,7× | 3,7× | 0,9 |
| T10I4D100K | 0,002 | 1,0× | 1,9× | 3,4× | 6,2× | 7,9× | 11× | 0,9 |
| retail | 0,002 | 1,0× | 1,8× | 3,1× | 5,3× | 6,0× | 2,2× | 1,0 |
| kosarak | 0,002 | 1,0× | 2,0× | 3,9× | 7,4× | 10× | 16× | 1,0 |

---

## 14. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 14.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,8 | 4,1× | 1,3× | 0,4× | 1,0× | 2,44 → 2,82 | **0,9×** | 0,8× | 6,30 → 7,28 | **0,9×** | 1,6× |
| chess | 0,7 | 3,9× | 1,7× | 0,5× | 4,0× | 11,1 → 3,77 | **2,9×** | 2,3× | 21,8 → 14,5 | **1,5×** | 2,1× |
| chess | 0,6 | 4,0× | 3,1× | 0,8× | 8,8× | 49,7 → 6,89 | **7,2×** | 4,3× | 102 → 54,0 | **1,9×** | 1,9× |
| chess | 0,5 | 3,8× | 3,5× | 0,8× | 14× | 240 → 18,8 | **13×** | 5,9× | 564 → 286 | **2,0×** | 1,8× |
| mushroom | 0,3 | 6,0× | 3,2× | 0,4× | 0,4× | 1,94 → 3,05 | **0,6×** | 0,6× | 5,14 → 7,45 | **0,7×** | 1,6× |
| mushroom | 0,2 | 5,8× | 3,9× | 0,6× | 1,0× | 6,53 → 6,58 | **1,0×** | 0,9× | 18,8 → 19,1 | **1,0×** | 1,5× |
| mushroom | 0,1 | 6,1× | 4,3× | 0,8× | 6,0× | 51,4 → 10,3 | **5,0×** | 2,6× | 182 → 128 | **1,4×** | 1,4× |
| mushroom | 0,05 | 6,0× | 4,1× | 1,2× | 12× | 260 → 24,2 | **11×** | 2,9× | 1.257 → 873 | **1,4×** | 1,3× |
| accidents | 0,8 | 108× | 22× | 4,9× | 0,09× | 48,0 → 4,72 | **10×** | 6,4× | 138 → 95,8 | **1,4×** | 1,5× |
| accidents | 0,6 | 129× | 35× | 7,8× | 0,5× | 94,1 → 12,6 | **7,5×** | 6,2× | 185 → 102 | **1,8×** | 2,1× |
| accidents | 0,4 | 121× | 46× | 15× | 2,2× | 216 → 33,2 | **6,5×** | 6,0× | 312 → 128 | **2,4×** | 3,3× |
| accidents | 0,3 | 94× | 46× | 19× | 2,8× | 327 → 59,7 | **5,5×** | 5,1× | 446 → 173 | **2,6×** | 3,8× |
| T10I4D100K | 0,01 | 21× | 23× | 26× | 17× | 58,0 → 2,72 | **21×** | 18× | 67,0 → 14,0 | **4,8×** | 7,3× |
| T10I4D100K | 0,005 | 22× | 25× | 43× | 21× | 89,6 → 3,00 | **30×** | 26× | 99,7 → 14,4 | **6,9×** | 11× |
| T10I4D100K | 0,002 | 21× | 24× | 45× | 24× | 113 → 3,69 | **30×** | 26× | 123 → 15,9 | **7,7×** | 12× |
| T10I4D100K | 0,001 | 21× | 25× | 45× | 27× | 129 → 4,07 | **32×** | 27× | 142 → 17,5 | **8,1×** | 11× |
| retail | 0,01 | 13× | 10× | 2,3× | 1,1× | 6,66 → 2,06 | **3,2×** | 2,7× | 17,7 → 14,0 | **1,3×** | 1,6× |
| retail | 0,005 | 14× | 13× | 6,6× | 4,6× | 15,3 → 2,21 | **6,9×** | 5,8× | 27,4 → 14,2 | **1,9×** | 2,3× |
| retail | 0,002 | 13× | 16× | 19× | 16× | 45,6 → 2,63 | **17×** | 14× | 55,3 → 14,7 | **3,8×** | 5,6× |
| retail | 0,001 | 13× | 19× | 22× | 18× | 65,4 → 3,31 | **20×** | 17× | 76,8 → 15,8 | **4,9×** | 7,3× |
| kosarak | 0,01 | 37× | 19× | 11× | 3,7× | 91,0 → 10,1 | **9,0×** | 7,5× | 247 → 166 | **1,5×** | 1,6× |
| kosarak | 0,005 | 34× | 22× | 23× | 15× | 218 → 11,9 | **18×** | 16× | 375 → 168 | **2,2×** | 2,4× |
| kosarak | 0,002 | 39× | 29× | 48× | 26× | 615 → 20,3 | **30×** | 27× | 776 → 183 | **4,2×** | 4,9× |
| kosarak | 0,001 | 40× | 31× | 72× | 42× | 1.511 → 33,3 | **45×** | 31× | 1.947 → 384 | **5,1×** | 4,5× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 3,8× | 17× | 129× | 17× |
| Pré-processamento | 1,3× | 19× | 46× | 12× |
| Construção | 0,4× | 9,5× | 72× | 6,0× |
| Mineração | 0,09× | 7,4× | 42× | 5,0× |
| **Núcleo** | 0,6× | 9,6× | 45× | 8,5× |
| Núcleo + transferências | 0,6× | 6,1× | 31× | 6,4× |
| **Total ponta a ponta** | 0,7× | 2,0× | 8,1× | 2,3× |
| Teto de Amdahl (núcleo = 0) | 1,3× | 2,2× | 12× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,264 | 7,192 |
| GPU estática | 1,663 | 4,259 |
| **GPU dinâmica (final)** | 0,286 | 2,910 |
| Speedup final | **15×** | **2,5×** |

Do total somado da GPU dinâmica, 0,02 s (1 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 2 % | 0 % | 13 % | 8 % | 75 % | 2 % | 54,0 ms |
| mushroom 0,1 | 1 % | 0 % | 8 % | 8 % | 81 % | 2 % | 128 ms |
| accidents 0,4 | 66 % | 2 % | 26 % | 0 % | 4 % | 1 % | 128 ms |
| T10I4D100K 0,002 | 53 % | 2 % | 23 % | 2 % | 14 % | 6 % | 15,9 ms |
| retail 0,002 | 62 % | 2 % | 18 % | 2 % | 10 % | 6 % | 14,7 ms |
| kosarak 0,002 | 83 % | 1 % | 11 % | 0 % | 4 % | 1 % | 183 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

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

## 16. Comparação com o relatório de suportes reduzidos

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes padrão | Suportes reduzidos |
| --- | ---: | ---: |
| Contagem de suporte | 17× | 18× |
| Pré-processamento | 12× | 15× |
| Construção da FP-tree | 6,0× | 14× |
| Mineração | 5,0× | 16× |
| Núcleo | 8,5× | 17× |
| Ponta a ponta | 2,3× | 3,0× |
| Configurações em que a mineração dinâmica perde da CPU | 4 | 0 |
| Configurações em que a GPU perde ponta a ponta | 3 | 0 |

A diferença entre os dois relatórios é o tamanho do problema. Com suportes reduzidos, quase todas as configurações têm trabalho de sobra e a GPU vence em praticamente tudo. Com os suportes padrão, várias configurações são pequenas demais: a GPU ainda vence nos esparsos e onde há muitos itemsets, mas perde onde o problema inteiro leva poucos milissegundos, por causa de custos fixos (lançamentos, alocações, duas passadas). Um deles, a preparação da mineração, ficava fora das etapas medidas até a correção da seção 11; a correção vale para os dois conjuntos.

---

## 17. Reprodução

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
| `results/low_support/` | o mesmo para os suportes reduzidos (`FPG_SET=low`) |
| `results/pre_fix/` | medições anteriores à correção da preparação da mineração |

---

## Apêndice A — Tempo sequencial por fase (todas as configurações)

ms (% do total).

| Dataset | minsup | Leitura | Contagem | Pré-proc. | Construção | Mineração | Escrita | Total |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 1,07 (17 %) | 0,047 (1 %) | 0,301 (5 %) | 0,295 (5 %) | 1,79 (28 %) | 2,78 (44 %) | 6,30 |
| chess | 0,7 | 1,04 (5 %) | 0,046 (0 %) | 0,393 (2 %) | 0,457 (2 %) | 10,2 (47 %) | 9,39 (43 %) | 21,8 |
| chess | 0,6 | 0,981 (1 %) | 0,045 (0 %) | 0,713 (1 %) | 0,967 (1 %) | 47,9 (47 %) | 51,7 (51 %) | 102 |
| chess | 0,5 | 1,02 (0 %) | 0,046 (0 %) | 0,829 (0 %) | 1,07 (0 %) | 238 (42 %) | 321 (57 %) | 564 |
| mushroom | 0,3 | 1,31 (26 %) | 0,074 (1 %) | 0,735 (14 %) | 0,707 (14 %) | 0,423 (8 %) | 1,88 (37 %) | 5,14 |
| mushroom | 0,2 | 1,33 (7 %) | 0,072 (0 %) | 0,900 (5 %) | 1,15 (6 %) | 4,41 (23 %) | 11,0 (58 %) | 18,8 |
| mushroom | 0,1 | 1,32 (1 %) | 0,074 (0 %) | 0,995 (1 %) | 1,67 (1 %) | 48,6 (27 %) | 129 (71 %) | 182 |
| mushroom | 0,05 | 1,35 (0 %) | 0,074 (0 %) | 0,966 (0 %) | 2,35 (0 %) | 256 (20 %) | 995 (79 %) | 1.257 |
| accidents | 0,8 | 88,2 (64 %) | 4,46 (3 %) | 30,6 (22 %) | 12,9 (9 %) | 0,058 (0 %) | 1,59 (1 %) | 138 |
| accidents | 0,6 | 87,6 (47 %) | 4,46 (2 %) | 54,0 (29 %) | 32,4 (18 %) | 3,20 (2 %) | 1,74 (1 %) | 185 |
| accidents | 0,4 | 88,5 (28 %) | 4,49 (1 %) | 75,5 (24 %) | 76,7 (25 %) | 59,4 (19 %) | 6,42 (2 %) | 312 |
| accidents | 0,3 | 88,6 (20 %) | 4,47 (1 %) | 76,7 (17 %) | 97,2 (22 %) | 149 (33 %) | 30,2 (7 %) | 446 |
| T10I4D100K | 0,01 | 8,93 (13 %) | 0,407 (1 %) | 7,98 (12 %) | 28,1 (42 %) | 21,5 (32 %) | 0,212 (0 %) | 67,0 |
| T10I4D100K | 0,005 | 9,12 (9 %) | 0,420 (0 %) | 8,52 (9 %) | 48,0 (48 %) | 32,6 (33 %) | 0,281 (0 %) | 99,7 |
| T10I4D100K | 0,002 | 8,72 (7 %) | 0,401 (0 %) | 8,20 (7 %) | 50,8 (41 %) | 53,2 (43 %) | 1,48 (1 %) | 123 |
| T10I4D100K | 0,001 | 8,92 (6 %) | 0,406 (0 %) | 8,52 (6 %) | 50,5 (36 %) | 69,3 (49 %) | 4,04 (3 %) | 142 |
| retail | 0,01 | 9,58 (54 %) | 0,377 (2 %) | 3,20 (18 %) | 2,32 (13 %) | 0,772 (4 %) | 1,49 (8 %) | 17,7 |
| retail | 0,005 | 10,3 (38 %) | 0,408 (1 %) | 4,22 (15 %) | 6,94 (25 %) | 3,74 (14 %) | 1,54 (6 %) | 27,4 |
| retail | 0,002 | 9,57 (17 %) | 0,381 (1 %) | 5,77 (10 %) | 21,5 (39 %) | 17,9 (32 %) | 0,350 (1 %) | 55,3 |
| retail | 0,001 | 9,83 (13 %) | 0,381 (0 %) | 7,03 (9 %) | 25,5 (33 %) | 32,5 (42 %) | 0,735 (1 %) | 76,8 |
| kosarak | 0,01 | 155 (63 %) | 4,19 (2 %) | 34,0 (14 %) | 34,2 (14 %) | 18,6 (8 %) | 0,173 (0 %) | 247 |
| kosarak | 0,005 | 155 (41 %) | 4,19 (1 %) | 41,9 (11 %) | 76,1 (20 %) | 95,6 (25 %) | 0,359 (0 %) | 375 |
| kosarak | 0,002 | 153 (20 %) | 4,22 (1 %) | 56,1 (7 %) | 177 (23 %) | 377 (49 %) | 6,46 (1 %) | 776 |
| kosarak | 0,001 | 155 (8 %) | 4,24 (0 %) | 65,1 (3 %) | 304 (16 %) | 1.138 (58 %) | 279 (14 %) | 1.947 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,295 | 0,823 | 0,4× | 0,612 | 0,015 | 0,015 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,111 | 74 % | 1,4× |
| chess | 0,7 | 2,2 k | 0,457 | 1,01 | 0,5× | 0,796 | 0,015 | 0,015 | 0,031 | 0,032 | 0,0052 | 0,0051 | 0,114 | 79 % | 2,1× |
| chess | 0,6 | 10,8 k | 0,967 | 1,23 | 0,8× | 0,993 | 0,016 | 0,015 | 0,032 | 0,031 | 0,0051 | 0,0049 | 0,133 | 80 % | 4,0× |
| chess | 0,5 | 15,7 k | 1,07 | 1,22 | 0,9× | 0,984 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0045 | 0,136 | 80 % | 4,4× |
| mushroom | 0,3 | 1,9 k | 0,707 | 1,68 | 0,4× | 1,46 | 0,015 | 0,015 | 0,029 | 0,032 | 0,0060 | 0,0051 | 0,117 | 87 % | 3,3× |
| mushroom | 0,2 | 6,5 k | 1,15 | 1,92 | 0,6× | 1,68 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0051 | 0,140 | 87 % | 4,8× |
| mushroom | 0,1 | 14,3 k | 1,67 | 1,99 | 0,8× | 1,74 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0052 | 0,0051 | 0,141 | 88 % | 6,7× |
| mushroom | 0,05 | 22,3 k | 2,35 | 1,88 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,140 | 87 % | 9,9× |
| accidents | 0,8 | 608 | 12,9 | 2,64 | 4,9× | 2,36 | 0,019 | 0,018 | 0,030 | 0,080 | 0,0070 | 0,0070 | 0,115 | 90 % | 47× |
| accidents | 0,6 | 41,6 k | 32,4 | 4,46 | 7,3× | 4,14 | 0,029 | 0,018 | 0,033 | 0,080 | 0,0072 | 0,0071 | 0,148 | 93 % | 101× |
| accidents | 0,4 | 409,7 k | 76,7 | 4,99 | 15× | 4,61 | 0,055 | 0,018 | 0,051 | 0,076 | 0,013 | 0,011 | 0,161 | 92 % | 199× |
| accidents | 0,3 | 528,0 k | 97,2 | 5,06 | 19× | 4,66 | 0,059 | 0,017 | 0,059 | 0,076 | 0,014 | 0,012 | 0,162 | 92 % | 242× |
| T10I4D100K | 0,01 | 515,1 k | 28,1 | 1,08 | 26× | 0,689 | 0,014 | 0,016 | 0,061 | 0,046 | 0,013 | 0,012 | 0,227 | 64 % | 72× |
| T10I4D100K | 0,005 | 646,1 k | 48,0 | 1,11 | 43× | 0,698 | 0,014 | 0,016 | 0,071 | 0,046 | 0,015 | 0,014 | 0,231 | 63 % | 117× |
| T10I4D100K | 0,002 | 703,4 k | 50,8 | 1,12 | 45× | 0,706 | 0,015 | 0,016 | 0,076 | 0,045 | 0,016 | 0,014 | 0,234 | 63 % | 122× |
| T10I4D100K | 0,001 | 711,0 k | 50,5 | 1,13 | 44× | 0,707 | 0,014 | 0,016 | 0,076 | 0,046 | 0,017 | 0,014 | 0,241 | 62 % | 118× |
| retail | 0,01 | 31,0 k | 2,32 | 1,01 | 2,3× | 0,755 | 0,014 | 0,016 | 0,029 | 0,044 | 0,0061 | 0,0054 | 0,140 | 75 % | 9,0× |
| retail | 0,005 | 106,3 k | 6,94 | 1,05 | 6,6× | 0,782 | 0,014 | 0,016 | 0,033 | 0,043 | 0,0068 | 0,0061 | 0,145 | 75 % | 26× |
| retail | 0,002 | 292,5 k | 21,5 | 1,12 | 19× | 0,822 | 0,014 | 0,016 | 0,048 | 0,044 | 0,0096 | 0,0089 | 0,157 | 73 % | 72× |
| retail | 0,001 | 433,4 k | 25,5 | 1,16 | 22× | 0,833 | 0,014 | 0,017 | 0,060 | 0,044 | 0,012 | 0,011 | 0,164 | 72 % | 78× |
| kosarak | 0,01 | 294,5 k | 34,2 | 3,07 | 11× | 2,62 | 0,024 | 0,020 | 0,049 | 0,171 | 0,013 | 0,011 | 0,165 | 85 % | 75× |
| kosarak | 0,005 | 857,7 k | 76,1 | 3,35 | 23× | 2,79 | 0,024 | 0,020 | 0,103 | 0,175 | 0,027 | 0,021 | 0,183 | 83 % | 137× |
| kosarak | 0,002 | 1,99 M | 177 | 3,89 | 46× | 3,06 | 0,026 | 0,019 | 0,242 | 0,175 | 0,058 | 0,050 | 0,258 | 79 % | 213× |
| kosarak | 0,001 | 2,90 M | 304 | 4,19 | 73× | 3,02 | 0,025 | 0,020 | 0,408 | 0,175 | 0,093 | 0,097 | 0,346 | 72 % | 260× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,79 | 6,86 | 0,3× | 1,75 | 1,0× | 3,9× | 1 | 1 | 4,4 | 9,26 | 50 |
| chess | 0,7 | 48,7 k | 10,2 | 27,0 | 0,4× | 2,52 | 4,0× | 11× | 1 | 1 | 4,2 | 2,67 | 243 |
| chess | 0,6 | 254,9 k | 47,9 | 127 | 0,4× | 5,46 | 8,8× | 23× | 1 | 1 | 6,0 | 1,29 | 1.043 |
| chess | 0,5 | 1,27 M | 238 | 457 | 0,5× | 17,3 | 14× | 26× | 1 | 1 | 5,4 | 1,08 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,423 | 1,24 | 0,3× | 1,13 | 0,4× | 1,1× | 1 | 1 | 5,1 | 26,86 | 23 |
| mushroom | 0,2 | 53,6 k | 4,41 | 6,23 | 0,7× | 4,42 | 1,0× | 1,4× | 1 | 1 | 9,3 | 30,58 | 71 |
| mushroom | 0,1 | 574,4 k | 48,6 | 22,0 | 2,2× | 8,11 | 6,0× | 2,7× | 1 | 1 | 6,2 | 8,68 | 473 |
| mushroom | 0,05 | 3,76 M | 256 | 239 | 1,1× | 22,0 | 12× | 11× | 2 | 2 | 10,7 | 2,76 | 5.066 |
| accidents | 0,8 | 149 | 0,058 | 0,678 | 0,09× | 0,676 | 0,09× | 1,0× | 1 | 1 | 2,2 | 49,85 | 5 |
| accidents | 0,6 | 2,1 k | 3,20 | 3,42 | 0,9× | 6,83 | 0,5× | 0,5× | 1 | 1 | 3,5 | 39,47 | 52 |
| accidents | 0,4 | 32,5 k | 59,4 | 21,5 | 2,8× | 26,5 | 2,2× | 0,8× | 1 | 1 | 2,1 | 17,00 | 685 |
| accidents | 0,3 | 149,5 k | 149 | 97,1 | 1,5× | 53,0 | 2,8× | 1,8× | 1 | 1 | 3,4 | 11,22 | 2.917 |
| T10I4D100K | 0,01 | 385 | 21,5 | 1,01 | 21× | 1,28 | 17× | 0,8× | 1 | 1 | 2,4 | 1,65 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 32,6 | 1,17 | 28× | 1,53 | 21× | 0,8× | 1 | 1 | 3,3 | 1,46 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 53,2 | 2,81 | 19× | 2,21 | 24× | 1,3× | 1 | 1 | 10,2 | 1,64 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 69,3 | 2,96 | 23× | 2,58 | 27× | 1,1× | 1 | 1 | 7,5 | 1,43 | 1.054 |
| retail | 0,01 | 159 | 0,772 | 0,580 | 1,3× | 0,709 | 1,1× | 0,8× | 1 | 1 | 2,0 | 7,16 | 17 |
| retail | 0,005 | 580 | 3,74 | 0,659 | 5,7× | 0,811 | 4,6× | 0,8× | 1 | 1 | 1,8 | 2,81 | 86 |
| retail | 0,002 | 2,7 k | 17,9 | 0,942 | 19× | 1,13 | 16× | 0,8× | 1 | 1 | 3,6 | 1,75 | 403 |
| retail | 0,001 | 7,6 k | 32,5 | 1,25 | 26× | 1,76 | 18× | 0,7× | 1 | 1 | 6,1 | 1,63 | 1.096 |
| kosarak | 0,01 | 383 | 18,6 | 2,95 | 6,3× | 5,05 | 3,7× | 0,6× | 1 | 1 | 2,7 | 11,71 | 39 |
| kosarak | 0,005 | 1,6 k | 95,6 | 4,36 | 22× | 6,51 | 15× | 0,7× | 1 | 1 | 1,9 | 3,43 | 126 |
| kosarak | 0,002 | 39,5 k | 377 | 40,4 | 9,3× | 14,6 | 26× | 2,8× | 1 | 1 | 16,5 | 1,60 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.138 | 522 | 2,2× | 26,8 | 42× | 19× | 1 | 1 | 134,5 | 1,01 | 21.462 |
