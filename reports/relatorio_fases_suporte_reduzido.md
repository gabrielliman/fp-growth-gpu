# FP-Growth em GPU: relatório detalhado por fase — suportes reduzidos

Mesmo relatório de `reports/relatorio_fases_suporte_padrao.md`, com os **suportes reduzidos** (`FPG_SET=low`): suportes abaixo dos usuais na literatura, escolhidos para que o sequencial leve de 0,17 s a 18 s e o problema tenha trabalho de sobra para a GPU. As descrições das implementações são as mesmas; todos os números, tabelas e leituras foram calculados a partir de `results/low_support/` por `scripts/relatorio_fases.py`.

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
| Contagem de suporte | histograma por bloco em memória compartilhada | 1,1× | 9,9× | 48× | 7,9× |
| Pré-processamento | scans + ordenação segmentada | 3,6× | 25× | 59× | 16× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,9× | 45× | 141× | 18× |
| Mineração | fila global dinâmica + blocos persistentes | 9,0× | 21× | 44× | 20× |
| **Núcleo** (as 4 fases acima) | — | **9,0×** | **23×** | **45×** | **22×** |
| Núcleo + transferências | — | 7,4× | 16× | 40× | 16× |
| **Ponta a ponta** (com leitura e escrita) | — | **8,9×** | **15×** | **27×** | **15×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **40,67 s para 2,18 s (19×)**, e o tempo total cai de **71,21 s para 4,60 s (15×)**.

Leituras principais:

- **Com os suportes reduzidos, todas as configurações têm trabalho de sobra.** A mineração sequencial leva de 100 ms a 6.489 ms e o tempo total sequencial de 172 ms a 17.784 ms.
- **Construção:** ganha 37×–140× nas árvores com 100 mil nós ou mais (16 configurações) e perde (0,9×–0,9×) nas 1 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 24 das 24 configurações. A fila dinâmica só faz diferença onde há carga grande e desigual: até 31× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 1 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,9–35,5 ms (seção 11).
- **Ponta a ponta:** 8,9×–27×. A GPU é mais rápida que o sequencial em todas as configurações.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 135–216 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,45) | 0,962 (0 %) | 0,056 (0 %) | 0,847 (0 %) | 1,58 (0 %) | 483 (58 %) | 335 (40 %) | 829 |
| mushroom (0,03) | 0,982 (0 %) | 0,074 (0 %) | 0,986 (0 %) | 2,42 (0 %) | 814 (43 %) | 1.055 (56 %) | 1.872 |
| accidents (0,2) | 18,1 (2 %) | 4,75 (0 %) | 82,5 (7 %) | 227 (20 %) | 703 (61 %) | 107 (9 %) | 1.147 |
| T10I4D100K (0,0001) | 6,96 (2 %) | 0,508 (0 %) | 8,79 (2 %) | 54,5 (13 %) | 332 (78 %) | 24,9 (6 %) | 425 |
| retail (0,0001) | 7,60 (3 %) | 0,395 (0 %) | 8,41 (3 %) | 50,1 (18 %) | 190 (69 %) | 18,6 (7 %) | 274 |
| kosarak (0,001) | 20,2 (1 %) | 4,09 (0 %) | 65,4 (4 %) | 311 (19 %) | 1.160 (69 %) | 101 (6 %) | 1.669 |

No conjunto inteiro (apêndice A):

- **Mineração:** 35 %–78 % do total.
- **Construção:** 0 %–29 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–5 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 1 %–64 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,820–0,993 ms em chess e mushroom, 7,01–7,78 ms em T10I4D100K e retail, 18 ms em accidents e 20 ms em kosarak.

**Melhoria implementada: parsing paralelo** (etapa 3.1 do plano, `NOTES.md`). O arquivo é mapeado com `mmap` e dividido em pedaços de pelo menos 1 MB, um por thread; cada thread converte as linhas que começam no seu pedaço, e as partes são concatenadas em paralelo a partir de uma soma de prefixos dos tamanhos. Os vetores grandes não são zerados (alocador sem inicialização, com *huge pages*). É a mesma leitura em todas as nossas implementações (o Borgelt tem a sua). A saída é idêntica à da leitura sequencial, conferida em `tests` e por `fpg_read --check`. Leitura isolada, sequencial → 24 threads (`results/micro/leitura_threads.csv`): 7,6× em kosarak e 4,5× em accidents, mas só 1,1–1,9× nas bases de poucos MB, que têm poucos pedaços.

**Atenção:** as medições deste conjunto são anteriores à leitura paralela.

A leitura ainda chega a 5 % do tempo sequencial e a uma fração maior do tempo da GPU (seção 14). Próxima opção: parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,047 ms (chess) a 4,63 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,047 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,63 | 1,89 | 0,036 | 53× | 129× |
| T10I4D100K | 1,01 M | 0,503 | 0,169 | 0,016 | 11× | 32× |
| retail | 908,6 k | 0,462 | 0,087 | 0,022 | 3,9× | 21× |
| kosarak | 8,02 M | 4,12 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,041–0,150 ms, muito mais que o kernel, e o speedup da fase vai de 1,1× a 48× (média geométrica 7,9×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,5 / 0,35 | 0,844 / 0,734 | 0,209 / 0,204 | 4,0× / 3,6× |
| mushroom | 0,05 / 0,01 | 1,04 / 0,979 | 0,210 / 0,208 | 5,0× / 4,7× |
| accidents | 0,3 / 0,1 | 68,8 / 96,1 | 1,55 / 1,62 | 44× / 59× |
| T10I4D100K | 0,0002 / 0,00003 | 8,73 / 8,63 | 0,329 / 0,310 | 27× / 28× |
| retail | 0,0002 / 0,00003 | 8,23 / 8,78 | 0,379 / 0,373 | 22× / 24× |
| kosarak | 0,002 / 0,00085 | 56,3 / 68,6 | 1,85 / 2,04 | 30× / 34× |

Faixa: 3,6×–59×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,068 | 7,1 GB/s |
| mushroom | 0,8 MB | 0,068 | 11,5 GB/s |
| accidents | 47,4 MB | 0,364 | 130,2 GB/s |
| T10I4D100K | 4,4 MB | 0,095 | 46,6 GB/s |
| retail | 4,0 MB | 0,095 | 41,8 GB/s |
| kosarak | 36,0 MB | 0,310 | 116,3 GB/s |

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
| chess | 0,5 | 15,7 k | 1,16 | 1,29 | 0,9× | 1,06 | 0,017 | 0,015 | 0,032 | 0,027 | 0,0045 | 0,0051 | 0,131 | 82 % | 5,0× |
| chess | 0,35 | 26,0 k | 1,69 | 1,28 | 1,3× | 1,05 | 0,017 | 0,015 | 0,033 | 0,027 | 0,0051 | 0,0050 | 0,130 | 82 % | 7,3× |
| mushroom | 0,05 | 22,3 k | 2,43 | 1,14 | 2,1× | 0,903 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0081 | 0,0051 | 0,131 | 79 % | 10× |
| mushroom | 0,01 | 26,6 k | 2,39 | 1,14 | 2,1× | 0,913 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0085 | 0,0048 | 0,130 | 80 % | 10× |
| accidents | 0,3 | 528,0 k | 96,0 | 1,78 | 54× | 1,39 | 0,062 | 0,019 | 0,062 | 0,069 | 0,014 | 0,012 | 0,152 | 78 % | 246× |
| accidents | 0,1 | 2,87 M | 399 | 2,90 | 138× | 2,09 | 0,095 | 0,018 | 0,252 | 0,072 | 0,055 | 0,045 | 0,272 | 72 % | 494× |
| T10I4D100K | 0,0002 | 714,6 k | 53,8 | 1,16 | 46× | 0,722 | 0,015 | 0,017 | 0,078 | 0,044 | 0,017 | 0,015 | 0,252 | 62 % | 122× |
| T10I4D100K | 0,00003 | 714,7 k | 55,0 | 1,09 | 50× | 0,676 | 0,015 | 0,017 | 0,075 | 0,041 | 0,016 | 0,014 | 0,239 | 62 % | 132× |
| retail | 0,0002 | 625,6 k | 47,6 | 1,28 | 37× | 0,856 | 0,015 | 0,017 | 0,080 | 0,043 | 0,015 | 0,014 | 0,246 | 67 % | 111× |
| retail | 0,00003 | 672,7 k | 52,5 | 1,23 | 43× | 0,802 | 0,014 | 0,016 | 0,079 | 0,041 | 0,015 | 0,013 | 0,245 | 65 % | 123× |
| kosarak | 0,002 | 1,99 M | 186 | 2,65 | 70× | 1,85 | 0,025 | 0,019 | 0,234 | 0,172 | 0,059 | 0,047 | 0,245 | 70 % | 233× |
| kosarak | 0,00085 | 3,08 M | 335 | 3,49 | 96× | 2,26 | 0,026 | 0,019 | 0,424 | 0,171 | 0,098 | 0,110 | 0,357 | 65 % | 272× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (16 configurações): 37×–140× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 70× com 1,99 M nós a 96× com 3,08 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 8 configurações): 0,9×–2,1×. A GPU perde em 1 delas (chess 0,5): a construção sequencial leva 1,16–1,16 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–82 % do tempo da fase. Sem ela, o resto seria 5,0×–518× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,110 ms mesmo com 3,08 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 396× sobre o sequencial (accidents 0,15), e a GPU passaria a ganhar em 1 das 1 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 100 ms a 6.489 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 242 | 461 | **0,5×** | 5,4 |
| chess | 0,35 | 15,11 M | 2.497 | 6.099 | **0,4×** | 4,4 |
| mushroom | 0,05 | 3,76 M | 259 | 239 | 1,1× | 10,6 |
| mushroom | 0,01 | 90,75 M | 6.489 | 5.945 | 1,1× | 7,9 |
| accidents | 0,3 | 149,5 k | 149 | 97,3 | 1,5× | 3,3 |
| accidents | 0,1 | 10,69 M | 4.990 | 9.542 | **0,5×** | 8,5 |
| T10I4D100K | 0,0002 | 129,9 k | 191 | 6,17 | 31× | 4,9 |
| T10I4D100K | 0,00003 | 6,17 M | 1.664 | 287 | 5,8× | 7,2 |
| retail | 0,0002 | 67,2 k | 100 | 3,84 | 26× | 22,9 |
| retail | 0,00003 | 20,65 M | 3.173 | 5.688 | **0,6×** | 1.645,5 |
| kosarak | 0,002 | 39,5 k | 372 | 37,8 | 9,8× | 16,4 |
| kosarak | 0,00085 | 6,46 M | 5.744 | 9.392 | **0,6×** | 220,5 |

A estática é **mais lenta que a CPU em 7 das 24 configurações** (chess 0,5, chess 0,45, chess 0,4, chess 0,35, accidents 0,1, retail 0,00003, kosarak 0,00085), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,6× a 31×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,00085, em que um único item domina o kernel (razão bloco mais lento / média de 221).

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

256 blocos persistentes consomem uma fila global MPMC sem travas (número de sequência por posição); árvores condicionais com base ≥ `grain` são copiadas para um pool global e publicadas como tarefas (com `--grain auto`, o padrão, só quando a fila tem menos de 2 × blocos tarefas esperando; o pool é reciclado por classes de tamanho, etapa 4.3); terminação por contador de pendentes; fila ou pool cheio → processamento local. (Tabela de mecanismos: seção 9.3 de `relatorio_fases.md`.)

**Desempenho** (`grain` automático):

| Dataset | minsup | Seq. (ms) | Estática (ms) | Dinâmica (ms) | Din. vs. seq. | Din. vs. est. | Mais lento / média: est. → din. | Tarefas na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| chess | 0,5 | 242 | 461 | 16,9 | 14× | 27× | 5,4 → 1,03 | 19.898 |
| chess | 0,35 | 2.497 | 6.099 | 276 | 9,1× | 22× | 4,4 → 1,01 | 321.425 |
| mushroom | 0,05 | 259 | 239 | 10,4 | 25× | 23× | 10,6 → 1,11 | 16.938 |
| mushroom | 0,01 | 6.489 | 5.945 | 195 | 33× | 31× | 7,9 → 1,09 | 216.100 |
| accidents | 0,3 | 149 | 97,3 | 16,5 | 9,0× | 5,9× | 3,3 → 1,78 | 9.231 |
| accidents | 0,1 | 4.990 | 9.542 | 422 | 12× | 23× | 8,5 → 1,06 | 354.500 |
| T10I4D100K | 0,0002 | 191 | 6,17 | 5,16 | 37× | 1,2× | 4,9 → 1,32 | 1.967 |
| T10I4D100K | 0,00003 | 1.664 | 287 | 136 | 12× | 2,1× | 7,2 → 1,07 | 27.509 |
| retail | 0,0002 | 100 | 3,84 | 4,74 | 21× | 0,8× | 22,9 → 1,17 | 2.988 |
| retail | 0,00003 | 3.173 | 5.688 | 192 | 17× | 30× | 1.645,5 → 1,02 | 112.735 |
| kosarak | 0,002 | 372 | 37,8 | 14,5 | 26× | 2,6× | 16,4 → 1,63 | 3.048 |
| kosarak | 0,00085 | 5.744 | 9.392 | 313 | 18× | 30× | 220,5 → 1,08 | 646.431 |

Resumo: a dinâmica é mais rápida que a CPU em 24 das 24 configurações (9,0×–44×, média geométrica 20×) e 0,8×–31× em relação à estática.

**Por regime:**

- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 1 configurações (retail 0,0002), por 0,8×–0,8×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,35 22×, kosarak 0,00085 30× sobre a estática.
- **Razão máx/média da dinâmica alta nos suportes altos** (até 2): não indica desbalanceamento, e sim que há menos tarefas do que os 256 blocos; a maioria fica ociosa e a métrica perde o sentido.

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
| chess | 0,45 | 886 | 99,2 | 33,9 | **33,2** | 59,3 | 358 | 902 | 27× | 1,0× |
| mushroom | 0,03 | 358 | 20,5 | **19,1** | 28,5 | 124 | 179 | 296 | 19× | 1,5× |
| accidents | 0,2 | 537 | 144 | 140 | 140 | **137** | 138 | 156 | 3,9× | 1,0× |
| T10I4D100K | 0,0001 | 16,6 | 12,0 | **11,2** | 11,5 | 11,7 | 11,9 | 14,6 | 1,5× | 1,0× |
| retail | 0,0001 | 30,8 | 13,8 | 10,4 | **9,95** | 34,7 | 33,7 | 33,9 | 3,1× | 1,0× |
| kosarak | 0,001 | 523 | 31,8 | 28,1 | **26,9** | 28,4 | 204 | 542 | 19× | 1,0× |

O melhor grain fica entre 16 e 256. O padrão 64 fica a até 1,5× do melhor (mushroom 0,03; a causa não foi investigada); nos outros datasets fica a no máximo 1,0×. Grains ≥ 1024 fazem a dinâmica voltar ao tempo da estática onde há carga desigual (chess, mushroom, kosarak). (Tabela acima: experimento antigo, anterior às etapas 3 e 4.)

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

Com a passada única, 14 das 24 configurações mineram em uma passada; as outras (chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,1, T10I4D100K 0,00003, retail 0,00003, kosarak 0,00085) têm saída maior que o buffer otimista e usam a retentativa.

### 9.6 Limites e o que ainda falta na mineração

- **Tarefa indivisível** (accidents): as primeiras árvores condicionais são construídas por um bloco só.
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,9–35,5 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 60,7 | 2.120 | 93,0 |
| mushroom | 0,01 | 90,75 M | 371 | 11.352 | 564 |
| accidents | 0,1 | 10,69 M | 44,9 | 2.432 | 70,5 |
| T10I4D100K | 0,00003 | 6,17 M | 13,6 | 629 | 28,0 |
| retail | 0,00003 | 20,65 M | 105 | 5.707 | 149 |
| kosarak | 0,00085 | 6,46 M | 36,3 | 1.408 | 60,0 |

Com os suportes reduzidos, a maior saída tem 90,75 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,01: 11.352 de 17.784 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 867 | 21,0 | 34,3 | 1,51 | 0,853 |
| chess | 0,35 | 12.227 | 58,0 | 435 | 1,48 | 3,08 |
| mushroom | 0,05 | 2.240 | 32,0 | 52,2 | 0,945 | 1,44 |
| mushroom | 0,01 | 81.893 | 331 | 1.140 | 1,03 | 8,11 |
| accidents | 0,3 | 313 | 24,9 | 39,7 | 11,0 | 0,751 |
| accidents | 0,1 | 11.882 | 93,7 | 560 | 35,5 | 3,56 |
| T10I4D100K | 0,0002 | 101 | 24,5 | 17,1 | 1,17 | 0,810 |
| T10I4D100K | 0,00003 | 3.479 | 37,3 | 187 | 1,29 | 1,55 |
| retail | 0,0002 | 74,3 | 26,6 | 15,4 | 2,13 | 1,13 |
| retail | 0,00003 | 16.602 | 108 | 459 | 3,94 | 4,63 |
| kosarak | 0,002 | 227 | 24,3 | 40,1 | 6,06 | 1,10 |
| kosarak | 0,00085 | 5.452 | 54,2 | 434 | 6,43 | 2,15 |

Antes, 21–331 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,9–35,5 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é 0,2–8,1 ms. O tempo total da dinâmica caiu até 80.753 ms por execução (mediana 1.684 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 4 para 0.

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
| chess | 0,5 | 244 | 18,5 | 635 | 461 | FP dinâmica | 25× |
| chess | 0,45 | 486 | 35,1 | 1.129 | 588 | FP dinâmica | 17× |
| chess | 0,4 | 1.161 | 128 | 4.153 | 1.282 | FP dinâmica | 10× |
| chess | 0,35 | 2.499 | 277 | 13.490 | 3.279 | FP dinâmica | 12× |
| mushroom | 0,05 | 263 | 11,9 | 1.305 | 739 | FP dinâmica | 62× |
| mushroom | 0,03 | 817 | 21,6 | 6.210 | 2.284 | FP dinâmica | 106× |
| mushroom | 0,02 | 1.724 | 40,6 | 18.293 | 5.095 | FP dinâmica | 125× |
| mushroom | 0,01 | 6.492 | 196 | 92.194 | 19.827 | FP dinâmica | 101× |
| accidents | 0,3 | 318 | 19,9 | 112 | 116 | FP dinâmica | 5,6× |
| accidents | 0,2 | 1.017 | 58,3 | 374 | 318 | FP dinâmica | 5,5× |
| accidents | 0,15 | 2.087 | 94,4 | 1.162 | 823 | FP dinâmica | 8,7× |
| accidents | 0,1 | 5.490 | 426 | 8.450 | 3.120 | FP dinâmica | 7,3× |
| T10I4D100K | 0,0002 | 254 | 6,68 | 273 | 139 | FP dinâmica | 21× |
| T10I4D100K | 0,0001 | 396 | 13,6 | 743 | 516 | FP dinâmica | 38× |
| T10I4D100K | 0,00005 | 841 | 32,8 | 2.585 | 2.619 | FP dinâmica | 79× |
| T10I4D100K | 0,00003 | 1.728 | 138 | 10.831 | 8.828 | FP dinâmica | 64× |
| retail | 0,0002 | 156 | 6,45 | 1.142 | 645 | FP dinâmica | 100× |
| retail | 0,0001 | 249 | 10,7 | 3.133 | 1.323 | FP dinâmica | 124× |
| retail | 0,00005 | 575 | 23,5 | 7.353 | 2.486 | FP dinâmica | 106× |
| retail | 0,00003 | 3.235 | 193 | 44.330 | 8.296 | FP dinâmica | 43× |
| kosarak | 0,002 | 618 | 19,2 | 120 | 158 | FP dinâmica | 6,3× |
| kosarak | 0,001 | 1.540 | 34,0 | 533 | 842 | FP dinâmica | 16× |
| kosarak | 0,0009 | 2.331 | 55,3 | 951 | 1.499 | FP dinâmica | 17× |
| kosarak | 0,00085 | 6.151 | 318 | 3.756 | 4.628 | FP dinâmica | 12× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,5 | 386 | 34,3 | 928 | 797 | FP dinâmica |
| chess | 0,45 | 829 | 66,0 | 1.611 | 1.119 | FP dinâmica |
| chess | 0,4 | 1.965 | 195 | 5.386 | 2.517 | FP dinâmica |
| chess | 0,35 | 4.623 | 435 | 16.637 | 6.081 | FP dinâmica |
| mushroom | 0,05 | 646 | 52,2 | 1.967 | 1.396 | FP dinâmica |
| mushroom | 0,03 | 1.872 | 121 | 8.087 | 4.087 | FP dinâmica |
| mushroom | 0,02 | 4.243 | 263 | 22.827 | 9.586 | FP dinâmica |
| mushroom | 0,01 | 17.784 | 1.140 | 112.662 | 39.249 | FP dinâmica |
| accidents | 0,3 | 355 | 39,7 | 149 | 153 | FP dinâmica |
| accidents | 0,2 | 1.147 | 85,7 | 495 | 453 | FP dinâmica |
| accidents | 0,15 | 2.564 | 138 | 1.597 | 1.376 | FP dinâmica |
| accidents | 0,1 | 7.933 | 560 | 10.288 | 5.538 | FP dinâmica |
| T10I4D100K | 0,0002 | 274 | 17,1 | 294 | 159 | FP dinâmica |
| T10I4D100K | 0,0001 | 425 | 28,6 | 787 | 547 | FP dinâmica |
| T10I4D100K | 0,00005 | 1.016 | 53,7 | 2.808 | 2.805 | FP dinâmica |
| T10I4D100K | 0,00003 | 2.363 | 187 | 11.698 | 9.501 | FP dinâmica |
| retail | 0,0002 | 172 | 15,4 | 1.179 | 666 | FP dinâmica |
| retail | 0,0001 | 274 | 23,9 | 3.195 | 1.361 | FP dinâmica |
| retail | 0,00005 | 820 | 47,7 | 7.589 | 2.713 | FP dinâmica |
| retail | 0,00003 | 8.975 | 459 | 48.023 | 12.593 | FP dinâmica |
| kosarak | 0,002 | 649 | 40,1 | 154 | 193 | FP dinâmica |
| kosarak | 0,001 | 1.669 | 64,6 | 662 | 976 | FP dinâmica |
| kosarak | 0,0009 | 2.648 | 99,1 | 1.270 | 1.819 | FP dinâmica |
| kosarak | 0,00085 | 7.575 | 434 | 5.118 | 6.180 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 24 configurações: chess 0,5, chess 0,45, chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,3, accidents 0,2, accidents 0,15, accidents 0,1, T10I4D100K 0,0002, T10I4D100K 0,0001, T10I4D100K 0,00005, T10I4D100K 0,00003, retail 0,0002, retail 0,0001, retail 0,00005, retail 0,00003, kosarak 0,002, kosarak 0,001, kosarak 0,0009, kosarak 0,00085.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 24 das 24 configurações (até 125×) e mais lento em 0.
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 10×–25×; mushroom 62×–125×; accidents 5,5×–8,7×; T10I4D100K 21×–79×; retail 43×–124×; kosarak 6,3×–17×.

**Leitura (tempo total).** FP dinâmica vence em 24.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 386 | 43,9 | 238 | 34,3 | 11× | 1,3× | 6,9× |
| chess | 0,45 | 829 | 84,1 | 501 | 66,0 | 13× | 1,3× | 7,6× |
| chess | 0,4 | 1.965 | 177 | 1.105 | 195 | 10× | 0,9× | 5,7× |
| chess | 0,35 | 4.623 | 386 | 4.065 | 435 | 11× | 0,9× | 9,3× |
| mushroom | 0,05 | 646 | 80,3 | 524 | 52,2 | 12× | 1,5× | 10× |
| mushroom | 0,03 | 1.872 | 192 | 1.321 | 121 | 15× | 1,6× | 11× |
| mushroom | 0,02 | 4.243 | 416 | 3.100 | 263 | 16× | 1,6× | 12× |
| mushroom | 0,01 | 17.784 | 1.661 | 13.603 | 1.140 | 16× | 1,5× | 12× |
| accidents | 0,3 | 355 | 438 | 160 | 39,7 | 8,9× | 11× | 4,0× |
| accidents | 0,2 | 1.147 | 862 | 452 | 85,7 | 13× | 10× | 5,3× |
| accidents | 0,15 | 2.564 | 1.320 | 1.054 | 138 | 19× | 9,6× | 7,6× |
| accidents | 0,1 | 7.933 | 2.441 | 3.643 | 560 | 14× | 4,4× | 6,5× |
| T10I4D100K | 0,0002 | 274 | 205 | 90,9 | 17,1 | 16× | 12× | 5,3× |
| T10I4D100K | 0,0001 | 425 | 273 | 124 | 28,6 | 15× | 9,6× | 4,3× |
| T10I4D100K | 0,00005 | 1.016 | 410 | 315 | 53,7 | 19× | 7,6× | 5,9× |
| T10I4D100K | 0,00003 | 2.363 | 650 | 881 | 187 | 13× | 3,5× | 4,7× |
| retail | 0,0002 | 172 | 126 | 85,0 | 15,4 | 11× | 8,2× | 5,5× |
| retail | 0,0001 | 274 | 163 | 105 | 23,9 | 11× | 6,8× | 4,4× |
| retail | 0,00005 | 820 | 263 | 392 | 47,7 | 17× | 5,5× | 8,2× |
| retail | 0,00003 | 8.975 | 808 | 6.645 | 459 | 20× | 1,8× | 14× |
| kosarak | 0,002 | 649 | 962 | 252 | 40,1 | 16× | 24× | 6,3× |
| kosarak | 0,001 | 1.669 | 1.595 | 567 | 64,6 | 26× | 25× | 8,8× |
| kosarak | 0,0009 | 2.648 | 1.788 | 882 | 99,1 | 27× | 18× | 8,9× |
| kosarak | 0,00085 | 7.575 | 2.086 | 2.929 | 434 | 17× | 4,8× | 6,8× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 8,9× | 15× | 27× | 15× | 0 de 24 |
| Borgelt | 0,9× | 5,2× | 25× | 4,4× | 2 de 24 |
| OpenMP | 4,0× | 6,8× | 14× | 7,1× | 0 de 24 |

A CPU mais rápida em cada configuração: Borgelt em 13; OpenMP em 11.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 244 | 95,6 | 18,5 | 2,6× | 5,2× |
| chess | 0,45 | 486 | 157 | 35,1 | 3,1× | 4,5× |
| chess | 0,4 | 1.161 | 292 | 128 | 4,0× | 2,3× |
| chess | 0,35 | 2.499 | 1.048 | 277 | 2,4× | 3,8× |
| mushroom | 0,05 | 263 | 131 | 11,9 | 2,0× | 11× |
| mushroom | 0,03 | 817 | 302 | 21,6 | 2,7× | 14× |
| mushroom | 0,02 | 1.724 | 637 | 40,6 | 2,7× | 16× |
| mushroom | 0,01 | 6.492 | 2.369 | 196 | 2,7× | 12× |
| accidents | 0,3 | 318 | 124 | 19,9 | 2,6× | 6,2× |
| accidents | 0,2 | 1.017 | 324 | 58,3 | 3,1× | 5,6× |
| accidents | 0,15 | 2.087 | 562 | 94,4 | 3,7× | 6,0× |
| accidents | 0,1 | 5.490 | 1.204 | 426 | 4,6× | 2,8× |
| T10I4D100K | 0,0002 | 254 | 72,4 | 6,68 | 3,5× | 11× |
| T10I4D100K | 0,0001 | 396 | 86,3 | 13,6 | 4,6× | 6,3× |
| T10I4D100K | 0,00005 | 841 | 135 | 32,8 | 6,2× | 4,1× |
| T10I4D100K | 0,00003 | 1.728 | 250 | 138 | 6,9× | 1,8× |
| retail | 0,0002 | 156 | 61,1 | 6,45 | 2,6× | 9,5× |
| retail | 0,0001 | 249 | 77,2 | 10,7 | 3,2× | 7,2× |
| retail | 0,00005 | 575 | 149 | 23,5 | 3,9× | 6,3× |
| retail | 0,00003 | 3.235 | 890 | 193 | 3,6× | 4,6× |
| kosarak | 0,002 | 618 | 224 | 19,2 | 2,8× | 12× |
| kosarak | 0,001 | 1.540 | 434 | 34,0 | 3,5× | 13× |
| kosarak | 0,0009 | 2.331 | 546 | 55,3 | 4,3× | 9,9× |
| kosarak | 0,00085 | 6.151 | 1.485 | 318 | 4,1× | 4,7× |

No núcleo, a GPU dinâmica fica 1,8×–16× em relação ao OpenMP (média geométrica 6,4×); o OpenMP sozinho fica 3,4× mais rápido que o sequencial (média geométrica).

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

**Versão final:** leitura paralela na CPU, cada parte copiada para a GPU pela thread que a interpretou → montagem da base na GPU (H2D) → contagem v2 → pré-processamento por primitivas → construção por ordenação + LCP + sparse table → mineração dinâmica (`grain` automático) → texto da saída formatado e ordenado na GPU (D2H) → cópia em pedaços sobreposta à gravação (escrita).

### 14.1 Speedup de cada fase e total, por configuração

Speedup = tempo do sequencial / tempo da versão final. Núcleo = contagem + pré-processamento + construção + mineração. "Amdahl" é o teto do speedup ponta a ponta se o núcleo levasse tempo zero: `T_seq / (T_leitura + T_escrita)`.

| Dataset | minsup | Contagem | Pré-proc. | Construção | Mineração | Núcleo seq. → GPU (ms) | **Núcleo** | Núcleo + transf. | Total seq. → GPU (ms) | **Total** | Amdahl |
| --- | --- | ---: | ---: | ---: | ---: | --- | ---: | ---: | --- | ---: | ---: |
| chess | 0,5 | 1,1× | 4,0× | 0,9× | 14× | 244 → 18,5 | **13×** | 11× | 386 → 34,3 | **11×** | 2,7× |
| chess | 0,45 | 1,3× | 4,0× | 1,2× | 14× | 486 → 35,1 | **14×** | 11× | 829 → 66,0 | **13×** | 2,5× |
| chess | 0,4 | 1,1× | 3,9× | 1,2× | 9,2× | 1.161 → 128 | **9,1×** | 7,7× | 1.965 → 195 | **10×** | 2,4× |
| chess | 0,35 | 1,1× | 3,6× | 1,3× | 9,1× | 2.499 → 277 | **9,0×** | 7,4× | 4.623 → 435 | **11×** | 2,2× |
| mushroom | 0,05 | 1,8× | 5,0× | 2,1× | 25× | 263 → 11,9 | **22×** | 11× | 646 → 52,2 | **12×** | 1,7× |
| mushroom | 0,03 | 1,8× | 4,6× | 2,1× | 40× | 817 → 21,6 | **38×** | 15× | 1.872 → 121 | **15×** | 1,8× |
| mushroom | 0,02 | 1,8× | 4,8× | 2,1× | 44× | 1.724 → 40,6 | **42×** | 14× | 4.243 → 263 | **16×** | 1,7× |
| mushroom | 0,01 | 1,8× | 4,7× | 2,1× | 33× | 6.492 → 196 | **33×** | 11× | 17.784 → 1.140 | **16×** | 1,6× |
| accidents | 0,3 | 45× | 44× | 54× | 9,0× | 318 → 19,9 | **16×** | 15× | 355 → 39,7 | **8,9×** | 10× |
| accidents | 0,2 | 48× | 52× | 99× | 13× | 1.017 → 58,3 | **17×** | 16× | 1.147 → 85,7 | **13×** | 9,2× |
| accidents | 0,15 | 47× | 56× | 141× | 18× | 2.087 → 94,4 | **22×** | 20× | 2.564 → 138 | **19×** | 5,3× |
| accidents | 0,1 | 48× | 59× | 137× | 12× | 5.490 → 426 | **13×** | 12× | 7.933 → 560 | **14×** | 3,2× |
| T10I4D100K | 0,0002 | 11× | 27× | 47× | 37× | 254 → 6,68 | **38×** | 32× | 274 → 17,1 | **16×** | 14× |
| T10I4D100K | 0,0001 | 11× | 27× | 48× | 27× | 396 → 13,6 | **29×** | 26× | 425 → 28,6 | **15×** | 13× |
| T10I4D100K | 0,00005 | 11× | 27× | 47× | 25× | 841 → 32,8 | **26×** | 23× | 1.016 → 53,7 | **19×** | 5,8× |
| T10I4D100K | 0,00003 | 11× | 28× | 51× | 12× | 1.728 → 138 | **13×** | 11× | 2.363 → 187 | **13×** | 3,7× |
| retail | 0,0002 | 8,2× | 22× | 37× | 21× | 156 → 6,45 | **24×** | 21× | 172 → 15,4 | **11×** | 12× |
| retail | 0,0001 | 7,4× | 21× | 39× | 21× | 249 → 10,7 | **23×** | 20× | 274 → 23,9 | **11×** | 10× |
| retail | 0,00005 | 9,1× | 23× | 40× | 24× | 575 → 23,5 | **24×** | 20× | 820 → 47,7 | **17×** | 3,4× |
| retail | 0,00003 | 9,1× | 24× | 43× | 17× | 3.235 → 193 | **17×** | 11× | 8.975 → 459 | **20×** | 1,6× |
| kosarak | 0,002 | 27× | 30× | 70× | 26× | 618 → 19,2 | **32×** | 30× | 649 → 40,1 | **16×** | 23× |
| kosarak | 0,001 | 28× | 32× | 91× | 41× | 1.540 → 34,0 | **45×** | 40× | 1.669 → 64,6 | **26×** | 14× |
| kosarak | 0,0009 | 28× | 33× | 96× | 39× | 2.331 → 55,3 | **42×** | 37× | 2.648 → 99,1 | **27×** | 8,3× |
| kosarak | 0,00085 | 28× | 34× | 96× | 18× | 6.151 → 318 | **19×** | 17× | 7.575 → 434 | **17×** | 5,3× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 1,1× | 9,9× | 48× | 7,9× |
| Pré-processamento | 3,6× | 25× | 59× | 16× |
| Construção | 0,9× | 45× | 141× | 18× |
| Mineração | 9,0× | 21× | 44× | 20× |
| **Núcleo** | 9,0× | 23× | 45× | 22× |
| Núcleo + transferências | 7,4× | 16× | 40× | 16× |
| **Total ponta a ponta** | 8,9× | 15× | 27× | 15× |
| Teto de Amdahl (núcleo = 0) | 1,6× | 4,5× | 23× | — |

### 14.3 Fração do teto de Amdahl alcançada

Teto com a E/S do sequencial: `T_seq / (T_leitura + T_escrita)` do sequencial (o da tabela 14.1). Como a GPU agora lê e escreve mais rápido que o sequencial (leitura paralela, texto da saída gerado na GPU), esse teto pode ser ultrapassado. Teto com a E/S da GPU: `T_seq / (leitura + H2D + D2H + escrita da GPU)`, o speedup que a GPU teria se o núcleo levasse tempo zero; a fração mostra quanto do tempo da GPU já é E/S.

| Dataset | minsup | **Total** | Teto (E/S seq.) | Fração | Teto (E/S GPU) | Fração |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | **11×** | 2,7× | 414 % | 26× | 44 % |
| chess | 0,45 | **13×** | 2,5× | 510 % | 28× | 45 % |
| chess | 0,4 | **10×** | 2,4× | 412 % | 30× | 34 % |
| chess | 0,35 | **11×** | 2,2× | 487 % | 30× | 36 % |
| mushroom | 0,05 | **12×** | 1,7× | 736 % | 17× | 74 % |
| mushroom | 0,03 | **15×** | 1,8× | 871 % | 19× | 80 % |
| mushroom | 0,02 | **16×** | 1,7× | 953 % | 19× | 83 % |
| mushroom | 0,01 | **16×** | 1,6× | 996 % | 19× | 82 % |
| accidents | 0,3 | **8,9×** | 10× | 87 % | 19× | 48 % |
| accidents | 0,2 | **13×** | 9,2× | 146 % | 45× | 30 % |
| accidents | 0,15 | **19×** | 5,3× | 349 % | 60× | 31 % |
| accidents | 0,1 | **14×** | 3,2× | 437 % | 61× | 23 % |
| T10I4D100K | 0,0002 | **16×** | 14× | 113 % | 29× | 56 % |
| T10I4D100K | 0,0001 | **15×** | 13× | 112 % | 30× | 49 % |
| T10I4D100K | 0,00005 | **19×** | 5,8× | 324 % | 49× | 38 % |
| T10I4D100K | 0,00003 | **13×** | 3,7× | 340 % | 50× | 25 % |
| retail | 0,0002 | **11×** | 12× | 94 % | 22× | 51 % |
| retail | 0,0001 | **11×** | 10× | 110 % | 23× | 51 % |
| retail | 0,00005 | **17×** | 3,4× | 508 % | 36× | 48 % |
| retail | 0,00003 | **20×** | 1,6× | 1246 % | 34× | 57 % |
| kosarak | 0,002 | **16×** | 23× | 71 % | 33× | 50 % |
| kosarak | 0,001 | **26×** | 14× | 187 % | 57× | 45 % |
| kosarak | 0,0009 | **27×** | 8,3× | 320 % | 63× | 43 % |
| kosarak | 0,00085 | **17×** | 5,3× | 329 % | 67× | 26 % |

Fração do teto com a E/S do sequencial: mediana 344 % (mín. 71 %, máx. 1246 %; 21 de 24 acima de 100 %). Com a E/S da GPU: mediana 46 % (mín. 23 %, máx. 83 %).

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 40,672 | 71,207 |
| GPU estática | 46,504 | 48,887 |
| **GPU dinâmica (final)** | 2,180 | 4,600 |
| Speedup final | **19×** | **15×** |

Do total somado da GPU dinâmica, 0,05 s (1 %) ficam fora das etapas medidas.

### 14.4 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,45 | 1 % | 0 % | 53 % | 14 % | 30 % | 2 % | 66,0 ms |
| mushroom 0,03 | 1 % | 0 % | 18 % | 28 % | 51 % | 2 % | 121 ms |
| accidents 0,2 | 17 % | 0 % | 68 % | 4 % | 9 % | 2 % | 85,7 ms |
| T10I4D100K 0,0001 | 23 % | 0 % | 48 % | 5 % | 20 % | 3 % | 28,6 ms |
| retail 0,0001 | 31 % | 0 % | 45 % | 7 % | 12 % | 5 % | 23,9 ms |
| kosarak 0,001 | 26 % | 0 % | 53 % | 6 % | 12 % | 2 % | 64,6 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes reduzidos**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,9–35,5 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing na GPU (o paralelo na CPU já foi feito) | leitura | leitura continua a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes padrão

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes reduzidos | Suportes padrão |
| --- | ---: | ---: |
| Contagem de suporte | 7,9× | 7,6× |
| Pré-processamento | 16× | 13× |
| Construção da FP-tree | 18× | 8,8× |
| Mineração | 20× | 6,9× |
| Núcleo | 22× | 12× |
| Ponta a ponta | 15× | 5,6× |
| Configurações em que a mineração dinâmica perde da CPU | 0 | 3 |
| Configurações em que a GPU perde ponta a ponta | 0 | 2 |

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
| chess | 0,5 | 0,820 (0 %) | 0,047 (0 %) | 0,844 (0 %) | 1,16 (0 %) | 242 (63 %) | 141 (37 %) | 386 |
| chess | 0,45 | 0,962 (0 %) | 0,056 (0 %) | 0,847 (0 %) | 1,58 (0 %) | 483 (58 %) | 335 (40 %) | 829 |
| chess | 0,4 | 0,820 (0 %) | 0,047 (0 %) | 0,798 (0 %) | 1,60 (0 %) | 1.159 (59 %) | 804 (41 %) | 1.965 |
| chess | 0,35 | 0,793 (0 %) | 0,047 (0 %) | 0,734 (0 %) | 1,69 (0 %) | 2.497 (54 %) | 2.120 (46 %) | 4.623 |
| mushroom | 0,05 | 1,00 (0 %) | 0,075 (0 %) | 1,04 (0 %) | 2,43 (0 %) | 259 (40 %) | 383 (59 %) | 646 |
| mushroom | 0,03 | 0,982 (0 %) | 0,074 (0 %) | 0,986 (0 %) | 2,42 (0 %) | 814 (43 %) | 1.055 (56 %) | 1.872 |
| mushroom | 0,02 | 0,958 (0 %) | 0,074 (0 %) | 0,978 (0 %) | 2,38 (0 %) | 1.720 (41 %) | 2.506 (59 %) | 4.243 |
| mushroom | 0,01 | 1,02 (0 %) | 0,074 (0 %) | 0,979 (0 %) | 2,39 (0 %) | 6.489 (36 %) | 11.352 (64 %) | 17.784 |
| accidents | 0,3 | 17,0 (5 %) | 4,49 (1 %) | 68,8 (19 %) | 96,0 (27 %) | 149 (42 %) | 17,7 (5 %) | 355 |
| accidents | 0,2 | 18,1 (2 %) | 4,75 (0 %) | 82,5 (7 %) | 227 (20 %) | 703 (61 %) | 107 (9 %) | 1.147 |
| accidents | 0,15 | 18,1 (1 %) | 4,64 (0 %) | 90,9 (4 %) | 347 (14 %) | 1.645 (64 %) | 464 (18 %) | 2.564 |
| accidents | 0,1 | 17,8 (0 %) | 4,61 (0 %) | 96,1 (1 %) | 399 (5 %) | 4.990 (63 %) | 2.432 (31 %) | 7.933 |
| T10I4D100K | 0,0002 | 7,08 (3 %) | 0,505 (0 %) | 8,73 (3 %) | 53,8 (20 %) | 191 (70 %) | 12,2 (4 %) | 274 |
| T10I4D100K | 0,0001 | 6,96 (2 %) | 0,508 (0 %) | 8,79 (2 %) | 54,5 (13 %) | 332 (78 %) | 24,9 (6 %) | 425 |
| T10I4D100K | 0,00005 | 7,05 (1 %) | 0,501 (0 %) | 8,62 (1 %) | 53,6 (5 %) | 778 (77 %) | 167 (16 %) | 1.016 |
| T10I4D100K | 0,00003 | 6,88 (0 %) | 0,500 (0 %) | 8,63 (0 %) | 55,0 (2 %) | 1.664 (70 %) | 629 (27 %) | 2.363 |
| retail | 0,0002 | 7,77 (5 %) | 0,450 (0 %) | 8,23 (5 %) | 47,6 (28 %) | 100 (58 %) | 6,65 (4 %) | 172 |
| retail | 0,0001 | 7,60 (3 %) | 0,395 (0 %) | 8,41 (3 %) | 50,1 (18 %) | 190 (69 %) | 18,6 (7 %) | 274 |
| retail | 0,00005 | 7,85 (1 %) | 0,474 (0 %) | 8,47 (1 %) | 49,3 (6 %) | 517 (63 %) | 235 (29 %) | 820 |
| retail | 0,00003 | 7,78 (0 %) | 0,476 (0 %) | 8,78 (0 %) | 52,5 (1 %) | 3.173 (35 %) | 5.707 (64 %) | 8.975 |
| kosarak | 0,002 | 20,0 (3 %) | 4,05 (1 %) | 56,3 (9 %) | 186 (29 %) | 372 (57 %) | 8,31 (1 %) | 649 |
| kosarak | 0,001 | 20,2 (1 %) | 4,09 (0 %) | 65,4 (4 %) | 311 (19 %) | 1.160 (69 %) | 101 (6 %) | 1.669 |
| kosarak | 0,0009 | 20,2 (1 %) | 4,15 (0 %) | 67,0 (3 %) | 325 (12 %) | 1.934 (73 %) | 297 (11 %) | 2.648 |
| kosarak | 0,00085 | 19,9 (0 %) | 4,22 (0 %) | 68,6 (1 %) | 335 (4 %) | 5.744 (76 %) | 1.408 (19 %) | 7.575 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 15,7 k | 1,16 | 1,29 | 0,9× | 1,06 | 0,017 | 0,015 | 0,032 | 0,027 | 0,0045 | 0,0051 | 0,131 | 82 % | 5,0× |
| chess | 0,45 | 18,6 k | 1,58 | 1,29 | 1,2× | 1,06 | 0,016 | 0,015 | 0,032 | 0,027 | 0,0051 | 0,0051 | 0,130 | 82 % | 6,9× |
| chess | 0,4 | 20,0 k | 1,60 | 1,28 | 1,2× | 1,05 | 0,017 | 0,015 | 0,033 | 0,027 | 0,0051 | 0,0045 | 0,129 | 82 % | 7,0× |
| chess | 0,35 | 26,0 k | 1,69 | 1,28 | 1,3× | 1,05 | 0,017 | 0,015 | 0,033 | 0,027 | 0,0051 | 0,0050 | 0,130 | 82 % | 7,3× |
| mushroom | 0,05 | 22,3 k | 2,43 | 1,14 | 2,1× | 0,903 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0081 | 0,0051 | 0,131 | 79 % | 10× |
| mushroom | 0,03 | 25,3 k | 2,42 | 1,14 | 2,1× | 0,912 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0090 | 0,0051 | 0,129 | 80 % | 11× |
| mushroom | 0,02 | 26,1 k | 2,38 | 1,15 | 2,1× | 0,910 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0082 | 0,0051 | 0,132 | 80 % | 10× |
| mushroom | 0,01 | 26,6 k | 2,39 | 1,14 | 2,1× | 0,913 | 0,015 | 0,015 | 0,029 | 0,029 | 0,0085 | 0,0048 | 0,130 | 80 % | 10× |
| accidents | 0,3 | 528,0 k | 96,0 | 1,78 | 54× | 1,39 | 0,062 | 0,019 | 0,062 | 0,069 | 0,014 | 0,012 | 0,152 | 78 % | 246× |
| accidents | 0,2 | 1,59 M | 227 | 2,29 | 99× | 1,74 | 0,077 | 0,018 | 0,128 | 0,071 | 0,032 | 0,027 | 0,193 | 76 % | 417× |
| accidents | 0,15 | 2,27 M | 347 | 2,48 | 140× | 1,81 | 0,088 | 0,018 | 0,188 | 0,070 | 0,044 | 0,037 | 0,226 | 73 % | 518× |
| accidents | 0,1 | 2,87 M | 399 | 2,90 | 138× | 2,09 | 0,095 | 0,018 | 0,252 | 0,072 | 0,055 | 0,045 | 0,272 | 72 % | 494× |
| T10I4D100K | 0,0002 | 714,6 k | 53,8 | 1,16 | 46× | 0,722 | 0,015 | 0,017 | 0,078 | 0,044 | 0,017 | 0,015 | 0,252 | 62 % | 122× |
| T10I4D100K | 0,0001 | 714,7 k | 54,5 | 1,15 | 47× | 0,719 | 0,015 | 0,017 | 0,077 | 0,044 | 0,016 | 0,015 | 0,242 | 63 % | 127× |
| T10I4D100K | 0,00005 | 714,7 k | 53,6 | 1,15 | 47× | 0,717 | 0,015 | 0,016 | 0,077 | 0,043 | 0,016 | 0,015 | 0,248 | 63 % | 125× |
| T10I4D100K | 0,00003 | 714,7 k | 55,0 | 1,09 | 50× | 0,676 | 0,015 | 0,017 | 0,075 | 0,041 | 0,016 | 0,014 | 0,239 | 62 % | 132× |
| retail | 0,0002 | 625,6 k | 47,6 | 1,28 | 37× | 0,856 | 0,015 | 0,017 | 0,080 | 0,043 | 0,015 | 0,014 | 0,246 | 67 % | 111× |
| retail | 0,0001 | 653,2 k | 50,1 | 1,29 | 39× | 0,859 | 0,015 | 0,016 | 0,083 | 0,046 | 0,015 | 0,014 | 0,239 | 66 % | 116× |
| retail | 0,00005 | 666,2 k | 49,3 | 1,21 | 41× | 0,796 | 0,014 | 0,016 | 0,079 | 0,044 | 0,015 | 0,013 | 0,234 | 66 % | 119× |
| retail | 0,00003 | 672,7 k | 52,5 | 1,23 | 43× | 0,802 | 0,014 | 0,016 | 0,079 | 0,041 | 0,015 | 0,013 | 0,245 | 65 % | 123× |
| kosarak | 0,002 | 1,99 M | 186 | 2,65 | 70× | 1,85 | 0,025 | 0,019 | 0,234 | 0,172 | 0,059 | 0,047 | 0,245 | 70 % | 233× |
| kosarak | 0,001 | 2,90 M | 311 | 3,41 | 91× | 2,21 | 0,025 | 0,020 | 0,413 | 0,172 | 0,092 | 0,098 | 0,346 | 65 % | 260× |
| kosarak | 0,0009 | 3,02 M | 325 | 3,47 | 94× | 2,22 | 0,026 | 0,020 | 0,405 | 0,171 | 0,098 | 0,103 | 0,362 | 64 % | 262× |
| kosarak | 0,00085 | 3,08 M | 335 | 3,49 | 96× | 2,26 | 0,026 | 0,019 | 0,424 | 0,171 | 0,098 | 0,110 | 0,357 | 65 % | 272× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 242 | 461 | 0,5× | 16,9 | 14× | 27× | 1 | 1 | 5,4 | 1,03 | 19.898 |
| chess | 0,45 | 2,83 M | 483 | 886 | 0,5× | 33,5 | 14× | 26× | 1 | 1 | 5,2 | 1,02 | 40.069 |
| chess | 0,4 | 6,44 M | 1.159 | 2.855 | 0,4× | 126 | 9,2× | 23× | 2 | 2 | 4,1 | 1,01 | 152.290 |
| chess | 0,35 | 15,11 M | 2.497 | 6.099 | 0,4× | 276 | 9,1× | 22× | 2 | 2 | 4,4 | 1,01 | 321.425 |
| mushroom | 0,05 | 3,76 M | 259 | 239 | 1,1× | 10,4 | 25× | 23× | 2 | 2 | 10,6 | 1,11 | 16.938 |
| mushroom | 0,03 | 9,99 M | 814 | 358 | 2,3× | 20,2 | 40× | 18× | 2 | 2 | 8,1 | 1,05 | 31.284 |
| mushroom | 0,02 | 22,56 M | 1.720 | 963 | 1,8× | 39,2 | 44× | 25× | 2 | 2 | 10,8 | 1,04 | 63.685 |
| mushroom | 0,01 | 90,75 M | 6.489 | 5.945 | 1,1× | 195 | 33× | 31× | 2 (lotes) | 2 (lotes) | 7,9 | 1,09 | 216.100 |
| accidents | 0,3 | 149,5 k | 149 | 97,3 | 1,5× | 16,5 | 9,0× | 5,9× | 1 | 1 | 3,3 | 1,78 | 9.231 |
| accidents | 0,2 | 889,9 k | 703 | 537 | 1,3× | 54,3 | 13× | 9,9× | 1 | 1 | 5,6 | 1,80 | 31.384 |
| accidents | 0,15 | 2,68 M | 1.645 | 1.079 | 1,5× | 90,2 | 18× | 12× | 1 | 1 | 5,3 | 1,18 | 71.791 |
| accidents | 0,1 | 10,69 M | 4.990 | 9.542 | 0,5× | 422 | 12× | 23× | 2 | 2 | 8,5 | 1,06 | 354.500 |
| T10I4D100K | 0,0002 | 129,9 k | 191 | 6,17 | 31× | 5,16 | 37× | 1,2× | 1 | 1 | 4,9 | 1,32 | 1.967 |
| T10I4D100K | 0,0001 | 411,4 k | 332 | 16,6 | 20× | 12,1 | 27× | 1,4× | 1 | 1 | 6,5 | 1,39 | 5.576 |
| T10I4D100K | 0,00005 | 1,92 M | 778 | 54,2 | 14× | 31,3 | 25× | 1,7× | 1 | 1 | 6,3 | 1,12 | 9.864 |
| T10I4D100K | 0,00003 | 6,17 M | 1.664 | 287 | 5,8× | 136 | 12× | 2,1× | 2 | 2 | 7,2 | 1,07 | 27.509 |
| retail | 0,0002 | 67,2 k | 100 | 3,84 | 26× | 4,74 | 21× | 0,8× | 1 | 1 | 22,9 | 1,17 | 2.988 |
| retail | 0,0001 | 240,9 k | 190 | 30,8 | 6,1× | 8,92 | 21× | 3,5× | 1 | 1 | 208,8 | 1,12 | 3.614 |
| retail | 0,00005 | 1,51 M | 517 | 404 | 1,3× | 21,9 | 24× | 18× | 1 | 1 | 1.011,8 | 1,01 | 11.941 |
| retail | 0,00003 | 20,65 M | 3.173 | 5.688 | 0,6× | 192 | 17× | 30× | 2 | 2 | 1.645,5 | 1,02 | 112.735 |
| kosarak | 0,002 | 39,5 k | 372 | 37,8 | 9,8× | 14,5 | 26× | 2,6× | 1 | 1 | 16,4 | 1,63 | 3.048 |
| kosarak | 0,001 | 759,4 k | 1.160 | 523 | 2,2× | 28,5 | 41× | 18× | 1 | 1 | 134,3 | 1,05 | 36.839 |
| kosarak | 0,0009 | 1,79 M | 1.934 | 936 | 2,1× | 49,7 | 39× | 19× | 1 | 1 | 137,6 | 1,05 | 88.582 |
| kosarak | 0,00085 | 6,46 M | 5.744 | 9.392 | 0,6× | 313 | 18× | 30× | 2 | 2 | 220,5 | 1,08 | 646.431 |
