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
| Contagem de suporte | histograma por bloco em memória compartilhada | 3,7× | 17× | 128× | 17× |
| Pré-processamento | scans + ordenação segmentada | 1,3× | 19× | 41× | 12× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,4× | 9,4× | 74× | 6,1× |
| Mineração | fila global dinâmica + blocos persistentes | 0,08× | 7,4× | 43× | 5,1× |
| **Núcleo** (as 4 fases acima) | — | **0,6×** | **9,3×** | **47×** | **8,6×** |
| Núcleo + transferências | — | 0,5× | 5,9× | 31× | 6,4× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,7×** | **4,1×** | **21×** | **4,1×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,29 s para 0,29 s (15×)**, e o tempo total cai de **5,25 s para 0,69 s (7,6×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,056 ms a 1.159 ms e o tempo total sequencial de 4,93 ms a 1.665 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 6,8×–74× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,4×–0,9×) nas 7 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 21 das 24 configurações. Perde nas 3 em que a mineração sequencial inteira leva no máximo 3,17 ms (mushroom 0,3, accidents 0,8, accidents 0,6). A fila dinâmica só faz diferença onde há carga grande e desigual: até 28× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 10 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,5–7,1 ms (seção 11).
- **Ponta a ponta:** 0,7×–21×. A GPU fica mais lenta que a CPU em 2 configurações (chess 0,8, mushroom 0,3), todas com tempo sequencial total de no máximo 6 ms.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 131–178 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,6) | 0,817 (1 %) | 0,046 (0 %) | 0,722 (1 %) | 1,02 (1 %) | 49,6 (65 %) | 24,5 (32 %) | 76,7 |
| mushroom (0,1) | 1,02 (1 %) | 0,074 (0 %) | 1,08 (1 %) | 1,64 (2 %) | 47,7 (48 %) | 47,0 (48 %) | 98,4 |
| accidents (0,4) | 17,4 (8 %) | 4,51 (2 %) | 66,2 (29 %) | 74,6 (33 %) | 59,4 (26 %) | 6,82 (3 %) | 229 |
| T10I4D100K (0,002) | 3,79 (3 %) | 0,401 (0 %) | 8,93 (7 %) | 53,5 (44 %) | 52,8 (44 %) | 1,58 (1 %) | 120 |
| retail (0,002) | 4,03 (8 %) | 0,385 (1 %) | 6,10 (12 %) | 22,3 (44 %) | 17,6 (35 %) | 1,42 (3 %) | 51,1 |
| kosarak (0,002) | 20,5 (3 %) | 4,03 (1 %) | 56,1 (9 %) | 186 (28 %) | 377 (58 %) | 6,96 (1 %) | 655 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–70 % do total.
- **Construção:** 0 %–53 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–30 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–60 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,835–1,03 ms em chess e mushroom, 3,81–3,94 ms em T10I4D100K e retail, 17 ms em accidents e 21 ms em kosarak.

**Melhoria implementada: parsing paralelo** (etapa 3.1 do plano, `NOTES.md`). O arquivo é mapeado com `mmap` e dividido em pedaços de pelo menos 1 MB, um por thread; cada thread converte as linhas que começam no seu pedaço, e as partes são concatenadas em paralelo a partir de uma soma de prefixos dos tamanhos. Os vetores grandes não são zerados (alocador sem inicialização, com *huge pages*). É a mesma leitura em todas as nossas implementações (o Borgelt tem a sua). A saída é idêntica à da leitura sequencial, conferida em `tests` e por `fpg_read --check`. Leitura isolada, sequencial → 24 threads (`results/micro/leitura_threads.csv`): 7,6× em kosarak e 4,5× em accidents, mas só 1,1–1,9× nas bases de poucos MB, que têm poucos pedaços.

Ponta a ponta, na GPU dinâmica, a leitura ficou 2,2× mais rápida (média geométrica; 1,1×–7,1×) em relação à rodada anterior, guardada em `results/pre_read/raw.csv` (comparação completa em `results/comparacao_leitura/`).

A leitura ainda chega a 30 % do tempo sequencial e a uma fração maior do tempo da GPU (seção 14). Próxima opção: parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,55 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,7× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,55 | 1,89 | 0,036 | 53× | 126× |
| T10I4D100K | 1,01 M | 0,403 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,384 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,10 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,124 ms, muito mais que o kernel, e o speedup da fase vai de 3,7× a 128× (média geométrica 17×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,299 / 0,840 | 0,234 / 0,232 | 1,3× / 3,6× |
| mushroom | 0,3 / 0,05 | 0,724 / 1,08 | 0,226 / 0,229 | 3,2× / 4,7× |
| accidents | 0,8 / 0,3 | 27,3 / 67,9 | 1,38 / 1,67 | 20× / 41× |
| T10I4D100K | 0,01 / 0,001 | 8,03 / 8,36 | 0,348 / 0,348 | 23× / 24× |
| retail | 0,01 / 0,001 | 3,34 / 7,05 | 0,315 / 0,368 | 11× / 19× |
| kosarak | 0,01 / 0,001 | 34,9 / 65,5 | 1,83 / 2,14 | 19× / 31× |

Faixa: 1,3×–41×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,089 | 5,5 GB/s |
| mushroom | 0,8 MB | 0,116 | 6,7 GB/s |
| accidents | 47,4 MB | 2,47 | 19,2 GB/s |
| T10I4D100K | 4,4 MB | 0,283 | 15,7 GB/s |
| retail | 4,0 MB | 0,264 | 15,1 GB/s |
| kosarak | 36,0 MB | 1,90 | 19,0 GB/s |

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
| chess | 0,8 | 720 | 0,296 | 0,825 | 0,4× | 0,613 | 0,015 | 0,016 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,111 | 74 % | 1,4× |
| chess | 0,5 | 15,7 k | 1,12 | 1,24 | 0,9× | 0,996 | 0,016 | 0,016 | 0,032 | 0,030 | 0,0050 | 0,0048 | 0,134 | 81 % | 4,7× |
| mushroom | 0,3 | 1,9 k | 0,684 | 1,68 | 0,4× | 1,46 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0051 | 0,0051 | 0,114 | 87 % | 3,2× |
| mushroom | 0,05 | 22,3 k | 2,40 | 1,89 | 1,3× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0052 | 0,0051 | 0,140 | 87 % | 10× |
| accidents | 0,8 | 608 | 12,9 | 2,63 | 4,9× | 2,35 | 0,019 | 0,018 | 0,031 | 0,080 | 0,0072 | 0,0071 | 0,114 | 89 % | 47× |
| accidents | 0,3 | 528,0 k | 97,0 | 5,07 | 19× | 4,67 | 0,061 | 0,018 | 0,058 | 0,076 | 0,014 | 0,012 | 0,162 | 92 % | 244× |
| T10I4D100K | 0,01 | 515,1 k | 28,7 | 1,08 | 26× | 0,690 | 0,015 | 0,017 | 0,061 | 0,046 | 0,013 | 0,011 | 0,235 | 64 % | 73× |
| T10I4D100K | 0,001 | 711,0 k | 53,4 | 1,14 | 47× | 0,711 | 0,015 | 0,016 | 0,076 | 0,046 | 0,017 | 0,015 | 0,238 | 63 % | 126× |
| retail | 0,01 | 31,0 k | 2,55 | 1,01 | 2,5× | 0,757 | 0,014 | 0,016 | 0,029 | 0,044 | 0,0061 | 0,0051 | 0,142 | 75 % | 9,9× |
| retail | 0,001 | 433,4 k | 25,2 | 1,15 | 22× | 0,832 | 0,015 | 0,016 | 0,060 | 0,044 | 0,012 | 0,011 | 0,163 | 72 % | 78× |
| kosarak | 0,01 | 294,5 k | 34,9 | 3,07 | 11× | 2,62 | 0,024 | 0,020 | 0,051 | 0,171 | 0,013 | 0,010 | 0,165 | 85 % | 77× |
| kosarak | 0,001 | 2,90 M | 312 | 4,21 | 74× | 3,02 | 0,026 | 0,020 | 0,413 | 0,175 | 0,093 | 0,097 | 0,356 | 72 % | 263× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 6,8×–74× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 11× com 294,5 k nós a 74× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,4×–7,1×. A GPU perde em 7 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1): a construção sequencial leva 0,296–1,64 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 63 %–92 % do tempo da fase. Sem ela, o resto seria 1,4×–263× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,097 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 193× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 7 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,056 ms a 1.159 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,79 | 6,70 | **0,3×** | 4,4 |
| chess | 0,5 | 1,27 M | 236 | 459 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,430 | 1,24 | **0,3×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 254 | 241 | 1,1× | 10,7 |
| accidents | 0,8 | 149 | 0,056 | 0,682 | **0,08×** | 2,2 |
| accidents | 0,3 | 149,5 k | 151 | 97,0 | 1,6× | 3,4 |
| T10I4D100K | 0,01 | 385 | 21,3 | 1,01 | 21× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 69,9 | 2,97 | 24× | 7,5 |
| retail | 0,01 | 159 | 0,804 | 0,584 | 1,4× | 2,1 |
| retail | 0,001 | 7,6 k | 32,1 | 1,25 | 26× | 6,2 |
| kosarak | 0,01 | 383 | 18,8 | 2,92 | 6,4× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.159 | 521 | 2,2× | 134,1 |

A estática é **mais lenta que a CPU em 8 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 1,4× a 29×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 134).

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
| chess | 0,8 | 1,79 | 6,70 | 1,66 | 1,1× | 4,0× | 4,4 → 9,33 | 50 |
| chess | 0,5 | 236 | 459 | 16,4 | 14× | 28× | 5,4 → 1,09 | 4.190 |
| mushroom | 0,3 | 0,430 | 1,24 | 1,13 | 0,4× | 1,1× | 5,1 → 26,95 | 23 |
| mushroom | 0,05 | 254 | 241 | 21,8 | 12× | 11× | 10,7 → 2,79 | 5.066 |
| accidents | 0,8 | 0,056 | 0,682 | 0,680 | 0,08× | 1,0× | 2,2 → 49,32 | 5 |
| accidents | 0,3 | 151 | 97,0 | 54,8 | 2,8× | 1,8× | 3,4 → 11,76 | 2.917 |
| T10I4D100K | 0,01 | 21,3 | 1,01 | 1,30 | 16× | 0,8× | 2,4 → 1,68 | 1 |
| T10I4D100K | 0,001 | 69,9 | 2,97 | 2,58 | 27× | 1,1× | 7,5 → 1,42 | 1.054 |
| retail | 0,01 | 0,804 | 0,584 | 0,706 | 1,1× | 0,8× | 2,1 → 7,35 | 17 |
| retail | 0,001 | 32,1 | 1,25 | 1,77 | 18× | 0,7× | 6,2 → 1,66 | 1.096 |
| kosarak | 0,01 | 18,8 | 2,92 | 5,17 | 3,6× | 0,6× | 2,7 → 12,43 | 39 |
| kosarak | 0,001 | 1.159 | 521 | 26,7 | 43× | 20× | 134,1 → 1,01 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 21 das 24 configurações (0,08×–43×, média geométrica 5,1×) e 0,5×–28× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (mushroom 0,3, accidents 0,8, accidents 0,6): a mineração sequencial leva 0,056–3,17 ms e a dinâmica 0,680–6,92 ms, dos quais 0,536–4,40 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 10 configurações (accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–0,8×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 28×, kosarak 0,001 20× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 49): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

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
| chess | 0,6 | 123 | 7,46 | **5,03** | 5,58 | 26,6 | 126 | 128 | 24× | 1,1× |
| mushroom | 0,1 | 22,0 | 2,23 | **2,21** | 8,14 | 12,3 | 22,9 | 22,8 | 9,9× | 3,7× |
| accidents | 0,4 | 21,5 | **25,5** | 25,5 | 25,5 | 25,8 | 26,4 | 26,7 | 0,8× | 1,0× |
| T10I4D100K | 0,002 | 2,81 | 2,08 | **1,91** | 2,20 | 3,52 | 3,51 | 3,31 | 1,5× | 1,2× |
| retail | 0,002 | 0,942 | **1,12** | 1,12 | 1,15 | 1,13 | 1,13 | 1,13 | 0,8× | 1,0× |
| kosarak | 0,002 | 37,8 | 14,6 | **14,5** | 15,0 | 14,6 | 28,3 | 41,7 | 2,6× | 1,0× |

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
| chess | 0,8 | 2,84 → 0,825 | 9,19 → 1,66 | 13,4 → 2,73 | 18,4 → 7,15 |
| chess | 0,5 | 3,70 → 1,24 | 36,7 → 16,4 | 42,0 → 17,9 | 866 → 34,6 |
| mushroom | 0,3 | 3,06 → 1,68 | 8,30 → 1,13 | 12,8 → 3,05 | 16,1 → 7,48 |
| mushroom | 0,05 | 3,49 → 2,00 | 32,4 → 21,8 | 37,4 → 24,0 | 2.267 → 67,3 |
| accidents | 0,8 | 5,21 → 2,63 | 7,48 → 0,680 | 15,4 → 4,74 | 104 → 28,7 |
| accidents | 0,3 | 7,84 → 5,07 | 90,0 → 54,8 | 101 → 61,6 | 259 → 88,6 |
| T10I4D100K | 0,01 | 2,90 → 1,08 | 9,42 → 1,30 | 13,3 → 2,75 | 25,1 → 10,6 |
| T10I4D100K | 0,001 | 3,10 → 1,14 | 13,3 → 2,58 | 17,4 → 4,09 | 38,2 → 14,2 |
| retail | 0,01 | 1,51 → 1,01 | 7,71 → 0,706 | 10,9 → 2,06 | 23,5 → 9,78 |
| retail | 0,001 | 2,12 → 1,16 | 11,6 → 1,77 | 15,5 → 3,33 | 30,7 → 11,5 |
| kosarak | 0,01 | 6,16 → 3,07 | 10,9 → 5,17 | 20,4 → 10,2 | 184 → 36,3 |
| kosarak | 0,001 | 8,23 → 4,20 | 54,1 → 26,7 | 65,3 → 33,1 | 702 → 79,7 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,6×–5,8× mais rápido (média geométrica 3,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,5–7,1 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 7,04 | 132 | 7,34 |
| mushroom | 0,05 | 3,76 M | 20,3 | 387 | 19,9 |
| accidents | 0,3 | 149,5 k | 3,13 | 17,5 | 2,28 |
| T10I4D100K | 0,001 | 27,5 k | 1,12 | 3,04 | 1,73 |
| retail | 0,001 | 7,6 k | 0,467 | 1,86 | 1,70 |
| kosarak | 0,001 | 759,4 k | 15,2 | 103 | 6,00 |

Com os suportes padrão, a maior saída tem 3,76 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,05: 387 de 644 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 7,15 | 0,579 | 1,02 |
| chess | 0,5 | 863 | 22,0 | 34,6 | 1,57 | 1,45 |
| mushroom | 0,3 | 26,7 | 18,7 | 7,48 | 0,615 | 0,964 |
| mushroom | 0,05 | 2.250 | 34,0 | 67,3 | 1,04 | 1,93 |
| accidents | 0,8 | 116 | 21,4 | 28,7 | 0,536 | 0,898 |
| accidents | 0,3 | 266 | 22,6 | 88,6 | 7,14 | 0,864 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 10,6 | 1,01 | 0,943 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 14,2 | 1,15 | 0,907 |
| retail | 0,01 | 33,2 | 18,3 | 9,78 | 0,630 | 0,835 |
| retail | 0,001 | 40,5 | 22,1 | 11,5 | 0,981 | 0,830 |
| kosarak | 0,01 | 192 | 21,6 | 36,3 | 3,02 | 0,860 |
| kosarak | 0,001 | 708 | 31,8 | 79,7 | 6,02 | 1,55 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,5–7,1 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,8–1,9 ms. O tempo total da dinâmica caiu até 2.183 ms por execução (mediana 63 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 2.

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
| chess | 0,8 | 2,44 | 2,73 | 3,33 | 91,9 | Sequencial | 1,2× |
| chess | 0,7 | 11,2 | 3,92 | 10,6 | 97,3 | FP dinâmica | 2,7× |
| chess | 0,6 | 51,4 | 7,06 | 55,9 | 130 | FP dinâmica | 7,9× |
| chess | 0,5 | 238 | 17,9 | 375 | 307 | FP dinâmica | 17× |
| mushroom | 0,3 | 1,91 | 3,05 | 2,88 | 30,7 | Sequencial | 0,9× |
| mushroom | 0,2 | 7,27 | 6,52 | 11,6 | 38,0 | FP dinâmica | 1,8× |
| mushroom | 0,1 | 50,5 | 10,3 | 131 | 131 | FP dinâmica | 13× |
| mushroom | 0,05 | 258 | 24,0 | 1.270 | 734 | FP dinâmica | 31× |
| accidents | 0,8 | 45,0 | 4,74 | 35,8 | 37,3 | FP dinâmica | 7,6× |
| accidents | 0,6 | 87,0 | 12,7 | 60,8 | 60,2 | FP dinâmica | 4,7× |
| accidents | 0,4 | 205 | 32,3 | 83,7 | 85,9 | FP dinâmica | 2,6× |
| accidents | 0,3 | 320 | 61,6 | 113 | 116 | FP dinâmica | 1,8× |
| T10I4D100K | 0,01 | 58,4 | 2,75 | 12,4 | 17,5 | FP dinâmica | 4,5× |
| T10I4D100K | 0,005 | 94,8 | 3,01 | 15,6 | 21,1 | FP dinâmica | 5,2× |
| T10I4D100K | 0,002 | 116 | 3,72 | 20,0 | 26,6 | FP dinâmica | 5,4× |
| T10I4D100K | 0,001 | 132 | 4,09 | 25,6 | 30,5 | FP dinâmica | 6,3× |
| retail | 0,01 | 7,08 | 2,06 | 4,60 | 10,1 | FP dinâmica | 2,2× |
| retail | 0,005 | 15,5 | 2,20 | 6,67 | 12,0 | FP dinâmica | 3,0× |
| retail | 0,002 | 46,4 | 2,65 | 21,3 | 28,0 | FP dinâmica | 8,0× |
| retail | 0,001 | 64,7 | 3,33 | 80,5 | 82,0 | FP dinâmica | 24× |
| kosarak | 0,01 | 92,9 | 10,2 | 46,3 | 49,4 | FP dinâmica | 4,5× |
| kosarak | 0,005 | 218 | 11,7 | 59,2 | 64,0 | FP dinâmica | 5,1× |
| kosarak | 0,002 | 624 | 20,2 | 121 | 159 | FP dinâmica | 6,0× |
| kosarak | 0,001 | 1.541 | 33,1 | 537 | 843 | FP dinâmica | 16× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 6,14 | 7,15 | 7,21 | 98,5 | Sequencial |
| chess | 0,7 | 21,0 | 9,23 | 20,9 | 110 | FP dinâmica |
| chess | 0,6 | 76,7 | 16,3 | 83,7 | 159 | FP dinâmica |
| chess | 0,5 | 371 | 34,6 | 553 | 492 | FP dinâmica |
| mushroom | 0,3 | 4,93 | 7,48 | 5,95 | 34,9 | Sequencial |
| mushroom | 0,2 | 18,6 | 12,4 | 23,8 | 51,6 | FP dinâmica |
| mushroom | 0,1 | 98,4 | 26,1 | 187 | 183 | FP dinâmica |
| mushroom | 0,05 | 644 | 67,3 | 1.946 | 1.377 | FP dinâmica |
| accidents | 0,8 | 63,3 | 28,7 | 54,4 | 55,6 | FP dinâmica |
| accidents | 0,6 | 106 | 36,8 | 79,9 | 79,6 | FP dinâmica |
| accidents | 0,4 | 229 | 56,7 | 107 | 109 | FP dinâmica |
| accidents | 0,3 | 355 | 88,6 | 148 | 153 | FP dinâmica |
| T10I4D100K | 0,01 | 63,9 | 10,6 | 20,5 | 24,0 | FP dinâmica |
| T10I4D100K | 0,005 | 99,7 | 12,6 | 22,5 | 28,0 | FP dinâmica |
| T10I4D100K | 0,002 | 120 | 12,9 | 28,2 | 35,1 | FP dinâmica |
| T10I4D100K | 0,001 | 139 | 14,2 | 35,4 | 40,2 | FP dinâmica |
| retail | 0,01 | 12,6 | 9,78 | 12,4 | 16,6 | FP dinâmica |
| retail | 0,005 | 21,1 | 12,6 | 14,1 | 18,7 | FP dinâmica |
| retail | 0,002 | 51,1 | 12,4 | 27,8 | 34,6 | FP dinâmica |
| retail | 0,001 | 71,1 | 11,5 | 90,9 | 92,6 | FP dinâmica |
| kosarak | 0,01 | 116 | 36,3 | 67,4 | 71,2 | FP dinâmica |
| kosarak | 0,005 | 240 | 38,5 | 81,6 | 87,0 | FP dinâmica |
| kosarak | 0,002 | 655 | 48,2 | 157 | 196 | FP dinâmica |
| kosarak | 0,001 | 1.665 | 79,7 | 663 | 978 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 22 configurações: chess 0,7, chess 0,6, chess 0,5, mushroom 0,2, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Sequencial** é a mais rápida em 2 configurações: chess 0,8, mushroom 0,3.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 23 das 24 configurações (até 31×) e mais lento em 1 (até 1,1× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 1,2×–17×; mushroom 0,9×–31×; accidents 1,8×–7,6×; T10I4D100K 4,5×–6,3×; retail 2,2×–24×; kosarak 4,5×–16×.

**Leitura (tempo total).** Sequencial vence em 2; FP dinâmica vence em 22.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 6,14 | 2,65 | 7,17 | 7,15 | 0,9× | 0,4× | 1,0× |
| chess | 0,7 | 21,0 | 4,70 | 17,8 | 9,23 | 2,3× | 0,5× | 1,9× |
| chess | 0,6 | 76,7 | 12,9 | 45,1 | 16,3 | 4,7× | 0,8× | 2,8× |
| chess | 0,5 | 371 | 45,3 | 213 | 34,6 | 11× | 1,3× | 6,1× |
| mushroom | 0,3 | 4,93 | 5,01 | 6,22 | 7,48 | 0,7× | 0,7× | 0,8× |
| mushroom | 0,2 | 18,6 | 6,99 | 18,3 | 12,4 | 1,5× | 0,6× | 1,5× |
| mushroom | 0,1 | 98,4 | 17,1 | 82,8 | 26,1 | 3,8× | 0,7× | 3,2× |
| mushroom | 0,05 | 644 | 83,0 | 523 | 67,3 | 9,6× | 1,2× | 7,8× |
| accidents | 0,8 | 63,3 | 248 | 39,2 | 28,7 | 2,2× | 8,6× | 1,4× |
| accidents | 0,6 | 106 | 301 | 60,3 | 36,8 | 2,9× | 8,2× | 1,6× |
| accidents | 0,4 | 229 | 394 | 123 | 56,7 | 4,0× | 7,0× | 2,2× |
| accidents | 0,3 | 355 | 447 | 161 | 88,6 | 4,0× | 5,0× | 1,8× |
| T10I4D100K | 0,01 | 63,9 | 56,9 | 48,4 | 10,6 | 6,1× | 5,4× | 4,6× |
| T10I4D100K | 0,005 | 99,7 | 74,3 | 65,4 | 12,6 | 7,9× | 5,9× | 5,2× |
| T10I4D100K | 0,002 | 120 | 88,6 | 69,9 | 12,9 | 9,3× | 6,9× | 5,4× |
| T10I4D100K | 0,001 | 139 | 107 | 77,4 | 14,2 | 9,8× | 7,5× | 5,4× |
| retail | 0,01 | 12,6 | 40,6 | 14,0 | 9,78 | 1,3× | 4,2× | 1,4× |
| retail | 0,005 | 21,1 | 41,1 | 28,3 | 12,6 | 1,7× | 3,3× | 2,3× |
| retail | 0,002 | 51,1 | 59,1 | 44,0 | 12,4 | 4,1× | 4,8× | 3,6× |
| retail | 0,001 | 71,1 | 74,9 | 50,2 | 11,5 | 6,2× | 6,5× | 4,4× |
| kosarak | 0,01 | 116 | 418 | 73,3 | 36,3 | 3,2× | 12× | 2,0× |
| kosarak | 0,005 | 240 | 521 | 125 | 38,5 | 6,3× | 14× | 3,3× |
| kosarak | 0,002 | 655 | 966 | 255 | 48,2 | 14× | 20× | 5,3× |
| kosarak | 0,001 | 1.665 | 1.599 | 551 | 79,7 | 21× | 20× | 6,9× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 0,7× | 4,1× | 21× | 4,1× | 2 de 24 |
| Borgelt | 0,4× | 5,2× | 20× | 3,4× | 6 de 24 |
| OpenMP | 0,8× | 3,0× | 7,8× | 2,8× | 1 de 24 |

A CPU mais rápida em cada configuração: Sequencial em 3; Borgelt em 7; OpenMP em 14.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 2,44 | 2,37 | 2,73 | 1,0× | 0,9× |
| chess | 0,7 | 11,2 | 5,78 | 3,92 | 1,9× | 1,5× |
| chess | 0,6 | 51,4 | 20,6 | 7,06 | 2,5× | 2,9× |
| chess | 0,5 | 238 | 71,6 | 17,9 | 3,3× | 4,0× |
| mushroom | 0,3 | 1,91 | 2,49 | 3,05 | 0,8× | 0,8× |
| mushroom | 0,2 | 7,27 | 5,79 | 6,52 | 1,3× | 0,9× |
| mushroom | 0,1 | 50,5 | 28,6 | 10,3 | 1,8× | 2,8× |
| mushroom | 0,05 | 258 | 132 | 24,0 | 1,9× | 5,5× |
| accidents | 0,8 | 45,0 | 20,0 | 4,74 | 2,2× | 4,2× |
| accidents | 0,6 | 87,0 | 40,4 | 12,7 | 2,2× | 3,2× |
| accidents | 0,4 | 205 | 97,1 | 32,3 | 2,1× | 3,0× |
| accidents | 0,3 | 320 | 127 | 61,6 | 2,5× | 2,1× |
| T10I4D100K | 0,01 | 58,4 | 41,1 | 2,75 | 1,4× | 15× |
| T10I4D100K | 0,005 | 94,8 | 58,7 | 3,01 | 1,6× | 19× |
| T10I4D100K | 0,002 | 116 | 60,6 | 3,72 | 1,9× | 16× |
| T10I4D100K | 0,001 | 132 | 61,1 | 4,09 | 2,2× | 15× |
| retail | 0,01 | 7,08 | 5,42 | 2,06 | 1,3× | 2,6× |
| retail | 0,005 | 15,5 | 20,6 | 2,20 | 0,8× | 9,4× |
| retail | 0,002 | 46,4 | 36,2 | 2,65 | 1,3× | 14× |
| retail | 0,001 | 64,7 | 42,1 | 3,33 | 1,5× | 13× |
| kosarak | 0,01 | 92,9 | 49,8 | 10,2 | 1,9× | 4,9× |
| kosarak | 0,005 | 218 | 103 | 11,7 | 2,1× | 8,8× |
| kosarak | 0,002 | 624 | 220 | 20,2 | 2,8× | 11× |
| kosarak | 0,001 | 1.541 | 427 | 33,1 | 3,6× | 13× |

No núcleo, a GPU dinâmica fica 0,8×–19× em relação ao OpenMP (média geométrica 4,8×); o OpenMP sozinho fica 1,8× mais rápido que o sequencial (média geométrica).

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
| chess | 0,8 | 3,8× | 1,3× | 0,4× | 1,1× | 2,44 → 2,73 | **0,9×** | 0,7× | 6,14 → 7,15 | **0,9×** | 1,7× |
| chess | 0,7 | 3,7× | 1,7× | 0,5× | 3,9× | 11,2 → 3,92 | **2,9×** | 2,0× | 21,0 → 9,23 | **2,3×** | 2,2× |
| chess | 0,6 | 4,1× | 3,2× | 0,8× | 8,8× | 51,4 → 7,06 | **7,3×** | 4,4× | 76,7 → 16,3 | **4,7×** | 3,0× |
| chess | 0,5 | 4,1× | 3,6× | 0,9× | 14× | 238 → 17,9 | **13×** | 9,5× | 371 → 34,6 | **11×** | 2,8× |
| mushroom | 0,3 | 6,1× | 3,2× | 0,4× | 0,4× | 1,91 → 3,05 | **0,6×** | 0,5× | 4,93 → 7,48 | **0,7×** | 1,6× |
| mushroom | 0,2 | 6,1× | 4,4× | 0,6× | 1,1× | 7,27 → 6,52 | **1,1×** | 0,9× | 18,6 → 12,4 | **1,5×** | 1,6× |
| mushroom | 0,1 | 6,1× | 4,7× | 0,8× | 5,9× | 50,5 → 10,3 | **4,9×** | 2,5× | 98,4 → 26,1 | **3,8×** | 2,0× |
| mushroom | 0,05 | 6,5× | 4,7× | 1,2× | 12× | 258 → 24,0 | **11×** | 5,8× | 644 → 67,3 | **9,6×** | 1,7× |
| accidents | 0,8 | 93× | 20× | 4,9× | 0,08× | 45,0 → 4,74 | **9,5×** | 5,9× | 63,3 → 28,7 | **2,2×** | 3,4× |
| accidents | 0,6 | 128× | 31× | 7,5× | 0,5× | 87,0 → 12,7 | **6,9×** | 5,5× | 106 → 36,8 | **2,9×** | 5,7× |
| accidents | 0,4 | 93× | 39× | 15× | 2,3× | 205 → 32,3 | **6,3×** | 5,7× | 229 → 56,7 | **4,0×** | 9,5× |
| accidents | 0,3 | 96× | 41× | 19× | 2,8× | 320 → 61,6 | **5,2×** | 4,8× | 355 → 88,6 | **4,0×** | 10× |
| T10I4D100K | 0,01 | 21× | 23× | 26× | 16× | 58,4 → 2,75 | **21×** | 17× | 63,9 → 10,6 | **6,1×** | 13× |
| T10I4D100K | 0,005 | 21× | 24× | 47× | 22× | 94,8 → 3,01 | **31×** | 24× | 99,7 → 12,6 | **7,9×** | 24× |
| T10I4D100K | 0,002 | 21× | 26× | 47× | 24× | 116 → 3,72 | **31×** | 24× | 120 → 12,9 | **9,3×** | 22× |
| T10I4D100K | 0,001 | 21× | 24× | 47× | 27× | 132 → 4,09 | **32×** | 24× | 139 → 14,2 | **9,8×** | 20× |
| retail | 0,01 | 13× | 11× | 2,5× | 1,1× | 7,08 → 2,06 | **3,4×** | 2,6× | 12,6 → 9,78 | **1,3×** | 2,3× |
| retail | 0,005 | 13× | 13× | 6,8× | 4,7× | 15,5 → 2,20 | **7,0×** | 5,5× | 21,1 → 12,6 | **1,7×** | 3,8× |
| retail | 0,002 | 13× | 17× | 20× | 15× | 46,4 → 2,65 | **17×** | 14× | 51,1 → 12,4 | **4,1×** | 9,4× |
| retail | 0,001 | 13× | 19× | 22× | 18× | 64,7 → 3,33 | **19×** | 16× | 71,1 → 11,5 | **6,2×** | 12× |
| kosarak | 0,01 | 34× | 19× | 11× | 3,6× | 92,9 → 10,2 | **9,1×** | 7,5× | 116 → 36,3 | **3,2×** | 5,1× |
| kosarak | 0,005 | 33× | 22× | 23× | 15× | 218 → 11,7 | **19×** | 16× | 240 → 38,5 | **6,3×** | 11× |
| kosarak | 0,002 | 35× | 29× | 51× | 26× | 624 → 20,2 | **31×** | 27× | 655 → 48,2 | **14×** | 24× |
| kosarak | 0,001 | 36× | 31× | 74× | 43× | 1.541 → 33,1 | **47×** | 31× | 1.665 → 79,7 | **21×** | 14× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 3,7× | 17× | 128× | 17× |
| Pré-processamento | 1,3× | 19× | 41× | 12× |
| Construção | 0,4× | 9,4× | 74× | 6,1× |
| Mineração | 0,08× | 7,4× | 43× | 5,1× |
| **Núcleo** | 0,6× | 9,3× | 47× | 8,6× |
| Núcleo + transferências | 0,5× | 5,9× | 31× | 6,4× |
| **Total ponta a ponta** | 0,7× | 4,1× | 21× | 4,1× |
| Teto de Amdahl (núcleo = 0) | 1,6× | 5,4× | 24× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,288 | 5,250 |
| GPU estática | 1,658 | 2,065 |
| **GPU dinâmica (final)** | 0,286 | 0,690 |
| Speedup final | **15×** | **7,6×** |

Do total somado da GPU dinâmica, 0,02 s (4 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 5 % | 1 % | 43 % | 28 % | 18 % | 6 % | 16,3 ms |
| mushroom 0,1 | 4 % | 0 % | 40 % | 36 % | 16 % | 4 % | 26,1 ms |
| accidents 0,4 | 32 % | 4 % | 57 % | 2 % | 3 % | 1 % | 56,7 ms |
| T10I4D100K 0,002 | 42 % | 2 % | 29 % | 6 % | 13 % | 7 % | 12,9 ms |
| retail 0,002 | 50 % | 2 % | 21 % | 4 % | 13 % | 9 % | 12,4 ms |
| kosarak 0,002 | 44 % | 4 % | 42 % | 3 % | 4 % | 3 % | 48,2 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,5–7,1 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing na GPU (o paralelo na CPU já foi feito) | leitura | leitura continua a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes reduzidos

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes padrão | Suportes reduzidos |
| --- | ---: | ---: |
| Contagem de suporte | 17× | 18× |
| Pré-processamento | 12× | 15× |
| Construção da FP-tree | 6,1× | 14× |
| Mineração | 5,1× | 16× |
| Núcleo | 8,6× | 17× |
| Ponta a ponta | 4,1× | 12× |
| Configurações em que a mineração dinâmica perde da CPU | 3 | 0 |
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
| chess | 0,8 | 0,839 (14 %) | 0,046 (1 %) | 0,299 (5 %) | 0,296 (5 %) | 1,79 (29 %) | 2,85 (46 %) | 6,14 |
| chess | 0,7 | 0,831 (4 %) | 0,046 (0 %) | 0,398 (2 %) | 0,458 (2 %) | 10,3 (49 %) | 8,90 (42 %) | 21,0 |
| chess | 0,6 | 0,817 (1 %) | 0,046 (0 %) | 0,722 (1 %) | 1,02 (1 %) | 49,6 (65 %) | 24,5 (32 %) | 76,7 |
| chess | 0,5 | 0,845 (0 %) | 0,046 (0 %) | 0,840 (0 %) | 1,12 (0 %) | 236 (64 %) | 132 (36 %) | 371 |
| mushroom | 0,3 | 1,03 (21 %) | 0,075 (2 %) | 0,724 (15 %) | 0,684 (14 %) | 0,430 (9 %) | 2,01 (41 %) | 4,93 |
| mushroom | 0,2 | 0,994 (5 %) | 0,074 (0 %) | 1,02 (5 %) | 1,19 (6 %) | 4,98 (27 %) | 10,5 (56 %) | 18,6 |
| mushroom | 0,1 | 1,02 (1 %) | 0,074 (0 %) | 1,08 (1 %) | 1,64 (2 %) | 47,7 (48 %) | 47,0 (48 %) | 98,4 |
| mushroom | 0,05 | 1,03 (0 %) | 0,073 (0 %) | 1,08 (0 %) | 2,40 (0 %) | 254 (39 %) | 387 (60 %) | 644 |
| accidents | 0,8 | 16,9 (27 %) | 4,67 (7 %) | 27,3 (43 %) | 12,9 (20 %) | 0,056 (0 %) | 1,59 (3 %) | 63,3 |
| accidents | 0,6 | 16,9 (16 %) | 4,56 (4 %) | 47,8 (45 %) | 31,5 (30 %) | 3,17 (3 %) | 1,93 (2 %) | 106 |
| accidents | 0,4 | 17,4 (8 %) | 4,51 (2 %) | 66,2 (29 %) | 74,6 (33 %) | 59,4 (26 %) | 6,82 (3 %) | 229 |
| accidents | 0,3 | 17,5 (5 %) | 4,53 (1 %) | 67,9 (19 %) | 97,0 (27 %) | 151 (43 %) | 17,5 (5 %) | 355 |
| T10I4D100K | 0,01 | 3,73 (6 %) | 0,403 (1 %) | 8,03 (13 %) | 28,7 (45 %) | 21,3 (33 %) | 1,34 (2 %) | 63,9 |
| T10I4D100K | 0,005 | 3,84 (4 %) | 0,419 (0 %) | 8,43 (8 %) | 52,6 (53 %) | 33,4 (33 %) | 0,336 (0 %) | 99,7 |
| T10I4D100K | 0,002 | 3,79 (3 %) | 0,401 (0 %) | 8,93 (7 %) | 53,5 (44 %) | 52,8 (44 %) | 1,58 (1 %) | 120 |
| T10I4D100K | 0,001 | 3,90 (3 %) | 0,403 (0 %) | 8,36 (6 %) | 53,4 (38 %) | 69,9 (50 %) | 3,04 (2 %) | 139 |
| retail | 0,01 | 3,75 (30 %) | 0,383 (3 %) | 3,34 (26 %) | 2,55 (20 %) | 0,804 (6 %) | 1,62 (13 %) | 12,6 |
| retail | 0,005 | 3,85 (18 %) | 0,392 (2 %) | 4,16 (20 %) | 7,12 (34 %) | 3,79 (18 %) | 1,63 (8 %) | 21,1 |
| retail | 0,002 | 4,03 (8 %) | 0,385 (1 %) | 6,10 (12 %) | 22,3 (44 %) | 17,6 (35 %) | 1,42 (3 %) | 51,1 |
| retail | 0,001 | 4,05 (6 %) | 0,381 (1 %) | 7,05 (10 %) | 25,2 (35 %) | 32,1 (45 %) | 1,86 (3 %) | 71,1 |
| kosarak | 0,01 | 21,4 (18 %) | 4,23 (4 %) | 34,9 (30 %) | 34,9 (30 %) | 18,8 (16 %) | 1,30 (1 %) | 116 |
| kosarak | 0,005 | 20,8 (9 %) | 4,03 (2 %) | 42,0 (17 %) | 76,9 (32 %) | 95,2 (40 %) | 1,59 (1 %) | 240 |
| kosarak | 0,002 | 20,5 (3 %) | 4,03 (1 %) | 56,1 (9 %) | 186 (28 %) | 377 (58 %) | 6,96 (1 %) | 655 |
| kosarak | 0,001 | 20,2 (1 %) | 4,17 (0 %) | 65,5 (4 %) | 312 (19 %) | 1.159 (70 %) | 103 (6 %) | 1.665 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,296 | 0,825 | 0,4× | 0,613 | 0,015 | 0,016 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,111 | 74 % | 1,4× |
| chess | 0,7 | 2,2 k | 0,458 | 1,01 | 0,5× | 0,795 | 0,015 | 0,015 | 0,030 | 0,031 | 0,0051 | 0,0051 | 0,111 | 79 % | 2,2× |
| chess | 0,6 | 10,8 k | 1,02 | 1,19 | 0,9× | 0,959 | 0,016 | 0,015 | 0,031 | 0,030 | 0,0051 | 0,0049 | 0,131 | 81 % | 4,4× |
| chess | 0,5 | 15,7 k | 1,12 | 1,24 | 0,9× | 0,996 | 0,016 | 0,016 | 0,032 | 0,030 | 0,0050 | 0,0048 | 0,134 | 81 % | 4,7× |
| mushroom | 0,3 | 1,9 k | 0,684 | 1,68 | 0,4× | 1,46 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0051 | 0,0051 | 0,114 | 87 % | 3,2× |
| mushroom | 0,2 | 6,5 k | 1,19 | 1,91 | 0,6× | 1,67 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0058 | 0,0051 | 0,140 | 87 % | 4,9× |
| mushroom | 0,1 | 14,3 k | 1,64 | 1,99 | 0,8× | 1,74 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0058 | 0,0051 | 0,142 | 88 % | 6,6× |
| mushroom | 0,05 | 22,3 k | 2,40 | 1,89 | 1,3× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0052 | 0,0051 | 0,140 | 87 % | 10× |
| accidents | 0,8 | 608 | 12,9 | 2,63 | 4,9× | 2,35 | 0,019 | 0,018 | 0,031 | 0,080 | 0,0072 | 0,0071 | 0,114 | 89 % | 47× |
| accidents | 0,6 | 41,6 k | 31,5 | 4,46 | 7,1× | 4,13 | 0,030 | 0,018 | 0,033 | 0,080 | 0,0079 | 0,0072 | 0,151 | 92 % | 94× |
| accidents | 0,4 | 409,7 k | 74,6 | 5,01 | 15× | 4,62 | 0,057 | 0,018 | 0,053 | 0,077 | 0,013 | 0,011 | 0,161 | 92 % | 191× |
| accidents | 0,3 | 528,0 k | 97,0 | 5,07 | 19× | 4,67 | 0,061 | 0,018 | 0,058 | 0,076 | 0,014 | 0,012 | 0,162 | 92 % | 244× |
| T10I4D100K | 0,01 | 515,1 k | 28,7 | 1,08 | 26× | 0,690 | 0,015 | 0,017 | 0,061 | 0,046 | 0,013 | 0,011 | 0,235 | 64 % | 73× |
| T10I4D100K | 0,005 | 646,1 k | 52,6 | 1,12 | 47× | 0,706 | 0,015 | 0,016 | 0,071 | 0,045 | 0,015 | 0,014 | 0,231 | 63 % | 129× |
| T10I4D100K | 0,002 | 703,4 k | 53,5 | 1,13 | 47× | 0,709 | 0,015 | 0,016 | 0,076 | 0,046 | 0,016 | 0,015 | 0,235 | 63 % | 127× |
| T10I4D100K | 0,001 | 711,0 k | 53,4 | 1,14 | 47× | 0,711 | 0,015 | 0,016 | 0,076 | 0,046 | 0,017 | 0,015 | 0,238 | 63 % | 126× |
| retail | 0,01 | 31,0 k | 2,55 | 1,01 | 2,5× | 0,757 | 0,014 | 0,016 | 0,029 | 0,044 | 0,0061 | 0,0051 | 0,142 | 75 % | 9,9× |
| retail | 0,005 | 106,3 k | 7,12 | 1,05 | 6,8× | 0,781 | 0,014 | 0,016 | 0,033 | 0,044 | 0,0063 | 0,0060 | 0,146 | 75 % | 27× |
| retail | 0,002 | 292,5 k | 22,3 | 1,12 | 20× | 0,821 | 0,015 | 0,016 | 0,047 | 0,044 | 0,0092 | 0,0084 | 0,157 | 73 % | 75× |
| retail | 0,001 | 433,4 k | 25,2 | 1,15 | 22× | 0,832 | 0,015 | 0,016 | 0,060 | 0,044 | 0,012 | 0,011 | 0,163 | 72 % | 78× |
| kosarak | 0,01 | 294,5 k | 34,9 | 3,07 | 11× | 2,62 | 0,024 | 0,020 | 0,051 | 0,171 | 0,013 | 0,010 | 0,165 | 85 % | 77× |
| kosarak | 0,005 | 857,7 k | 76,9 | 3,34 | 23× | 2,79 | 0,025 | 0,020 | 0,105 | 0,174 | 0,027 | 0,021 | 0,184 | 83 % | 138× |
| kosarak | 0,002 | 1,99 M | 186 | 3,66 | 51× | 2,86 | 0,026 | 0,020 | 0,230 | 0,172 | 0,056 | 0,047 | 0,245 | 78 % | 234× |
| kosarak | 0,001 | 2,90 M | 312 | 4,21 | 74× | 3,02 | 0,026 | 0,020 | 0,413 | 0,175 | 0,093 | 0,097 | 0,356 | 72 % | 263× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,79 | 6,70 | 0,3× | 1,66 | 1,1× | 4,0× | 1 | 1 | 4,4 | 9,33 | 50 |
| chess | 0,7 | 48,7 k | 10,3 | 27,0 | 0,4× | 2,66 | 3,9× | 10× | 1 | 1 | 4,2 | 2,67 | 243 |
| chess | 0,6 | 254,9 k | 49,6 | 123 | 0,4× | 5,61 | 8,8× | 22× | 1 | 1 | 6,0 | 1,33 | 1.043 |
| chess | 0,5 | 1,27 M | 236 | 459 | 0,5× | 16,4 | 14× | 28× | 1 | 1 | 5,4 | 1,09 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,430 | 1,24 | 0,3× | 1,13 | 0,4× | 1,1× | 1 | 1 | 5,1 | 26,95 | 23 |
| mushroom | 0,2 | 53,6 k | 4,98 | 6,22 | 0,8× | 4,36 | 1,1× | 1,4× | 1 | 1 | 9,3 | 30,63 | 71 |
| mushroom | 0,1 | 574,4 k | 47,7 | 22,0 | 2,2× | 8,09 | 5,9× | 2,7× | 1 | 1 | 6,2 | 8,60 | 473 |
| mushroom | 0,05 | 3,76 M | 254 | 241 | 1,1× | 21,8 | 12× | 11× | 2 | 2 | 10,7 | 2,79 | 5.066 |
| accidents | 0,8 | 149 | 0,056 | 0,682 | 0,08× | 0,680 | 0,08× | 1,0× | 1 | 1 | 2,2 | 49,32 | 5 |
| accidents | 0,6 | 2,1 k | 3,17 | 3,46 | 0,9× | 6,92 | 0,5× | 0,5× | 1 | 1 | 3,5 | 40,86 | 52 |
| accidents | 0,4 | 32,5 k | 59,4 | 21,5 | 2,8× | 25,6 | 2,3× | 0,8× | 1 | 1 | 2,1 | 16,73 | 685 |
| accidents | 0,3 | 149,5 k | 151 | 97,0 | 1,6× | 54,8 | 2,8× | 1,8× | 1 | 1 | 3,4 | 11,76 | 2.917 |
| T10I4D100K | 0,01 | 385 | 21,3 | 1,01 | 21× | 1,30 | 16× | 0,8× | 1 | 1 | 2,4 | 1,68 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 33,4 | 1,15 | 29× | 1,53 | 22× | 0,7× | 1 | 1 | 3,2 | 1,48 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 52,8 | 2,81 | 19× | 2,21 | 24× | 1,3× | 1 | 1 | 10,2 | 1,63 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 69,9 | 2,97 | 24× | 2,58 | 27× | 1,1× | 1 | 1 | 7,5 | 1,42 | 1.054 |
| retail | 0,01 | 159 | 0,804 | 0,584 | 1,4× | 0,706 | 1,1× | 0,8× | 1 | 1 | 2,1 | 7,35 | 17 |
| retail | 0,005 | 580 | 3,79 | 0,664 | 5,7× | 0,803 | 4,7× | 0,8× | 1 | 1 | 1,8 | 2,87 | 86 |
| retail | 0,002 | 2,7 k | 17,6 | 0,942 | 19× | 1,14 | 15× | 0,8× | 1 | 1 | 3,5 | 1,66 | 403 |
| retail | 0,001 | 7,6 k | 32,1 | 1,25 | 26× | 1,77 | 18× | 0,7× | 1 | 1 | 6,2 | 1,66 | 1.096 |
| kosarak | 0,01 | 383 | 18,8 | 2,92 | 6,4× | 5,17 | 3,6× | 0,6× | 1 | 1 | 2,7 | 12,43 | 39 |
| kosarak | 0,005 | 1,6 k | 95,2 | 4,29 | 22× | 6,33 | 15× | 0,7× | 1 | 1 | 1,9 | 3,29 | 126 |
| kosarak | 0,002 | 39,5 k | 377 | 37,8 | 10,0× | 14,5 | 26× | 2,6× | 1 | 1 | 16,4 | 1,61 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.159 | 521 | 2,2× | 26,7 | 43× | 20× | 1 | 1 | 134,1 | 1,01 | 21.462 |
