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
| Contagem de suporte | histograma por bloco em memória compartilhada | 4,0× | 17× | 127× | 18× |
| Pré-processamento | scans + ordenação segmentada | 1,2× | 20× | 41× | 12× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,4× | 9,5× | 74× | 6,0× |
| Mineração | fila global dinâmica + blocos persistentes | 0,08× | 7,5× | 43× | 5,0× |
| **Núcleo** (as 4 fases acima) | — | **0,6×** | **9,7×** | **46×** | **8,5×** |
| Núcleo + transferências | — | 0,6× | 5,8× | 32× | 6,4× |
| **Ponta a ponta** (com leitura e escrita) | — | **0,7×** | **3,1×** | **12×** | **2,9×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **4,25 s para 0,28 s (15×)**, e o tempo total cai de **6,28 s para 2,09 s (3,0×)**.

Leituras principais:

- **Com os suportes padrão, a maior parte das configurações é pequena.** A mineração sequencial leva de 0,057 ms a 1.147 ms e o tempo total sequencial de 4,82 ms a 1.806 ms. Nessa escala, custos fixos da GPU (lançamentos, alocações, sincronizações) pesam tanto quanto o trabalho.
- **Construção:** ganha 6,6×–74× nas árvores com 100 mil nós ou mais (13 configurações) e perde (0,4×–0,9×) nas 7 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 21 das 24 configurações. Perde nas 3 em que a mineração sequencial inteira leva no máximo 3,15 ms (mushroom 0,3, accidents 0,8, accidents 0,6). A fila dinâmica só faz diferença onde há carga grande e desigual: até 27× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 11 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,5–7,2 ms (seção 11).
- **Ponta a ponta:** 0,7×–12×. A GPU fica mais lenta que a CPU em 2 configurações (chess 0,8, mushroom 0,3), todas com tempo sequencial total de no máximo 6 ms.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 133–180 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,6) | 0,780 (1 %) | 0,047 (0 %) | 0,735 (1 %) | 0,995 (1 %) | 49,0 (47 %) | 51,7 (50 %) | 104 |
| mushroom (0,1) | 0,969 (1 %) | 0,075 (0 %) | 1,03 (1 %) | 1,69 (1 %) | 48,1 (26 %) | 128 (71 %) | 182 |
| accidents (0,4) | 16,4 (7 %) | 4,61 (2 %) | 67,0 (29 %) | 74,2 (32 %) | 59,3 (26 %) | 6,33 (3 %) | 228 |
| T10I4D100K (0,002) | 3,66 (3 %) | 0,400 (0 %) | 8,28 (7 %) | 50,5 (43 %) | 52,4 (45 %) | 1,47 (1 %) | 118 |
| retail (0,002) | 3,90 (8 %) | 0,384 (1 %) | 5,90 (12 %) | 21,0 (41 %) | 17,5 (35 %) | 1,39 (3 %) | 50,5 |
| kosarak (0,002) | 20,2 (3 %) | 4,05 (1 %) | 55,8 (9 %) | 180 (28 %) | 369 (58 %) | 6,55 (1 %) | 633 |

No conjunto inteiro (apêndice A):

- **Mineração:** 0 %–64 % do total.
- **Construção:** 0 %–51 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–31 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 0 %–79 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,797–0,980 ms em chess e mushroom, 3,75–3,89 ms em T10I4D100K e retail, 17 ms em accidents e 20 ms em kosarak.

**Melhoria implementada: parsing paralelo** (etapa 3.1 do plano, `NOTES.md`). O arquivo é mapeado com `mmap` e dividido em pedaços de pelo menos 1 MB, um por thread; cada thread converte as linhas que começam no seu pedaço, e as partes são concatenadas em paralelo a partir de uma soma de prefixos dos tamanhos. Os vetores grandes não são zerados (alocador sem inicialização, com *huge pages*). É a mesma leitura em todas as nossas implementações (o Borgelt tem a sua). A saída é idêntica à da leitura sequencial, conferida em `tests` e por `fpg_read --check`. Leitura isolada, sequencial → 24 threads (`results/micro/leitura_threads.csv`): 7,6× em kosarak e 4,5× em accidents, mas só 1,1–1,9× nas bases de poucos MB, que têm poucos pedaços.

Ponta a ponta, na GPU dinâmica, a leitura ficou 2,1× mais rápida (média geométrica; 1,1×–7,3×) em relação à rodada anterior, guardada em `results/pre_read/raw.csv` (comparação completa em `results/comparacao_leitura/`).

A leitura ainda chega a 31 % do tempo sequencial e a uma fração maior do tempo da GPU (seção 14). Próxima opção: parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,63 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,63 | 1,89 | 0,036 | 53× | 129× |
| T10I4D100K | 1,01 M | 0,403 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,393 | 0,087 | 0,022 | 3,9× | 18× |
| kosarak | 8,02 M | 4,19 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,122 ms, muito mais que o kernel, e o speedup da fase vai de 4,0× a 127× (média geométrica 18×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,8 / 0,5 | 0,291 / 0,837 | 0,234 / 0,235 | 1,2× / 3,6× |
| mushroom | 0,3 / 0,05 | 0,773 / 0,997 | 0,226 / 0,236 | 3,4× / 4,2× |
| accidents | 0,8 / 0,3 | 28,4 / 68,3 | 1,38 / 1,66 | 21× / 41× |
| T10I4D100K | 0,01 / 0,001 | 8,07 / 8,67 | 0,343 / 0,352 | 24× / 25× |
| retail | 0,01 / 0,001 | 3,31 / 7,25 | 0,322 / 0,367 | 10× / 20× |
| kosarak | 0,01 / 0,001 | 36,2 / 66,4 | 1,83 / 2,13 | 20× / 31× |

Faixa: 1,2×–41×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,088 | 5,5 GB/s |
| mushroom | 0,8 MB | 0,116 | 6,7 GB/s |
| accidents | 47,4 MB | 2,47 | 19,2 GB/s |
| T10I4D100K | 4,4 MB | 0,284 | 15,6 GB/s |
| retail | 4,0 MB | 0,265 | 15,1 GB/s |
| kosarak | 36,0 MB | 1,92 | 18,8 GB/s |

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
| chess | 0,8 | 720 | 0,292 | 0,821 | 0,4× | 0,609 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0051 | 0,0051 | 0,113 | 74 % | 1,4× |
| chess | 0,5 | 15,7 k | 1,09 | 1,22 | 0,9× | 0,985 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0043 | 0,136 | 80 % | 4,6× |
| mushroom | 0,3 | 1,9 k | 0,693 | 1,67 | 0,4× | 1,45 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0052 | 0,0051 | 0,114 | 87 % | 3,2× |
| mushroom | 0,05 | 22,3 k | 2,32 | 1,90 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0053 | 0,0048 | 0,140 | 87 % | 9,5× |
| accidents | 0,8 | 608 | 13,5 | 2,63 | 5,1× | 2,35 | 0,019 | 0,018 | 0,031 | 0,080 | 0,0069 | 0,0069 | 0,120 | 89 % | 48× |
| accidents | 0,3 | 528,0 k | 95,5 | 5,07 | 19× | 4,67 | 0,060 | 0,018 | 0,059 | 0,076 | 0,013 | 0,013 | 0,164 | 92 % | 239× |
| T10I4D100K | 0,01 | 515,1 k | 28,7 | 1,07 | 27× | 0,679 | 0,014 | 0,016 | 0,061 | 0,046 | 0,013 | 0,012 | 0,230 | 63 % | 73× |
| T10I4D100K | 0,001 | 711,0 k | 51,7 | 1,13 | 46× | 0,708 | 0,015 | 0,016 | 0,077 | 0,046 | 0,016 | 0,015 | 0,239 | 63 % | 122× |
| retail | 0,01 | 31,0 k | 2,52 | 1,01 | 2,5× | 0,757 | 0,014 | 0,016 | 0,029 | 0,043 | 0,0061 | 0,0055 | 0,139 | 75 % | 9,9× |
| retail | 0,001 | 433,4 k | 25,3 | 1,15 | 22× | 0,830 | 0,015 | 0,016 | 0,060 | 0,044 | 0,012 | 0,011 | 0,164 | 72 % | 79× |
| kosarak | 0,01 | 294,5 k | 35,5 | 3,07 | 12× | 2,61 | 0,024 | 0,020 | 0,050 | 0,171 | 0,013 | 0,011 | 0,166 | 85 % | 78× |
| kosarak | 0,001 | 2,90 M | 310 | 4,20 | 74× | 3,02 | 0,026 | 0,020 | 0,412 | 0,173 | 0,093 | 0,097 | 0,348 | 72 % | 264× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (13 configurações): 6,6×–74× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 12× com 294,5 k nós a 74× com 2,90 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 11 configurações): 0,4×–7,0×. A GPU perde em 7 delas (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, mushroom 0,1): a construção sequencial leva 0,292–1,69 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 63 %–93 % do tempo da fase. Sem ela, o resto seria 1,4×–264× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,097 ms mesmo com 2,90 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 193× sobre o sequencial (kosarak 0,001), e a GPU passaria a ganhar em 7 das 7 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 0,057 ms a 1.147 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,78 | 6,70 | **0,3×** | 4,4 |
| chess | 0,5 | 1,27 M | 231 | 457 | **0,5×** | 5,4 |
| mushroom | 0,3 | 2,7 k | 0,432 | 1,23 | **0,4×** | 5,1 |
| mushroom | 0,05 | 3,76 M | 256 | 240 | 1,1× | 10,7 |
| accidents | 0,8 | 149 | 0,057 | 0,662 | **0,09×** | 2,2 |
| accidents | 0,3 | 149,5 k | 148 | 97,0 | 1,5× | 3,4 |
| T10I4D100K | 0,01 | 385 | 21,0 | 1,04 | 20× | 2,4 |
| T10I4D100K | 0,001 | 27,5 k | 69,7 | 2,96 | 24× | 7,5 |
| retail | 0,01 | 159 | 0,803 | 0,665 | 1,2× | 2,0 |
| retail | 0,001 | 7,6 k | 32,0 | 1,24 | 26× | 6,2 |
| kosarak | 0,01 | 383 | 18,8 | 3,01 | 6,2× | 2,7 |
| kosarak | 0,001 | 759,4 k | 1.147 | 519 | 2,2× | 133,8 |

A estática é **mais lenta que a CPU em 8 das 24 configurações** (chess 0,8, chess 0,7, chess 0,6, chess 0,5, mushroom 0,3, mushroom 0,2, accidents 0,8, accidents 0,6), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 1,2× a 28×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,001, em que um único item domina o kernel (razão bloco mais lento / média de 134).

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
| chess | 0,8 | 1,78 | 6,70 | 1,69 | 1,1× | 4,0× | 4,4 → 9,29 | 50 |
| chess | 0,5 | 231 | 457 | 17,2 | 13× | 27× | 5,4 → 1,08 | 4.190 |
| mushroom | 0,3 | 0,432 | 1,23 | 1,12 | 0,4× | 1,1× | 5,1 → 26,90 | 23 |
| mushroom | 0,05 | 256 | 240 | 22,0 | 12× | 11× | 10,7 → 2,79 | 5.066 |
| accidents | 0,8 | 0,057 | 0,662 | 0,675 | 0,08× | 1,0× | 2,2 → 49,74 | 5 |
| accidents | 0,3 | 148 | 97,0 | 50,4 | 2,9× | 1,9× | 3,4 → 10,44 | 2.917 |
| T10I4D100K | 0,01 | 21,0 | 1,04 | 1,28 | 16× | 0,8× | 2,4 → 1,69 | 1 |
| T10I4D100K | 0,001 | 69,7 | 2,96 | 2,58 | 27× | 1,1× | 7,5 → 1,42 | 1.054 |
| retail | 0,01 | 0,803 | 0,665 | 0,709 | 1,1× | 0,9× | 2,0 → 6,96 | 17 |
| retail | 0,001 | 32,0 | 1,24 | 1,77 | 18× | 0,7× | 6,2 → 1,68 | 1.096 |
| kosarak | 0,01 | 18,8 | 3,01 | 5,04 | 3,7× | 0,6× | 2,7 → 11,94 | 39 |
| kosarak | 0,001 | 1.147 | 519 | 26,7 | 43× | 19× | 133,8 → 1,01 | 21.462 |

Resumo: a dinâmica é mais rápida que a CPU em 21 das 24 configurações (0,08×–43×, média geométrica 5,0×) e 0,5×–27× em relação à estática.

**Por regime:**

- **Configurações minúsculas** (mushroom 0,3, accidents 0,8, accidents 0,6): a mineração sequencial leva 0,057–3,15 ms e a dinâmica 0,675–6,94 ms, dos quais 0,538–4,40 ms são a preparação (reserva de arenas e pool); o resto é lançamento, sincronização e árvores condicionais construídas por um bloco com dezenas de barreiras.
- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 11 configurações (accidents 0,8, accidents 0,6, accidents 0,4, T10I4D100K 0,01, T10I4D100K 0,005, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005), por 0,5×–1,0×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,5 27×, kosarak 0,001 19× sobre a estática.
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
| chess | 0,6 | 122 | 7,46 | **5,03** | 5,58 | 26,6 | 126 | 128 | 24× | 1,1× |
| mushroom | 0,1 | 22,0 | 2,23 | **2,21** | 8,14 | 12,3 | 22,9 | 22,8 | 9,9× | 3,7× |
| accidents | 0,4 | 21,6 | **25,5** | 25,5 | 25,5 | 25,8 | 26,4 | 26,7 | 0,8× | 1,0× |
| T10I4D100K | 0,002 | 2,81 | 2,08 | **1,91** | 2,20 | 3,52 | 3,51 | 3,31 | 1,5× | 1,2× |
| retail | 0,002 | 0,921 | **1,12** | 1,12 | 1,15 | 1,13 | 1,13 | 1,13 | 0,8× | 1,0× |
| kosarak | 0,002 | 40,3 | 14,6 | **14,5** | 15,0 | 14,6 | 28,3 | 41,7 | 2,8× | 1,0× |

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
| chess | 0,8 | 2,84 → 0,822 | 9,19 → 1,69 | 13,4 → 2,76 | 18,4 → 7,39 |
| chess | 0,5 | 3,70 → 1,30 | 36,7 → 17,2 | 42,0 → 18,7 | 866 → 286 |
| mushroom | 0,3 | 3,06 → 1,67 | 8,30 → 1,12 | 12,8 → 3,04 | 16,1 → 7,28 |
| mushroom | 0,05 | 3,49 → 2,02 | 32,4 → 22,0 | 37,4 → 24,2 | 2.267 → 864 |
| accidents | 0,8 | 5,21 → 2,63 | 7,48 → 0,675 | 15,4 → 4,72 | 104 → 28,8 |
| accidents | 0,3 | 7,84 → 5,06 | 90,0 → 50,4 | 101 → 57,1 | 259 → 104 |
| T10I4D100K | 0,01 | 2,90 → 1,08 | 9,42 → 1,28 | 13,3 → 2,72 | 25,1 → 12,7 |
| T10I4D100K | 0,001 | 3,10 → 1,13 | 13,3 → 2,58 | 17,4 → 4,08 | 38,2 → 15,5 |
| retail | 0,01 | 1,51 → 1,01 | 7,71 → 0,709 | 10,9 → 2,07 | 23,5 → 10,5 |
| retail | 0,001 | 2,12 → 1,15 | 11,6 → 1,77 | 15,5 → 3,32 | 30,7 → 13,6 |
| kosarak | 0,01 | 6,16 → 3,07 | 10,9 → 5,04 | 20,4 → 10,1 | 184 → 35,5 |
| kosarak | 0,001 | 8,23 → 4,19 | 54,1 → 26,7 | 65,3 → 33,1 | 702 → 254 |

Nas 24 configurações, o núcleo da GPU dinâmica ficou 1,5×–5,8× mais rápido (média geométrica 3,1×).

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,5–7,2 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 21,6 | 320 | 243 |
| mushroom | 0,05 | 3,76 M | 65,4 | 994 | 771 |
| accidents | 0,3 | 149,5 k | 2,39 | 30,3 | 23,5 |
| T10I4D100K | 0,001 | 27,5 k | 0,370 | 2,86 | 3,78 |
| retail | 0,001 | 7,6 k | 0,291 | 1,84 | 1,93 |
| kosarak | 0,001 | 759,4 k | 13,1 | 260 | 184 |

Com os suportes padrão, a maior saída tem 3,76 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,05: 994 de 1.255 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 28,7 | 18,7 | 7,39 | 0,576 | 1,08 |
| chess | 0,5 | 863 | 22,0 | 286 | 1,49 | 1,10 |
| mushroom | 0,3 | 26,7 | 18,7 | 7,28 | 0,611 | 0,966 |
| mushroom | 0,05 | 2.250 | 34,0 | 864 | 0,940 | 2,24 |
| accidents | 0,8 | 116 | 21,4 | 28,8 | 0,538 | 0,824 |
| accidents | 0,3 | 266 | 22,6 | 104 | 7,16 | -0,0015 |
| T10I4D100K | 0,01 | 35,2 | 20,7 | 12,7 | 0,990 | 0,805 |
| T10I4D100K | 0,001 | 47,6 | 22,1 | 15,5 | 1,15 | 0,884 |
| retail | 0,01 | 33,2 | 18,3 | 10,5 | 0,639 | 0,863 |
| retail | 0,001 | 40,5 | 22,1 | 13,6 | 0,983 | 1,03 |
| kosarak | 0,01 | 192 | 21,6 | 35,5 | 3,02 | 0,872 |
| kosarak | 0,001 | 708 | 31,8 | 254 | 5,98 | 1,08 |

Antes, 18–34 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,5–7,2 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é -0,0–2,2 ms. O tempo total da dinâmica caiu até 1.386 ms por execução (mediana 59 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 7 para 2.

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
| chess | 0,8 | 2,40 | 2,76 | 3,33 | 86,9 | Sequencial | 1,2× |
| chess | 0,7 | 11,1 | 3,73 | 10,6 | 92,5 | FP dinâmica | 2,8× |
| chess | 0,6 | 50,8 | 6,85 | 54,3 | 124 | FP dinâmica | 7,9× |
| chess | 0,5 | 233 | 18,7 | 369 | 300 | FP dinâmica | 16× |
| mushroom | 0,3 | 1,97 | 3,04 | 2,84 | 28,8 | Sequencial | 0,9× |
| mushroom | 0,2 | 6,84 | 6,50 | 11,8 | 35,6 | FP dinâmica | 1,8× |
| mushroom | 0,1 | 50,9 | 10,4 | 127 | 129 | FP dinâmica | 12× |
| mushroom | 0,05 | 260 | 24,2 | 1.273 | 725 | FP dinâmica | 30× |
| accidents | 0,8 | 46,7 | 4,72 | 34,3 | 38,3 | FP dinâmica | 7,3× |
| accidents | 0,6 | 89,3 | 12,7 | 58,7 | 62,8 | FP dinâmica | 4,6× |
| accidents | 0,4 | 205 | 33,3 | 82,8 | 86,7 | FP dinâmica | 2,5× |
| accidents | 0,3 | 316 | 57,1 | 113 | 116 | FP dinâmica | 2,0× |
| T10I4D100K | 0,01 | 58,2 | 2,72 | 11,9 | 17,5 | FP dinâmica | 4,4× |
| T10I4D100K | 0,005 | 90,0 | 2,99 | 15,2 | 21,2 | FP dinâmica | 5,1× |
| T10I4D100K | 0,002 | 112 | 3,80 | 19,9 | 26,4 | FP dinâmica | 5,2× |
| T10I4D100K | 0,001 | 130 | 4,08 | 25,3 | 30,6 | FP dinâmica | 6,2× |
| retail | 0,01 | 7,03 | 2,07 | 4,58 | 10,0 | FP dinâmica | 2,2× |
| retail | 0,005 | 15,5 | 2,31 | 6,66 | 11,8 | FP dinâmica | 2,9× |
| retail | 0,002 | 44,7 | 2,64 | 21,3 | 27,7 | FP dinâmica | 8,1× |
| retail | 0,001 | 65,0 | 3,32 | 79,1 | 81,3 | FP dinâmica | 24× |
| kosarak | 0,01 | 94,7 | 10,1 | 45,7 | 49,0 | FP dinâmica | 4,5× |
| kosarak | 0,005 | 219 | 11,6 | 58,7 | 63,5 | FP dinâmica | 5,1× |
| kosarak | 0,002 | 608 | 20,0 | 118 | 158 | FP dinâmica | 5,9× |
| kosarak | 0,001 | 1.527 | 33,1 | 532 | 840 | FP dinâmica | 16× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,8 | 5,79 | 7,39 | 7,13 | 93,1 | Sequencial |
| chess | 0,7 | 21,5 | 14,4 | 21,6 | 107 | FP dinâmica |
| chess | 0,6 | 104 | 53,7 | 111 | 186 | FP dinâmica |
| chess | 0,5 | 554 | 286 | 744 | 729 | FP dinâmica |
| mushroom | 0,3 | 4,82 | 7,28 | 5,95 | 32,9 | Sequencial |
| mushroom | 0,2 | 19,0 | 18,7 | 24,7 | 49,8 | FP dinâmica |
| mushroom | 0,1 | 182 | 125 | 279 | 282 | FP dinâmica |
| mushroom | 0,05 | 1.255 | 864 | 2.573 | 2.098 | FP dinâmica |
| accidents | 0,8 | 65,4 | 28,8 | 53,1 | 57,1 | FP dinâmica |
| accidents | 0,6 | 108 | 37,0 | 77,5 | 81,4 | FP dinâmica |
| accidents | 0,4 | 228 | 61,4 | 106 | 111 | FP dinâmica |
| accidents | 0,3 | 364 | 104 | 162 | 165 | FP dinâmica |
| T10I4D100K | 0,01 | 63,0 | 12,7 | 18,5 | 23,2 | FP dinâmica |
| T10I4D100K | 0,005 | 94,2 | 11,7 | 21,8 | 28,3 | FP dinâmica |
| T10I4D100K | 0,002 | 118 | 15,2 | 26,2 | 33,1 | FP dinâmica |
| T10I4D100K | 0,001 | 138 | 15,5 | 33,7 | 40,7 | FP dinâmica |
| retail | 0,01 | 12,4 | 10,5 | 10,2 | 17,1 | Apriori GPU |
| retail | 0,005 | 21,1 | 12,2 | 13,0 | 19,5 | FP dinâmica |
| retail | 0,002 | 50,5 | 11,5 | 28,3 | 35,4 | FP dinâmica |
| retail | 0,001 | 71,3 | 13,6 | 88,8 | 90,6 | FP dinâmica |
| kosarak | 0,01 | 116 | 35,5 | 66,5 | 70,1 | FP dinâmica |
| kosarak | 0,005 | 241 | 38,2 | 80,8 | 86,3 | FP dinâmica |
| kosarak | 0,002 | 633 | 52,4 | 152 | 194 | FP dinâmica |
| kosarak | 0,001 | 1.806 | 254 | 766 | 1.117 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 22 configurações: chess 0,7, chess 0,6, chess 0,5, mushroom 0,2, mushroom 0,1, mushroom 0,05, accidents 0,8, accidents 0,6, accidents 0,4, accidents 0,3, T10I4D100K 0,01, T10I4D100K 0,005, T10I4D100K 0,002, T10I4D100K 0,001, retail 0,01, retail 0,005, retail 0,002, retail 0,001, kosarak 0,01, kosarak 0,005, kosarak 0,002, kosarak 0,001.
- **Sequencial** é a mais rápida em 2 configurações: chess 0,8, mushroom 0,3.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 23 das 24 configurações (até 30×) e mais lento em 1 (até 1,1× mais lento).
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 1,2×–16×; mushroom 0,9×–30×; accidents 2,0×–7,3×; T10I4D100K 4,4×–6,2×; retail 2,2×–24×; kosarak 4,5×–16×.

**Leitura (tempo total).** Sequencial vence em 2; FP dinâmica vence em 21; Apriori GPU vence em 1.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 5,79 | 3,07 | 7,31 | 7,39 | 0,8× | 0,4× | 1,0× |
| chess | 0,7 | 21,5 | 5,29 | 19,9 | 14,4 | 1,5× | 0,4× | 1,4× |
| chess | 0,6 | 104 | 12,9 | 79,3 | 53,7 | 1,9× | 0,2× | 1,5× |
| chess | 0,5 | 554 | 44,7 | 409 | 286 | 1,9× | 0,2× | 1,4× |
| mushroom | 0,3 | 4,82 | 4,80 | 6,08 | 7,28 | 0,7× | 0,7× | 0,8× |
| mushroom | 0,2 | 19,0 | 7,23 | 22,0 | 18,7 | 1,0× | 0,4× | 1,2× |
| mushroom | 0,1 | 182 | 17,8 | 169 | 125 | 1,5× | 0,1× | 1,3× |
| mushroom | 0,05 | 1.255 | 82,9 | 1.172 | 864 | 1,5× | 0,10× | 1,4× |
| accidents | 0,8 | 65,4 | 244 | 38,5 | 28,8 | 2,3× | 8,5× | 1,3× |
| accidents | 0,6 | 108 | 299 | 70,5 | 37,0 | 2,9× | 8,1× | 1,9× |
| accidents | 0,4 | 228 | 392 | 119 | 61,4 | 3,7× | 6,4× | 1,9× |
| accidents | 0,3 | 364 | 441 | 176 | 104 | 3,5× | 4,2× | 1,7× |
| T10I4D100K | 0,01 | 63,0 | 57,0 | 41,3 | 12,7 | 5,0× | 4,5× | 3,3× |
| T10I4D100K | 0,005 | 94,2 | 71,1 | 69,7 | 11,7 | 8,0× | 6,1× | 5,9× |
| T10I4D100K | 0,002 | 118 | 88,1 | 82,3 | 15,2 | 7,7× | 5,8× | 5,4× |
| T10I4D100K | 0,001 | 138 | 103 | 70,2 | 15,5 | 8,9× | 6,7× | 4,5× |
| retail | 0,01 | 12,4 | 39,0 | 14,0 | 10,5 | 1,2× | 3,7× | 1,3× |
| retail | 0,005 | 21,1 | 41,4 | 20,0 | 12,2 | 1,7× | 3,4× | 1,6× |
| retail | 0,002 | 50,5 | 60,0 | 33,8 | 11,5 | 4,4× | 5,2× | 3,0× |
| retail | 0,001 | 71,3 | 76,2 | 41,7 | 13,6 | 5,3× | 5,6× | 3,1× |
| kosarak | 0,01 | 116 | 416 | 79,9 | 35,5 | 3,3× | 12× | 2,2× |
| kosarak | 0,005 | 241 | 525 | 126 | 38,2 | 6,3× | 14× | 3,3× |
| kosarak | 0,002 | 633 | 962 | 244 | 52,4 | 12× | 18× | 4,7× |
| kosarak | 0,001 | 1.806 | 1.597 | 723 | 254 | 7,1× | 6,3× | 2,8× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 0,7× | 3,1× | 12× | 2,9× | 2 de 24 |
| Borgelt | 0,10× | 4,9× | 18× | 2,2× | 8 de 24 |
| OpenMP | 0,8× | 1,8× | 5,9× | 2,1× | 2 de 24 |

A CPU mais rápida em cada configuração: Sequencial em 1; Borgelt em 8; OpenMP em 15.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 2,40 | 2,43 | 2,76 | 1,0× | 0,9× |
| chess | 0,7 | 11,1 | 5,62 | 3,73 | 2,0× | 1,5× |
| chess | 0,6 | 50,8 | 20,7 | 6,85 | 2,5× | 3,0× |
| chess | 0,5 | 233 | 72,3 | 18,7 | 3,2× | 3,9× |
| mushroom | 0,3 | 1,97 | 2,45 | 3,04 | 0,8× | 0,8× |
| mushroom | 0,2 | 6,84 | 5,72 | 6,50 | 1,2× | 0,9× |
| mushroom | 0,1 | 50,9 | 25,9 | 10,4 | 2,0× | 2,5× |
| mushroom | 0,05 | 260 | 123 | 24,2 | 2,1× | 5,1× |
| accidents | 0,8 | 46,7 | 20,1 | 4,72 | 2,3× | 4,3× |
| accidents | 0,6 | 89,3 | 51,0 | 12,7 | 1,8× | 4,0× |
| accidents | 0,4 | 205 | 95,8 | 33,3 | 2,1× | 2,9× |
| accidents | 0,3 | 316 | 128 | 57,1 | 2,5× | 2,2× |
| T10I4D100K | 0,01 | 58,2 | 35,3 | 2,72 | 1,7× | 13× |
| T10I4D100K | 0,005 | 90,0 | 61,9 | 2,99 | 1,5× | 21× |
| T10I4D100K | 0,002 | 112 | 67,5 | 3,80 | 1,7× | 18× |
| T10I4D100K | 0,001 | 130 | 59,7 | 4,08 | 2,2× | 15× |
| retail | 0,01 | 7,03 | 5,35 | 2,07 | 1,3× | 2,6× |
| retail | 0,005 | 15,5 | 9,97 | 2,31 | 1,6× | 4,3× |
| retail | 0,002 | 44,7 | 26,3 | 2,64 | 1,7× | 10,0× |
| retail | 0,001 | 65,0 | 34,1 | 3,32 | 1,9× | 10× |
| kosarak | 0,01 | 94,7 | 57,6 | 10,1 | 1,6× | 5,7× |
| kosarak | 0,005 | 219 | 101 | 11,6 | 2,2× | 8,7× |
| kosarak | 0,002 | 608 | 217 | 20,0 | 2,8× | 11× |
| kosarak | 0,001 | 1.527 | 422 | 33,1 | 3,6× | 13× |

No núcleo, a GPU dinâmica fica 0,8×–21× em relação ao OpenMP (média geométrica 4,6×); o OpenMP sozinho fica 1,9× mais rápido que o sequencial (média geométrica).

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
| chess | 0,8 | 4,0× | 1,2× | 0,4× | 1,1× | 2,40 → 2,76 | **0,9×** | 0,8× | 5,79 → 7,39 | **0,8×** | 1,7× |
| chess | 0,7 | 4,1× | 1,7× | 0,5× | 4,1× | 11,1 → 3,73 | **3,0×** | 2,4× | 21,5 → 14,4 | **1,5×** | 2,1× |
| chess | 0,6 | 4,1× | 3,2× | 0,8× | 9,1× | 50,8 → 6,85 | **7,4×** | 4,6× | 104 → 53,7 | **1,9×** | 2,0× |
| chess | 0,5 | 4,1× | 3,6× | 0,8× | 13× | 233 → 18,7 | **12×** | 5,8× | 554 → 286 | **1,9×** | 1,7× |
| mushroom | 0,3 | 6,1× | 3,4× | 0,4× | 0,4× | 1,97 → 3,04 | **0,6×** | 0,6× | 4,82 → 7,28 | **0,7×** | 1,7× |
| mushroom | 0,2 | 6,0× | 4,1× | 0,6× | 1,1× | 6,84 → 6,50 | **1,1×** | 0,9× | 19,0 → 18,7 | **1,0×** | 1,6× |
| mushroom | 0,1 | 6,2× | 4,4× | 0,8× | 5,9× | 50,9 → 10,4 | **4,9×** | 2,5× | 182 → 125 | **1,5×** | 1,4× |
| mushroom | 0,05 | 6,1× | 4,2× | 1,2× | 12× | 260 → 24,2 | **11×** | 2,9× | 1.255 → 864 | **1,5×** | 1,3× |
| accidents | 0,8 | 122× | 21× | 5,1× | 0,08× | 46,7 → 4,72 | **9,9×** | 6,3× | 65,4 → 28,8 | **2,3×** | 3,6× |
| accidents | 0,6 | 127× | 33× | 7,5× | 0,5× | 89,3 → 12,7 | **7,0×** | 5,8× | 108 → 37,0 | **2,9×** | 5,8× |
| accidents | 0,4 | 127× | 40× | 15× | 2,2× | 205 → 33,3 | **6,2×** | 5,7× | 228 → 61,4 | **3,7×** | 10× |
| accidents | 0,3 | 93× | 41× | 19× | 2,9× | 316 → 57,1 | **5,5×** | 5,1× | 364 → 104 | **3,5×** | 7,7× |
| T10I4D100K | 0,01 | 21× | 24× | 27× | 16× | 58,2 → 2,72 | **21×** | 18× | 63,0 → 12,7 | **5,0×** | 12× |
| T10I4D100K | 0,005 | 21× | 24× | 43× | 22× | 90,0 → 2,99 | **30×** | 26× | 94,2 → 11,7 | **8,0×** | 23× |
| T10I4D100K | 0,002 | 21× | 24× | 45× | 23× | 112 → 3,80 | **29×** | 25× | 118 → 15,2 | **7,7×** | 23× |
| T10I4D100K | 0,001 | 21× | 25× | 46× | 27× | 130 → 4,08 | **32×** | 28× | 138 → 15,5 | **8,9×** | 21× |
| retail | 0,01 | 14× | 10× | 2,5× | 1,1× | 7,03 → 2,07 | **3,4×** | 2,8× | 12,4 → 10,5 | **1,2×** | 2,3× |
| retail | 0,005 | 14× | 13× | 6,6× | 4,3× | 15,5 → 2,31 | **6,7×** | 5,6× | 21,1 → 12,2 | **1,7×** | 3,8× |
| retail | 0,002 | 13× | 16× | 19× | 15× | 44,7 → 2,64 | **17×** | 14× | 50,5 → 11,5 | **4,4×** | 9,6× |
| retail | 0,001 | 14× | 20× | 22× | 18× | 65,0 → 3,32 | **20×** | 17× | 71,3 → 13,6 | **5,3×** | 12× |
| kosarak | 0,01 | 34× | 20× | 12× | 3,7× | 94,7 → 10,1 | **9,4×** | 7,8× | 116 → 35,5 | **3,3×** | 5,4× |
| kosarak | 0,005 | 37× | 22× | 23× | 15× | 219 → 11,6 | **19×** | 16× | 241 → 38,2 | **6,3×** | 11× |
| kosarak | 0,002 | 35× | 28× | 49× | 26× | 608 → 20,0 | **30×** | 27× | 633 → 52,4 | **12×** | 24× |
| kosarak | 0,001 | 36× | 31× | 74× | 43× | 1.527 → 33,1 | **46×** | 32× | 1.806 → 254 | **7,1×** | 6,4× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 4,0× | 17× | 127× | 18× |
| Pré-processamento | 1,2× | 20× | 41× | 12× |
| Construção | 0,4× | 9,5× | 74× | 6,0× |
| Mineração | 0,08× | 7,5× | 43× | 5,0× |
| **Núcleo** | 0,6× | 9,7× | 46× | 8,5× |
| Núcleo + transferências | 0,6× | 5,8× | 32× | 6,4× |
| **Total ponta a ponta** | 0,7× | 3,1× | 12× | 2,9× |
| Teto de Amdahl (núcleo = 0) | 1,3× | 5,6× | 24× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 4,246 | 6,277 |
| GPU estática | 1,655 | 3,448 |
| **GPU dinâmica (final)** | 0,283 | 2,091 |
| Speedup final | **15×** | **3,0×** |

Do total somado da GPU dinâmica, 0,02 s (1 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,6 | 2 % | 0 % | 13 % | 8 % | 76 % | 2 % | 53,7 ms |
| mushroom 0,1 | 1 % | 0 % | 8 % | 8 % | 82 % | 1 % | 125 ms |
| accidents 0,4 | 31 % | 4 % | 54 % | 1 % | 9 % | 1 % | 61,4 ms |
| T10I4D100K 0,002 | 49 % | 2 % | 25 % | 2 % | 16 % | 5 % | 15,2 ms |
| retail 0,002 | 43 % | 2 % | 23 % | 2 % | 15 % | 14 % | 11,5 ms |
| kosarak 0,002 | 42 % | 4 % | 38 % | 1 % | 13 % | 2 % | 52,4 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes padrão**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,5–7,2 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing na GPU (o paralelo na CPU já foi feito) | leitura | leitura continua a maior fase restante em kosarak e accidents |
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
| Mineração | 5,0× | 16× |
| Núcleo | 8,5× | 17× |
| Ponta a ponta | 2,9× | 3,0× |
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
| chess | 0,8 | 0,792 (14 %) | 0,046 (1 %) | 0,291 (5 %) | 0,292 (5 %) | 1,78 (31 %) | 2,60 (45 %) | 5,79 |
| chess | 0,7 | 0,802 (4 %) | 0,046 (0 %) | 0,390 (2 %) | 0,469 (2 %) | 10,2 (47 %) | 9,60 (45 %) | 21,5 |
| chess | 0,6 | 0,780 (1 %) | 0,047 (0 %) | 0,735 (1 %) | 0,995 (1 %) | 49,0 (47 %) | 51,7 (50 %) | 104 |
| chess | 0,5 | 0,826 (0 %) | 0,046 (0 %) | 0,837 (0 %) | 1,09 (0 %) | 231 (42 %) | 320 (58 %) | 554 |
| mushroom | 0,3 | 0,984 (20 %) | 0,074 (2 %) | 0,773 (16 %) | 0,693 (14 %) | 0,432 (9 %) | 1,86 (39 %) | 4,82 |
| mushroom | 0,2 | 0,988 (5 %) | 0,071 (0 %) | 0,943 (5 %) | 1,14 (6 %) | 4,69 (25 %) | 10,9 (57 %) | 19,0 |
| mushroom | 0,1 | 0,969 (1 %) | 0,075 (0 %) | 1,03 (1 %) | 1,69 (1 %) | 48,1 (26 %) | 128 (71 %) | 182 |
| mushroom | 0,05 | 0,976 (0 %) | 0,075 (0 %) | 0,997 (0 %) | 2,32 (0 %) | 256 (20 %) | 994 (79 %) | 1.255 |
| accidents | 0,8 | 16,6 (25 %) | 4,65 (7 %) | 28,4 (43 %) | 13,5 (21 %) | 0,057 (0 %) | 1,67 (3 %) | 65,4 |
| accidents | 0,6 | 16,7 (15 %) | 4,66 (4 %) | 50,2 (46 %) | 31,3 (29 %) | 3,15 (3 %) | 1,85 (2 %) | 108 |
| accidents | 0,4 | 16,4 (7 %) | 4,61 (2 %) | 67,0 (29 %) | 74,2 (32 %) | 59,3 (26 %) | 6,33 (3 %) | 228 |
| accidents | 0,3 | 16,7 (5 %) | 4,50 (1 %) | 68,3 (19 %) | 95,5 (26 %) | 148 (41 %) | 30,3 (8 %) | 364 |
| T10I4D100K | 0,01 | 3,84 (6 %) | 0,405 (1 %) | 8,07 (13 %) | 28,7 (46 %) | 21,0 (33 %) | 1,29 (2 %) | 63,0 |
| T10I4D100K | 0,005 | 3,79 (4 %) | 0,405 (0 %) | 8,12 (9 %) | 48,0 (51 %) | 33,5 (36 %) | 0,302 (0 %) | 94,2 |
| T10I4D100K | 0,002 | 3,66 (3 %) | 0,400 (0 %) | 8,28 (7 %) | 50,5 (43 %) | 52,4 (45 %) | 1,47 (1 %) | 118 |
| T10I4D100K | 0,001 | 3,72 (3 %) | 0,401 (0 %) | 8,67 (6 %) | 51,7 (37 %) | 69,7 (51 %) | 2,86 (2 %) | 138 |
| retail | 0,01 | 3,89 (31 %) | 0,392 (3 %) | 3,31 (27 %) | 2,52 (20 %) | 0,803 (6 %) | 1,54 (12 %) | 12,4 |
| retail | 0,005 | 3,95 (19 %) | 0,398 (2 %) | 4,22 (20 %) | 6,95 (33 %) | 3,89 (18 %) | 1,63 (8 %) | 21,1 |
| retail | 0,002 | 3,90 (8 %) | 0,384 (1 %) | 5,90 (12 %) | 21,0 (41 %) | 17,5 (35 %) | 1,39 (3 %) | 50,5 |
| retail | 0,001 | 3,87 (5 %) | 0,395 (1 %) | 7,25 (10 %) | 25,3 (36 %) | 32,0 (45 %) | 1,84 (3 %) | 71,3 |
| kosarak | 0,01 | 20,3 (17 %) | 4,20 (4 %) | 36,2 (31 %) | 35,5 (30 %) | 18,8 (16 %) | 1,30 (1 %) | 116 |
| kosarak | 0,005 | 20,3 (8 %) | 4,25 (2 %) | 42,0 (17 %) | 76,8 (32 %) | 95,6 (40 %) | 1,52 (1 %) | 241 |
| kosarak | 0,002 | 20,2 (3 %) | 4,05 (1 %) | 55,8 (9 %) | 180 (28 %) | 369 (58 %) | 6,55 (1 %) | 633 |
| kosarak | 0,001 | 20,2 (1 %) | 4,19 (0 %) | 66,4 (4 %) | 310 (17 %) | 1.147 (64 %) | 260 (14 %) | 1.806 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 720 | 0,292 | 0,821 | 0,4× | 0,609 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0051 | 0,0051 | 0,113 | 74 % | 1,4× |
| chess | 0,7 | 2,2 k | 0,469 | 1,01 | 0,5× | 0,798 | 0,015 | 0,016 | 0,031 | 0,031 | 0,0051 | 0,0051 | 0,112 | 79 % | 2,2× |
| chess | 0,6 | 10,8 k | 0,995 | 1,19 | 0,8× | 0,953 | 0,016 | 0,015 | 0,031 | 0,030 | 0,0051 | 0,0049 | 0,131 | 80 % | 4,3× |
| chess | 0,5 | 15,7 k | 1,09 | 1,22 | 0,9× | 0,985 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0043 | 0,136 | 80 % | 4,6× |
| mushroom | 0,3 | 1,9 k | 0,693 | 1,67 | 0,4× | 1,45 | 0,015 | 0,015 | 0,029 | 0,031 | 0,0052 | 0,0051 | 0,114 | 87 % | 3,2× |
| mushroom | 0,2 | 6,5 k | 1,14 | 1,91 | 0,6× | 1,67 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0058 | 0,0051 | 0,139 | 87 % | 4,7× |
| mushroom | 0,1 | 14,3 k | 1,69 | 1,99 | 0,9× | 1,75 | 0,015 | 0,015 | 0,030 | 0,032 | 0,0059 | 0,0051 | 0,142 | 88 % | 6,9× |
| mushroom | 0,05 | 22,3 k | 2,32 | 1,90 | 1,2× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0053 | 0,0048 | 0,140 | 87 % | 9,5× |
| accidents | 0,8 | 608 | 13,5 | 2,63 | 5,1× | 2,35 | 0,019 | 0,018 | 0,031 | 0,080 | 0,0069 | 0,0069 | 0,120 | 89 % | 48× |
| accidents | 0,6 | 41,6 k | 31,3 | 4,45 | 7,0× | 4,13 | 0,029 | 0,018 | 0,033 | 0,080 | 0,0078 | 0,0072 | 0,152 | 93 % | 96× |
| accidents | 0,4 | 409,7 k | 74,2 | 5,00 | 15× | 4,61 | 0,057 | 0,018 | 0,052 | 0,077 | 0,013 | 0,012 | 0,164 | 92 % | 191× |
| accidents | 0,3 | 528,0 k | 95,5 | 5,07 | 19× | 4,67 | 0,060 | 0,018 | 0,059 | 0,076 | 0,013 | 0,013 | 0,164 | 92 % | 239× |
| T10I4D100K | 0,01 | 515,1 k | 28,7 | 1,07 | 27× | 0,679 | 0,014 | 0,016 | 0,061 | 0,046 | 0,013 | 0,012 | 0,230 | 63 % | 73× |
| T10I4D100K | 0,005 | 646,1 k | 48,0 | 1,11 | 43× | 0,696 | 0,014 | 0,016 | 0,072 | 0,045 | 0,015 | 0,014 | 0,232 | 63 % | 117× |
| T10I4D100K | 0,002 | 703,4 k | 50,5 | 1,14 | 44× | 0,716 | 0,015 | 0,016 | 0,076 | 0,045 | 0,016 | 0,015 | 0,238 | 63 % | 120× |
| T10I4D100K | 0,001 | 711,0 k | 51,7 | 1,13 | 46× | 0,708 | 0,015 | 0,016 | 0,077 | 0,046 | 0,016 | 0,015 | 0,239 | 63 % | 122× |
| retail | 0,01 | 31,0 k | 2,52 | 1,01 | 2,5× | 0,757 | 0,014 | 0,016 | 0,029 | 0,043 | 0,0061 | 0,0055 | 0,139 | 75 % | 9,9× |
| retail | 0,005 | 106,3 k | 6,95 | 1,06 | 6,6× | 0,791 | 0,014 | 0,017 | 0,033 | 0,044 | 0,0063 | 0,0061 | 0,144 | 75 % | 26× |
| retail | 0,002 | 292,5 k | 21,0 | 1,10 | 19× | 0,804 | 0,014 | 0,016 | 0,046 | 0,043 | 0,0092 | 0,0082 | 0,158 | 73 % | 71× |
| retail | 0,001 | 433,4 k | 25,3 | 1,15 | 22× | 0,830 | 0,015 | 0,016 | 0,060 | 0,044 | 0,012 | 0,011 | 0,164 | 72 % | 79× |
| kosarak | 0,01 | 294,5 k | 35,5 | 3,07 | 12× | 2,61 | 0,024 | 0,020 | 0,050 | 0,171 | 0,013 | 0,011 | 0,166 | 85 % | 78× |
| kosarak | 0,005 | 857,7 k | 76,8 | 3,35 | 23× | 2,79 | 0,025 | 0,020 | 0,105 | 0,174 | 0,027 | 0,021 | 0,193 | 83 % | 137× |
| kosarak | 0,002 | 1,99 M | 180 | 3,88 | 46× | 3,05 | 0,025 | 0,019 | 0,240 | 0,176 | 0,057 | 0,050 | 0,258 | 79 % | 218× |
| kosarak | 0,001 | 2,90 M | 310 | 4,20 | 74× | 3,02 | 0,026 | 0,020 | 0,412 | 0,173 | 0,093 | 0,097 | 0,348 | 72 % | 264× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 1,78 | 6,70 | 0,3× | 1,69 | 1,1× | 4,0× | 1 | 1 | 4,4 | 9,29 | 50 |
| chess | 0,7 | 48,7 k | 10,2 | 27,0 | 0,4× | 2,49 | 4,1× | 11× | 1 | 1 | 4,2 | 2,64 | 243 |
| chess | 0,6 | 254,9 k | 49,0 | 122 | 0,4× | 5,41 | 9,1× | 23× | 1 | 1 | 6,0 | 1,26 | 1.043 |
| chess | 0,5 | 1,27 M | 231 | 457 | 0,5× | 17,2 | 13× | 27× | 1 | 1 | 5,4 | 1,08 | 4.190 |
| mushroom | 0,3 | 2,7 k | 0,432 | 1,23 | 0,4× | 1,12 | 0,4× | 1,1× | 1 | 1 | 5,1 | 26,90 | 23 |
| mushroom | 0,2 | 53,6 k | 4,69 | 6,22 | 0,8× | 4,34 | 1,1× | 1,4× | 1 | 1 | 9,3 | 30,52 | 71 |
| mushroom | 0,1 | 574,4 k | 48,1 | 22,0 | 2,2× | 8,15 | 5,9× | 2,7× | 1 | 1 | 6,2 | 8,74 | 473 |
| mushroom | 0,05 | 3,76 M | 256 | 240 | 1,1× | 22,0 | 12× | 11× | 2 | 2 | 10,7 | 2,79 | 5.066 |
| accidents | 0,8 | 149 | 0,057 | 0,662 | 0,09× | 0,675 | 0,08× | 1,0× | 1 | 1 | 2,2 | 49,74 | 5 |
| accidents | 0,6 | 2,1 k | 3,15 | 3,40 | 0,9× | 6,94 | 0,5× | 0,5× | 1 | 1 | 3,5 | 40,92 | 52 |
| accidents | 0,4 | 32,5 k | 59,3 | 21,6 | 2,7× | 26,6 | 2,2× | 0,8× | 1 | 1 | 2,1 | 17,07 | 685 |
| accidents | 0,3 | 149,5 k | 148 | 97,0 | 1,5× | 50,4 | 2,9× | 1,9× | 1 | 1 | 3,4 | 10,44 | 2.917 |
| T10I4D100K | 0,01 | 385 | 21,0 | 1,04 | 20× | 1,28 | 16× | 0,8× | 1 | 1 | 2,4 | 1,69 | 1 |
| T10I4D100K | 0,005 | 1,1 k | 33,5 | 1,18 | 28× | 1,52 | 22× | 0,8× | 1 | 1 | 3,3 | 1,46 | 94 |
| T10I4D100K | 0,002 | 13,3 k | 52,4 | 2,81 | 19× | 2,30 | 23× | 1,2× | 1 | 1 | 10,2 | 1,60 | 641 |
| T10I4D100K | 0,001 | 27,5 k | 69,7 | 2,96 | 24× | 2,58 | 27× | 1,1× | 1 | 1 | 7,5 | 1,42 | 1.054 |
| retail | 0,01 | 159 | 0,803 | 0,665 | 1,2× | 0,709 | 1,1× | 0,9× | 1 | 1 | 2,0 | 6,96 | 17 |
| retail | 0,005 | 580 | 3,89 | 0,681 | 5,7× | 0,912 | 4,3× | 0,7× | 1 | 1 | 1,8 | 2,66 | 86 |
| retail | 0,002 | 2,7 k | 17,5 | 0,921 | 19× | 1,13 | 15× | 0,8× | 1 | 1 | 3,6 | 1,62 | 403 |
| retail | 0,001 | 7,6 k | 32,0 | 1,24 | 26× | 1,77 | 18× | 0,7× | 1 | 1 | 6,2 | 1,68 | 1.096 |
| kosarak | 0,01 | 383 | 18,8 | 3,01 | 6,2× | 5,04 | 3,7× | 0,6× | 1 | 1 | 2,7 | 11,94 | 39 |
| kosarak | 0,005 | 1,6 k | 95,6 | 4,31 | 22× | 6,24 | 15× | 0,7× | 1 | 1 | 1,9 | 3,20 | 126 |
| kosarak | 0,002 | 39,5 k | 369 | 40,3 | 9,2× | 14,3 | 26× | 2,8× | 1 | 1 | 16,4 | 1,60 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.147 | 519 | 2,2× | 26,7 | 43× | 19× | 1 | 1 | 133,8 | 1,01 | 21.462 |
