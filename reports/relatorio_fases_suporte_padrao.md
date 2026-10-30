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

Na tabela, **speedup = tempo do sequencial / tempo da versão final em GPU** (mineração dinâmica, `grain` automático). Faixa e média geométrica sobre as 24 configurações (6 datasets × 4 suportes).

| Fase | Ideia final | Speedup mín. | Speedup mediano | Speedup máx. | Média geométrica |
| --- | --- | ---: | ---: | ---: | ---: |
| Contagem de suporte | histograma por bloco em memória compartilhada | 1,1× | 9,0× | 47× | 7,7× |
| Pré-processamento | scans + ordenação segmentada | 1,4× | 22× | 44× | 13× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,4× | 20× | 96× | 8,9× |
| Mineração | fila global dinâmica + blocos persistentes | 0,09× | 12× | 45× | 7,1× |
| **Núcleo** (as 4 fases acima) | — | **1,1×** | **16×** | **50×** | **12×** |
| Núcleo + transferências | — | 0,8× | 13× | 44× | 9,6× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,8×** | **7,3×** | **28×** | **5,7×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,57 s para 0,19 s (24×)**, e o tempo total cai de **5,58 s para 0,49 s (11×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,056 ms a 1.263 ms e o tempo total sequencial de 3,70 ms a 1.796 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 6,5×–97× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,4×–0,9×) nas 5 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 20 das 24 configurações. Perde nas 4 em que a mineração sequencial inteira leva no máximo 3,17 ms (mushroom 0,3, accidents 0,8, accidents 0,6, retail 0,01). A fila dinâmica só faz diferença onde há carga grande e desigual: até 29× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 9 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,5–11,0 ms (seção 11).
- **Ponta a ponta:** 0,8×–28×. A GPU fica mais lenta que a CPU em 2 configurações (chess 0,8, mushroom 0,3), todas com tempo sequencial total de no máximo 5 ms.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 129–218 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,6) | 0,835 (1 %) | 0,047 (0 %) | 0,732 (1 %) | 1,06 (1 %) | 48,4 (64 %) | 24,8 (33 %) | 75,9 |
| mushroom (0,1) | 0,988 (1 %) | 0,072 (0 %) | 1,000 (1 %) | 1,65 (2 %) | 47,1 (48 %) | 46,4 (48 %) | 97,2 |
| accidents (0,4) | 18,5 (8 %) | 4,72 (2 %) | 67,3 (28 %) | 82,7 (35 %) | 59,4 (25 %) | 5,84 (2 %) | 238 |
| T10I4D100K (0,002) | 6,87 (6 %) | 0,499 (0 %) | 8,31 (7 %) | 49,4 (42 %) | 51,5 (44 %) | 1,44 (1 %) | 118 |
| retail (0,002) | 7,77 (12 %) | 0,488 (1 %) | 7,80 (12 %) | 26,4 (40 %) | 22,6 (34 %) | 0,420 (1 %) | 66,3 |
| kosarak (0,002) | 20,4 (3 %) | 4,08 (1 %) | 55,9 (8 %) | 191 (27 %) | 427 (60 %) | 8,73 (1 %) | 708 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–70 % do total.
- **Construção:** 0 %–52 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–51 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–60 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,830–0,993 ms em chess e mushroom, 6,00–7,77 ms em T10I4D100K e retail, 18 ms em accidents e 20 ms em kosarak.

**Melhoria implementada: parsing paralelo** (etapa 3.1 do plano, `NOTES.md`). O arquivo é mapeado com `mmap` e dividido em pedaços de pelo menos 1 MB, um por thread; cada thread converte as linhas que começam no seu pedaço, e as partes são concatenadas em paralelo a partir de uma soma de prefixos dos tamanhos. Os vetores grandes não são zerados (alocador sem inicialização, com *huge pages*). É a mesma leitura em todas as nossas implementações (o Borgelt tem a sua). A saída é idêntica à da leitura sequencial, conferida em `tests` e por `fpg_read --check`. Leitura isolada, sequencial → 24 threads (`results/micro/leitura_threads.csv`): 7,6× em kosarak e 4,5× em accidents, mas só 1,1–1,9× nas bases de poucos MB, que têm poucos pedaços.

Ponta a ponta, na GPU dinâmica, a leitura ficou 2,3× mais rápida (média geométrica; 1,1×–9,0×) em relação à rodada anterior, guardada em `results/pre_read/raw.csv` (comparação completa em `results/comparacao_leitura/`).

A leitura ainda chega a 51 % do tempo sequencial e a uma fração maior do tempo da GPU (seção 14). Próxima opção: parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,047 ms (chess) a 4,69 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,047 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,69 | 1,89 | 0,036 | 53× | 130× |
| T10I4D100K | 1,01 M | 0,484 | 0,169 | 0,016 | 11× | 31× |
| retail | 908,6 k | 0,440 | 0,087 | 0,022 | 3,9× | 20× |
| kosarak | 8,02 M | 4,20 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,040–0,159 ms, muito mais que o kernel, e o speedup da fase vai de 1,1× a 47× (média geométrica 7,7×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,297 / 0,836 | 0,206 / 0,206 | 1,4× / 4,1× |
| mushroom | 0,3 / 0,05 | 0,854 / 1,01 | 0,201 / 0,206 | 4,3× / 4,9× |
| accidents | 0,8 / 0,3 | 27,9 / 68,5 | 1,26 / 1,54 | 22× / 44× |
| T10I4D100K | 0,01 / 0,001 | 8,43 / 8,58 | 0,309 / 0,324 | 27× / 27× |
| retail | 0,01 / 0,001 | 3,38 / 7,31 | 0,296 / 0,345 | 11× / 21× |
| kosarak | 0,01 / 0,001 | 34,8 / 67,7 | 1,72 / 2,02 | 20× / 34× |

Faixa: 1,4×–44×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,069 | 7,1 GB/s |
| mushroom | 0,8 MB | 0,068 | 11,5 GB/s |
| accidents | 47,4 MB | 0,368 | 128,8 GB/s |
| T10I4D100K | 4,4 MB | 0,097 | 46,0 GB/s |
| retail | 4,0 MB | 0,097 | 41,3 GB/s |
| kosarak | 36,0 MB | 0,311 | 115,9 GB/s |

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
| chess | 0,8 | 720 | 0,297 | 0,799 | 0,4× | 0,592 | 0,015 | 0,015 | 0,028 | 0,028 | 0,0051 | 0,0051 | 0,116 | 74 % | 1,4× |
| chess | 0,5 | 15,7 k | 1,12 | 1,29 | 0,9× | 1,06 | 0,017 | 0,015 | 0,032 | 0,027 | 0,0051 | 0,0051 | 0,130 | 82 % | 4,8× |
| mushroom | 0,3 | 1,9 k | 0,704 | 0,842 | 0,8× | 0,630 | 0,014 | 0,016 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,110 | 75 % | 3,3× |
| mushroom | 0,05 | 22,3 k | 2,40 | 1,14 | 2,1× | 0,904 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0082 | 0,0051 | 0,129 | 80 % | 10× |
| accidents | 0,8 | 608 | 13,0 | 0,749 | 17× | 0,478 | 0,027 | 0,017 | 0,030 | 0,072 | 0,0072 | 0,0063 | 0,116 | 64 % | 48× |
| accidents | 0,3 | 528,0 k | 102 | 1,76 | 58× | 1,38 | 0,055 | 0,017 | 0,065 | 0,069 | 0,014 | 0,012 | 0,147 | 79 % | 270× |
| T10I4D100K | 0,01 | 515,1 k | 36,6 | 1,07 | 34× | 0,679 | 0,015 | 0,016 | 0,060 | 0,044 | 0,013 | 0,011 | 0,240 | 64 % | 94× |
| T10I4D100K | 0,001 | 711,0 k | 56,1 | 1,13 | 49× | 0,712 | 0,015 | 0,016 | 0,076 | 0,044 | 0,016 | 0,014 | 0,243 | 63 % | 133× |
| retail | 0,01 | 31,0 k | 2,58 | 1,02 | 2,5× | 0,762 | 0,014 | 0,017 | 0,029 | 0,042 | 0,0061 | 0,0061 | 0,144 | 75 % | 10× |
| retail | 0,001 | 433,4 k | 26,1 | 1,16 | 22× | 0,836 | 0,014 | 0,016 | 0,062 | 0,043 | 0,012 | 0,011 | 0,166 | 72 % | 80× |
| kosarak | 0,01 | 294,5 k | 34,6 | 2,06 | 17× | 1,63 | 0,024 | 0,019 | 0,048 | 0,169 | 0,014 | 0,011 | 0,150 | 79 % | 79× |
| kosarak | 0,001 | 2,90 M | 327 | 3,38 | 97× | 2,22 | 0,025 | 0,019 | 0,413 | 0,172 | 0,092 | 0,098 | 0,344 | 66 % | 281× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 6,5×–97× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 17× com 294,5 k nós a 97× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,4×–24×. A GPU perde em 5 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3): a construção sequencial leva 0,297–1,12 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 63 %–82 % do tempo da fase. Sem ela, o resto seria 1,4×–281× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,098 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 205× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 5 das 5 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,056 ms a 1.263 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,78 | 6,96 | **0,3×** | 4,4 |
| chess | 0,5 | 1,27 M | 238 | 470 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,424 | 1,28 | **0,3×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 257 | 151 | 1,7× | 10,6 |
| accidents | 0,8 | 149 | 0,056 | 0,667 | **0,08×** | 2,2 |
| accidents | 0,3 | 149,5 k | 150 | 99,9 | 1,5× | 3,4 |
| T10I4D100K | 0,01 | 385 | 21,9 | 1,12 | 20× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 70,8 | 3,04 | 23× | 7,6 |
| retail | 0,01 | 159 | 0,804 | 0,527 | 1,5× | 2,1 |
| retail | 0,001 | 7,6 k | 32,6 | 1,27 | 26× | 6,6 |
| kosarak | 0,01 | 383 | 19,0 | 2,81 | 6,8× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.263 | 533 | 2,4× | 135,4 |

A estática é **mais lenta que a CPU em 8 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 1,5× a 30×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 135).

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

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas (com `--grain auto`, o padrão, só quando a fila tem menos de 2 × blocos tarefas esperando; o pool é reciclado por classes de tamanho, etapa 4.3); terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` automático):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,8 | 1,78 | 6,96 | 0,983 | 1,8× | 7,1× | 4,4 → 2,20 | 412 |
| chess | 0,5 | 238 | 470 | 16,4 | 15× | 29× | 5,4 → 1,03 | 21.051 |
| mushroom | 0,3 | 0,424 | 1,28 | 0,851 | 0,5× | 1,5× | 5,1 → 9,64 | 64 |
| mushroom | 0,05 | 257 | 151 | 8,94 | 29× | 17× | 10,6 → 1,11 | 13.709 |
| accidents | 0,8 | 0,056 | 0,667 | 0,630 | 0,09× | 1,1× | 2,2 → 30,38 | 10 |
| accidents | 0,3 | 150 | 99,9 | 15,9 | 9,4× | 6,3× | 3,4 → 1,56 | 9.277 |
| T10I4D100K | 0,01 | 21,9 | 1,12 | 1,32 | 17× | 0,8× | 2,4 → 1,66 | 1 |
| T10I4D100K | 0,001 | 70,8 | 3,04 | 2,29 | 31× | 1,3× | 7,6 → 1,11 | 1.737 |
| retail | 0,01 | 0,804 | 0,527 | 0,823 | 1,0× | 0,6× | 2,1 → 6,78 | 20 |
| retail | 0,001 | 32,6 | 1,27 | 1,63 | 20× | 0,8× | 6,6 → 1,44 | 865 |
| kosarak | 0,01 | 19,0 | 2,81 | 5,19 | 3,7× | 0,5× | 2,7 → 28,26 | 29 |
| kosarak | 0,001 | 1.263 | 533 | 28,0 | 45× | 19× | 135,4 → 1,05 | 36.849 |

Resumo: a dinâmica é mais rápida que a CPU em 20 das 24 configurações (0,09×–45×, média geométrica 7,1×) e 0,5×–29× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (mushroom 0,3, accidents 0,8, accidents 0,6, retail 0,01): a mineração sequencial leva 0,056–3,17 ms e a dinâmica 0,630–4,11 ms, dos quais 0,530–3,21 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 9 configurações (accidents 0,6, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–0,9×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 29×, kosarak 0,001 19× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 30): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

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
| chess | 0,6 | 126 | 7,46 | **5,03** | 5,58 | 26,6 | 126 | 128 | 25× | 1,1× |
| mushroom | 0,1 | 22,7 | 2,23 | **2,21** | 8,14 | 12,3 | 22,9 | 22,8 | 10× | 3,7× |
| accidents | 0,4 | 21,5 | **25,5** | 25,5 | 25,5 | 25,8 | 26,4 | 26,7 | 0,8× | 1,0× |
| T10I4D100K | 0,002 | 2,95 | 2,08 | **1,91** | 2,20 | 3,52 | 3,51 | 3,31 | 1,5× | 1,2× |
| retail | 0,002 | 1,00 | **1,12** | 1,12 | 1,15 | 1,13 | 1,13 | 1,13 | 0,9× | 1,0× |
| kosarak | 0,002 | 41,0 | 14,6 | **14,5** | 15,0 | 14,6 | 28,3 | 41,7 | 2,8× | 1,0× |

O melhor grain fica entre 0 e 16. O padrão 64 fica a até 3,7× do melhor (mushroom 0,1; a causa não foi investigada); nos outros datasets fica a no máximo 1,2×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak). (Tabela acima: experimento antigo, anterior às etapas 3 e 4.)

**`grain` automático (etapa 4.3).** O padrão 64 perdia por outro motivo: o pool da fila só crescia, e com grain pequeno as árvores pequenas do começo o esgotavam, deixando as grandes do fim num bloco só. Com o pool reciclado e a publicação sob demanda (`--grain auto`: grain mínimo 16, só com menos de 2 × blocos tarefas na fila), a varredura de `results/grain_auto/varredura.csv` (55 configurações dos três conjuntos, `--no-output`, mediana de 3) dá, em razão sobre o melhor grain fixo de cada configuração:

| Grain | Média geométrica | Pior | Fora de 10 % | Fora de 10 % (> 2 ms) |
| --- | ---: | ---: | ---: | ---: |
| 0 | 1,434 | 4,4× | 35 | 30 |
| 8 | 1,183 | 1,8× | 27 | 23 |
| 16 | 1,072 | 1,5× | 12 | 11 |
| 32 | 1,093 | 2,6× | 16 | 8 |
| 64 | 1,156 | 3,7× | 16 | 8 |
| 128 | 1,321 | 6,9× | 21 | 13 |
| 256 | 1,598 | 12× | 22 | 15 |
| 1024 | 2,391 | 29× | 34 | 28 |
| auto | 1,018 | 1,2× | 3 | 0 |

As configurações de menos de 2 ms fora dos 10 % ficam dentro do ruído (NOTES, 2026-10-30).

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
| chess | 0,8 | 2,84 → 0,802 | 9,19 → 0,983 | 13,4 → 2,03 | 18,4 → 4,85 |
| chess | 0,5 | 3,70 → 1,29 | 36,7 → 16,4 | 42,0 → 17,9 | 866 → 33,4 |
| mushroom | 0,3 | 3,06 → 0,843 | 8,30 → 0,851 | 12,8 → 1,94 | 16,1 → 4,69 |
| mushroom | 0,05 | 3,49 → 1,17 | 32,4 → 8,94 | 37,4 → 10,4 | 2.267 → 51,9 |
| accidents | 0,8 | 5,21 → 0,753 | 7,48 → 0,630 | 15,4 → 2,75 | 104 → 18,6 |
| accidents | 0,3 | 7,84 → 1,76 | 90,0 → 15,9 | 101 → 19,3 | 259 → 39,1 |
| T10I4D100K | 0,01 | 2,90 → 1,05 | 9,42 → 1,32 | 13,3 → 2,73 | 25,1 → 9,62 |
| T10I4D100K | 0,001 | 3,10 → 1,13 | 13,3 → 2,29 | 17,4 → 3,79 | 38,2 → 12,6 |
| retail | 0,01 | 1,51 → 1,02 | 7,71 → 0,823 | 10,9 → 2,20 | 23,5 → 8,65 |
| retail | 0,001 | 2,12 → 1,17 | 11,6 → 1,63 | 15,5 → 3,20 | 30,7 → 11,2 |
| kosarak | 0,01 | 6,16 → 2,07 | 10,9 → 5,19 | 20,4 → 9,14 | 184 → 27,9 |
| kosarak | 0,001 | 8,23 → 3,40 | 54,1 → 28,0 | 65,3 → 33,6 | 702 → 63,9 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,8×–6,7× mais rápido (média geométrica 4,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,5–11,0 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 3,92 | 138 | 9,57 |
| mushroom | 0,05 | 3,76 M | 11,5 | 390 | 25,4 |
| accidents | 0,3 | 149,5 k | 1,33 | 17,8 | 2,62 |
| T10I4D100K | 0,001 | 27,5 k | 1,11 | 2,93 | 0,432 |
| retail | 0,001 | 7,6 k | 0,461 | 0,691 | 0,182 |
| kosarak | 0,001 | 759,4 k | 3,99 | 114 | 7,45 |

Com os suportes padrão, a maior saída tem 3,76 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,05: 390 de 654 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 4,85 | 0,616 | 0,887 |
| chess | 0,5 | 863 | 22,0 | 33,4 | 1,64 | 1,02 |
| mushroom | 0,3 | 26,7 | 18,7 | 4,69 | 0,627 | 0,806 |
| mushroom | 0,05 | 2.250 | 34,0 | 51,9 | 0,931 | 3,50 |
| accidents | 0,8 | 116 | 21,4 | 18,6 | 0,530 | 0,793 |
| accidents | 0,3 | 266 | 22,6 | 39,1 | 11,0 | 0,822 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 9,62 | 1,04 | 0,886 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 12,6 | 1,16 | 0,921 |
| retail | 0,01 | 33,2 | 18,3 | 8,65 | 0,742 | 0,723 |
| retail | 0,001 | 40,5 | 22,1 | 11,2 | 0,982 | 0,912 |
| kosarak | 0,01 | 192 | 21,6 | 27,9 | 4,05 | 0,929 |
| kosarak | 0,001 | 708 | 31,8 | 63,9 | 6,00 | 1,73 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,5–11,0 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,7–3,5 ms. O tempo total da dinâmica caiu até 2.198 ms por execução (mediana 71 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 2.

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
| chess | 0,8 | 2,42 | 2,03 | 4,50 | 85,5 | FP dinâmica | 2,2× |
| chess | 0,7 | 11,1 | 3,01 | 10,4 | 91,6 | FP dinâmica | 3,5× |
| chess | 0,6 | 50,3 | 6,59 | 56,1 | 125 | FP dinâmica | 8,5× |
| chess | 0,5 | 240 | 17,9 | 617 | 297 | FP dinâmica | 17× |
| mushroom | 0,3 | 2,06 | 1,94 | 2,80 | 28,7 | FP dinâmica | 1,4× |
| mushroom | 0,2 | 6,91 | 2,67 | 11,7 | 36,4 | FP dinâmica | 4,4× |
| mushroom | 0,1 | 49,8 | 3,77 | 129 | 131 | FP dinâmica | 34× |
| mushroom | 0,05 | 261 | 10,4 | 1.308 | 732 | FP dinâmica | 71× |
| accidents | 0,8 | 45,5 | 2,75 | 35,0 | 38,8 | FP dinâmica | 13× |
| accidents | 0,6 | 91,4 | 6,97 | 57,7 | 63,0 | FP dinâmica | 8,3× |
| accidents | 0,4 | 214 | 13,7 | 82,3 | 86,7 | FP dinâmica | 6,0× |
| accidents | 0,3 | 325 | 19,3 | 113 | 119 | FP dinâmica | 5,8× |
| T10I4D100K | 0,01 | 67,5 | 2,73 | 15,1 | 16,9 | FP dinâmica | 5,5× |
| T10I4D100K | 0,005 | 95,1 | 3,03 | 15,0 | 20,8 | FP dinâmica | 5,0× |
| T10I4D100K | 0,002 | 110 | 3,48 | 20,0 | 27,7 | FP dinâmica | 5,7× |
| T10I4D100K | 0,001 | 136 | 3,79 | 25,7 | 29,8 | FP dinâmica | 6,8× |
| retail | 0,01 | 7,23 | 2,20 | 4,57 | 9,63 | FP dinâmica | 2,1× |
| retail | 0,005 | 15,4 | 2,21 | 6,68 | 14,8 | FP dinâmica | 3,0× |
| retail | 0,002 | 57,3 | 2,66 | 21,5 | 27,6 | FP dinâmica | 8,1× |
| retail | 0,001 | 66,4 | 3,20 | 82,6 | 80,8 | FP dinâmica | 25× |
| kosarak | 0,01 | 92,7 | 9,14 | 46,4 | 49,8 | FP dinâmica | 5,1× |
| kosarak | 0,005 | 286 | 12,8 | 59,1 | 66,9 | FP dinâmica | 4,6× |
| kosarak | 0,002 | 678 | 18,9 | 121 | 159 | FP dinâmica | 6,4× |
| kosarak | 0,001 | 1.663 | 33,6 | 538 | 839 | FP dinâmica | 16× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 4,78 | 4,85 | 8,56 | 91,1 | Sequencial |
| chess | 0,7 | 21,7 | 7,08 | 20,4 | 104 | FP dinâmica |
| chess | 0,6 | 75,9 | 15,4 | 83,5 | 155 | FP dinâmica |
| chess | 0,5 | 379 | 33,4 | 875 | 507 | FP dinâmica |
| mushroom | 0,3 | 3,70 | 4,69 | 4,43 | 32,1 | Sequencial |
| mushroom | 0,2 | 20,1 | 7,40 | 24,7 | 49,5 | FP dinâmica |
| mushroom | 0,1 | 97,2 | 13,3 | 188 | 185 | FP dinâmica |
| mushroom | 0,05 | 654 | 51,9 | 1.978 | 1.372 | FP dinâmica |
| accidents | 0,8 | 64,4 | 18,6 | 52,9 | 56,9 | FP dinâmica |
| accidents | 0,6 | 113 | 23,4 | 75,7 | 80,6 | FP dinâmica |
| accidents | 0,4 | 238 | 30,4 | 106 | 110 | FP dinâmica |
| accidents | 0,3 | 364 | 39,1 | 149 | 155 | FP dinâmica |
| T10I4D100K | 0,01 | 74,5 | 9,62 | 23,2 | 24,8 | FP dinâmica |
| T10I4D100K | 0,005 | 101 | 10,5 | 21,2 | 27,5 | FP dinâmica |
| T10I4D100K | 0,002 | 118 | 11,4 | 27,9 | 36,4 | FP dinâmica |
| T10I4D100K | 0,001 | 146 | 12,6 | 35,6 | 40,4 | FP dinâmica |
| retail | 0,01 | 15,3 | 8,65 | 10,9 | 15,7 | FP dinâmica |
| retail | 0,005 | 23,4 | 8,67 | 13,2 | 20,6 | FP dinâmica |
| retail | 0,002 | 66,3 | 9,05 | 30,6 | 36,3 | FP dinâmica |
| retail | 0,001 | 77,0 | 11,2 | 91,9 | 90,1 | FP dinâmica |
| kosarak | 0,01 | 114 | 27,9 | 69,1 | 71,0 | FP dinâmica |
| kosarak | 0,005 | 300 | 31,7 | 80,9 | 90,4 | FP dinâmica |
| kosarak | 0,002 | 708 | 39,3 | 156 | 194 | FP dinâmica |
| kosarak | 0,001 | 1.796 | 63,9 | 674 | 982 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 24 configurações: chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 24 das 24 configurações (até 71×) e mais lento em 0.
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 2,2×–17×; mushroom 1,4×–71×; accidents 5,8×–13×; T10I4D100K 5,0×–6,8×; retail 2,1×–25×; kosarak 4,6×–16×.

**Leitura (tempo total).** Sequencial vence em 2; FP dinâmica vence em 22.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 4,78 | 2,62 | 33,8 | 4,85 | 1,0× | 0,5× | 7,0× |
| chess | 0,7 | 21,7 | 4,46 | 14,5 | 7,08 | 3,1× | 0,6× | 2,0× |
| chess | 0,6 | 75,9 | 12,4 | 74,3 | 15,4 | 4,9× | 0,8× | 4,8× |
| chess | 0,5 | 379 | 42,6 | 239 | 33,4 | 11× | 1,3× | 7,2× |
| mushroom | 0,3 | 3,70 | 4,04 | 39,8 | 4,69 | 0,8× | 0,9× | 8,5× |
| mushroom | 0,2 | 20,1 | 5,79 | 47,3 | 7,40 | 2,7× | 0,8× | 6,4× |
| mushroom | 0,1 | 97,2 | 16,8 | 94,0 | 13,3 | 7,3× | 1,3× | 7,1× |
| mushroom | 0,05 | 654 | 75,5 | 529 | 51,9 | 13× | 1,5× | 10× |
| accidents | 0,8 | 64,4 | 247 | 66,4 | 18,6 | 3,5× | 13× | 3,6× |
| accidents | 0,6 | 113 | 300 | 87,1 | 23,4 | 4,8× | 13× | 3,7× |
| accidents | 0,4 | 238 | 392 | 149 | 30,4 | 7,8× | 13× | 4,9× |
| accidents | 0,3 | 364 | 439 | 167 | 39,1 | 9,3× | 11× | 4,3× |
| T10I4D100K | 0,01 | 74,5 | 58,4 | 57,5 | 9,62 | 7,7× | 6,1× | 6,0× |
| T10I4D100K | 0,005 | 101 | 73,3 | 97,8 | 10,5 | 9,6× | 6,9× | 9,3× |
| T10I4D100K | 0,002 | 118 | 89,4 | 105 | 11,4 | 10× | 7,8× | 9,2× |
| T10I4D100K | 0,001 | 146 | 104 | 105 | 12,6 | 12× | 8,3× | 8,4× |
| retail | 0,01 | 15,3 | 37,7 | 27,5 | 8,65 | 1,8× | 4,4× | 3,2× |
| retail | 0,005 | 23,4 | 42,0 | 53,7 | 8,67 | 2,7× | 4,8× | 6,2× |
| retail | 0,002 | 66,3 | 58,6 | 44,7 | 9,05 | 7,3× | 6,5× | 4,9× |
| retail | 0,001 | 77,0 | 76,2 | 58,3 | 11,2 | 6,9× | 6,8× | 5,2× |
| kosarak | 0,01 | 114 | 415 | 67,3 | 27,9 | 4,1× | 15× | 2,4× |
| kosarak | 0,005 | 300 | 517 | 164 | 31,7 | 9,5× | 16× | 5,2× |
| kosarak | 0,002 | 708 | 963 | 297 | 39,3 | 18× | 25× | 7,6× |
| kosarak | 0,001 | 1.796 | 1.596 | 623 | 63,9 | 28× | 25× | 9,7× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 0,8× | 7,3× | 28× | 5,7× | 2 de 24 |
| Borgelt | 0,5× | 6,6× | 25× | 4,5× | 5 de 24 |
| OpenMP | 2,0× | 6,1× | 10× | 5,6× | 0 de 24 |

A CPU mais rápida em cada configuração: Sequencial em 4; Borgelt em 10; OpenMP em 10.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 2,42 | 29,2 | 2,03 | 0,08× | 14× |
| chess | 0,7 | 11,1 | 5,38 | 3,01 | 2,1× | 1,8× |
| chess | 0,6 | 50,3 | 47,5 | 6,59 | 1,1× | 7,2× |
| chess | 0,5 | 240 | 99,3 | 17,9 | 2,4× | 5,5× |
| mushroom | 0,3 | 2,06 | 34,9 | 1,94 | 0,06× | 18× |
| mushroom | 0,2 | 6,91 | 39,7 | 2,67 | 0,2× | 15× |
| mushroom | 0,1 | 49,8 | 42,1 | 3,77 | 1,2× | 11× |
| mushroom | 0,05 | 261 | 147 | 10,4 | 1,8× | 14× |
| accidents | 0,8 | 45,5 | 45,2 | 2,75 | 1,0× | 16× |
| accidents | 0,6 | 91,4 | 69,6 | 6,97 | 1,3× | 10,0× |
| accidents | 0,4 | 214 | 124 | 13,7 | 1,7× | 9,1× |
| accidents | 0,3 | 325 | 136 | 19,3 | 2,4× | 7,0× |
| T10I4D100K | 0,01 | 67,5 | 58,8 | 2,73 | 1,1× | 22× |
| T10I4D100K | 0,005 | 95,1 | 91,8 | 3,03 | 1,0× | 30× |
| T10I4D100K | 0,002 | 110 | 96,6 | 3,48 | 1,1× | 28× |
| T10I4D100K | 0,001 | 136 | 98,8 | 3,79 | 1,4× | 26× |
| retail | 0,01 | 7,23 | 16,2 | 2,20 | 0,4× | 7,4× |
| retail | 0,005 | 15,4 | 48,6 | 2,21 | 0,3× | 22× |
| retail | 0,002 | 57,3 | 33,4 | 2,66 | 1,7× | 13× |
| retail | 0,001 | 66,4 | 53,6 | 3,20 | 1,2× | 17× |
| kosarak | 0,01 | 92,7 | 47,6 | 9,14 | 1,9× | 5,2× |
| kosarak | 0,005 | 286 | 128 | 12,8 | 2,2× | 10,0× |
| kosarak | 0,002 | 678 | 269 | 18,9 | 2,5× | 14× |
| kosarak | 0,001 | 1.663 | 480 | 33,6 | 3,5× | 14× |

No núcleo, a GPU dinâmica fica 1,8×–30× em relação ao OpenMP (média geométrica 12×); o OpenMP sozinho fica 1,0× mais rápido que o sequencial (média geométrica).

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

**Versão final:** leitura paralela na CPU, cada parte copiada para a GPU pela thread que a interpretou → montagem da base na GPU (H2D) → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` automático) → texto da saída formatado e ordenado na GPU (D2H) → cópia em pedaços sobreposta à gravação (escrita).

### 14.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,8 | 1,1× | 1,4× | 0,4× | 1,8× | 2,42 → 2,03 | **1,2×** | 0,8× | 4,78 → 4,85 | **1,0×** | 2,2× |
| chess | 0,7 | 1,1× | 1,9× | 0,5× | 5,9× | 11,1 → 3,01 | **3,7×** | 2,6× | 21,7 → 7,08 | **3,1×** | 2,0× |
| chess | 0,6 | 1,1× | 3,6× | 0,8× | 9,6× | 50,3 → 6,59 | **7,6×** | 6,1× | 75,9 → 15,4 | **4,9×** | 3,0× |
| chess | 0,5 | 1,2× | 4,1× | 0,9× | 15× | 240 → 17,9 | **13×** | 11× | 379 → 33,4 | **11×** | 2,7× |
| mushroom | 0,3 | 1,8× | 4,3× | 0,8× | 0,5× | 2,06 → 1,94 | **1,1×** | 0,8× | 3,70 → 4,69 | **0,8×** | 2,6× |
| mushroom | 0,2 | 1,8× | 4,8× | 1,0× | 3,6× | 6,91 → 2,67 | **2,6×** | 1,8× | 20,1 → 7,40 | **2,7×** | 1,6× |
| mushroom | 0,1 | 1,8× | 4,8× | 1,4× | 20× | 49,8 → 3,77 | **13×** | 8,1× | 97,2 → 13,3 | **7,3×** | 2,1× |
| mushroom | 0,05 | 1,8× | 4,9× | 2,0× | 29× | 261 → 10,4 | **25×** | 12× | 654 → 51,9 | **13×** | 1,7× |
| accidents | 0,8 | 46× | 22× | 17× | 0,09× | 45,5 → 2,75 | **17×** | 13× | 64,4 → 18,6 | **3,5×** | 3,5× |
| accidents | 0,6 | 47× | 36× | 24× | 0,8× | 91,4 → 6,97 | **13×** | 11× | 113 → 23,4 | **4,8×** | 6,1× |
| accidents | 0,4 | 46× | 42× | 47× | 5,8× | 214 → 13,7 | **16×** | 14× | 238 → 30,4 | **7,8×** | 9,8× |
| accidents | 0,3 | 47× | 44× | 58× | 9,4× | 325 → 19,3 | **17×** | 15× | 364 → 39,1 | **9,3×** | 10× |
| T10I4D100K | 0,01 | 10× | 27× | 35× | 17× | 67,5 → 2,73 | **25×** | 21× | 74,5 → 9,62 | **7,7×** | 10× |
| T10I4D100K | 0,005 | 9,2× | 28× | 47× | 22× | 95,1 → 3,03 | **31×** | 26× | 101 → 10,5 | **9,6×** | 22× |
| T10I4D100K | 0,002 | 10× | 25× | 43× | 26× | 110 → 3,48 | **32×** | 25× | 118 → 11,4 | **10×** | 14× |
| T10I4D100K | 0,001 | 11× | 27× | 50× | 31× | 136 → 3,79 | **36×** | 27× | 146 → 12,6 | **12×** | 18× |
| retail | 0,01 | 7,9× | 11× | 2,5× | 1,0× | 7,23 → 2,20 | **3,3×** | 2,7× | 15,3 → 8,65 | **1,8×** | 1,9× |
| retail | 0,005 | 7,4× | 14× | 6,5× | 4,9× | 15,4 → 2,21 | **7,0×** | 5,8× | 23,4 → 8,67 | **2,7×** | 3,0× |
| retail | 0,002 | 8,8× | 23× | 24× | 20× | 57,3 → 2,66 | **22×** | 18× | 66,3 → 9,05 | **7,3×** | 8,1× |
| retail | 0,001 | 7,4× | 21× | 22× | 20× | 66,4 → 3,20 | **21×** | 18× | 77,0 → 11,2 | **6,9×** | 9,1× |
| kosarak | 0,01 | 27× | 20× | 17× | 3,7× | 92,7 → 9,14 | **10×** | 9,5× | 114 → 27,9 | **4,1×** | 5,6× |
| kosarak | 0,005 | 27× | 27× | 45× | 15× | 286 → 12,8 | **22×** | 21× | 300 → 31,7 | **9,5×** | 15× |
| kosarak | 0,002 | 27× | 30× | 72× | 30× | 678 → 18,9 | **36×** | 33× | 708 → 39,3 | **18×** | 24× |
| kosarak | 0,001 | 28× | 34× | 96× | 45× | 1.663 → 33,6 | **50×** | 44× | 1.796 → 63,9 | **28×** | 13× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 1,1× | 9,0× | 47× | 7,7× |
| Pré-processamento | 1,4× | 22× | 44× | 13× |
| Construção | 0,4× | 20× | 96× | 8,9× |
| Mineração | 0,09× | 12× | 45× | 7,1× |
| **Núcleo** | 1,1× | 16× | 50× | 12× |
| Núcleo + transferências | 0,8× | 13× | 44× | 9,6× |
| **Total ponta a ponta** | 0,8× | 7,3× | 28× | 5,7× |
| Teto de Amdahl (núcleo = 0) | 1,6× | 5,8× | 24× | — |

### 14.3 Fração do teto de Amdahl alcançada

Teto com a E/S do sequencial: `T_seq / (T_leitura + T_escrita)` do sequencial (o da tabela 14.1). Como a GPU agora lê e escreve mais rápido que o sequencial (leitura paralela, texto da saída gerado na GPU), esse teto pode ser ultrapassado. Teto com a E/S da GPU: `T_seq / (leitura + H2D + D2H + escrita da GPU)`, o speedup que a GPU teria se o núcleo levasse tempo zero; a fração mostra quanto do tempo da GPU já é E/S.

| Dataset | minsup | **Total** | Teto (E/S seq.) | Fração | Teto (E/S GPU) | Fração |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | **1,0×** | 2,2× | 45 % | 2,5× | 40 % |
| chess | 0,7 | **3,1×** | 2,0× | 152 % | 6,8× | 45 % |
| chess | 0,6 | **4,9×** | 3,0× | 166 % | 9,5× | 52 % |
| chess | 0,5 | **11×** | 2,7× | 415 % | 26× | 43 % |
| mushroom | 0,3 | **0,8×** | 2,6× | 30 % | 1,9× | 41 % |
| mushroom | 0,2 | **2,7×** | 1,6× | 175 % | 5,2× | 52 % |
| mushroom | 0,1 | **7,3×** | 2,1× | 356 % | 11× | 65 % |
| mushroom | 0,05 | **13×** | 1,7× | 752 % | 17× | 73 % |
| accidents | 0,8 | **3,5×** | 3,5× | 98 % | 4,3× | 81 % |
| accidents | 0,6 | **4,8×** | 6,1× | 79 % | 7,2× | 66 % |
| accidents | 0,4 | **7,8×** | 9,8× | 80 % | 15× | 53 % |
| accidents | 0,3 | **9,3×** | 10× | 93 % | 19× | 48 % |
| T10I4D100K | 0,01 | **7,7×** | 10× | 75 % | 12× | 62 % |
| T10I4D100K | 0,005 | **9,6×** | 22× | 43 % | 16× | 62 % |
| T10I4D100K | 0,002 | **10×** | 14× | 73 % | 17× | 62 % |
| T10I4D100K | 0,001 | **12×** | 18× | 64 % | 19× | 63 % |
| retail | 0,01 | **1,8×** | 1,9× | 91 % | 2,7× | 66 % |
| retail | 0,005 | **2,7×** | 3,0× | 91 % | 4,1× | 65 % |
| retail | 0,002 | **7,3×** | 8,1× | 91 % | 12× | 62 % |
| retail | 0,001 | **6,9×** | 9,1× | 75 % | 11× | 63 % |
| kosarak | 0,01 | **4,1×** | 5,6× | 74 % | 6,4× | 64 % |
| kosarak | 0,005 | **9,5×** | 15× | 64 % | 16× | 57 % |
| kosarak | 0,002 | **18×** | 24× | 74 % | 37× | 49 % |
| kosarak | 0,001 | **28×** | 13× | 211 % | 63× | 45 % |

Fração do teto com a E/S do sequencial: mediana 85 % (mín. 30 %, máx. 752 %; 7 de 24 acima de 100 %). Com a E/S da GPU: mediana 62 % (mín. 40 %, máx. 81 %).

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,573 | 5,576 |
| GPU estática | 1,583 | 1,891 |
| **GPU dinâmica (final)** | 0,189 | 0,494 |
| Speedup final | **24×** | **11×** |

Do total somado da GPU dinâmica, 0,02 s (5 %) ficam fora das etapas medidas.

### 14.4 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 5 % | 0 % | 43 % | 10 % | 36 % | 5 % | 15,4 ms |
| mushroom 0,1 | 8 % | 1 % | 28 % | 17 % | 40 % | 6 % | 13,3 ms |
| accidents 0,4 | 47 % | 1 % | 45 % | 3 % | 2 % | 2 % | 30,4 ms |
| T10I4D100K 0,002 | 52 % | 1 % | 30 % | 7 % | 2 % | 7 % | 11,4 ms |
| retail 0,002 | 54 % | 1 % | 29 % | 5 % | 1 % | 9 % | 9,05 ms |
| kosarak 0,002 | 43 % | 1 % | 48 % | 3 % | 3 % | 3 % | 39,3 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,5–11,0 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing na GPU (o paralelo na CPU já foi feito) | leitura | leitura continua a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes reduzidos

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes padrão | Suportes reduzidos |
| --- | ---: | ---: |
| Contagem de suporte | 7,7× | 7,9× |
| Pré-processamento | 13× | 16× |
| Construção da FP-tree | 8,9× | 19× |
| Mineração | 7,1× | 23× |
| Núcleo | 12× | 24× |
| Ponta a ponta | 5,7× | 16× |
| Configurações em que a mineração dinâmica perde da CPU | 4 | 0 |
| Configurações em que a GPU perde ponta a ponta | 2 | 0 |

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
| chess | 0,8 | 0,816 (17 %) | 0,046 (1 %) | 0,297 (6 %) | 0,297 (6 %) | 1,78 (37 %) | 1,38 (29 %) | 4,78 |
| chess | 0,7 | 0,830 (4 %) | 0,047 (0 %) | 0,391 (2 %) | 0,467 (2 %) | 10,2 (47 %) | 9,96 (46 %) | 21,7 |
| chess | 0,6 | 0,835 (1 %) | 0,047 (0 %) | 0,732 (1 %) | 1,06 (1 %) | 48,4 (64 %) | 24,8 (33 %) | 75,9 |
| chess | 0,5 | 0,830 (0 %) | 0,047 (0 %) | 0,836 (0 %) | 1,12 (0 %) | 238 (63 %) | 138 (36 %) | 379 |
| mushroom | 0,3 | 0,993 (27 %) | 0,074 (2 %) | 0,854 (23 %) | 0,704 (19 %) | 0,424 (11 %) | 0,417 (11 %) | 3,70 |
| mushroom | 0,2 | 1,08 (5 %) | 0,074 (0 %) | 0,982 (5 %) | 1,19 (6 %) | 4,67 (23 %) | 11,9 (59 %) | 20,1 |
| mushroom | 0,1 | 0,988 (1 %) | 0,072 (0 %) | 1,000 (1 %) | 1,65 (2 %) | 47,1 (48 %) | 46,4 (48 %) | 97,2 |
| mushroom | 0,05 | 0,993 (0 %) | 0,075 (0 %) | 1,01 (0 %) | 2,40 (0 %) | 257 (39 %) | 390 (60 %) | 654 |
| accidents | 0,8 | 18,1 (28 %) | 4,66 (7 %) | 27,9 (43 %) | 13,0 (20 %) | 0,056 (0 %) | 0,130 (0 %) | 64,4 |
| accidents | 0,6 | 18,1 (16 %) | 4,81 (4 %) | 51,9 (46 %) | 31,6 (28 %) | 3,17 (3 %) | 0,382 (0 %) | 113 |
| accidents | 0,4 | 18,5 (8 %) | 4,72 (2 %) | 67,3 (28 %) | 82,7 (35 %) | 59,4 (25 %) | 5,84 (2 %) | 238 |
| accidents | 0,3 | 18,4 (5 %) | 4,64 (1 %) | 68,5 (19 %) | 102 (28 %) | 150 (41 %) | 17,8 (5 %) | 364 |
| T10I4D100K | 0,01 | 7,11 (10 %) | 0,469 (1 %) | 8,43 (11 %) | 36,6 (49 %) | 21,9 (29 %) | 0,140 (0 %) | 74,5 |
| T10I4D100K | 0,005 | 4,37 (4 %) | 0,425 (0 %) | 8,97 (9 %) | 52,3 (52 %) | 33,4 (33 %) | 0,182 (0 %) | 101 |
| T10I4D100K | 0,002 | 6,87 (6 %) | 0,499 (0 %) | 8,31 (7 %) | 49,4 (42 %) | 51,5 (44 %) | 1,44 (1 %) | 118 |
| T10I4D100K | 0,001 | 5,13 (4 %) | 0,513 (0 %) | 8,58 (6 %) | 56,1 (38 %) | 70,8 (48 %) | 2,93 (2 %) | 146 |
| retail | 0,01 | 7,78 (51 %) | 0,471 (3 %) | 3,38 (22 %) | 2,58 (17 %) | 0,804 (5 %) | 0,090 (1 %) | 15,3 |
| retail | 0,005 | 7,77 (33 %) | 0,410 (2 %) | 4,21 (18 %) | 6,86 (29 %) | 3,95 (17 %) | 0,145 (1 %) | 23,4 |
| retail | 0,002 | 7,77 (12 %) | 0,488 (1 %) | 7,80 (12 %) | 26,4 (40 %) | 22,6 (34 %) | 0,420 (1 %) | 66,3 |
| retail | 0,001 | 7,75 (10 %) | 0,403 (1 %) | 7,31 (10 %) | 26,1 (34 %) | 32,6 (42 %) | 0,691 (1 %) | 77,0 |
| kosarak | 0,01 | 20,4 (18 %) | 4,19 (4 %) | 34,8 (30 %) | 34,6 (30 %) | 19,0 (17 %) | 0,140 (0 %) | 114 |
| kosarak | 0,005 | 20,0 (7 %) | 4,26 (1 %) | 48,6 (16 %) | 105 (35 %) | 128 (43 %) | 0,303 (0 %) | 300 |
| kosarak | 0,002 | 20,4 (3 %) | 4,08 (1 %) | 55,9 (8 %) | 191 (27 %) | 427 (60 %) | 8,73 (1 %) | 708 |
| kosarak | 0,001 | 21,4 (1 %) | 4,22 (0 %) | 67,7 (4 %) | 327 (18 %) | 1.263 (70 %) | 114 (6 %) | 1.796 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,297 | 0,799 | 0,4× | 0,592 | 0,015 | 0,015 | 0,028 | 0,028 | 0,0051 | 0,0051 | 0,116 | 74 % | 1,4× |
| chess | 0,7 | 2,2 k | 0,467 | 1,03 | 0,5× | 0,820 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0051 | 0,0051 | 0,111 | 80 % | 2,2× |
| chess | 0,6 | 10,8 k | 1,06 | 1,29 | 0,8× | 1,06 | 0,016 | 0,015 | 0,031 | 0,027 | 0,0051 | 0,0052 | 0,131 | 82 % | 4,5× |
| chess | 0,5 | 15,7 k | 1,12 | 1,29 | 0,9× | 1,06 | 0,017 | 0,015 | 0,032 | 0,027 | 0,0051 | 0,0051 | 0,130 | 82 % | 4,8× |
| mushroom | 0,3 | 1,9 k | 0,704 | 0,842 | 0,8× | 0,630 | 0,014 | 0,016 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,110 | 75 % | 3,3× |
| mushroom | 0,2 | 6,5 k | 1,19 | 1,14 | 1,0× | 0,902 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,134 | 79 % | 5,1× |
| mushroom | 0,1 | 14,3 k | 1,65 | 1,18 | 1,4× | 0,945 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0085 | 0,0051 | 0,132 | 80 % | 7,0× |
| mushroom | 0,05 | 22,3 k | 2,40 | 1,14 | 2,1× | 0,904 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0082 | 0,0051 | 0,129 | 80 % | 10× |
| accidents | 0,8 | 608 | 13,0 | 0,749 | 17× | 0,478 | 0,027 | 0,017 | 0,030 | 0,072 | 0,0072 | 0,0063 | 0,116 | 64 % | 48× |
| accidents | 0,6 | 41,6 k | 31,6 | 1,29 | 24× | 0,983 | 0,028 | 0,018 | 0,035 | 0,073 | 0,0072 | 0,0072 | 0,136 | 76 % | 102× |
| accidents | 0,4 | 409,7 k | 82,7 | 1,70 | 49× | 1,33 | 0,052 | 0,018 | 0,050 | 0,078 | 0,013 | 0,011 | 0,153 | 78 % | 221× |
| accidents | 0,3 | 528,0 k | 102 | 1,76 | 58× | 1,38 | 0,055 | 0,017 | 0,065 | 0,069 | 0,014 | 0,012 | 0,147 | 79 % | 270× |
| T10I4D100K | 0,01 | 515,1 k | 36,6 | 1,07 | 34× | 0,679 | 0,015 | 0,016 | 0,060 | 0,044 | 0,013 | 0,011 | 0,240 | 64 % | 94× |
| T10I4D100K | 0,005 | 646,1 k | 52,3 | 1,11 | 47× | 0,701 | 0,015 | 0,017 | 0,073 | 0,044 | 0,015 | 0,014 | 0,242 | 63 % | 127× |
| T10I4D100K | 0,002 | 703,4 k | 49,4 | 1,13 | 44× | 0,713 | 0,014 | 0,016 | 0,074 | 0,044 | 0,016 | 0,014 | 0,242 | 63 % | 117× |
| T10I4D100K | 0,001 | 711,0 k | 56,1 | 1,13 | 49× | 0,712 | 0,015 | 0,016 | 0,076 | 0,044 | 0,016 | 0,014 | 0,243 | 63 % | 133× |
| retail | 0,01 | 31,0 k | 2,58 | 1,02 | 2,5× | 0,762 | 0,014 | 0,017 | 0,029 | 0,042 | 0,0061 | 0,0061 | 0,144 | 75 % | 10× |
| retail | 0,005 | 106,3 k | 6,86 | 1,05 | 6,5× | 0,790 | 0,014 | 0,017 | 0,033 | 0,043 | 0,0071 | 0,0060 | 0,149 | 75 % | 26× |
| retail | 0,002 | 292,5 k | 26,4 | 1,13 | 23× | 0,825 | 0,015 | 0,017 | 0,047 | 0,043 | 0,010 | 0,0089 | 0,163 | 73 % | 87× |
| retail | 0,001 | 433,4 k | 26,1 | 1,16 | 22× | 0,836 | 0,014 | 0,016 | 0,062 | 0,043 | 0,012 | 0,011 | 0,166 | 72 % | 80× |
| kosarak | 0,01 | 294,5 k | 34,6 | 2,06 | 17× | 1,63 | 0,024 | 0,019 | 0,048 | 0,169 | 0,014 | 0,011 | 0,150 | 79 % | 79× |
| kosarak | 0,005 | 857,7 k | 105 | 2,31 | 45× | 1,76 | 0,025 | 0,019 | 0,105 | 0,173 | 0,027 | 0,021 | 0,179 | 76 % | 190× |
| kosarak | 0,002 | 1,99 M | 191 | 2,76 | 69× | 1,92 | 0,026 | 0,019 | 0,259 | 0,175 | 0,060 | 0,049 | 0,253 | 70 % | 227× |
| kosarak | 0,001 | 2,90 M | 327 | 3,38 | 97× | 2,22 | 0,025 | 0,019 | 0,413 | 0,172 | 0,092 | 0,098 | 0,344 | 66 % | 281× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,78 | 6,96 | 0,3× | 0,983 | 1,8× | 7,1× | 1 | 1 | 4,4 | 2,20 | 412 |
| chess | 0,7 | 48,7 k | 10,2 | 27,9 | 0,4× | 1,73 | 5,9× | 16× | 1 | 1 | 4,2 | 1,25 | 2.040 |
| chess | 0,6 | 254,9 k | 48,4 | 126 | 0,4× | 5,05 | 9,6× | 25× | 1 | 1 | 6,0 | 1,07 | 6.112 |
| chess | 0,5 | 1,27 M | 238 | 470 | 0,5× | 16,4 | 15× | 29× | 1 | 1 | 5,4 | 1,03 | 21.051 |
| mushroom | 0,3 | 2,7 k | 0,424 | 1,28 | 0,3× | 0,851 | 0,5× | 1,5× | 1 | 1 | 5,1 | 9,64 | 64 |
| mushroom | 0,2 | 53,6 k | 4,67 | 6,44 | 0,7× | 1,28 | 3,6× | 5,0× | 1 | 1 | 9,3 | 3,12 | 282 |
| mushroom | 0,1 | 574,4 k | 47,1 | 22,7 | 2,1× | 2,34 | 20× | 9,7× | 1 | 1 | 6,2 | 1,35 | 2.166 |
| mushroom | 0,05 | 3,76 M | 257 | 151 | 1,7× | 8,94 | 29× | 17× | 2 | 2 | 10,6 | 1,11 | 13.709 |
| accidents | 0,8 | 149 | 0,056 | 0,667 | 0,08× | 0,630 | 0,09× | 1,1× | 1 | 1 | 2,2 | 30,38 | 10 |
| accidents | 0,6 | 2,1 k | 3,17 | 3,43 | 0,9× | 4,11 | 0,8× | 0,8× | 1 | 1 | 3,5 | 17,99 | 135 |
| accidents | 0,4 | 32,5 k | 59,4 | 21,5 | 2,8× | 10,2 | 5,8× | 2,1× | 1 | 1 | 2,1 | 4,64 | 2.107 |
| accidents | 0,3 | 149,5 k | 150 | 99,9 | 1,5× | 15,9 | 9,4× | 6,3× | 1 | 1 | 3,4 | 1,56 | 9.277 |
| T10I4D100K | 0,01 | 385 | 21,9 | 1,12 | 20× | 1,32 | 17× | 0,8× | 1 | 1 | 2,4 | 1,66 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 33,4 | 1,33 | 25× | 1,54 | 22× | 0,9× | 1 | 1 | 3,2 | 1,40 | 95 |
| T10I4D100K | 0,002 | 13,3 k | 51,5 | 2,95 | 17× | 1,96 | 26× | 1,5× | 1 | 1 | 10,3 | 1,13 | 1.193 |
| T10I4D100K | 0,001 | 27,5 k | 70,8 | 3,04 | 23× | 2,29 | 31× | 1,3× | 1 | 1 | 7,6 | 1,11 | 1.737 |
| retail | 0,01 | 159 | 0,804 | 0,527 | 1,5× | 0,823 | 1,0× | 0,6× | 1 | 1 | 2,1 | 6,78 | 20 |
| retail | 0,005 | 580 | 3,95 | 0,678 | 5,8× | 0,807 | 4,9× | 0,8× | 1 | 1 | 1,9 | 2,89 | 92 |
| retail | 0,002 | 2,7 k | 22,6 | 1,00 | 23× | 1,14 | 20× | 0,9× | 1 | 1 | 3,7 | 1,64 | 436 |
| retail | 0,001 | 7,6 k | 32,6 | 1,27 | 26× | 1,63 | 20× | 0,8× | 1 | 1 | 6,6 | 1,44 | 865 |
| kosarak | 0,01 | 383 | 19,0 | 2,81 | 6,8× | 5,19 | 3,7× | 0,5× | 1 | 1 | 2,7 | 28,26 | 29 |
| kosarak | 0,005 | 1,6 k | 128 | 4,29 | 30× | 8,60 | 15× | 0,5× | 1 | 1 | 1,9 | 18,53 | 107 |
| kosarak | 0,002 | 39,5 k | 427 | 41,0 | 10× | 14,3 | 30× | 2,9× | 1 | 1 | 16,9 | 1,62 | 3.048 |
| kosarak | 0,001 | 759,4 k | 1.263 | 533 | 2,4× | 28,0 | 45× | 19× | 1 | 1 | 135,4 | 1,05 | 36.849 |
