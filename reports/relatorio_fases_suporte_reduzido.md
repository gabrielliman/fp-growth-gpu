# FP-Growth em GPU: relatório detalhado por fase — suportes reduzidos

Mesmo relatório de `reports/relatorio_fases_suporte_padrao.md`, com os **suportes reduzidos** (`FPG_SET=low`): suportes abaixo dos usuais na literatura, escolhidos para que o sequencial leve de 0,17 s a 48 s e o problema tenha trabalho de sobra para a GPU. As descrições das implementações são as mesmas; todos os números, tabelas e leituras foram calculados a partir de `results/low_support/` por `scripts/relatorio_fases.py`.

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
| Contagem de suporte | histograma por bloco em memória compartilhada | 4,1× | 18× | 126× | 18× |
| Pré-processamento | scans + ordenação segmentada | 3,0× | 23× | 62× | 15× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,8× | 40× | 76× | 14× |
| Mineração | fila global dinâmica + blocos persistentes | 3,1× | 18× | 42× | 16× |
| **Núcleo** (as 4 fases acima) | — | **6,1×** | **19×** | **45×** | **17×** |
| Núcleo + transferências | — | 1,8× | 7,2× | 31× | 8,7× |
| **Ponta a ponta** (com leitura e escrita) | — | **1,3×** | **3,2×** | **9,2×** | **3,0×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **40,58 s para 3,11 s (13×)**, e o tempo total cai de **123,96 s para 71,81 s (1,7×)**.

Leituras principais:

- **Com os suportes reduzidos, todas as configurações têm trabalho de sobra.** A mineração sequencial leva de 99,4 ms a 6.519 ms e o tempo total sequencial de 174 ms a 47.995 ms.
- **Construção:** ganha 20×–76× nas árvores com 100 mil nós ou mais (16 configurações) e perde (0,9×–0,9×) nas 1 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 24 das 24 configurações. A fila dinâmica só faz diferença onde há carga grande e desigual: até 33× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 1 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,9–9,7 ms (seção 11).
- **Ponta a ponta:** 1,3×–9,2×. A GPU é mais rápida que o sequencial em todas as configurações.

---

## 2. Ambiente, dados e método

**Hardware.** NVIDIA RTX 4090: 128 SMs, 24 GB e banda de pico de 1008 GB/s; medimos 920 GB/s numa cópia D2D. Ela fica num slot PCIe Gen4 x16 (26,6 GB/s com memória *pinned*, 24,2 GB/s *pageable*). CPU AMD Ryzen 9 7900 (12 núcleos), 60 GB de RAM, CUDA 12.4, g++ 13, `-O3`.

A máquina tem uma segunda RTX 4090 num link x4 (6,4 GB/s). Ela não foi usada. Cada execução registra o barramento PCI, e os scripts falham se alguma tiver rodado em outra placa.

**Datasets.** Seis bases do repositório FIMI, obtidas de um espelho da Wayback Machine porque o site original está fora do ar.

| Dataset | Tipo | Transações | Itens distintos | Tam. médio | Tam. máx. | Suportes avaliados |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | denso, pequeno | 3.196 | 75 | 37,0 | 37 | 0,5 · 0,45 · 0,4 · 0,35 |
| mushroom | denso, pequeno | 8.124 | 119 | 23,0 | 23 | 0,05 · 0,03 · 0,02 · 0,01 |
| accidents | denso, grande | 340.183 | 468 | 33,8 | 51 | 0,3 · 0,2 · 0,15 · 0,1 |
| T10I4D100K | esparso, sintético | 100.000 | 870 | 10,1 | 29 | 0,0002 · 0,0001 · 0,00005 · 0,00003 |
| retail | esparso, real | 88.162 | 16.470 | 10,3 | 76 | 0,0002 · 0,0001 · 0,00005 · 0,00003 |
| kosarak | esparso, grande | 990.002 | 41.270 | 8,1 | 2.497 | 0,002 · 0,001 · 0,0009 · 0,00085 |

Os suportes são os mais usados com estes datasets na literatura FIMI (a tabela do plano original). O conjunto com suportes reduzidos está descrito em `reports/relatorio_fases.md` (números anteriores à correção da seção 11); suas medições serão refeitas em `results/low_support/` (TODO 1.1).

**O que cada configuração produz** (maior suporte → menor suporte):

| Dataset | Itens frequentes | Nós da FP-tree | Itemsets frequentes |
| --- | ---: | ---: | ---: |
| chess | 37 → 45 | 15,7 k → 26,0 k | 1,27 M → 15,11 M |
| mushroom | 73 → 96 | 22,3 k → 26,6 k | 3,76 M → 90,75 M |
| accidents | 32 → 75 | 528,0 k → 2,87 M | 149,5 k → 10,69 M |
| T10I4D100K | 859 → 869 | 714,6 k → 714,7 k | 129,9 k → 6,17 M |
| retail | 6.686 → 12.889 | 625,6 k → 672,7 k | 67,2 k → 20,65 M |
| kosarak | 568 → 1.461 | 1,99 M → 3,08 M | 39,5 k → 6,46 M |

Comparado ao conjunto reduzido, as saídas são de 10× a 1.000× menores (no máximo 90,75 M itemsets) e várias árvores são pequenas: o regime em que custos fixos da GPU importam.

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 132–198 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,45) | 1,01 (0 %) | 0,046 (0 %) | 0,784 (0 %) | 1,57 (0 %) | 475 (38 %) | 781 (62 %) | 1.260 |
| mushroom (0,03) | 1,33 (0 %) | 0,074 (0 %) | 0,962 (0 %) | 2,36 (0 %) | 814 (23 %) | 2.767 (77 %) | 3.587 |
| accidents (0,2) | 86,8 (6 %) | 4,45 (0 %) | 92,2 (7 %) | 225 (17 %) | 691 (51 %) | 247 (18 %) | 1.351 |
| T10I4D100K (0,0001) | 9,17 (2 %) | 0,418 (0 %) | 8,39 (2 %) | 53,8 (12 %) | 335 (73 %) | 51,3 (11 %) | 459 |
| retail (0,0001) | 9,86 (3 %) | 0,378 (0 %) | 7,91 (3 %) | 47,2 (16 %) | 191 (66 %) | 34,2 (12 %) | 291 |
| kosarak (0,001) | 157 (8 %) | 4,21 (0 %) | 67,9 (4 %) | 301 (16 %) | 1.130 (58 %) | 282 (15 %) | 1.936 |

No conjunto inteiro (apêndice A):

- **Mineração:** 14 %–73 % do total.
- **Construção:** 0 %–28 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–20 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 1 %–86 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 1,02–1,32 ms em chess e mushroom, 9,17–9,89 ms em T10I4D100K e retail, 88 ms em accidents e 156 ms em kosarak.

**Ideias de melhoria:** nenhuma implementada; a leitura é idêntica nas três versões. Ela chega a 20 % do tempo sequencial e a uma fração ainda maior do tempo da GPU (seção 14). Opções futuras: parsing paralelo com os 12 núcleos (ganho ideal ~12×) ou parsing na GPU com um scan sobre os separadores.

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
| T10I4D100K | 1,01 M | 0,416 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,381 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,21 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,116 ms, muito mais que o kernel, e o speedup da fase vai de 4,1× a 126× (média geométrica 18×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,5 / 0,35 | 0,838 / 0,715 | 0,234 / 0,235 | 3,6× / 3,0× |
| mushroom | 0,05 / 0,01 | 0,949 / 0,954 | 0,231 / 0,233 | 4,1× / 4,1× |
| accidents | 0,3 / 0,1 | 75,8 / 109 | 1,65 / 1,75 | 46× / 62× |
| T10I4D100K | 0,0002 / 0,00003 | 8,77 / 8,12 | 0,346 / 0,330 | 25× / 25× |
| retail | 0,0002 / 0,00003 | 7,82 / 8,39 | 0,388 / 0,388 | 20× / 22× |
| kosarak | 0,002 / 0,00085 | 57,3 / 68,1 | 1,96 / 2,19 | 29× / 31× |

Faixa: 3,0×–62×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,093 | 5,2 GB/s |
| mushroom | 0,8 MB | 0,120 | 6,5 GB/s |
| accidents | 47,4 MB | 2,61 | 18,1 GB/s |
| T10I4D100K | 4,4 MB | 0,287 | 15,5 GB/s |
| retail | 4,0 MB | 0,263 | 15,2 GB/s |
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
| chess | 0,5 | 15,7 k | 1,09 | 1,22 | 0,9× | 0,986 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0048 | 0,0051 | 0,132 | 81 % | 4,7× |
| chess | 0,35 | 26,0 k | 1,69 | 1,36 | 1,2× | 1,11 | 0,018 | 0,015 | 0,035 | 0,031 | 0,0051 | 0,0051 | 0,140 | 82 % | 6,8× |
| mushroom | 0,05 | 22,3 k | 2,27 | 1,88 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0050 | 0,137 | 87 % | 9,5× |
| mushroom | 0,01 | 26,6 k | 2,41 | 2,03 | 1,2× | 1,79 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0051 | 0,143 | 88 % | 9,8× |
| accidents | 0,3 | 528,0 k | 102 | 5,06 | 20× | 4,66 | 0,059 | 0,018 | 0,058 | 0,076 | 0,014 | 0,013 | 0,163 | 92 % | 253× |
| accidents | 0,1 | 2,87 M | 406 | 5,99 | 68× | 5,15 | 0,095 | 0,018 | 0,255 | 0,076 | 0,055 | 0,046 | 0,279 | 86 % | 485× |
| T10I4D100K | 0,0002 | 714,6 k | 51,8 | 1,13 | 46× | 0,712 | 0,015 | 0,016 | 0,077 | 0,044 | 0,016 | 0,014 | 0,234 | 63 % | 124× |
| T10I4D100K | 0,00003 | 714,7 k | 51,2 | 1,08 | 47× | 0,667 | 0,014 | 0,016 | 0,074 | 0,042 | 0,015 | 0,013 | 0,234 | 62 % | 124× |
| retail | 0,0002 | 625,6 k | 48,0 | 1,27 | 38× | 0,854 | 0,015 | 0,016 | 0,080 | 0,045 | 0,015 | 0,014 | 0,236 | 67 % | 114× |
| retail | 0,00003 | 672,7 k | 50,3 | 1,28 | 39× | 0,854 | 0,015 | 0,016 | 0,083 | 0,044 | 0,016 | 0,014 | 0,238 | 67 % | 119× |
| kosarak | 0,002 | 1,99 M | 178 | 3,64 | 49× | 2,85 | 0,024 | 0,019 | 0,226 | 0,171 | 0,056 | 0,046 | 0,249 | 78 % | 225× |
| kosarak | 0,00085 | 3,08 M | 319 | 4,48 | 71× | 3,22 | 0,028 | 0,020 | 0,450 | 0,179 | 0,100 | 0,111 | 0,376 | 72 % | 253× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (16 configurações): 20×–76× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 49× com 1,99 M nós a 71× com 3,08 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 8 configurações): 0,9×–1,3×. A GPU perde em 1 delas (chess 0,5): a construção sequencial leva 1,09–1,09 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–92 % do tempo da fase. Sem ela, o resto seria 4,7×–507× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,111 ms mesmo com 3,08 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 390× sobre o sequencial (accidents 0,1), e a GPU passaria a ganhar em 1 das 1 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 99,4 ms a 6.519 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 236 | 457 | **0,5×** | 5,4 |
| chess | 0,35 | 15,11 M | 2.462 | 6.078 | **0,4×** | 4,4 |
| mushroom | 0,05 | 3,76 M | 263 | 239 | 1,1× | 10,7 |
| mushroom | 0,01 | 90,75 M | 6.519 | 5.977 | 1,1× | 7,9 |
| accidents | 0,3 | 149,5 k | 150 | 97,1 | 1,5× | 3,4 |
| accidents | 0,1 | 10,69 M | 5.005 | 9.522 | **0,5×** | 8,5 |
| T10I4D100K | 0,0002 | 129,9 k | 190 | 5,98 | 32× | 4,8 |
| T10I4D100K | 0,00003 | 6,17 M | 1.689 | 284 | 6,0× | 7,3 |
| retail | 0,0002 | 67,2 k | 99,4 | 3,82 | 26× | 22,4 |
| retail | 0,00003 | 20,65 M | 3.173 | 5.636 | **0,6×** | 1.645,0 |
| kosarak | 0,002 | 39,5 k | 378 | 37,9 | 10,0× | 16,4 |
| kosarak | 0,00085 | 6,46 M | 5.686 | 9.414 | **0,6×** | 222,6 |

A estática é **mais lenta que a CPU em 7 das 24 configurações** (chess 0,5, chess 0,45, chess 0,4, chess 0,35, accidents 0,1, retail 0,00003, kosarak 0,00085), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,6× a 32×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,00085, em que um único item domina o kernel (razão bloco mais lento / média de 223).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,45 | 39 | 947 | 183 | 3 % |
| mushroom | 0,03 | 82 | 204 | 25,1 | 4 % |
| accidents | 0,2 | 48 | 570 | 101 | 3 % |
| T10I4D100K | 0,0001 | 867 | 15,0 | 2,24 | 51 % |
| retail | 0,0001 | 8.919 | 29,2 | 0,139 | 17 % |
| kosarak | 0,001 | 1.259 | 549 | 4,09 | 4 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,5 | 236 | 457 | 17,2 | 14× | 27× | 5,4 → 1,08 | 4.190 |
| chess | 0,35 | 2.462 | 6.078 | 284 | 8,7× | 21× | 4,4 → 1,01 | 76.406 |
| mushroom | 0,05 | 263 | 239 | 22,1 | 12× | 11× | 10,7 → 2,77 | 5.066 |
| mushroom | 0,01 | 6.519 | 5.977 | 230 | 28× | 26× | 7,9 → 4,87 | 67.780 |
| accidents | 0,3 | 150 | 97,1 | 47,6 | 3,1× | 2,0× | 3,4 → 10,04 | 2.917 |
| accidents | 0,1 | 5.005 | 9.522 | 825 | 6,1× | 12× | 8,5 → 1,45 | 308.921 |
| T10I4D100K | 0,0002 | 190 | 5,98 | 5,93 | 32× | 1,0× | 4,8 → 1,49 | 4.297 |
| T10I4D100K | 0,00003 | 1.689 | 284 | 133 | 13× | 2,1× | 7,3 → 1,03 | 82.196 |
| retail | 0,0002 | 99,4 | 3,82 | 4,94 | 20× | 0,8× | 22,4 → 1,28 | 3.909 |
| retail | 0,00003 | 3.173 | 5.636 | 421 | 7,5× | 13× | 1.645,0 → 2,34 | 32.156 |
| kosarak | 0,002 | 378 | 37,9 | 14,5 | 26× | 2,6× | 16,4 → 1,56 | 1.262 |
| kosarak | 0,00085 | 5.686 | 9.414 | 287 | 20× | 33× | 222,6 → 1,00 | 537.648 |

Resumo: a dinâmica é mais rápida que a CPU em 24 das 24 configurações (3,1×–42×, média geométrica 16×) e 0,8×–33× em relação à estática.

**Por regime:**

- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 1 configurações (retail 0,0002), por 0,8×–0,8×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,35 21×, kosarak 0,00085 33× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 10): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,45 | 3 % | 96 % |
| mushroom | 0,03 | 4 % | 61 % |
| accidents | 0,2 | 3 % | 22 % |
| T10I4D100K | 0,0001 | 51 % | 79 % |
| retail | 0,0001 | 17 % | 77 % |
| kosarak | 0,001 | 4 % | 99 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,45 | 880 | 99,2 | 33,9 | **33,2** | 59,3 | 358 | 902 | 26× | 1,0× |
| mushroom | 0,03 | 375 | 20,5 | **19,1** | 28,5 | 124 | 179 | 296 | 20× | 1,5× |
| accidents | 0,2 | 536 | 144 | 140 | 140 | **137** | 138 | 156 | 3,9× | 1,0× |
| T10I4D100K | 0,0001 | 16,1 | 12,0 | **11,2** | 11,5 | 11,7 | 11,9 | 14,6 | 1,4× | 1,0× |
| retail | 0,0001 | 30,7 | 13,8 | 10,4 | **9,95** | 34,7 | 33,7 | 33,9 | 3,1× | 1,0× |
| kosarak | 0,001 | 521 | 31,8 | 28,1 | **26,9** | 28,4 | 204 | 542 | 19× | 1,0× |

O melhor grain fica entre 16 e 256. O padrão 64 fica a até 1,5× do melhor (mushroom 0,03; a causa não foi investigada); nos outros datasets fica a no máximo 1,0×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak).

### 9.5 Otimizações de custo fixo

Com os suportes padrão, o que fazia a GPU perder nas configurações pequenas eram custos fixos, não o trabalho (a tabela de efeito abaixo é sempre a do conjunto padrão). Quatro mudanças atacaram esses custos:

| Mudança | Antes | Depois | Por quê |
| --- | --- | --- | --- |
| Arenas e pool dimensionados pela necessidade | 6–9 GB fixos reservados a cada execução | o host estima a memória da maior construção condicional (soma das profundidades dos nós de cada item) e reserva 2× isso por arena; na estática, no máximo uma arena por item raiz | reservar memória custa ~1 ms por dezena de MB; uma estimativa curta só gera estouro, que é tratado (4.8) |
| Passada única otimista | sempre duas passadas (contagem + escrita) | uma passada já escrevendo num buffer de 4 M itemsets; se estourar, os contadores dão o tamanho exato e uma retentativa usa esse tamanho; saídas maiores que o orçamento caem no esquema por lotes | a passada de contagem custava ~47 % da mineração |
| Memory pool do CUDA | cada vetor e temporário do Thrust/CUB fazia `cudaMalloc`/`cudaFree` | `cudaMallocAsync` no pool padrão com limiar de liberação máximo, inicializado junto do contexto | alocar/liberar custa ~80 µs (blocos pequenos) a ~1 ms (dezenas de MB) contra ~1 µs no pool |
| Ordenação de bloco para poucas transações | `thrust::sort` com comparador para qualquer n | até 16 K transações, um único bloco ordena (o merge sort de bloco da mineração) | evita os lançamentos e temporários do merge sort do Thrust |

Com a passada única, 14 das 24 configurações mineram em uma passada; as outras (chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,1, T10I4D100K 0,00003, retail 0,00003, kosarak 0,00085) têm saída maior que o buffer otimista e usam a retentativa.

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,9–9,7 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 290 | 4.871 | 3.707 |
| mushroom | 0,01 | 90,75 M | 3.304 | 41.513 | 33.862 |
| accidents | 0,1 | 10,69 M | 414 | 4.652 | 3.122 |
| T10I4D100K | 0,00003 | 6,17 M | 71,4 | 1.362 | 739 |
| retail | 0,00003 | 20,65 M | 354 | 10.336 | 5.788 |
| kosarak | 0,00085 | 6,46 M | 119 | 3.024 | 2.352 |

Com os suportes reduzidos, a maior saída tem 90,75 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,01: 41.513 de 47.995 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 867 | 21,0 | 285 | 1,51 | 0,145 |
| chess | 0,35 | 12.227 | 58,0 | 4.291 | 1,59 | 6,46 |
| mushroom | 0,05 | 2.240 | 32,0 | 868 | 1,03 | 2,72 |
| mushroom | 0,01 | 81.893 | 331 | 37.406 | 0,934 | 6,04 |
| accidents | 0,3 | 313 | 24,9 | 170 | 7,26 | 1,09 |
| accidents | 0,1 | 11.882 | 93,7 | 4.465 | 9,70 | 9,48 |
| T10I4D100K | 0,0002 | 101 | 24,5 | 30,1 | 1,15 | 0,964 |
| T10I4D100K | 0,00003 | 3.479 | 37,3 | 955 | 1,22 | 1,11 |
| retail | 0,0002 | 74,3 | 26,6 | 23,6 | 2,11 | 1,23 |
| retail | 0,00003 | 16.602 | 108 | 6.579 | 3,88 | 5,39 |
| kosarak | 0,002 | 227 | 24,3 | 183 | 6,14 | 2,15 |
| kosarak | 0,00085 | 5.452 | 54,2 | 2.922 | 6,22 | 4,36 |

Antes, 21–331 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,9–9,7 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,1–9,5 ms. O tempo total da dinâmica caiu até 44.486 ms por execução (mediana 1.056 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 4 para 0.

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
| chess | 0,5 | 238 | 18,8 | 366 | 302 | FP dinâmica | 16× |
| chess | 0,45 | 478 | 34,9 | 968 | 584 | FP dinâmica | 17× |
| chess | 0,4 | 1.146 | 134 | 3.566 | 1.278 | FP dinâmica | 9,5× |
| chess | 0,35 | 2.465 | 286 | 12.587 | 3.198 | FP dinâmica | 11× |
| mushroom | 0,05 | 266 | 24,3 | 1.273 | 728 | FP dinâmica | 30× |
| mushroom | 0,03 | 818 | 30,8 | 6.197 | 2.285 | FP dinâmica | 74× |
| mushroom | 0,02 | 1.742 | 44,1 | 18.429 | 5.084 | FP dinâmica | 115× |
| mushroom | 0,01 | 6.522 | 232 | 93.065 | 19.846 | FP dinâmica | 85× |
| accidents | 0,3 | 331 | 54,3 | 122 | 124 | FP dinâmica | 2,2× |
| accidents | 0,2 | 1.013 | 141 | 379 | 327 | FP dinâmica | 2,3× |
| accidents | 0,15 | 2.084 | 212 | 1.159 | 831 | FP dinâmica | 3,9× |
| accidents | 0,1 | 5.525 | 832 | 8.471 | 3.114 | FP dinâmica | 3,7× |
| T10I4D100K | 0,0002 | 251 | 7,43 | 269 | 139 | FP dinâmica | 19× |
| T10I4D100K | 0,0001 | 398 | 13,0 | 734 | 518 | FP dinâmica | 40× |
| T10I4D100K | 0,00005 | 853 | 32,3 | 2.559 | 2.631 | FP dinâmica | 79× |
| T10I4D100K | 0,00003 | 1.749 | 135 | 10.347 | 8.863 | FP dinâmica | 66× |
| retail | 0,0002 | 156 | 6,63 | 1.087 | 648 | FP dinâmica | 98× |
| retail | 0,0001 | 246 | 11,5 | 3.021 | 1.332 | FP dinâmica | 116× |
| retail | 0,00005 | 573 | 31,3 | 7.125 | 2.516 | FP dinâmica | 80× |
| retail | 0,00003 | 3.232 | 423 | 41.763 | 8.325 | FP dinâmica | 20× |
| kosarak | 0,002 | 618 | 20,2 | 121 | 160 | FP dinâmica | 6,0× |
| kosarak | 0,001 | 1.503 | 33,3 | 529 | 841 | FP dinâmica | 16× |
| kosarak | 0,0009 | 2.294 | 53,6 | 939 | 1.491 | FP dinâmica | 18× |
| kosarak | 0,00085 | 6.077 | 294 | 3.687 | 4.596 | FP dinâmica | 13× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,5 | 559 | 285 | 760 | 728 | FP dinâmica |
| chess | 0,45 | 1.260 | 677 | 1.928 | 1.635 | FP dinâmica |
| chess | 0,4 | 3.060 | 1.713 | 5.950 | 3.826 | FP dinâmica |
| chess | 0,35 | 7.336 | 4.291 | 18.972 | 9.536 | FP dinâmica |
| mushroom | 0,05 | 1.267 | 868 | 2.635 | 2.078 | FP dinâmica |
| mushroom | 0,03 | 3.587 | 2.371 | 10.086 | 6.294 | FP dinâmica |
| mushroom | 0,02 | 8.451 | 5.670 | 27.677 | 14.836 | FP dinâmica |
| mushroom | 0,01 | 47.995 | 37.406 | 145.765 | 72.850 | FP dinâmica |
| accidents | 0,3 | 448 | 170 | 235 | 239 | FP dinâmica |
| accidents | 0,2 | 1.351 | 423 | 712 | 677 | FP dinâmica |
| accidents | 0,15 | 3.081 | 954 | 2.134 | 1.933 | FP dinâmica |
| accidents | 0,1 | 10.286 | 4.465 | 12.603 | 7.889 | FP dinâmica |
| T10I4D100K | 0,0002 | 278 | 30,1 | 296 | 164 | FP dinâmica |
| T10I4D100K | 0,0001 | 459 | 64,2 | 809 | 579 | FP dinâmica |
| T10I4D100K | 0,00005 | 1.216 | 263 | 2.970 | 2.998 | FP dinâmica |
| T10I4D100K | 0,00003 | 3.116 | 955 | 11.935 | 10.332 | FP dinâmica |
| retail | 0,0002 | 174 | 23,6 | 1.125 | 675 | FP dinâmica |
| retail | 0,0001 | 291 | 47,4 | 3.100 | 1.386 | FP dinâmica |
| retail | 0,00005 | 1.025 | 321 | 7.519 | 2.916 | FP dinâmica |
| retail | 0,00003 | 13.580 | 6.579 | 49.104 | 16.417 | FP dinâmica |
| kosarak | 0,002 | 782 | 183 | 285 | 327 | FP dinâmica |
| kosarak | 0,001 | 1.936 | 385 | 909 | 1.239 | FP dinâmica |
| kosarak | 0,0009 | 3.166 | 744 | 1.697 | 2.310 | FP dinâmica |
| kosarak | 0,00085 | 9.260 | 2.922 | 6.725 | 7.806 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 24 configurações: chess 0,5, chess 0,45, chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,3, accidents 0,2, accidents 0,15, accidents 0,1, T10I4D100K 0,0002, T10I4D100K 0,0001, T10I4D100K 0,00005, T10I4D100K 0,00003, retail 0,0002, retail 0,0001, retail 0,00005, retail 0,00003, kosarak 0,002, kosarak 0,001, kosarak 0,0009, kosarak 0,00085.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 24 das 24 configurações (até 116×) e mais lento em 0.
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 9,5×–17×; mushroom 30×–115×; accidents 2,2×–3,9×; T10I4D100K 19×–79×; retail 20×–116×; kosarak 6,0×–18×.

**Leitura (tempo total).** FP dinâmica vence em 24.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 559 | 44,2 | 400 | 285 | 2,0× | 0,2× | 1,4× |
| chess | 0,45 | 1.260 | 87,6 | 925 | 677 | 1,9× | 0,1× | 1,4× |
| chess | 0,4 | 3.060 | 185 | 2.184 | 1.713 | 1,8× | 0,1× | 1,3× |
| chess | 0,35 | 7.336 | 412 | 5.510 | 4.291 | 1,7× | 0,10× | 1,3× |
| mushroom | 0,05 | 1.267 | 81,9 | 1.137 | 868 | 1,5× | 0,09× | 1,3× |
| mushroom | 0,03 | 3.587 | 207 | 3.049 | 2.371 | 1,5× | 0,09× | 1,3× |
| mushroom | 0,02 | 8.451 | 457 | 7.370 | 5.670 | 1,5× | 0,08× | 1,3× |
| mushroom | 0,01 | 47.995 | 1.812 | 46.199 | 37.406 | 1,3× | 0,05× | 1,2× |
| accidents | 0,3 | 448 | 444 | 263 | 170 | 2,6× | 2,6× | 1,5× |
| accidents | 0,2 | 1.351 | 871 | 675 | 423 | 3,2× | 2,1× | 1,6× |
| accidents | 0,15 | 3.081 | 1.346 | 1.586 | 954 | 3,2× | 1,4× | 1,7× |
| accidents | 0,1 | 10.286 | 2.498 | 5.950 | 4.465 | 2,3× | 0,6× | 1,3× |
| T10I4D100K | 0,0002 | 278 | 222 | 104 | 30,1 | 9,2× | 7,4× | 3,5× |
| T10I4D100K | 0,0001 | 459 | 285 | 162 | 64,2 | 7,1× | 4,4× | 2,5× |
| T10I4D100K | 0,00005 | 1.216 | 414 | 509 | 263 | 4,6× | 1,6× | 1,9× |
| T10I4D100K | 0,00003 | 3.116 | 655 | 1.621 | 955 | 3,3× | 0,7× | 1,7× |
| retail | 0,0002 | 174 | 125 | 80,7 | 23,6 | 7,4× | 5,3× | 3,4× |
| retail | 0,0001 | 291 | 168 | 123 | 47,4 | 6,1× | 3,6× | 2,6× |
| retail | 0,00005 | 1.025 | 269 | 608 | 321 | 3,2× | 0,8× | 1,9× |
| retail | 0,00003 | 13.580 | 871 | 11.292 | 6.579 | 2,1× | 0,1× | 1,7× |
| kosarak | 0,002 | 782 | 968 | 393 | 183 | 4,3× | 5,3× | 2,1× |
| kosarak | 0,001 | 1.936 | 1.601 | 845 | 385 | 5,0× | 4,2× | 2,2× |
| kosarak | 0,0009 | 3.166 | 1.799 | 1.430 | 744 | 4,3× | 2,4× | 1,9× |
| kosarak | 0,00085 | 9.260 | 2.119 | 4.690 | 2.922 | 3,2× | 0,7× | 1,6× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 1,3× | 3,2× | 9,2× | 3,0× | 0 de 24 |
| Borgelt | 0,05× | 0,8× | 7,4× | 0,7× | 13 de 24 |
| OpenMP | 1,2× | 1,6× | 3,5× | 1,7× | 0 de 24 |

A CPU mais rápida em cada configuração: Borgelt em 15; OpenMP em 9.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 238 | 74,4 | 18,8 | 3,2× | 4,0× |
| chess | 0,45 | 478 | 136 | 34,9 | 3,5× | 3,9× |
| chess | 0,4 | 1.146 | 259 | 134 | 4,4× | 1,9× |
| chess | 0,35 | 2.465 | 594 | 286 | 4,1× | 2,1× |
| mushroom | 0,05 | 266 | 132 | 24,3 | 2,0× | 5,4× |
| mushroom | 0,03 | 818 | 285 | 30,8 | 2,9× | 9,3× |
| mushroom | 0,02 | 1.742 | 625 | 44,1 | 2,8× | 14× |
| mushroom | 0,01 | 6.522 | 2.352 | 232 | 2,8× | 10× |
| accidents | 0,3 | 331 | 138 | 54,3 | 2,4× | 2,5× |
| accidents | 0,2 | 1.013 | 333 | 141 | 3,0× | 2,4× |
| accidents | 0,15 | 2.084 | 579 | 212 | 3,6× | 2,7× |
| accidents | 0,1 | 5.525 | 1.220 | 832 | 4,5× | 1,5× |
| T10I4D100K | 0,0002 | 251 | 71,8 | 7,43 | 3,5× | 9,7× |
| T10I4D100K | 0,0001 | 398 | 85,3 | 13,0 | 4,7× | 6,6× |
| T10I4D100K | 0,00005 | 853 | 139 | 32,3 | 6,2× | 4,3× |
| T10I4D100K | 0,00003 | 1.749 | 248 | 135 | 7,1× | 1,8× |
| retail | 0,0002 | 156 | 62,2 | 6,63 | 2,5× | 9,4× |
| retail | 0,0001 | 246 | 77,8 | 11,5 | 3,2× | 6,8× |
| retail | 0,00005 | 573 | 157 | 31,3 | 3,7× | 5,0× |
| retail | 0,00003 | 3.232 | 880 | 423 | 3,7× | 2,1× |
| kosarak | 0,002 | 618 | 230 | 20,2 | 2,7× | 11× |
| kosarak | 0,001 | 1.503 | 423 | 33,3 | 3,5× | 13× |
| kosarak | 0,0009 | 2.294 | 548 | 53,6 | 4,2× | 10× |
| kosarak | 0,00085 | 6.077 | 1.475 | 294 | 4,1× | 5,0× |

No núcleo, a GPU dinâmica fica 1,5×–14× em relação ao OpenMP (média geométrica 4,8×); o OpenMP sozinho fica 3,5× mais rápido que o sequencial (média geométrica).

**Escalabilidade do OpenMP** (mineração, suporte intermediário, speedup sobre 1 thread; figura `fig_i_threads.png`):

| Dataset | minsup | 1 thr. | 2 thr. | 4 thr. | 8 thr. | 12 thr. | 24 thr. | carga média da máquina |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,45 | 1,0× | 1,8× | 2,9× | 3,5× | 3,9× | 3,5× | 1,1 |
| mushroom | 0,03 | 1,0× | 1,5× | 2,2× | 2,6× | 2,7× | 2,4× | 1,5 |
| accidents | 0,2 | 1,0× | 1,9× | 3,5× | 5,6× | 7,2× | 7,7× | 2,2 |
| T10I4D100K | 0,0001 | 1,0× | 2,0× | 3,8× | 6,7× | 9,1× | 12× | 2,2 |
| retail | 0,0001 | 1,0× | 1,9× | 3,6× | 6,0× | 7,8× | 7,9× | 2,0 |
| kosarak | 0,001 | 1,0× | 2,0× | 3,9× | 7,5× | 10× | 13× | 1,9 |

---

## 14. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 14.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,5 | 4,1× | 3,6× | 0,8× | 14× | 238 → 18,8 | **13×** | 5,8× | 559 → 285 | **2,0×** | 1,7× |
| chess | 0,45 | 4,1× | 3,4× | 1,2× | 14× | 478 → 34,9 | **14×** | 5,6× | 1.260 → 677 | **1,9×** | 1,6× |
| chess | 0,4 | 4,1× | 3,4× | 1,2× | 8,6× | 1.146 → 134 | **8,5×** | 4,5× | 3.060 → 1.713 | **1,8×** | 1,6× |
| chess | 0,35 | 4,1× | 3,0× | 1,3× | 8,7× | 2.465 → 286 | **8,6×** | 4,3× | 7.336 → 4.291 | **1,7×** | 1,5× |
| mushroom | 0,05 | 6,3× | 4,1× | 1,1× | 12× | 266 → 24,3 | **11×** | 3,0× | 1.267 → 868 | **1,5×** | 1,3× |
| mushroom | 0,03 | 6,1× | 4,2× | 1,2× | 29× | 818 → 30,8 | **27×** | 3,8× | 3.587 → 2.371 | **1,5×** | 1,3× |
| mushroom | 0,02 | 6,2× | 4,1× | 1,2× | 42× | 1.742 → 44,1 | **40×** | 3,8× | 8.451 → 5.670 | **1,5×** | 1,3× |
| mushroom | 0,01 | 6,4× | 4,1× | 1,2× | 28× | 6.522 → 232 | **28×** | 1,8× | 47.995 → 37.406 | **1,3×** | 1,2× |
| accidents | 0,3 | 120× | 46× | 20× | 3,1× | 331 → 54,3 | **6,1×** | 5,6× | 448 → 170 | **2,6×** | 3,8× |
| accidents | 0,2 | 125× | 54× | 41× | 5,2× | 1.013 → 141 | **7,2×** | 6,4× | 1.351 → 423 | **3,2×** | 4,0× |
| accidents | 0,15 | 126× | 58× | 61× | 8,0× | 2.084 → 212 | **9,8×** | 7,9× | 3.081 → 954 | **3,2×** | 3,1× |
| accidents | 0,1 | 112× | 62× | 69× | 6,1× | 5.525 → 832 | **6,6×** | 4,4× | 10.286 → 4.465 | **2,3×** | 2,2× |
| T10I4D100K | 0,0002 | 22× | 25× | 46× | 32× | 251 → 7,43 | **34×** | 28× | 278 → 30,1 | **9,2×** | 11× |
| T10I4D100K | 0,0001 | 22× | 24× | 47× | 29× | 398 → 13,0 | **31×** | 23× | 459 → 64,2 | **7,1×** | 7,6× |
| T10I4D100K | 0,00005 | 22× | 25× | 48× | 26× | 853 → 32,3 | **26×** | 16× | 1.216 → 263 | **4,6×** | 3,4× |
| T10I4D100K | 0,00003 | 22× | 25× | 48× | 13× | 1.749 → 135 | **13×** | 8,5× | 3.116 → 955 | **3,3×** | 2,3× |
| retail | 0,0002 | 13× | 20× | 38× | 20× | 156 → 6,63 | **23×** | 21× | 174 → 23,6 | **7,4×** | 9,7× |
| retail | 0,0001 | 13× | 19× | 37× | 20× | 246 → 11,5 | **21×** | 18× | 291 → 47,4 | **6,1×** | 6,6× |
| retail | 0,00005 | 13× | 20× | 38× | 17× | 573 → 31,3 | **18×** | 11× | 1.025 → 321 | **3,2×** | 2,3× |
| retail | 0,00003 | 14× | 22× | 42× | 7,5× | 3.232 → 423 | **7,6×** | 4,2× | 13.580 → 6.579 | **2,1×** | 1,3× |
| kosarak | 0,002 | 36× | 29× | 49× | 26× | 618 → 20,2 | **31×** | 27× | 782 → 183 | **4,3×** | 4,8× |
| kosarak | 0,001 | 36× | 32× | 72× | 42× | 1.503 → 33,3 | **45×** | 31× | 1.936 → 385 | **5,0×** | 4,4× |
| kosarak | 0,0009 | 36× | 32× | 76× | 40× | 2.294 → 53,6 | **43×** | 26× | 3.166 → 744 | **4,3×** | 3,6× |
| kosarak | 0,00085 | 37× | 31× | 76× | 20× | 6.077 → 294 | **21×** | 15× | 9.260 → 2.922 | **3,2×** | 2,9× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 4,1× | 18× | 126× | 18× |
| Pré-processamento | 3,0× | 23× | 62× | 15× |
| Construção | 0,8× | 40× | 76× | 14× |
| Mineração | 3,1× | 18× | 42× | 16× |
| **Núcleo** | 6,1× | 19× | 45× | 17× |
| Núcleo + transferências | 1,8× | 7,2× | 31× | 8,7× |
| **Total ponta a ponta** | 1,3× | 3,2× | 9,2× | 3,0× |
| Teto de Amdahl (núcleo = 0) | 1,2× | 2,6× | 11× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 40,577 | 123,964 |
| GPU estática | 46,464 | 114,321 |
| **GPU dinâmica (final)** | 3,106 | 71,812 |
| Speedup final | **13×** | **1,7×** |

Do total somado da GPU dinâmica, 0,07 s (0 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,45 | 0 % | 0 % | 5 % | 8 % | 87 % | 0 % | 677 ms |
| mushroom 0,03 | 0 % | 0 % | 1 % | 8 % | 91 % | 0 % | 2.371 ms |
| accidents 0,2 | 20 % | 1 % | 33 % | 3 % | 41 % | 2 % | 423 ms |
| T10I4D100K 0,0001 | 13 % | 0 % | 20 % | 6 % | 58 % | 1 % | 64,2 ms |
| retail 0,0001 | 19 % | 1 % | 24 % | 4 % | 48 % | 3 % | 47,4 ms |
| kosarak 0,001 | 40 % | 1 % | 9 % | 3 % | 48 % | 0 % | 385 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes reduzidos**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,9–9,7 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing paralelo ou na GPU | leitura | leitura é a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes padrão

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes reduzidos | Suportes padrão |
| --- | ---: | ---: |
| Contagem de suporte | 18× | 17× |
| Pré-processamento | 15× | 12× |
| Construção da FP-tree | 14× | 6,0× |
| Mineração | 16× | 5,0× |
| Núcleo | 17× | 8,5× |
| Ponta a ponta | 3,0× | 2,3× |
| Configurações em que a mineração dinâmica perde da CPU | 0 | 4 |
| Configurações em que a GPU perde ponta a ponta | 0 | 3 |

A diferença entre os dois relatórios é o tamanho do problema. Com suportes reduzidos, quase todas as configurações têm trabalho de sobra e a GPU vence em praticamente tudo. Com os suportes padrão, várias configurações são pequenas demais: a GPU ainda vence nos esparsos e onde há muitos itemsets, mas perde onde o problema inteiro leva poucos milissegundos, por causa de custos fixos (lançamentos, alocações, duas passadas). Um deles, a preparação da mineração, ficava fora das etapas medidas até a correção da seção 11; a correção vale para os dois conjuntos.

---

## 17. Reprodução

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j
./scripts/download_data.sh
FPG_SET=low PY=/caminho/python3 ./scripts/run_all.sh
FPG_SET=low python3 scripts/relatorio_fases.py reports/relatorio_fases_suporte_reduzido.md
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
| chess | 0,5 | 1,03 (0 %) | 0,046 (0 %) | 0,838 (0 %) | 1,09 (0 %) | 236 (42 %) | 321 (57 %) | 559 |
| chess | 0,45 | 1,01 (0 %) | 0,046 (0 %) | 0,784 (0 %) | 1,57 (0 %) | 475 (38 %) | 781 (62 %) | 1.260 |
| chess | 0,4 | 1,03 (0 %) | 0,047 (0 %) | 0,789 (0 %) | 1,61 (0 %) | 1.144 (37 %) | 1.931 (63 %) | 3.060 |
| chess | 0,35 | 1,02 (0 %) | 0,047 (0 %) | 0,715 (0 %) | 1,69 (0 %) | 2.462 (34 %) | 4.871 (66 %) | 7.336 |
| mushroom | 0,05 | 1,32 (0 %) | 0,074 (0 %) | 0,949 (0 %) | 2,27 (0 %) | 263 (21 %) | 1.001 (79 %) | 1.267 |
| mushroom | 0,03 | 1,33 (0 %) | 0,074 (0 %) | 0,962 (0 %) | 2,36 (0 %) | 814 (23 %) | 2.767 (77 %) | 3.587 |
| mushroom | 0,02 | 1,33 (0 %) | 0,075 (0 %) | 0,961 (0 %) | 2,46 (0 %) | 1.739 (21 %) | 6.710 (79 %) | 8.451 |
| mushroom | 0,01 | 1,31 (0 %) | 0,074 (0 %) | 0,954 (0 %) | 2,41 (0 %) | 6.519 (14 %) | 41.513 (86 %) | 47.995 |
| accidents | 0,3 | 88,3 (20 %) | 4,48 (1 %) | 75,8 (17 %) | 102 (23 %) | 150 (33 %) | 30,3 (7 %) | 448 |
| accidents | 0,2 | 86,8 (6 %) | 4,45 (0 %) | 92,2 (7 %) | 225 (17 %) | 691 (51 %) | 247 (18 %) | 1.351 |
| accidents | 0,15 | 86,7 (3 %) | 4,46 (0 %) | 102 (3 %) | 344 (11 %) | 1.634 (53 %) | 914 (30 %) | 3.081 |
| accidents | 0,1 | 90,8 (1 %) | 4,48 (0 %) | 109 (1 %) | 406 (4 %) | 5.005 (49 %) | 4.652 (45 %) | 10.286 |
| T10I4D100K | 0,0002 | 9,17 (3 %) | 0,415 (0 %) | 8,77 (3 %) | 51,8 (19 %) | 190 (68 %) | 16,5 (6 %) | 278 |
| T10I4D100K | 0,0001 | 9,17 (2 %) | 0,418 (0 %) | 8,39 (2 %) | 53,8 (12 %) | 335 (73 %) | 51,3 (11 %) | 459 |
| T10I4D100K | 0,00005 | 9,01 (1 %) | 0,426 (0 %) | 8,59 (1 %) | 54,5 (4 %) | 789 (65 %) | 353 (29 %) | 1.216 |
| T10I4D100K | 0,00003 | 9,31 (0 %) | 0,404 (0 %) | 8,12 (0 %) | 51,2 (2 %) | 1.689 (54 %) | 1.362 (44 %) | 3.116 |
| retail | 0,0002 | 9,93 (6 %) | 0,383 (0 %) | 7,82 (4 %) | 48,0 (28 %) | 99,4 (57 %) | 8,01 (5 %) | 174 |
| retail | 0,0001 | 9,86 (3 %) | 0,378 (0 %) | 7,91 (3 %) | 47,2 (16 %) | 191 (66 %) | 34,2 (12 %) | 291 |
| retail | 0,00005 | 9,78 (1 %) | 0,378 (0 %) | 8,05 (1 %) | 48,2 (5 %) | 516 (50 %) | 440 (43 %) | 1.025 |
| retail | 0,00003 | 10,1 (0 %) | 0,393 (0 %) | 8,39 (0 %) | 50,3 (0 %) | 3.173 (23 %) | 10.336 (76 %) | 13.580 |
| kosarak | 0,002 | 155 (20 %) | 4,20 (1 %) | 57,3 (7 %) | 178 (23 %) | 378 (48 %) | 6,47 (1 %) | 782 |
| kosarak | 0,001 | 157 (8 %) | 4,21 (0 %) | 67,9 (4 %) | 301 (16 %) | 1.130 (58 %) | 282 (15 %) | 1.936 |
| kosarak | 0,0009 | 157 (5 %) | 4,17 (0 %) | 69,4 (2 %) | 313 (10 %) | 1.908 (60 %) | 725 (23 %) | 3.166 |
| kosarak | 0,00085 | 156 (2 %) | 4,29 (0 %) | 68,1 (1 %) | 319 (3 %) | 5.686 (61 %) | 3.024 (33 %) | 9.260 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 15,7 k | 1,09 | 1,22 | 0,9× | 0,986 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0048 | 0,0051 | 0,132 | 81 % | 4,7× |
| chess | 0,45 | 18,6 k | 1,57 | 1,25 | 1,3× | 1,01 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0044 | 0,132 | 81 % | 6,7× |
| chess | 0,4 | 20,0 k | 1,61 | 1,34 | 1,2× | 1,09 | 0,017 | 0,016 | 0,034 | 0,032 | 0,0051 | 0,0051 | 0,139 | 81 % | 6,5× |
| chess | 0,35 | 26,0 k | 1,69 | 1,36 | 1,2× | 1,11 | 0,018 | 0,015 | 0,035 | 0,031 | 0,0051 | 0,0051 | 0,140 | 82 % | 6,8× |
| mushroom | 0,05 | 22,3 k | 2,27 | 1,88 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0050 | 0,137 | 87 % | 9,5× |
| mushroom | 0,03 | 25,3 k | 2,36 | 2,03 | 1,2× | 1,78 | 0,015 | 0,015 | 0,031 | 0,032 | 0,0051 | 0,0051 | 0,141 | 88 % | 9,5× |
| mushroom | 0,02 | 26,1 k | 2,46 | 2,03 | 1,2× | 1,78 | 0,015 | 0,015 | 0,031 | 0,032 | 0,0053 | 0,0051 | 0,142 | 88 % | 9,9× |
| mushroom | 0,01 | 26,6 k | 2,41 | 2,03 | 1,2× | 1,79 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0051 | 0,0051 | 0,143 | 88 % | 9,8× |
| accidents | 0,3 | 528,0 k | 102 | 5,06 | 20× | 4,66 | 0,059 | 0,018 | 0,058 | 0,076 | 0,014 | 0,013 | 0,163 | 92 % | 253× |
| accidents | 0,2 | 1,59 M | 225 | 5,47 | 41× | 4,92 | 0,079 | 0,017 | 0,129 | 0,075 | 0,032 | 0,028 | 0,196 | 90 % | 404× |
| accidents | 0,15 | 2,27 M | 344 | 5,66 | 61× | 4,99 | 0,088 | 0,018 | 0,190 | 0,074 | 0,043 | 0,037 | 0,229 | 88 % | 507× |
| accidents | 0,1 | 2,87 M | 406 | 5,99 | 68× | 5,15 | 0,095 | 0,018 | 0,255 | 0,076 | 0,055 | 0,046 | 0,279 | 86 % | 485× |
| T10I4D100K | 0,0002 | 714,6 k | 51,8 | 1,13 | 46× | 0,712 | 0,015 | 0,016 | 0,077 | 0,044 | 0,016 | 0,014 | 0,234 | 63 % | 124× |
| T10I4D100K | 0,0001 | 714,7 k | 53,8 | 1,14 | 47× | 0,715 | 0,015 | 0,016 | 0,079 | 0,044 | 0,017 | 0,014 | 0,232 | 63 % | 128× |
| T10I4D100K | 0,00005 | 714,7 k | 54,5 | 1,14 | 48× | 0,712 | 0,015 | 0,016 | 0,079 | 0,045 | 0,016 | 0,015 | 0,240 | 63 % | 128× |
| T10I4D100K | 0,00003 | 714,7 k | 51,2 | 1,08 | 47× | 0,667 | 0,014 | 0,016 | 0,074 | 0,042 | 0,015 | 0,013 | 0,234 | 62 % | 124× |
| retail | 0,0002 | 625,6 k | 48,0 | 1,27 | 38× | 0,854 | 0,015 | 0,016 | 0,080 | 0,045 | 0,015 | 0,014 | 0,236 | 67 % | 114× |
| retail | 0,0001 | 653,2 k | 47,2 | 1,27 | 37× | 0,850 | 0,015 | 0,016 | 0,082 | 0,044 | 0,015 | 0,014 | 0,235 | 67 % | 113× |
| retail | 0,00005 | 666,2 k | 48,2 | 1,20 | 40× | 0,792 | 0,015 | 0,016 | 0,079 | 0,042 | 0,014 | 0,013 | 0,232 | 66 % | 117× |
| retail | 0,00003 | 672,7 k | 50,3 | 1,28 | 39× | 0,854 | 0,015 | 0,016 | 0,083 | 0,044 | 0,016 | 0,014 | 0,238 | 67 % | 119× |
| kosarak | 0,002 | 1,99 M | 178 | 3,64 | 49× | 2,85 | 0,024 | 0,019 | 0,226 | 0,171 | 0,056 | 0,046 | 0,249 | 78 % | 225× |
| kosarak | 0,001 | 2,90 M | 301 | 4,20 | 72× | 3,02 | 0,026 | 0,020 | 0,413 | 0,174 | 0,093 | 0,097 | 0,352 | 72 % | 255× |
| kosarak | 0,0009 | 3,02 M | 313 | 4,13 | 76× | 2,97 | 0,026 | 0,019 | 0,378 | 0,174 | 0,097 | 0,103 | 0,364 | 72 % | 269× |
| kosarak | 0,00085 | 3,08 M | 319 | 4,48 | 71× | 3,22 | 0,028 | 0,020 | 0,450 | 0,179 | 0,100 | 0,111 | 0,376 | 72 % | 253× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 236 | 457 | 0,5× | 17,2 | 14× | 27× | 1 | 1 | 5,4 | 1,08 | 4.190 |
| chess | 0,45 | 2,83 M | 475 | 880 | 0,5× | 33,3 | 14× | 26× | 1 | 1 | 5,2 | 1,04 | 8.594 |
| chess | 0,4 | 6,44 M | 1.144 | 2.835 | 0,4× | 133 | 8,6× | 21× | 2 | 2 | 4,0 | 1,02 | 35.632 |
| chess | 0,35 | 15,11 M | 2.462 | 6.078 | 0,4× | 284 | 8,7× | 21× | 2 | 2 | 4,4 | 1,01 | 76.406 |
| mushroom | 0,05 | 3,76 M | 263 | 239 | 1,1× | 22,1 | 12× | 11× | 2 | 2 | 10,7 | 2,77 | 5.066 |
| mushroom | 0,03 | 9,99 M | 814 | 375 | 2,2× | 28,5 | 29× | 13× | 2 | 2 | 8,1 | 1,64 | 10.276 |
| mushroom | 0,02 | 22,56 M | 1.739 | 975 | 1,8× | 41,8 | 42× | 23× | 2 | 2 | 10,8 | 1,11 | 21.104 |
| mushroom | 0,01 | 90,75 M | 6.519 | 5.977 | 1,1× | 230 | 28× | 26× | 2 (lotes) | 2 (lotes) | 7,9 | 4,87 | 67.780 |
| accidents | 0,3 | 149,5 k | 150 | 97,1 | 1,5× | 47,6 | 3,1× | 2,0× | 1 | 1 | 3,4 | 10,04 | 2.917 |
| accidents | 0,2 | 889,9 k | 691 | 536 | 1,3× | 134 | 5,2× | 4,0× | 1 | 1 | 5,6 | 4,43 | 15.754 |
| accidents | 0,15 | 2,68 M | 1.634 | 1.074 | 1,5× | 205 | 8,0× | 5,2× | 1 | 1 | 5,2 | 2,88 | 44.497 |
| accidents | 0,1 | 10,69 M | 5.005 | 9.522 | 0,5× | 825 | 6,1× | 12× | 2 | 2 | 8,5 | 1,45 | 308.921 |
| T10I4D100K | 0,0002 | 129,9 k | 190 | 5,98 | 32× | 5,93 | 32× | 1,0× | 1 | 1 | 4,8 | 1,49 | 4.297 |
| T10I4D100K | 0,0001 | 411,4 k | 335 | 16,1 | 21× | 11,5 | 29× | 1,4× | 1 | 1 | 6,5 | 1,25 | 9.759 |
| T10I4D100K | 0,00005 | 1,92 M | 789 | 53,2 | 15× | 30,8 | 26× | 1,7× | 1 | 1 | 6,2 | 1,05 | 24.483 |
| T10I4D100K | 0,00003 | 6,17 M | 1.689 | 284 | 6,0× | 133 | 13× | 2,1× | 2 | 2 | 7,3 | 1,03 | 82.196 |
| retail | 0,0002 | 67,2 k | 99,4 | 3,82 | 26× | 4,94 | 20× | 0,8× | 1 | 1 | 22,4 | 1,28 | 3.909 |
| retail | 0,0001 | 240,9 k | 191 | 30,7 | 6,2× | 9,78 | 20× | 3,1× | 1 | 1 | 210,1 | 1,30 | 5.690 |
| retail | 0,00005 | 1,51 M | 516 | 402 | 1,3× | 29,6 | 17× | 14× | 1 | 1 | 1.020,4 | 1,36 | 9.041 |
| retail | 0,00003 | 20,65 M | 3.173 | 5.636 | 0,6× | 421 | 7,5× | 13× | 2 | 2 | 1.645,0 | 2,34 | 32.156 |
| kosarak | 0,002 | 39,5 k | 378 | 37,9 | 10,0× | 14,5 | 26× | 2,6× | 1 | 1 | 16,4 | 1,56 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.130 | 521 | 2,2× | 26,9 | 42× | 19× | 1 | 1 | 134,4 | 1,01 | 21.462 |
| kosarak | 0,0009 | 1,79 M | 1.908 | 930 | 2,1× | 47,2 | 40× | 20× | 1 | 1 | 137,1 | 1,00 | 58.292 |
| kosarak | 0,00085 | 6,46 M | 5.686 | 9.414 | 0,6× | 287 | 20× | 33× | 2 | 2 | 222,6 | 1,00 | 537.648 |
