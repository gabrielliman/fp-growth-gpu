# FP-Growth em GPU: relatório detalhado por fase — suportes reduzidos

Mesmo relatório de `reports/relatorio_fases_suporte_padrao.md`, com os **suportes reduzidos** (`FPG_SET=low`): suportes abaixo dos usuais na literatura, escolhidos para que o sequencial leve de 0,16 s a 47 s e o problema tenha trabalho de sobra para a GPU. As descrições das implementações são as mesmas; todos os números, tabelas e leituras foram calculados a partir de `results/low_support/` por `scripts/relatorio_fases.py`.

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
| Contagem de suporte | histograma por bloco em memória compartilhada | 3,8× | 17× | 129× | 18× |
| Pré-processamento | scans + ordenação segmentada | 3,1× | 22× | 61× | 15× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,8× | 39× | 75× | 14× |
| Mineração | fila global dinâmica + blocos persistentes | 3,1× | 15× | 42× | 15× |
| **Núcleo** (as 4 fases acima) | — | **6,1×** | **17×** | **44×** | **16×** |
| Núcleo + transferências | — | 1,8× | 7,3× | 31× | 8,4× |
| **Ponta a ponta** (com leitura e escrita) | — | **1,4×** | **2,9×** | **9,0×** | **2,9×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **38,82 s para 3,11 s (12×)**, e o tempo total cai de **121,11 s para 63,53 s (1,9×)**.

Leituras principais:

- **Com os suportes reduzidos, todas as configurações têm trabalho de sobra.** A mineração sequencial leva de 86,5 ms a 6.424 ms e o tempo total sequencial de 157 ms a 46.663 ms.
- **Construção:** ganha 20×–75× nas árvores com 100 mil nós ou mais (16 configurações) e perde (0,9×–0,9×) nas 1 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 24 das 24 configurações. A fila dinâmica só faz diferença onde há carga grande e desigual: até 33× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 2 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,9–9,8 ms (seção 11).
- **Ponta a ponta:** 1,4×–9,0×. A GPU é mais rápida que o sequencial em todas as configurações.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 132–192 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,45) | 0,953 (0 %) | 0,046 (0 %) | 0,790 (0 %) | 1,54 (0 %) | 476 (38 %) | 782 (62 %) | 1.261 |
| mushroom (0,03) | 1,20 (0 %) | 0,076 (0 %) | 0,950 (0 %) | 2,32 (0 %) | 800 (22 %) | 2.779 (78 %) | 3.583 |
| accidents (0,2) | 83,9 (6 %) | 4,47 (0 %) | 92,2 (7 %) | 225 (17 %) | 677 (51 %) | 244 (18 %) | 1.332 |
| T10I4D100K (0,0001) | 8,07 (2 %) | 0,409 (0 %) | 8,18 (2 %) | 50,5 (11 %) | 326 (73 %) | 50,8 (11 %) | 447 |
| retail (0,0001) | 9,18 (4 %) | 0,382 (0 %) | 7,87 (3 %) | 47,8 (18 %) | 159 (62 %) | 33,9 (13 %) | 259 |
| kosarak (0,001) | 150 (8 %) | 4,23 (0 %) | 65,0 (3 %) | 303 (16 %) | 1.108 (59 %) | 258 (14 %) | 1.888 |

No conjunto inteiro (apêndice A):

- **Mineração:** 14 %–73 % do total.
- **Construção:** 0 %–28 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–20 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 1 %–86 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,959–1,25 ms em chess e mushroom, 8,44–9,26 ms em T10I4D100K e retail, 84 ms em accidents e 152 ms em kosarak.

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
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,7× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,47 | 1,89 | 0,036 | 53× | 124× |
| T10I4D100K | 1,01 M | 0,418 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,385 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,26 | 1,08 | 0,173 | 6,2× | 25× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,117 ms, muito mais que o kernel, e o speedup da fase vai de 3,8× a 129× (média geométrica 18×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,5 / 0,35 | 0,829 / 0,710 | 0,232 / 0,230 | 3,6× / 3,1× |
| mushroom | 0,05 / 0,01 | 0,976 / 0,967 | 0,234 / 0,232 | 4,2× / 4,2× |
| accidents | 0,3 / 0,1 | 76,2 / 107 | 1,67 / 1,75 | 46× / 61× |
| T10I4D100K | 0,0002 / 0,00003 | 8,46 / 8,39 | 0,347 / 0,331 | 24× / 25× |
| retail | 0,0002 / 0,00003 | 7,99 / 8,15 | 0,386 / 0,391 | 21× / 21× |
| kosarak | 0,002 / 0,00085 | 57,6 / 69,6 | 1,95 / 2,20 | 29× / 32× |

Faixa: 3,1×–61×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,093 | 5,2 GB/s |
| mushroom | 0,8 MB | 0,120 | 6,5 GB/s |
| accidents | 47,4 MB | 2,62 | 18,1 GB/s |
| T10I4D100K | 4,4 MB | 0,286 | 15,5 GB/s |
| retail | 4,0 MB | 0,266 | 15,0 GB/s |
| kosarak | 36,0 MB | 1,96 | 18,4 GB/s |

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
| chess | 0,5 | 15,7 k | 1,08 | 1,23 | 0,9× | 0,988 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,134 | 80 % | 4,5× |
| chess | 0,35 | 26,0 k | 1,67 | 1,36 | 1,2× | 1,11 | 0,017 | 0,015 | 0,035 | 0,031 | 0,0053 | 0,0051 | 0,138 | 82 % | 6,8× |
| mushroom | 0,05 | 22,3 k | 2,29 | 1,89 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0048 | 0,140 | 87 % | 9,6× |
| mushroom | 0,01 | 26,6 k | 2,45 | 2,04 | 1,2× | 1,79 | 0,015 | 0,016 | 0,031 | 0,032 | 0,0059 | 0,0051 | 0,142 | 88 % | 9,9× |
| accidents | 0,3 | 528,0 k | 98,9 | 5,06 | 20× | 4,67 | 0,060 | 0,017 | 0,058 | 0,076 | 0,014 | 0,012 | 0,161 | 92 % | 249× |
| accidents | 0,1 | 2,87 M | 397 | 5,90 | 67× | 5,09 | 0,094 | 0,018 | 0,253 | 0,074 | 0,054 | 0,045 | 0,277 | 86 % | 487× |
| T10I4D100K | 0,0002 | 714,6 k | 51,9 | 1,13 | 46× | 0,712 | 0,015 | 0,016 | 0,077 | 0,044 | 0,016 | 0,014 | 0,235 | 63 % | 124× |
| T10I4D100K | 0,00003 | 714,7 k | 54,5 | 1,07 | 51× | 0,665 | 0,014 | 0,016 | 0,074 | 0,042 | 0,015 | 0,014 | 0,228 | 62 % | 134× |
| retail | 0,0002 | 625,6 k | 44,7 | 1,27 | 35× | 0,851 | 0,014 | 0,016 | 0,079 | 0,044 | 0,015 | 0,014 | 0,235 | 67 % | 107× |
| retail | 0,00003 | 672,7 k | 51,4 | 1,28 | 40× | 0,854 | 0,014 | 0,016 | 0,083 | 0,044 | 0,015 | 0,014 | 0,234 | 67 % | 122× |
| kosarak | 0,002 | 1,99 M | 183 | 3,70 | 49× | 2,90 | 0,025 | 0,019 | 0,234 | 0,173 | 0,056 | 0,048 | 0,254 | 78 % | 228× |
| kosarak | 0,00085 | 3,08 M | 319 | 4,48 | 71× | 3,22 | 0,028 | 0,020 | 0,447 | 0,179 | 0,100 | 0,111 | 0,378 | 72 % | 254× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (16 configurações): 20×–75× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 49× com 1,99 M nós a 71× com 3,08 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 8 configurações): 0,9×–1,2×. A GPU perde em 1 delas (chess 0,5): a construção sequencial leva 1,08–1,08 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–92 % do tempo da fase. Sem ela, o resto seria 4,5×–496× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,111 ms mesmo com 3,08 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 389× sobre o sequencial (accidents 0,1), e a GPU passaria a ganhar em 1 das 1 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 86,5 ms a 6.424 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 230 | 467 | **0,5×** | 5,4 |
| chess | 0,35 | 15,11 M | 2.512 | 6.182 | **0,4×** | 4,4 |
| mushroom | 0,05 | 3,76 M | 251 | 245 | 1,0× | 10,7 |
| mushroom | 0,01 | 90,75 M | 6.424 | 6.084 | 1,1× | 7,9 |
| accidents | 0,3 | 149,5 k | 144 | 99,2 | 1,5× | 3,4 |
| accidents | 0,1 | 10,69 M | 4.924 | 9.724 | **0,5×** | 8,5 |
| T10I4D100K | 0,0002 | 129,9 k | 185 | 5,97 | 31× | 4,8 |
| T10I4D100K | 0,00003 | 6,17 M | 1.607 | 287 | 5,6× | 7,3 |
| retail | 0,0002 | 67,2 k | 86,5 | 3,87 | 22× | 22,2 |
| retail | 0,00003 | 20,65 M | 2.903 | 5.707 | **0,5×** | 1.650,2 |
| kosarak | 0,002 | 39,5 k | 373 | 38,7 | 9,6× | 16,0 |
| kosarak | 0,00085 | 6,46 M | 4.816 | 9.511 | **0,5×** | 221,5 |

A estática é **mais lenta que a CPU em 7 das 24 configurações** (chess 0,5, chess 0,45, chess 0,4, chess 0,35, accidents 0,1, retail 0,00003, kosarak 0,00085), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,5× a 31×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,00085, em que um único item domina o kernel (razão bloco mais lento / média de 221).

Distribuição do tempo por bloco (suporte intermediário):

| Dataset | minsup | Blocos (itens) | Bloco mais lento (ms) | Média (ms) | Eficiência* |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,45 | 39 | 966 | 187 | 3 % |
| mushroom | 0,03 | 82 | 208 | 25,6 | 4 % |
| accidents | 0,2 | 48 | 580 | 103 | 3 % |
| T10I4D100K | 0,0001 | 867 | 15,1 | 2,26 | 51 % |
| retail | 0,0001 | 8.919 | 29,4 | 0,141 | 17 % |
| kosarak | 0,001 | 1.259 | 560 | 4,20 | 4 % |

\* trabalho total dividido por 256 blocos residentes, sobre o tempo do bloco mais lento.

### 9.3 Ideia 2 — Mineração dinâmica: fila global de tarefas com blocos persistentes

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas; terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` = 64):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,5 | 230 | 467 | 17,3 | 13× | 27× | 5,4 → 1,08 | 4.190 |
| chess | 0,35 | 2.512 | 6.182 | 285 | 8,8× | 22× | 4,4 → 1,01 | 76.406 |
| mushroom | 0,05 | 251 | 245 | 22,5 | 11× | 11× | 10,7 → 2,89 | 5.066 |
| mushroom | 0,01 | 6.424 | 6.084 | 232 | 28× | 26× | 7,9 → 4,91 | 67.780 |
| accidents | 0,3 | 144 | 99,2 | 46,4 | 3,1× | 2,1× | 3,4 → 9,75 | 2.917 |
| accidents | 0,1 | 4.924 | 9.724 | 833 | 5,9× | 12× | 8,5 → 1,48 | 308.916 |
| T10I4D100K | 0,0002 | 185 | 5,97 | 6,00 | 31× | 1,0× | 4,8 → 1,51 | 4.297 |
| T10I4D100K | 0,00003 | 1.607 | 287 | 134 | 12× | 2,1× | 7,3 → 1,03 | 82.196 |
| retail | 0,0002 | 86,5 | 3,87 | 4,93 | 18× | 0,8× | 22,2 → 1,27 | 3.909 |
| retail | 0,00003 | 2.903 | 5.707 | 421 | 6,9× | 14× | 1.650,2 → 2,31 | 32.156 |
| kosarak | 0,002 | 373 | 38,7 | 14,6 | 26× | 2,7× | 16,0 → 1,59 | 1.262 |
| kosarak | 0,00085 | 4.816 | 9.511 | 291 | 17× | 33× | 221,5 → 1,00 | 537.648 |

Resumo: a dinâmica é mais rápida que a CPU em 24 das 24 configurações (3,1×–42×, média geométrica 15×) e 0,8×–33× em relação à estática.

**Por regime:**

- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 2 configurações (T10I4D100K 0,0002, retail 0,0002), por 0,8×–1,0×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,35 22×, kosarak 0,00085 33× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 10): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

**Eficiência de balanceamento** (suporte intermediário):

| Dataset | minsup | Estática | Dinâmica |
| --- | --- | ---: | ---: |
| chess | 0,45 | 3 % | 96 % |
| mushroom | 0,03 | 4 % | 65 % |
| accidents | 0,2 | 3 % | 21 % |
| T10I4D100K | 0,0001 | 51 % | 80 % |
| retail | 0,0001 | 17 % | 77 % |
| kosarak | 0,001 | 4 % | 99 % |

### 9.4 Ideia 3 — Ajuste da granularidade (`grain`)

Mineração dinâmica em ms, suporte intermediário; o melhor em negrito:

| Dataset | minsup | Estática | g = 0 | g = 16 | g = 64 | g = 256 | g = 1024 | g = 4096 | Melhor vs. estática | 64 vs. melhor |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,45 | 898 | 141 | 34,1 | **33,6** | 59,2 | 364 | 905 | 27× | 1,0× |
| mushroom | 0,03 | 375 | 20,5 | **19,2** | 28,5 | 123 | 179 | 296 | 20× | 1,5× |
| accidents | 0,2 | 545 | **129** | 138 | 133 | 135 | 145 | 155 | 4,2× | 1,0× |
| T10I4D100K | 0,0001 | 16,6 | 12,0 | **11,2** | 11,4 | 11,8 | 12,0 | 14,7 | 1,5× | 1,0× |
| retail | 0,0001 | 31,2 | 13,9 | 10,3 | **9,79** | 35,5 | 33,6 | 33,8 | 3,2× | 1,0× |
| kosarak | 0,001 | 525 | 30,4 | 28,2 | **27,0** | 28,7 | 202 | 543 | 19× | 1,0× |

O melhor grain fica entre 0 e 64. O padrão 64 fica a até 1,5× do melhor (mushroom 0,03; a causa não foi investigada); nos outros datasets fica a no máximo 1,0×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak).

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
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,9–9,8 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 281 | 4.950 | 3.722 |
| mushroom | 0,01 | 90,75 M | 3.266 | 40.234 | 25.632 |
| accidents | 0,1 | 10,69 M | 400 | 4.641 | 3.110 |
| T10I4D100K | 0,00003 | 6,17 M | 70,1 | 1.354 | 735 |
| retail | 0,00003 | 20,65 M | 343 | 10.355 | 5.794 |
| kosarak | 0,00085 | 6,46 M | 115 | 3.017 | 2.353 |

Com os suportes reduzidos, a maior saída tem 90,75 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,01: 40.234 de 46.663 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 867 | 21,0 | 287 | 1,50 | 0,227 |
| chess | 0,35 | 12.227 | 58,0 | 4.297 | 1,51 | 7,01 |
| mushroom | 0,05 | 2.240 | 32,0 | 868 | 0,944 | 1,77 |
| mushroom | 0,01 | 81.893 | 331 | 29.141 | 0,930 | 7,33 |
| accidents | 0,3 | 313 | 24,9 | 168 | 7,13 | 1,95 |
| accidents | 0,1 | 11.882 | 93,7 | 4.450 | 9,79 | 11,0 |
| T10I4D100K | 0,0002 | 101 | 24,5 | 30,2 | 1,14 | 1,16 |
| T10I4D100K | 0,00003 | 3.479 | 37,3 | 950 | 1,30 | 1,16 |
| retail | 0,0002 | 74,3 | 26,6 | 23,3 | 2,08 | 1,32 |
| retail | 0,00003 | 16.602 | 108 | 6.572 | 3,77 | 3,28 |
| kosarak | 0,002 | 227 | 24,3 | 182 | 6,12 | 1,31 |
| kosarak | 0,00085 | 5.452 | 54,2 | 2.921 | 6,25 | 3,60 |

Antes, 21–331 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,9–9,8 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é -0,1–11,0 ms. O tempo total da dinâmica caiu até 52.752 ms por execução (mediana 1.054 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 4 para 0.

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
| chess | 0,5 | 232 | 18,9 | 367 | 305 | FP dinâmica | 16× |
| chess | 0,45 | 479 | 34,8 | 966 | 584 | FP dinâmica | 17× |
| chess | 0,4 | 1.147 | 135 | 3.540 | 1.277 | FP dinâmica | 9,4× |
| chess | 0,35 | 2.514 | 287 | 12.641 | 3.185 | FP dinâmica | 11× |
| mushroom | 0,05 | 254 | 24,8 | 1.273 | 727 | FP dinâmica | 29× |
| mushroom | 0,03 | 804 | 30,7 | 6.280 | 2.257 | FP dinâmica | 74× |
| mushroom | 0,02 | 1.746 | 44,2 | 18.383 | 5.074 | FP dinâmica | 115× |
| mushroom | 0,01 | 6.427 | 234 | 92.881 | 19.680 | FP dinâmica | 84× |
| accidents | 0,3 | 324 | 53,2 | 121 | 121 | FP dinâmica | 2,3× |
| accidents | 0,2 | 998 | 135 | 378 | 325 | FP dinâmica | 2,4× |
| accidents | 0,15 | 2.053 | 208 | 1.150 | 825 | FP dinâmica | 4,0× |
| accidents | 0,1 | 5.433 | 840 | 8.378 | 3.097 | FP dinâmica | 3,7× |
| T10I4D100K | 0,0002 | 246 | 7,51 | 267 | 138 | FP dinâmica | 18× |
| T10I4D100K | 0,0001 | 385 | 13,0 | 730 | 514 | FP dinâmica | 40× |
| T10I4D100K | 0,00005 | 818 | 32,4 | 2.518 | 2.607 | FP dinâmica | 78× |
| T10I4D100K | 0,00003 | 1.670 | 135 | 10.188 | 8.794 | FP dinâmica | 65× |
| retail | 0,0002 | 140 | 6,62 | 1.086 | 637 | FP dinâmica | 96× |
| retail | 0,0001 | 215 | 11,5 | 2.994 | 1.306 | FP dinâmica | 113× |
| retail | 0,00005 | 493 | 31,4 | 7.081 | 2.463 | FP dinâmica | 79× |
| retail | 0,00003 | 2.963 | 422 | 41.404 | 8.238 | FP dinâmica | 20× |
| kosarak | 0,002 | 618 | 20,3 | 121 | 159 | FP dinâmica | 6,0× |
| kosarak | 0,001 | 1.480 | 33,3 | 534 | 836 | FP dinâmica | 16× |
| kosarak | 0,0009 | 2.169 | 53,8 | 938 | 1.488 | FP dinâmica | 17× |
| kosarak | 0,00085 | 5.210 | 297 | 3.701 | 4.587 | FP dinâmica | 12× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,5 | 556 | 287 | 754 | 741 | FP dinâmica |
| chess | 0,45 | 1.261 | 679 | 1.889 | 1.661 | FP dinâmica |
| chess | 0,4 | 3.082 | 1.710 | 5.829 | 3.904 | FP dinâmica |
| chess | 0,35 | 7.457 | 4.297 | 18.790 | 9.704 | FP dinâmica |
| mushroom | 0,05 | 1.250 | 868 | 2.575 | 2.149 | FP dinâmica |
| mushroom | 0,03 | 3.583 | 2.367 | 10.013 | 6.389 | FP dinâmica |
| mushroom | 0,02 | 8.573 | 5.703 | 27.272 | 15.423 | FP dinâmica |
| mushroom | 0,01 | 46.663 | 29.141 | 145.485 | 78.759 | FP dinâmica |
| accidents | 0,3 | 439 | 168 | 240 | 233 | FP dinâmica |
| accidents | 0,2 | 1.332 | 410 | 706 | 674 | FP dinâmica |
| accidents | 0,15 | 3.051 | 945 | 2.087 | 1.952 | FP dinâmica |
| accidents | 0,1 | 10.159 | 4.450 | 12.340 | 8.042 | FP dinâmica |
| T10I4D100K | 0,0002 | 271 | 30,2 | 293 | 163 | FP dinâmica |
| T10I4D100K | 0,0001 | 447 | 64,3 | 800 | 575 | FP dinâmica |
| T10I4D100K | 0,00005 | 1.179 | 261 | 2.925 | 2.977 | FP dinâmica |
| T10I4D100K | 0,00003 | 3.032 | 950 | 11.758 | 10.290 | FP dinâmica |
| retail | 0,0002 | 157 | 23,3 | 1.124 | 664 | FP dinâmica |
| retail | 0,0001 | 259 | 47,4 | 3.072 | 1.359 | FP dinâmica |
| retail | 0,00005 | 940 | 322 | 7.458 | 2.875 | FP dinâmica |
| retail | 0,00003 | 13.339 | 6.572 | 48.307 | 16.773 | FP dinâmica |
| kosarak | 0,002 | 773 | 182 | 289 | 324 | FP dinâmica |
| kosarak | 0,001 | 1.888 | 384 | 908 | 1.241 | FP dinâmica |
| kosarak | 0,0009 | 3.050 | 747 | 1.666 | 2.342 | FP dinâmica |
| kosarak | 0,00085 | 8.374 | 2.921 | 6.543 | 8.000 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 24 configurações: chess 0,5, chess 0,45, chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,3, accidents 0,2, accidents 0,15, accidents 0,1, T10I4D100K 0,0002, T10I4D100K 0,0001, T10I4D100K 0,00005, T10I4D100K 0,00003, retail 0,0002, retail 0,0001, retail 0,00005, retail 0,00003, kosarak 0,002, kosarak 0,001, kosarak 0,0009, kosarak 0,00085.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 24 das 24 configurações (até 115×) e mais lento em 0.
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 9,4×–17×; mushroom 29×–115×; accidents 2,3×–4,0×; T10I4D100K 18×–78×; retail 20×–113×; kosarak 6,0×–17×.

**Leitura (tempo total).** FP dinâmica vence em 24.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 556 | 43,4 | 404 | 287 | 1,9× | 0,2× | 1,4× |
| chess | 0,45 | 1.261 | 88,8 | 932 | 679 | 1,9× | 0,1× | 1,4× |
| chess | 0,4 | 3.082 | 185 | 2.200 | 1.710 | 1,8× | 0,1× | 1,3× |
| chess | 0,35 | 7.457 | 414 | 5.496 | 4.297 | 1,7× | 0,10× | 1,3× |
| mushroom | 0,05 | 1.250 | 81,5 | 1.125 | 868 | 1,4× | 0,09× | 1,3× |
| mushroom | 0,03 | 3.583 | 209 | 3.056 | 2.367 | 1,5× | 0,09× | 1,3× |
| mushroom | 0,02 | 8.573 | 466 | 7.356 | 5.703 | 1,5× | 0,08× | 1,3× |
| mushroom | 0,01 | 46.663 | 1.809 | 46.646 | 29.141 | 1,6× | 0,06× | 1,6× |
| accidents | 0,3 | 439 | 443 | 265 | 168 | 2,6× | 2,6× | 1,6× |
| accidents | 0,2 | 1.332 | 873 | 666 | 410 | 3,2× | 2,1× | 1,6× |
| accidents | 0,15 | 3.051 | 1.330 | 1.570 | 945 | 3,2× | 1,4× | 1,7× |
| accidents | 0,1 | 10.159 | 2.489 | 5.938 | 4.450 | 2,3× | 0,6× | 1,3× |
| T10I4D100K | 0,0002 | 271 | 208 | 100 | 30,2 | 9,0× | 6,9× | 3,3× |
| T10I4D100K | 0,0001 | 447 | 279 | 167 | 64,3 | 7,0× | 4,3× | 2,6× |
| T10I4D100K | 0,00005 | 1.179 | 414 | 506 | 261 | 4,5× | 1,6× | 1,9× |
| T10I4D100K | 0,00003 | 3.032 | 663 | 1.597 | 950 | 3,2× | 0,7× | 1,7× |
| retail | 0,0002 | 157 | 123 | 80,9 | 23,3 | 6,7× | 5,3× | 3,5× |
| retail | 0,0001 | 259 | 167 | 122 | 47,4 | 5,5× | 3,5× | 2,6× |
| retail | 0,00005 | 940 | 268 | 602 | 322 | 2,9× | 0,8× | 1,9× |
| retail | 0,00003 | 13.339 | 869 | 11.189 | 6.572 | 2,0× | 0,1× | 1,7× |
| kosarak | 0,002 | 773 | 968 | 380 | 182 | 4,2× | 5,3× | 2,1× |
| kosarak | 0,001 | 1.888 | 1.613 | 840 | 384 | 4,9× | 4,2× | 2,2× |
| kosarak | 0,0009 | 3.050 | 1.794 | 1.420 | 747 | 4,1× | 2,4× | 1,9× |
| kosarak | 0,00085 | 8.374 | 2.111 | 4.628 | 2.921 | 2,9× | 0,7× | 1,6× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 1,4× | 2,9× | 9,0× | 2,9× | 0 de 24 |
| Borgelt | 0,06× | 0,8× | 6,9× | 0,7× | 13 de 24 |
| OpenMP | 1,3× | 1,6× | 3,5× | 1,8× | 0 de 24 |

A CPU mais rápida em cada configuração: Borgelt em 15; OpenMP em 9.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 232 | 74,5 | 18,9 | 3,1× | 4,0× |
| chess | 0,45 | 479 | 145 | 34,8 | 3,3× | 4,2× |
| chess | 0,4 | 1.147 | 269 | 135 | 4,3× | 2,0× |
| chess | 0,35 | 2.514 | 592 | 287 | 4,2× | 2,1× |
| mushroom | 0,05 | 254 | 125 | 24,8 | 2,0× | 5,1× |
| mushroom | 0,03 | 804 | 299 | 30,7 | 2,7× | 9,8× |
| mushroom | 0,02 | 1.746 | 618 | 44,2 | 2,8× | 14× |
| mushroom | 0,01 | 6.427 | 2.328 | 234 | 2,8× | 10,0× |
| accidents | 0,3 | 324 | 147 | 53,2 | 2,2× | 2,8× |
| accidents | 0,2 | 998 | 340 | 135 | 2,9× | 2,5× |
| accidents | 0,15 | 2.053 | 579 | 208 | 3,5× | 2,8× |
| accidents | 0,1 | 5.433 | 1.205 | 840 | 4,5× | 1,4× |
| T10I4D100K | 0,0002 | 246 | 73,4 | 7,51 | 3,4× | 9,8× |
| T10I4D100K | 0,0001 | 385 | 89,6 | 13,0 | 4,3× | 6,9× |
| T10I4D100K | 0,00005 | 818 | 140 | 32,4 | 5,9× | 4,3× |
| T10I4D100K | 0,00003 | 1.670 | 241 | 135 | 6,9× | 1,8× |
| retail | 0,0002 | 140 | 59,9 | 6,62 | 2,3× | 9,1× |
| retail | 0,0001 | 215 | 79,4 | 11,5 | 2,7× | 6,9× |
| retail | 0,00005 | 493 | 150 | 31,4 | 3,3× | 4,8× |
| retail | 0,00003 | 2.963 | 855 | 422 | 3,5× | 2,0× |
| kosarak | 0,002 | 618 | 219 | 20,3 | 2,8× | 11× |
| kosarak | 0,001 | 1.480 | 416 | 33,3 | 3,6× | 12× |
| kosarak | 0,0009 | 2.169 | 543 | 53,8 | 4,0× | 10× |
| kosarak | 0,00085 | 5.210 | 1.443 | 297 | 3,6× | 4,9× |

No núcleo, a GPU dinâmica fica 1,4×–14× em relação ao OpenMP (média geométrica 4,8×); o OpenMP sozinho fica 3,4× mais rápido que o sequencial (média geométrica).

**Escalabilidade do OpenMP** (mineração, suporte intermediário, speedup sobre 1 thread; figura `fig_i_threads.png`):

| Dataset | minsup | 1 thr. | 2 thr. | 4 thr. | 8 thr. | 12 thr. | 24 thr. | carga média da máquina |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,45 | 1,0× | 1,8× | 2,9× | 3,5× | 3,7× | 3,4× | 1,7 |
| mushroom | 0,03 | 1,0× | 1,6× | 2,2× | 2,6× | 2,8× | 2,4× | 1,5 |
| accidents | 0,2 | 1,0× | 1,9× | 3,4× | 5,6× | 7,5× | 7,8× | 1,3 |
| T10I4D100K | 0,0001 | 1,0× | 2,0× | 3,7× | 6,7× | 8,9× | 11× | 1,2 |
| retail | 0,0001 | 1,0× | 1,9× | 3,6× | 5,9× | 7,7× | 9,6× | 2,9 |
| kosarak | 0,001 | 1,0× | 2,0× | 3,8× | 7,0× | 10× | 13× | 2,4 |

---

## 14. Comparação final: tudo junto

**Versão final:** leitura (CPU) → H2D → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` 64) → D2H → escrita (CPU).

### 14.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,5 | 4,1× | 3,6× | 0,8× | 13× | 232 → 18,9 | **12×** | 5,7× | 556 → 287 | **1,9×** | 1,7× |
| chess | 0,45 | 3,8× | 3,4× | 1,2× | 14× | 479 → 34,8 | **14×** | 5,6× | 1.261 → 679 | **1,9×** | 1,6× |
| chess | 0,4 | 4,1× | 3,3× | 1,1× | 8,6× | 1.147 → 135 | **8,5×** | 4,6× | 3.082 → 1.710 | **1,8×** | 1,6× |
| chess | 0,35 | 3,8× | 3,1× | 1,2× | 8,8× | 2.514 → 287 | **8,8×** | 4,4× | 7.457 → 4.297 | **1,7×** | 1,5× |
| mushroom | 0,05 | 6,2× | 4,2× | 1,1× | 11× | 254 → 24,8 | **10×** | 2,8× | 1.250 → 868 | **1,4×** | 1,3× |
| mushroom | 0,03 | 6,7× | 4,1× | 1,1× | 28× | 804 → 30,7 | **26×** | 3,9× | 3.583 → 2.367 | **1,5×** | 1,3× |
| mushroom | 0,02 | 6,0× | 4,1× | 1,2× | 42× | 1.746 → 44,2 | **39×** | 3,9× | 8.573 → 5.703 | **1,5×** | 1,3× |
| mushroom | 0,01 | 6,4× | 4,2× | 1,2× | 28× | 6.427 → 234 | **27×** | 1,8× | 46.663 → 29.141 | **1,6×** | 1,2× |
| accidents | 0,3 | 129× | 46× | 20× | 3,1× | 324 → 53,2 | **6,1×** | 5,6× | 439 → 168 | **2,6×** | 3,9× |
| accidents | 0,2 | 92× | 54× | 41× | 5,3× | 998 → 135 | **7,4×** | 6,6× | 1.332 → 410 | **3,2×** | 4,1× |
| accidents | 0,15 | 128× | 58× | 60× | 8,0× | 2.053 → 208 | **9,9×** | 8,0× | 3.051 → 945 | **3,2×** | 3,1× |
| accidents | 0,1 | 96× | 61× | 67× | 5,9× | 5.433 → 840 | **6,5×** | 4,4× | 10.159 → 4.450 | **2,3×** | 2,1× |
| T10I4D100K | 0,0002 | 22× | 24× | 46× | 31× | 246 → 7,51 | **33×** | 27× | 271 → 30,2 | **9,0×** | 11× |
| T10I4D100K | 0,0001 | 21× | 24× | 44× | 29× | 385 → 13,0 | **30×** | 22× | 447 → 64,3 | **7,0×** | 7,6× |
| T10I4D100K | 0,00005 | 22× | 24× | 45× | 25× | 818 → 32,4 | **25×** | 15× | 1.179 → 261 | **4,5×** | 3,3× |
| T10I4D100K | 0,00003 | 23× | 25× | 51× | 12× | 1.670 → 135 | **12×** | 8,1× | 3.032 → 950 | **3,2×** | 2,2× |
| retail | 0,0002 | 13× | 21× | 35× | 18× | 140 → 6,62 | **21×** | 19× | 157 → 23,3 | **6,7×** | 9,2× |
| retail | 0,0001 | 13× | 20× | 37× | 16× | 215 → 11,5 | **19×** | 16× | 259 → 47,4 | **5,5×** | 6,0× |
| retail | 0,00005 | 14× | 20× | 37× | 15× | 493 → 31,4 | **16×** | 9,7× | 940 → 322 | **2,9×** | 2,1× |
| retail | 0,00003 | 14× | 21× | 43× | 6,9× | 2.963 → 422 | **7,0×** | 3,9× | 13.339 → 6.572 | **2,0×** | 1,3× |
| kosarak | 0,002 | 37× | 29× | 50× | 26× | 618 → 20,3 | **30×** | 27× | 773 → 182 | **4,2×** | 4,9× |
| kosarak | 0,001 | 39× | 31× | 72× | 41× | 1.480 → 33,3 | **44×** | 31× | 1.888 → 384 | **4,9×** | 4,6× |
| kosarak | 0,0009 | 39× | 31× | 74× | 38× | 2.169 → 53,8 | **40×** | 25× | 3.050 → 747 | **4,1×** | 3,5× |
| kosarak | 0,00085 | 37× | 32× | 75× | 17× | 5.210 → 297 | **18×** | 13× | 8.374 → 2.921 | **2,9×** | 2,6× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 3,8× | 17× | 129× | 18× |
| Pré-processamento | 3,1× | 22× | 61× | 15× |
| Construção | 0,8× | 39× | 75× | 14× |
| Mineração | 3,1× | 15× | 42× | 15× |
| **Núcleo** | 6,1× | 17× | 44× | 16× |
| Núcleo + transferências | 1,8× | 7,3× | 31× | 8,4× |
| **Total ponta a ponta** | 1,4× | 2,9× | 9,0× | 2,9× |
| Teto de Amdahl (núcleo = 0) | 1,2× | 2,4× | 11× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 38,817 | 121,114 |
| GPU estática | 47,214 | 116,861 |
| **GPU dinâmica (final)** | 3,110 | 63,529 |
| Speedup final | **12×** | **1,9×** |

Do total somado da GPU dinâmica, 0,07 s (0 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,45 | 0 % | 0 % | 5 % | 7 % | 87 % | 0 % | 679 ms |
| mushroom 0,03 | 0 % | 0 % | 1 % | 7 % | 91 % | 0 % | 2.367 ms |
| accidents 0,2 | 20 % | 1 % | 33 % | 4 % | 42 % | 1 % | 410 ms |
| T10I4D100K 0,0001 | 13 % | 0 % | 20 % | 6 % | 58 % | 2 % | 64,3 ms |
| retail 0,0001 | 19 % | 1 % | 24 % | 4 % | 48 % | 3 % | 47,4 ms |
| kosarak 0,001 | 39 % | 1 % | 9 % | 3 % | 48 % | 1 % | 384 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes reduzidos**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,9–9,8 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing paralelo ou na GPU | leitura | leitura é a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes padrão

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes reduzidos | Suportes padrão |
| --- | ---: | ---: |
| Contagem de suporte | 18× | 18× |
| Pré-processamento | 15× | 12× |
| Construção da FP-tree | 14× | 6,0× |
| Mineração | 15× | 5,0× |
| Núcleo | 16× | 8,6× |
| Ponta a ponta | 2,9× | 2,3× |
| Configurações em que a mineração dinâmica perde da CPU | 0 | 4 |
| Configurações em que a GPU perde ponta a ponta | 0 | 2 |

A diferença entre os dois relatórios é o tamanho do problema. Com suportes reduzidos, quase todas as configurações têm trabalho de sobra e a GPU vence em praticamente tudo. Com os suportes padrão, várias configurações são pequenas demais: a GPU ainda vence nos esparsos e onde há muitos itemsets, mas perde onde o problema inteiro leva poucos milissegundos, por causa de custos fixos (lançamentos, alocações, duas passadas). Um deles, a preparação da mineração, ficava fora das etapas medidas até a correção da seção 11; a correção vale para os dois conjuntos.

---

## 17. Reprodução

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build -j
./scripts/download_data.sh
FPG_SET=low PY=/caminho/python3 ./scripts/run_all.sh
FPG_SET=low python3 scripts/relatorio_fases.py results/tmp/rl.md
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
| chess | 0,5 | 0,953 (0 %) | 0,046 (0 %) | 0,829 (0 %) | 1,08 (0 %) | 230 (41 %) | 322 (58 %) | 556 |
| chess | 0,45 | 0,953 (0 %) | 0,046 (0 %) | 0,790 (0 %) | 1,54 (0 %) | 476 (38 %) | 782 (62 %) | 1.261 |
| chess | 0,4 | 0,965 (0 %) | 0,046 (0 %) | 0,782 (0 %) | 1,53 (0 %) | 1.145 (37 %) | 1.932 (63 %) | 3.082 |
| chess | 0,35 | 0,972 (0 %) | 0,046 (0 %) | 0,710 (0 %) | 1,67 (0 %) | 2.512 (34 %) | 4.950 (66 %) | 7.457 |
| mushroom | 0,05 | 1,27 (0 %) | 0,074 (0 %) | 0,976 (0 %) | 2,29 (0 %) | 251 (20 %) | 994 (80 %) | 1.250 |
| mushroom | 0,03 | 1,20 (0 %) | 0,076 (0 %) | 0,950 (0 %) | 2,32 (0 %) | 800 (22 %) | 2.779 (78 %) | 3.583 |
| mushroom | 0,02 | 1,26 (0 %) | 0,073 (0 %) | 0,963 (0 %) | 2,45 (0 %) | 1.743 (20 %) | 6.820 (80 %) | 8.573 |
| mushroom | 0,01 | 1,24 (0 %) | 0,074 (0 %) | 0,967 (0 %) | 2,45 (0 %) | 6.424 (14 %) | 40.234 (86 %) | 46.663 |
| accidents | 0,3 | 83,5 (19 %) | 4,50 (1 %) | 76,2 (17 %) | 98,9 (23 %) | 144 (33 %) | 30,2 (7 %) | 439 |
| accidents | 0,2 | 83,9 (6 %) | 4,47 (0 %) | 92,2 (7 %) | 225 (17 %) | 677 (51 %) | 244 (18 %) | 1.332 |
| accidents | 0,15 | 83,7 (3 %) | 4,47 (0 %) | 101 (3 %) | 339 (11 %) | 1.608 (53 %) | 915 (30 %) | 3.051 |
| accidents | 0,1 | 85,3 (1 %) | 4,47 (0 %) | 107 (1 %) | 397 (4 %) | 4.924 (48 %) | 4.641 (46 %) | 10.159 |
| T10I4D100K | 0,0002 | 8,48 (3 %) | 0,423 (0 %) | 8,46 (3 %) | 51,9 (19 %) | 185 (68 %) | 15,6 (6 %) | 271 |
| T10I4D100K | 0,0001 | 8,07 (2 %) | 0,409 (0 %) | 8,18 (2 %) | 50,5 (11 %) | 326 (73 %) | 50,8 (11 %) | 447 |
| T10I4D100K | 0,00005 | 8,40 (1 %) | 0,418 (0 %) | 8,29 (1 %) | 51,0 (4 %) | 758 (64 %) | 346 (29 %) | 1.179 |
| T10I4D100K | 0,00003 | 8,53 (0 %) | 0,417 (0 %) | 8,39 (0 %) | 54,5 (2 %) | 1.607 (53 %) | 1.354 (45 %) | 3.032 |
| retail | 0,0002 | 9,09 (6 %) | 0,387 (0 %) | 7,99 (5 %) | 44,7 (28 %) | 86,5 (55 %) | 7,99 (5 %) | 157 |
| retail | 0,0001 | 9,18 (4 %) | 0,382 (0 %) | 7,87 (3 %) | 47,8 (18 %) | 159 (62 %) | 33,9 (13 %) | 259 |
| retail | 0,00005 | 9,34 (1 %) | 0,384 (0 %) | 8,01 (1 %) | 47,1 (5 %) | 437 (47 %) | 436 (46 %) | 940 |
| retail | 0,00003 | 9,54 (0 %) | 0,389 (0 %) | 8,15 (0 %) | 51,4 (0 %) | 2.903 (22 %) | 10.355 (78 %) | 13.339 |
| kosarak | 0,002 | 152 (20 %) | 4,25 (1 %) | 57,6 (7 %) | 183 (24 %) | 373 (48 %) | 6,44 (1 %) | 773 |
| kosarak | 0,001 | 150 (8 %) | 4,23 (0 %) | 65,0 (3 %) | 303 (16 %) | 1.108 (59 %) | 258 (14 %) | 1.888 |
| kosarak | 0,0009 | 152 (5 %) | 4,30 (0 %) | 67,0 (2 %) | 311 (10 %) | 1.786 (59 %) | 727 (24 %) | 3.050 |
| kosarak | 0,00085 | 152 (2 %) | 4,27 (0 %) | 69,6 (1 %) | 319 (4 %) | 4.816 (58 %) | 3.017 (36 %) | 8.374 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 15,7 k | 1,08 | 1,23 | 0,9× | 0,988 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,134 | 80 % | 4,5× |
| chess | 0,45 | 18,6 k | 1,54 | 1,25 | 1,2× | 1,01 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,135 | 81 % | 6,4× |
| chess | 0,4 | 20,0 k | 1,53 | 1,34 | 1,1× | 1,10 | 0,017 | 0,015 | 0,033 | 0,031 | 0,0051 | 0,0051 | 0,137 | 82 % | 6,2× |
| chess | 0,35 | 26,0 k | 1,67 | 1,36 | 1,2× | 1,11 | 0,017 | 0,015 | 0,035 | 0,031 | 0,0053 | 0,0051 | 0,138 | 82 % | 6,8× |
| mushroom | 0,05 | 22,3 k | 2,29 | 1,89 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0048 | 0,140 | 87 % | 9,6× |
| mushroom | 0,03 | 25,3 k | 2,32 | 2,03 | 1,1× | 1,78 | 0,015 | 0,016 | 0,031 | 0,032 | 0,0052 | 0,0051 | 0,144 | 88 % | 9,3× |
| mushroom | 0,02 | 26,1 k | 2,45 | 2,03 | 1,2× | 1,78 | 0,015 | 0,015 | 0,031 | 0,031 | 0,0052 | 0,0051 | 0,142 | 88 % | 10,0× |
| mushroom | 0,01 | 26,6 k | 2,45 | 2,04 | 1,2× | 1,79 | 0,015 | 0,016 | 0,031 | 0,032 | 0,0059 | 0,0051 | 0,142 | 88 % | 9,9× |
| accidents | 0,3 | 528,0 k | 98,9 | 5,06 | 20× | 4,67 | 0,060 | 0,017 | 0,058 | 0,076 | 0,014 | 0,012 | 0,161 | 92 % | 249× |
| accidents | 0,2 | 1,59 M | 225 | 5,47 | 41× | 4,91 | 0,079 | 0,018 | 0,127 | 0,076 | 0,032 | 0,028 | 0,197 | 90 % | 404× |
| accidents | 0,15 | 2,27 M | 339 | 5,69 | 60× | 5,00 | 0,087 | 0,017 | 0,190 | 0,074 | 0,043 | 0,037 | 0,234 | 88 % | 496× |
| accidents | 0,1 | 2,87 M | 397 | 5,90 | 67× | 5,09 | 0,094 | 0,018 | 0,253 | 0,074 | 0,054 | 0,045 | 0,277 | 86 % | 487× |
| T10I4D100K | 0,0002 | 714,6 k | 51,9 | 1,13 | 46× | 0,712 | 0,015 | 0,016 | 0,077 | 0,044 | 0,016 | 0,014 | 0,235 | 63 % | 124× |
| T10I4D100K | 0,0001 | 714,7 k | 50,5 | 1,14 | 44× | 0,715 | 0,015 | 0,016 | 0,079 | 0,045 | 0,016 | 0,014 | 0,236 | 63 % | 119× |
| T10I4D100K | 0,00005 | 714,7 k | 51,0 | 1,13 | 45× | 0,710 | 0,015 | 0,016 | 0,078 | 0,044 | 0,016 | 0,014 | 0,238 | 63 % | 120× |
| T10I4D100K | 0,00003 | 714,7 k | 54,5 | 1,07 | 51× | 0,665 | 0,014 | 0,016 | 0,074 | 0,042 | 0,015 | 0,014 | 0,228 | 62 % | 134× |
| retail | 0,0002 | 625,6 k | 44,7 | 1,27 | 35× | 0,851 | 0,014 | 0,016 | 0,079 | 0,044 | 0,015 | 0,014 | 0,235 | 67 % | 107× |
| retail | 0,0001 | 653,2 k | 47,8 | 1,27 | 38× | 0,854 | 0,015 | 0,016 | 0,083 | 0,044 | 0,015 | 0,014 | 0,232 | 67 % | 114× |
| retail | 0,00005 | 666,2 k | 47,1 | 1,20 | 39× | 0,791 | 0,014 | 0,016 | 0,078 | 0,042 | 0,014 | 0,013 | 0,230 | 66 % | 114× |
| retail | 0,00003 | 672,7 k | 51,4 | 1,28 | 40× | 0,854 | 0,014 | 0,016 | 0,083 | 0,044 | 0,015 | 0,014 | 0,234 | 67 % | 122× |
| kosarak | 0,002 | 1,99 M | 183 | 3,70 | 49× | 2,90 | 0,025 | 0,019 | 0,234 | 0,173 | 0,056 | 0,048 | 0,254 | 78 % | 228× |
| kosarak | 0,001 | 2,90 M | 303 | 4,18 | 72× | 3,01 | 0,026 | 0,019 | 0,407 | 0,173 | 0,093 | 0,097 | 0,348 | 72 % | 260× |
| kosarak | 0,0009 | 3,02 M | 311 | 4,13 | 75× | 2,97 | 0,026 | 0,019 | 0,387 | 0,174 | 0,096 | 0,103 | 0,362 | 72 % | 268× |
| kosarak | 0,00085 | 3,08 M | 319 | 4,48 | 71× | 3,22 | 0,028 | 0,020 | 0,447 | 0,179 | 0,100 | 0,111 | 0,378 | 72 % | 254× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 230 | 467 | 0,5× | 17,3 | 13× | 27× | 1 | 1 | 5,4 | 1,08 | 4.190 |
| chess | 0,45 | 2,83 M | 476 | 898 | 0,5× | 33,2 | 14× | 27× | 1 | 1 | 5,2 | 1,04 | 8.594 |
| chess | 0,4 | 6,44 M | 1.145 | 2.886 | 0,4× | 134 | 8,6× | 22× | 2 | 2 | 4,0 | 1,02 | 35.632 |
| chess | 0,35 | 15,11 M | 2.512 | 6.182 | 0,4× | 285 | 8,8× | 22× | 2 | 2 | 4,4 | 1,01 | 76.406 |
| mushroom | 0,05 | 3,76 M | 251 | 245 | 1,0× | 22,5 | 11× | 11× | 2 | 2 | 10,7 | 2,89 | 5.066 |
| mushroom | 0,03 | 9,99 M | 800 | 375 | 2,1× | 28,4 | 28× | 13× | 2 | 2 | 8,1 | 1,64 | 10.276 |
| mushroom | 0,02 | 22,56 M | 1.743 | 997 | 1,7× | 41,9 | 42× | 24× | 2 | 2 | 10,8 | 1,11 | 21.104 |
| mushroom | 0,01 | 90,75 M | 6.424 | 6.084 | 1,1× | 232 | 28× | 26× | 2 (lotes) | 2 (lotes) | 7,9 | 4,91 | 67.780 |
| accidents | 0,3 | 149,5 k | 144 | 99,2 | 1,5× | 46,4 | 3,1× | 2,1× | 1 | 1 | 3,4 | 9,75 | 2.917 |
| accidents | 0,2 | 889,9 k | 677 | 545 | 1,2× | 127 | 5,3× | 4,3× | 1 | 1 | 5,6 | 4,75 | 15.754 |
| accidents | 0,15 | 2,68 M | 1.608 | 1.099 | 1,5× | 201 | 8,0× | 5,5× | 1 | 1 | 5,3 | 2,77 | 44.497 |
| accidents | 0,1 | 10,69 M | 4.924 | 9.724 | 0,5× | 833 | 5,9× | 12× | 2 | 2 | 8,5 | 1,48 | 308.916 |
| T10I4D100K | 0,0002 | 129,9 k | 185 | 5,97 | 31× | 6,00 | 31× | 1,0× | 1 | 1 | 4,8 | 1,51 | 4.297 |
| T10I4D100K | 0,0001 | 411,4 k | 326 | 16,6 | 20× | 11,5 | 29× | 1,5× | 1 | 1 | 6,7 | 1,25 | 9.759 |
| T10I4D100K | 0,00005 | 1,92 M | 758 | 54,1 | 14× | 30,9 | 25× | 1,8× | 1 | 1 | 6,3 | 1,05 | 24.483 |
| T10I4D100K | 0,00003 | 6,17 M | 1.607 | 287 | 5,6× | 134 | 12× | 2,1× | 2 | 2 | 7,3 | 1,03 | 82.196 |
| retail | 0,0002 | 67,2 k | 86,5 | 3,87 | 22× | 4,93 | 18× | 0,8× | 1 | 1 | 22,2 | 1,27 | 3.909 |
| retail | 0,0001 | 240,9 k | 159 | 31,2 | 5,1× | 9,81 | 16× | 3,2× | 1 | 1 | 209,6 | 1,30 | 5.690 |
| retail | 0,00005 | 1,51 M | 437 | 405 | 1,1× | 29,7 | 15× | 14× | 1 | 1 | 1.014,0 | 1,36 | 9.041 |
| retail | 0,00003 | 20,65 M | 2.903 | 5.707 | 0,5× | 421 | 6,9× | 14× | 2 | 2 | 1.650,2 | 2,31 | 32.156 |
| kosarak | 0,002 | 39,5 k | 373 | 38,7 | 9,6× | 14,6 | 26× | 2,7× | 1 | 1 | 16,0 | 1,59 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.108 | 525 | 2,1× | 26,9 | 41× | 20× | 1 | 1 | 131,7 | 1,01 | 21.462 |
| kosarak | 0,0009 | 1,79 M | 1.786 | 944 | 1,9× | 47,3 | 38× | 20× | 1 | 1 | 136,0 | 1,00 | 58.292 |
| kosarak | 0,00085 | 6,46 M | 4.816 | 9.511 | 0,5× | 291 | 17× | 33× | 2 | 2 | 221,5 | 1,00 | 537.648 |
