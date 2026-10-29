# FP-Growth em GPU: relatório detalhado por fase — suportes reduzidos

Mesmo relatório de `reports/relatorio_fases_suporte_padrao.md`, com os **suportes reduzidos** (`FPG_SET=low`): suportes abaixo dos usuais na literatura, escolhidos para que o sequencial leve de 0,17 s a 38 s e o problema tenha trabalho de sobra para a GPU. As descrições das implementações são as mesmas; todos os números, tabelas e leituras foram calculados a partir de `results/low_support/` por `scripts/relatorio_fases.py`.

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
| Contagem de suporte | histograma por bloco em memória compartilhada | 3,8× | 17× | 131× | 17× |
| Pré-processamento | scans + ordenação segmentada | 3,1× | 23× | 55× | 15× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,9× | 39× | 77× | 14× |
| Mineração | fila global dinâmica + blocos persistentes | 2,9× | 18× | 44× | 16× |
| **Núcleo** (as 4 fases acima) | — | **5,6×** | **19×** | **47×** | **17×** |
| Núcleo + transferências | — | 1,8× | 6,8× | 32× | 8,5× |
| **Ponta a ponta** (com leitura e escrita) | — | **1,3×** | **3,2×** | **12×** | **3,2×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **40,50 s para 3,15 s (13×)**, e o tempo total cai de **114,71 s para 65,39 s (1,8×)**.

Leituras principais:

- **Com os suportes reduzidos, todas as configurações têm trabalho de sobra.** A mineração sequencial leva de 99,3 ms a 6.541 ms e o tempo total sequencial de 166 ms a 38.360 ms.
- **Construção:** ganha 19×–76× nas árvores com 100 mil nós ou mais (16 configurações) e perde (0,9×–0,9×) nas 1 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 24 das 24 configurações. A fila dinâmica só faz diferença onde há carga grande e desigual: até 33× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 1 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,9–10,0 ms (seção 11).
- **Ponta a ponta:** 1,3×–12×. A GPU é mais rápida que o sequencial em todas as configurações.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 132–205 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,45) | 0,905 (0 %) | 0,046 (0 %) | 0,790 (0 %) | 1,58 (0 %) | 485 (37 %) | 808 (62 %) | 1.296 |
| mushroom (0,03) | 1,06 (0 %) | 0,074 (0 %) | 1,03 (0 %) | 2,47 (0 %) | 817 (22 %) | 2.877 (78 %) | 3.697 |
| accidents (0,2) | 17,5 (1 %) | 4,65 (0 %) | 82,7 (6 %) | 224 (17 %) | 689 (54 %) | 254 (20 %) | 1.279 |
| T10I4D100K (0,0001) | 3,90 (1 %) | 0,410 (0 %) | 8,52 (2 %) | 56,5 (13 %) | 328 (73 %) | 52,0 (12 %) | 450 |
| retail (0,0001) | 3,81 (1 %) | 0,381 (0 %) | 8,14 (3 %) | 48,0 (17 %) | 189 (67 %) | 33,4 (12 %) | 283 |
| kosarak (0,001) | 20,4 (1 %) | 4,18 (0 %) | 66,0 (4 %) | 315 (17 %) | 1.163 (64 %) | 267 (15 %) | 1.830 |

No conjunto inteiro (apêndice A):

- **Mineração:** 17 %–73 % do total.
- **Construção:** 0 %–29 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–5 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 1 %–83 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,895–1,06 ms em chess e mushroom, 3,87–3,79 ms em T10I4D100K e retail, 18 ms em accidents e 20 ms em kosarak.

**Melhoria implementada: parsing paralelo** (etapa 3.1 do plano, `NOTES.md`). O arquivo é mapeado com `mmap` e dividido em pedaços de pelo menos 1 MB, um por thread; cada thread converte as linhas que começam no seu pedaço, e as partes são concatenadas em paralelo a partir de uma soma de prefixos dos tamanhos. Os vetores grandes não são zerados (alocador sem inicialização, com *huge pages*). É a mesma leitura em todas as nossas implementações (o Borgelt tem a sua). A saída é idêntica à da leitura sequencial, conferida em `tests` e por `fpg_read --check`. Leitura isolada, sequencial → 24 threads (`results/micro/leitura_threads.csv`): 7,6× em kosarak e 4,5× em accidents, mas só 1,1–1,9× nas bases de poucos MB, que têm poucos pedaços.

**Atenção:** as medições deste conjunto são anteriores à leitura paralela.

A leitura ainda chega a 5 % do tempo sequencial e a uma fração maior do tempo da GPU (seção 14). Próxima opção: parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,64 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,64 | 1,89 | 0,036 | 53× | 129× |
| T10I4D100K | 1,01 M | 0,410 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,385 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,10 | 1,08 | 0,173 | 6,2× | 24× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,116 ms, muito mais que o kernel, e o speedup da fase vai de 3,8× a 131× (média geométrica 17×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,5 / 0,35 | 0,837 / 0,725 | 0,231 / 0,235 | 3,6× / 3,1× |
| mushroom | 0,05 / 0,01 | 1,00 / 0,997 | 0,234 / 0,233 | 4,3× / 4,3× |
| accidents | 0,3 / 0,1 | 68,0 / 95,3 | 1,65 / 1,75 | 41× / 55× |
| T10I4D100K | 0,0002 / 0,00003 | 8,33 / 8,53 | 0,344 / 0,328 | 24× / 26× |
| retail | 0,0002 / 0,00003 | 8,24 / 8,81 | 0,401 / 0,388 | 21× / 23× |
| kosarak | 0,002 / 0,00085 | 55,9 / 67,2 | 1,95 / 2,26 | 29× / 30× |

Faixa: 3,1×–55×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,088 | 5,5 GB/s |
| mushroom | 0,8 MB | 0,116 | 6,7 GB/s |
| accidents | 47,4 MB | 2,45 | 19,3 GB/s |
| T10I4D100K | 4,4 MB | 0,285 | 15,6 GB/s |
| retail | 4,0 MB | 0,265 | 15,1 GB/s |
| kosarak | 36,0 MB | 1,90 | 18,9 GB/s |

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
| chess | 0,5 | 15,7 k | 1,11 | 1,23 | 0,9× | 0,992 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0041 | 0,134 | 81 % | 4,7× |
| chess | 0,35 | 26,0 k | 1,76 | 1,36 | 1,3× | 1,11 | 0,018 | 0,015 | 0,034 | 0,031 | 0,0052 | 0,0051 | 0,139 | 82 % | 7,1× |
| mushroom | 0,05 | 22,3 k | 2,38 | 1,89 | 1,3× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0050 | 0,137 | 87 % | 9,9× |
| mushroom | 0,01 | 26,6 k | 2,49 | 2,04 | 1,2× | 1,79 | 0,015 | 0,015 | 0,031 | 0,032 | 0,0057 | 0,0049 | 0,144 | 88 % | 10× |
| accidents | 0,3 | 528,0 k | 98,2 | 5,07 | 19× | 4,66 | 0,059 | 0,018 | 0,059 | 0,076 | 0,014 | 0,012 | 0,163 | 92 % | 244× |
| accidents | 0,1 | 2,87 M | 399 | 5,86 | 68× | 5,05 | 0,094 | 0,018 | 0,248 | 0,074 | 0,054 | 0,045 | 0,277 | 86 % | 493× |
| T10I4D100K | 0,0002 | 714,6 k | 52,1 | 1,14 | 46× | 0,716 | 0,015 | 0,016 | 0,078 | 0,044 | 0,016 | 0,015 | 0,239 | 63 % | 123× |
| T10I4D100K | 0,00003 | 714,7 k | 54,8 | 1,08 | 51× | 0,666 | 0,014 | 0,016 | 0,075 | 0,043 | 0,015 | 0,014 | 0,232 | 62 % | 134× |
| retail | 0,0002 | 625,6 k | 46,3 | 1,28 | 36× | 0,855 | 0,014 | 0,017 | 0,079 | 0,045 | 0,015 | 0,013 | 0,237 | 67 % | 110× |
| retail | 0,00003 | 672,7 k | 51,1 | 1,29 | 40× | 0,860 | 0,015 | 0,016 | 0,084 | 0,044 | 0,016 | 0,014 | 0,241 | 67 % | 119× |
| kosarak | 0,002 | 1,99 M | 185 | 3,68 | 50× | 2,85 | 0,025 | 0,019 | 0,241 | 0,171 | 0,056 | 0,048 | 0,247 | 77 % | 223× |
| kosarak | 0,00085 | 3,08 M | 327 | 4,52 | 72× | 3,25 | 0,027 | 0,020 | 0,458 | 0,179 | 0,100 | 0,111 | 0,376 | 72 % | 257× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (16 configurações): 19×–76× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 50× com 1,99 M nós a 72× com 3,08 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 8 configurações): 0,9×–1,3×. A GPU perde em 1 delas (chess 0,5): a construção sequencial leva 1,11–1,11 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–92 % do tempo da fase. Sem ela, o resto seria 4,7×–496× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,111 ms mesmo com 3,08 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 393× sobre o sequencial (accidents 0,1), e a GPU passaria a ganhar em 1 das 1 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 99,3 ms a 6.541 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 232 | 459 | **0,5×** | 5,4 |
| chess | 0,35 | 15,11 M | 2.440 | 6.074 | **0,4×** | 4,4 |
| mushroom | 0,05 | 3,76 M | 257 | 239 | 1,1× | 10,7 |
| mushroom | 0,01 | 90,75 M | 6.541 | 5.971 | 1,1× | 7,9 |
| accidents | 0,3 | 149,5 k | 148 | 97,0 | 1,5× | 3,4 |
| accidents | 0,1 | 10,69 M | 4.999 | 9.510 | **0,5×** | 8,5 |
| T10I4D100K | 0,0002 | 129,9 k | 188 | 5,98 | 31× | 4,8 |
| T10I4D100K | 0,00003 | 6,17 M | 1.643 | 283 | 5,8× | 7,3 |
| retail | 0,0002 | 67,2 k | 99,3 | 3,84 | 26× | 22,8 |
| retail | 0,00003 | 20,65 M | 3.162 | 5.642 | **0,6×** | 1.640,8 |
| kosarak | 0,002 | 39,5 k | 377 | 37,9 | 9,9× | 16,5 |
| kosarak | 0,00085 | 6,46 M | 5.661 | 9.479 | **0,6×** | 222,1 |

A estática é **mais lenta que a CPU em 7 das 24 configurações** (chess 0,5, chess 0,45, chess 0,4, chess 0,35, accidents 0,1, retail 0,00003, kosarak 0,00085), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,6× a 31×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,00085, em que um único item domina o kernel (razão bloco mais lento / média de 222).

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
| chess | 0,5 | 232 | 459 | 17,3 | 13× | 27× | 5,4 → 1,09 | 4.190 |
| chess | 0,35 | 2.440 | 6.074 | 281 | 8,7× | 22× | 4,4 → 1,01 | 76.406 |
| mushroom | 0,05 | 257 | 239 | 22,3 | 12× | 11× | 10,7 → 2,80 | 5.066 |
| mushroom | 0,01 | 6.541 | 5.971 | 229 | 29× | 26× | 7,9 → 4,78 | 67.780 |
| accidents | 0,3 | 148 | 97,0 | 50,5 | 2,9× | 1,9× | 3,4 → 10,41 | 2.917 |
| accidents | 0,1 | 4.999 | 9.510 | 853 | 5,9× | 11× | 8,5 → 1,47 | 308.920 |
| T10I4D100K | 0,0002 | 188 | 5,98 | 5,98 | 31× | 1,0× | 4,8 → 1,51 | 4.297 |
| T10I4D100K | 0,00003 | 1.643 | 283 | 133 | 12× | 2,1× | 7,3 → 1,02 | 82.196 |
| retail | 0,0002 | 99,3 | 3,84 | 4,94 | 20× | 0,8× | 22,8 → 1,27 | 3.909 |
| retail | 0,00003 | 3.162 | 5.642 | 420 | 7,5× | 13× | 1.640,8 → 2,31 | 32.156 |
| kosarak | 0,002 | 377 | 37,9 | 14,3 | 26× | 2,6× | 16,5 → 1,63 | 1.262 |
| kosarak | 0,00085 | 5.661 | 9.479 | 288 | 20× | 33× | 222,1 → 1,00 | 537.648 |

Resumo: a dinâmica é mais rápida que a CPU em 24 das 24 configurações (2,9×–44×, média geométrica 16×) e 0,8×–33× em relação à estática.

**Por regime:**

- **Carga leve** (esparsos em suporte alto, accidents): dinâmica e estática ficam próximas; a dinâmica perde por pouco em 1 configurações (retail 0,0002), por 0,8×–0,8×. Sem tarefas grandes, a fila só acrescenta o custo de cópia e de sincronização.
- **Carga grande e desigual** (chess ≤ 0,6, mushroom 0,05, kosarak ≤ 0,002): é onde a fila compensa — chess 0,35 22×, kosarak 0,00085 33× sobre a estática.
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
| chess | 0,45 | 881 | 99,2 | 33,9 | **33,2** | 59,3 | 358 | 902 | 26× | 1,0× |
| mushroom | 0,03 | 374 | 20,5 | **19,1** | 28,5 | 124 | 179 | 296 | 20× | 1,5× |
| accidents | 0,2 | 536 | 144 | 140 | 140 | **137** | 138 | 156 | 3,9× | 1,0× |
| T10I4D100K | 0,0001 | 16,1 | 12,0 | **11,2** | 11,5 | 11,7 | 11,9 | 14,6 | 1,4× | 1,0× |
| retail | 0,0001 | 30,6 | 13,8 | 10,4 | **9,95** | 34,7 | 33,7 | 33,9 | 3,1× | 1,0× |
| kosarak | 0,001 | 522 | 31,8 | 28,1 | **26,9** | 28,4 | 204 | 542 | 19× | 1,0× |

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
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,9–10,0 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 310 | 5.061 | 3.935 |
| mushroom | 0,01 | 90,75 M | 3.337 | 31.800 | 26.626 |
| accidents | 0,1 | 10,69 M | 428 | 4.763 | 3.211 |
| T10I4D100K | 0,00003 | 6,17 M | 72,0 | 1.370 | 756 |
| retail | 0,00003 | 20,65 M | 359 | 10.565 | 6.101 |
| kosarak | 0,00085 | 6,46 M | 124 | 3.173 | 2.484 |

Com os suportes reduzidos, a maior saída tem 90,75 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,01: 31.800 de 38.360 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 867 | 21,0 | 299 | 1,50 | 1,57 |
| chess | 0,35 | 12.227 | 58,0 | 4.531 | 1,51 | 3,11 |
| mushroom | 0,05 | 2.240 | 32,0 | 919 | 0,954 | 3,01 |
| mushroom | 0,01 | 81.893 | 331 | 30.203 | 0,939 | 7,40 |
| accidents | 0,3 | 313 | 24,9 | 107 | 7,18 | 1,52 |
| accidents | 0,1 | 11.882 | 93,7 | 4.511 | 9,64 | -9,00 |
| T10I4D100K | 0,0002 | 101 | 24,5 | 27,7 | 1,15 | 0,649 |
| T10I4D100K | 0,00003 | 3.479 | 37,3 | 971 | 1,14 | 2,03 |
| retail | 0,0002 | 74,3 | 26,6 | 21,1 | 2,11 | 2,01 |
| retail | 0,00003 | 16.602 | 108 | 6.885 | 3,72 | -2,92 |
| kosarak | 0,002 | 227 | 24,3 | 52,3 | 5,92 | 1,50 |
| kosarak | 0,00085 | 5.452 | 54,2 | 2.925 | 6,16 | -0,477 |

Antes, 21–331 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,9–10,0 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é -9,0–7,4 ms. O tempo total da dinâmica caiu até 51.690 ms por execução (mediana 1.084 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 4 para 0.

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
| chess | 0,5 | 234 | 18,8 | 368 | 302 | FP dinâmica | 16× |
| chess | 0,45 | 488 | 35,3 | 977 | 582 | FP dinâmica | 17× |
| chess | 0,4 | 1.164 | 135 | 3.578 | 1.271 | FP dinâmica | 9,4× |
| chess | 0,35 | 2.442 | 282 | 12.632 | 3.217 | FP dinâmica | 11× |
| mushroom | 0,05 | 260 | 24,6 | 1.276 | 725 | FP dinâmica | 29× |
| mushroom | 0,03 | 821 | 30,4 | 6.168 | 2.281 | FP dinâmica | 75× |
| mushroom | 0,02 | 1.754 | 44,1 | 18.402 | 5.097 | FP dinâmica | 116× |
| mushroom | 0,01 | 6.544 | 231 | 93.116 | 19.642 | FP dinâmica | 85× |
| accidents | 0,3 | 319 | 57,3 | 111 | 116 | FP dinâmica | 1,9× |
| accidents | 0,2 | 1.000 | 147 | 367 | 317 | FP dinâmica | 2,2× |
| accidents | 0,15 | 2.070 | 227 | 1.147 | 816 | FP dinâmica | 3,6× |
| accidents | 0,1 | 5.497 | 861 | 8.464 | 3.093 | FP dinâmica | 3,6× |
| T10I4D100K | 0,0002 | 249 | 7,48 | 267 | 139 | FP dinâmica | 19× |
| T10I4D100K | 0,0001 | 394 | 13,0 | 732 | 511 | FP dinâmica | 39× |
| T10I4D100K | 0,00005 | 835 | 32,3 | 2.542 | 2.598 | FP dinâmica | 79× |
| T10I4D100K | 0,00003 | 1.707 | 135 | 10.298 | 8.768 | FP dinâmica | 65× |
| retail | 0,0002 | 154 | 6,65 | 1.090 | 637 | FP dinâmica | 96× |
| retail | 0,0001 | 245 | 11,5 | 3.002 | 1.305 | FP dinâmica | 114× |
| retail | 0,00005 | 568 | 31,5 | 7.124 | 2.463 | FP dinâmica | 78× |
| retail | 0,00003 | 3.222 | 422 | 41.798 | 8.261 | FP dinâmica | 20× |
| kosarak | 0,002 | 622 | 20,1 | 122 | 160 | FP dinâmica | 6,1× |
| kosarak | 0,001 | 1.548 | 33,1 | 533 | 842 | FP dinâmica | 16× |
| kosarak | 0,0009 | 2.305 | 54,3 | 948 | 1.500 | FP dinâmica | 17× |
| kosarak | 0,00085 | 6.059 | 294 | 3.693 | 4.606 | FP dinâmica | 13× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,5 | 566 | 299 | 755 | 735 | FP dinâmica |
| chess | 0,45 | 1.296 | 709 | 1.926 | 1.655 | FP dinâmica |
| chess | 0,4 | 3.194 | 1.811 | 5.954 | 3.867 | FP dinâmica |
| chess | 0,35 | 7.500 | 4.531 | 18.924 | 9.659 | FP dinâmica |
| mushroom | 0,05 | 1.294 | 919 | 2.603 | 2.107 | FP dinâmica |
| mushroom | 0,03 | 3.697 | 2.500 | 9.984 | 6.354 | FP dinâmica |
| mushroom | 0,02 | 8.770 | 6.016 | 27.571 | 15.076 | FP dinâmica |
| mushroom | 0,01 | 38.360 | 30.203 | 134.898 | 64.876 | FP dinâmica |
| accidents | 0,3 | 368 | 107 | 160 | 164 | FP dinâmica |
| accidents | 0,2 | 1.279 | 370 | 635 | 597 | FP dinâmica |
| accidents | 0,15 | 3.033 | 929 | 2.058 | 1.869 | FP dinâmica |
| accidents | 0,1 | 10.292 | 4.511 | 12.484 | 7.891 | FP dinâmica |
| T10I4D100K | 0,0002 | 269 | 27,7 | 291 | 162 | FP dinâmica |
| T10I4D100K | 0,0001 | 450 | 61,4 | 801 | 571 | FP dinâmica |
| T10I4D100K | 0,00005 | 1.194 | 261 | 2.949 | 2.971 | FP dinâmica |
| T10I4D100K | 0,00003 | 3.082 | 971 | 11.867 | 10.253 | FP dinâmica |
| retail | 0,0002 | 166 | 21,1 | 1.128 | 661 | FP dinâmica |
| retail | 0,0001 | 283 | 44,9 | 3.077 | 1.357 | FP dinâmica |
| retail | 0,00005 | 1.018 | 329 | 7.525 | 2.871 | FP dinâmica |
| retail | 0,00003 | 13.784 | 6.885 | 48.941 | 16.568 | FP dinâmica |
| kosarak | 0,002 | 649 | 52,3 | 156 | 195 | FP dinâmica |
| kosarak | 0,001 | 1.830 | 265 | 782 | 1.121 | FP dinâmica |
| kosarak | 0,0009 | 3.092 | 645 | 1.573 | 2.206 | FP dinâmica |
| kosarak | 0,00085 | 9.246 | 2.925 | 6.509 | 7.786 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 24 configurações: chess 0,5, chess 0,45, chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,3, accidents 0,2, accidents 0,15, accidents 0,1, T10I4D100K 0,0002, T10I4D100K 0,0001, T10I4D100K 0,00005, T10I4D100K 0,00003, retail 0,0002, retail 0,0001, retail 0,00005, retail 0,00003, kosarak 0,002, kosarak 0,001, kosarak 0,0009, kosarak 0,00085.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 24 das 24 configurações (até 116×) e mais lento em 0.
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 9,4×–17×; mushroom 29×–116×; accidents 1,9×–3,6×; T10I4D100K 19×–79×; retail 20×–114×; kosarak 6,1×–17×.

**Leitura (tempo total).** FP dinâmica vence em 24.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 566 | 45,0 | 422 | 299 | 1,9× | 0,2× | 1,4× |
| chess | 0,45 | 1.296 | 88,5 | 947 | 709 | 1,8× | 0,1× | 1,3× |
| chess | 0,4 | 3.194 | 186 | 2.255 | 1.811 | 1,8× | 0,1× | 1,2× |
| chess | 0,35 | 7.500 | 407 | 5.652 | 4.531 | 1,7× | 0,09× | 1,2× |
| mushroom | 0,05 | 1.294 | 85,4 | 1.173 | 919 | 1,4× | 0,09× | 1,3× |
| mushroom | 0,03 | 3.697 | 208 | 3.156 | 2.500 | 1,5× | 0,08× | 1,3× |
| mushroom | 0,02 | 8.770 | 454 | 7.535 | 6.016 | 1,5× | 0,08× | 1,3× |
| mushroom | 0,01 | 38.360 | 1.784 | 33.790 | 30.203 | 1,3× | 0,06× | 1,1× |
| accidents | 0,3 | 368 | 454 | 183 | 107 | 3,5× | 4,3× | 1,7× |
| accidents | 0,2 | 1.279 | 875 | 607 | 370 | 3,5× | 2,4× | 1,6× |
| accidents | 0,15 | 3.033 | 1.327 | 1.533 | 929 | 3,3× | 1,4× | 1,7× |
| accidents | 0,1 | 10.292 | 2.505 | 5.935 | 4.511 | 2,3× | 0,6× | 1,3× |
| T10I4D100K | 0,0002 | 269 | 209 | 105 | 27,7 | 9,7× | 7,5× | 3,8× |
| T10I4D100K | 0,0001 | 450 | 280 | 150 | 61,4 | 7,3× | 4,6× | 2,4× |
| T10I4D100K | 0,00005 | 1.194 | 415 | 503 | 261 | 4,6× | 1,6× | 1,9× |
| T10I4D100K | 0,00003 | 3.082 | 662 | 1.629 | 971 | 3,2× | 0,7× | 1,7× |
| retail | 0,0002 | 166 | 125 | 81,3 | 21,1 | 7,9× | 5,9× | 3,9× |
| retail | 0,0001 | 283 | 167 | 115 | 44,9 | 6,3× | 3,7× | 2,6× |
| retail | 0,00005 | 1.018 | 268 | 608 | 329 | 3,1× | 0,8× | 1,8× |
| retail | 0,00003 | 13.784 | 859 | 11.413 | 6.885 | 2,0× | 0,1× | 1,7× |
| kosarak | 0,002 | 649 | 965 | 250 | 52,3 | 12× | 18× | 4,8× |
| kosarak | 0,001 | 1.830 | 1.611 | 723 | 265 | 6,9× | 6,1× | 2,7× |
| kosarak | 0,0009 | 3.092 | 1.792 | 1.332 | 645 | 4,8× | 2,8× | 2,1× |
| kosarak | 0,00085 | 9.246 | 2.119 | 4.626 | 2.925 | 3,2× | 0,7× | 1,6× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 1,3× | 3,2× | 12× | 3,2× | 0 de 24 |
| Borgelt | 0,06× | 0,8× | 18× | 0,7× | 13 de 24 |
| OpenMP | 1,1× | 1,7× | 4,8× | 1,8× | 0 de 24 |

A CPU mais rápida em cada configuração: Borgelt em 15; OpenMP em 9.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 234 | 88,0 | 18,8 | 2,7× | 4,7× |
| chess | 0,45 | 488 | 139 | 35,3 | 3,5× | 4,0× |
| chess | 0,4 | 1.164 | 268 | 135 | 4,3× | 2,0× |
| chess | 0,35 | 2.442 | 624 | 282 | 3,9× | 2,2× |
| mushroom | 0,05 | 260 | 132 | 24,6 | 2,0× | 5,4× |
| mushroom | 0,03 | 821 | 307 | 30,4 | 2,7× | 10× |
| mushroom | 0,02 | 1.754 | 651 | 44,1 | 2,7× | 15× |
| mushroom | 0,01 | 6.544 | 2.358 | 231 | 2,8× | 10× |
| accidents | 0,3 | 319 | 129 | 57,3 | 2,5× | 2,2× |
| accidents | 0,2 | 1.000 | 323 | 147 | 3,1× | 2,2× |
| accidents | 0,15 | 2.070 | 565 | 227 | 3,7× | 2,5× |
| accidents | 0,1 | 5.497 | 1.197 | 861 | 4,6× | 1,4× |
| T10I4D100K | 0,0002 | 249 | 82,5 | 7,48 | 3,0× | 11× |
| T10I4D100K | 0,0001 | 394 | 87,3 | 13,0 | 4,5× | 6,7× |
| T10I4D100K | 0,00005 | 835 | 137 | 32,3 | 6,1× | 4,2× |
| T10I4D100K | 0,00003 | 1.707 | 249 | 135 | 6,9× | 1,9× |
| retail | 0,0002 | 154 | 66,9 | 6,65 | 2,3× | 10× |
| retail | 0,0001 | 245 | 72,2 | 11,5 | 3,4× | 6,3× |
| retail | 0,00005 | 568 | 150 | 31,5 | 3,8× | 4,8× |
| retail | 0,00003 | 3.222 | 893 | 422 | 3,6× | 2,1× |
| kosarak | 0,002 | 622 | 221 | 20,1 | 2,8× | 11× |
| kosarak | 0,001 | 1.548 | 433 | 33,1 | 3,6× | 13× |
| kosarak | 0,0009 | 2.305 | 547 | 54,3 | 4,2× | 10× |
| kosarak | 0,00085 | 6.059 | 1.484 | 294 | 4,1× | 5,0× |

No núcleo, a GPU dinâmica fica 1,4×–15× em relação ao OpenMP (média geométrica 4,9×); o OpenMP sozinho fica 3,5× mais rápido que o sequencial (média geométrica).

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
| chess | 0,5 | 3,9× | 3,6× | 0,9× | 13× | 234 → 18,8 | **12×** | 5,7× | 566 → 299 | **1,9×** | 1,7× |
| chess | 0,45 | 3,8× | 3,4× | 1,2× | 14× | 488 → 35,3 | **14×** | 5,6× | 1.296 → 709 | **1,8×** | 1,6× |
| chess | 0,4 | 4,1× | 3,4× | 1,2× | 8,7× | 1.164 → 135 | **8,6×** | 4,4× | 3.194 → 1.811 | **1,8×** | 1,6× |
| chess | 0,35 | 4,1× | 3,1× | 1,3× | 8,7× | 2.442 → 282 | **8,6×** | 4,1× | 7.500 → 4.531 | **1,7×** | 1,5× |
| mushroom | 0,05 | 6,1× | 4,3× | 1,2× | 12× | 260 → 24,6 | **11×** | 2,8× | 1.294 → 919 | **1,4×** | 1,3× |
| mushroom | 0,03 | 6,1× | 4,4× | 1,2× | 29× | 821 → 30,4 | **27×** | 3,7× | 3.697 → 2.500 | **1,5×** | 1,3× |
| mushroom | 0,02 | 6,6× | 4,3× | 1,2× | 42× | 1.754 → 44,1 | **40×** | 3,6× | 8.770 → 6.016 | **1,5×** | 1,2× |
| mushroom | 0,01 | 6,0× | 4,3× | 1,2× | 29× | 6.544 → 231 | **28×** | 1,8× | 38.360 → 30.203 | **1,3×** | 1,2× |
| accidents | 0,3 | 93× | 41× | 19× | 2,9× | 319 → 57,3 | **5,6×** | 5,1× | 368 → 107 | **3,5×** | 7,4× |
| accidents | 0,2 | 96× | 49× | 41× | 4,9× | 1.000 → 147 | **6,8×** | 6,1× | 1.279 → 370 | **3,5×** | 4,7× |
| accidents | 0,15 | 131× | 52× | 59× | 7,5× | 2.070 → 227 | **9,1×** | 7,5× | 3.033 → 929 | **3,3×** | 3,2× |
| accidents | 0,1 | 128× | 55× | 68× | 5,9× | 5.497 → 861 | **6,4×** | 4,3× | 10.292 → 4.511 | **2,3×** | 2,2× |
| T10I4D100K | 0,0002 | 21× | 24× | 46× | 31× | 249 → 7,48 | **33×** | 28× | 269 → 27,7 | **9,7×** | 14× |
| T10I4D100K | 0,0001 | 22× | 25× | 50× | 29× | 394 → 13,0 | **30×** | 23× | 450 → 61,4 | **7,3×** | 8,0× |
| T10I4D100K | 0,00005 | 21× | 25× | 50× | 25× | 835 → 32,3 | **26×** | 16× | 1.194 → 261 | **4,6×** | 3,3× |
| T10I4D100K | 0,00003 | 22× | 26× | 51× | 12× | 1.707 → 135 | **13×** | 8,3× | 3.082 → 971 | **3,2×** | 2,2× |
| retail | 0,0002 | 13× | 21× | 36× | 20× | 154 → 6,65 | **23×** | 21× | 166 → 21,1 | **7,9×** | 14× |
| retail | 0,0001 | 13× | 20× | 38× | 19× | 245 → 11,5 | **21×** | 17× | 283 → 44,9 | **6,3×** | 7,6× |
| retail | 0,00005 | 14× | 21× | 38× | 17× | 568 → 31,5 | **18×** | 11× | 1.018 → 329 | **3,1×** | 2,3× |
| retail | 0,00003 | 14× | 23× | 42× | 7,5× | 3.222 → 422 | **7,6×** | 4,1× | 13.784 → 6.885 | **2,0×** | 1,3× |
| kosarak | 0,002 | 35× | 29× | 51× | 26× | 622 → 20,1 | **31×** | 28× | 649 → 52,3 | **12×** | 24× |
| kosarak | 0,001 | 36× | 31× | 75× | 44× | 1.548 → 33,1 | **47×** | 32× | 1.830 → 265 | **6,9×** | 6,4× |
| kosarak | 0,0009 | 39× | 31× | 76× | 40× | 2.305 → 54,3 | **42×** | 26× | 3.092 → 645 | **4,8×** | 4,0× |
| kosarak | 0,00085 | 35× | 30× | 77× | 20× | 6.059 → 294 | **21×** | 14× | 9.246 → 2.925 | **3,2×** | 2,9× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 3,8× | 17× | 131× | 17× |
| Pré-processamento | 3,1× | 23× | 55× | 15× |
| Construção | 0,9× | 39× | 77× | 14× |
| Mineração | 2,9× | 18× | 44× | 16× |
| **Núcleo** | 5,6× | 19× | 47× | 17× |
| Núcleo + transferências | 1,8× | 6,8× | 32× | 8,5× |
| **Total ponta a ponta** | 1,3× | 3,2× | 12× | 3,2× |
| Teto de Amdahl (núcleo = 0) | 1,2× | 2,6× | 24× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 40,502 | 114,713 |
| GPU estática | 46,523 | 107,466 |
| **GPU dinâmica (final)** | 3,154 | 65,394 |
| Speedup final | **13×** | **1,8×** |

Do total somado da GPU dinâmica, 0,03 s (0 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,45 | 0 % | 0 % | 5 % | 7 % | 87 % | 0 % | 709 ms |
| mushroom 0,03 | 0 % | 0 % | 1 % | 8 % | 91 % | 0 % | 2.500 ms |
| accidents 0,2 | 5 % | 1 % | 40 % | 4 % | 49 % | 2 % | 370 ms |
| T10I4D100K 0,0001 | 9 % | 0 % | 21 % | 7 % | 61 % | 2 % | 61,4 ms |
| retail 0,0001 | 13 % | 1 % | 26 % | 6 % | 52 % | 3 % | 44,9 ms |
| kosarak 0,001 | 8 % | 1 % | 12 % | 5 % | 73 % | 1 % | 265 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes reduzidos**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,9–10,0 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing na GPU (o paralelo na CPU já foi feito) | leitura | leitura continua a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes padrão

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes reduzidos | Suportes padrão |
| --- | ---: | ---: |
| Contagem de suporte | 17× | 18× |
| Pré-processamento | 15× | 12× |
| Construção da FP-tree | 14× | 6,0× |
| Mineração | 16× | 5,0× |
| Núcleo | 17× | 8,5× |
| Ponta a ponta | 3,2× | 2,9× |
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
| chess | 0,5 | 0,894 (0 %) | 0,046 (0 %) | 0,837 (0 %) | 1,11 (0 %) | 232 (41 %) | 330 (58 %) | 566 |
| chess | 0,45 | 0,905 (0 %) | 0,046 (0 %) | 0,790 (0 %) | 1,58 (0 %) | 485 (37 %) | 808 (62 %) | 1.296 |
| chess | 0,4 | 0,884 (0 %) | 0,046 (0 %) | 0,787 (0 %) | 1,59 (0 %) | 1.162 (36 %) | 1.997 (63 %) | 3.194 |
| chess | 0,35 | 0,896 (0 %) | 0,046 (0 %) | 0,725 (0 %) | 1,76 (0 %) | 2.440 (33 %) | 5.061 (67 %) | 7.500 |
| mushroom | 0,05 | 1,05 (0 %) | 0,075 (0 %) | 1,00 (0 %) | 2,38 (0 %) | 257 (20 %) | 1.033 (80 %) | 1.294 |
| mushroom | 0,03 | 1,06 (0 %) | 0,074 (0 %) | 1,03 (0 %) | 2,47 (0 %) | 817 (22 %) | 2.877 (78 %) | 3.697 |
| mushroom | 0,02 | 1,06 (0 %) | 0,074 (0 %) | 1,00 (0 %) | 2,45 (0 %) | 1.750 (20 %) | 7.015 (80 %) | 8.770 |
| mushroom | 0,01 | 1,06 (0 %) | 0,074 (0 %) | 0,997 (0 %) | 2,49 (0 %) | 6.541 (17 %) | 31.800 (83 %) | 38.360 |
| accidents | 0,3 | 18,0 (5 %) | 4,47 (1 %) | 68,0 (18 %) | 98,2 (27 %) | 148 (40 %) | 31,7 (9 %) | 368 |
| accidents | 0,2 | 17,5 (1 %) | 4,65 (0 %) | 82,7 (6 %) | 224 (17 %) | 689 (54 %) | 254 (20 %) | 1.279 |
| accidents | 0,15 | 18,4 (1 %) | 4,63 (0 %) | 91,5 (3 %) | 338 (11 %) | 1.635 (54 %) | 940 (31 %) | 3.033 |
| accidents | 0,1 | 17,5 (0 %) | 4,65 (0 %) | 95,3 (1 %) | 399 (4 %) | 4.999 (49 %) | 4.763 (46 %) | 10.292 |
| T10I4D100K | 0,0002 | 3,82 (1 %) | 0,401 (0 %) | 8,33 (3 %) | 52,1 (19 %) | 188 (70 %) | 15,8 (6 %) | 269 |
| T10I4D100K | 0,0001 | 3,90 (1 %) | 0,410 (0 %) | 8,52 (2 %) | 56,5 (13 %) | 328 (73 %) | 52,0 (12 %) | 450 |
| T10I4D100K | 0,00005 | 3,99 (0 %) | 0,412 (0 %) | 8,60 (1 %) | 56,4 (5 %) | 770 (64 %) | 356 (30 %) | 1.194 |
| T10I4D100K | 0,00003 | 3,84 (0 %) | 0,411 (0 %) | 8,53 (0 %) | 54,8 (2 %) | 1.643 (53 %) | 1.370 (44 %) | 3.082 |
| retail | 0,0002 | 3,77 (2 %) | 0,383 (0 %) | 8,24 (5 %) | 46,3 (28 %) | 99,3 (60 %) | 7,76 (5 %) | 166 |
| retail | 0,0001 | 3,81 (1 %) | 0,381 (0 %) | 8,14 (3 %) | 48,0 (17 %) | 189 (67 %) | 33,4 (12 %) | 283 |
| retail | 0,00005 | 3,93 (0 %) | 0,394 (0 %) | 8,53 (1 %) | 48,4 (5 %) | 511 (50 %) | 445 (44 %) | 1.018 |
| retail | 0,00003 | 3,77 (0 %) | 0,386 (0 %) | 8,81 (0 %) | 51,1 (0 %) | 3.162 (23 %) | 10.565 (77 %) | 13.784 |
| kosarak | 0,002 | 20,4 (3 %) | 4,02 (1 %) | 55,9 (9 %) | 185 (29 %) | 377 (58 %) | 6,66 (1 %) | 649 |
| kosarak | 0,001 | 20,4 (1 %) | 4,18 (0 %) | 66,0 (4 %) | 315 (17 %) | 1.163 (64 %) | 267 (15 %) | 1.830 |
| kosarak | 0,0009 | 20,9 (1 %) | 4,15 (0 %) | 67,1 (2 %) | 320 (10 %) | 1.913 (62 %) | 745 (24 %) | 3.092 |
| kosarak | 0,00085 | 20,6 (0 %) | 4,05 (0 %) | 67,2 (1 %) | 327 (4 %) | 5.661 (61 %) | 3.173 (34 %) | 9.246 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 15,7 k | 1,11 | 1,23 | 0,9× | 0,992 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0041 | 0,134 | 81 % | 4,7× |
| chess | 0,45 | 18,6 k | 1,58 | 1,25 | 1,3× | 1,01 | 0,016 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0049 | 0,132 | 81 % | 6,6× |
| chess | 0,4 | 20,0 k | 1,59 | 1,34 | 1,2× | 1,10 | 0,017 | 0,015 | 0,033 | 0,031 | 0,0052 | 0,0051 | 0,139 | 82 % | 6,5× |
| chess | 0,35 | 26,0 k | 1,76 | 1,36 | 1,3× | 1,11 | 0,018 | 0,015 | 0,034 | 0,031 | 0,0052 | 0,0051 | 0,139 | 82 % | 7,1× |
| mushroom | 0,05 | 22,3 k | 2,38 | 1,89 | 1,3× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0050 | 0,137 | 87 % | 9,9× |
| mushroom | 0,03 | 25,3 k | 2,47 | 2,02 | 1,2× | 1,78 | 0,015 | 0,015 | 0,031 | 0,032 | 0,0052 | 0,0051 | 0,143 | 88 % | 10,0× |
| mushroom | 0,02 | 26,1 k | 2,45 | 2,03 | 1,2× | 1,79 | 0,015 | 0,015 | 0,031 | 0,031 | 0,0051 | 0,0051 | 0,142 | 88 % | 10,0× |
| mushroom | 0,01 | 26,6 k | 2,49 | 2,04 | 1,2× | 1,79 | 0,015 | 0,015 | 0,031 | 0,032 | 0,0057 | 0,0049 | 0,144 | 88 % | 10× |
| accidents | 0,3 | 528,0 k | 98,2 | 5,07 | 19× | 4,66 | 0,059 | 0,018 | 0,059 | 0,076 | 0,014 | 0,012 | 0,163 | 92 % | 244× |
| accidents | 0,2 | 1,59 M | 224 | 5,46 | 41× | 4,90 | 0,079 | 0,018 | 0,127 | 0,075 | 0,032 | 0,028 | 0,198 | 90 % | 401× |
| accidents | 0,15 | 2,27 M | 338 | 5,68 | 60× | 5,00 | 0,089 | 0,018 | 0,192 | 0,074 | 0,043 | 0,037 | 0,232 | 88 % | 496× |
| accidents | 0,1 | 2,87 M | 399 | 5,86 | 68× | 5,05 | 0,094 | 0,018 | 0,248 | 0,074 | 0,054 | 0,045 | 0,277 | 86 % | 493× |
| T10I4D100K | 0,0002 | 714,6 k | 52,1 | 1,14 | 46× | 0,716 | 0,015 | 0,016 | 0,078 | 0,044 | 0,016 | 0,015 | 0,239 | 63 % | 123× |
| T10I4D100K | 0,0001 | 714,7 k | 56,5 | 1,14 | 50× | 0,716 | 0,015 | 0,016 | 0,079 | 0,044 | 0,016 | 0,015 | 0,235 | 63 % | 133× |
| T10I4D100K | 0,00005 | 714,7 k | 56,4 | 1,14 | 49× | 0,715 | 0,015 | 0,016 | 0,079 | 0,045 | 0,016 | 0,015 | 0,238 | 63 % | 133× |
| T10I4D100K | 0,00003 | 714,7 k | 54,8 | 1,08 | 51× | 0,666 | 0,014 | 0,016 | 0,075 | 0,043 | 0,015 | 0,014 | 0,232 | 62 % | 134× |
| retail | 0,0002 | 625,6 k | 46,3 | 1,28 | 36× | 0,855 | 0,014 | 0,017 | 0,079 | 0,045 | 0,015 | 0,013 | 0,237 | 67 % | 110× |
| retail | 0,0001 | 653,2 k | 48,0 | 1,28 | 38× | 0,856 | 0,015 | 0,016 | 0,082 | 0,044 | 0,015 | 0,014 | 0,232 | 67 % | 114× |
| retail | 0,00005 | 666,2 k | 48,4 | 1,20 | 40× | 0,794 | 0,014 | 0,016 | 0,079 | 0,042 | 0,014 | 0,013 | 0,232 | 66 % | 118× |
| retail | 0,00003 | 672,7 k | 51,1 | 1,29 | 40× | 0,860 | 0,015 | 0,016 | 0,084 | 0,044 | 0,016 | 0,014 | 0,241 | 67 % | 119× |
| kosarak | 0,002 | 1,99 M | 185 | 3,68 | 50× | 2,85 | 0,025 | 0,019 | 0,241 | 0,171 | 0,056 | 0,048 | 0,247 | 77 % | 223× |
| kosarak | 0,001 | 2,90 M | 315 | 4,19 | 75× | 3,03 | 0,025 | 0,020 | 0,411 | 0,174 | 0,093 | 0,097 | 0,351 | 72 % | 270× |
| kosarak | 0,0009 | 3,02 M | 320 | 4,18 | 76× | 2,97 | 0,026 | 0,020 | 0,427 | 0,175 | 0,097 | 0,103 | 0,359 | 71 % | 265× |
| kosarak | 0,00085 | 3,08 M | 327 | 4,52 | 72× | 3,25 | 0,027 | 0,020 | 0,458 | 0,179 | 0,100 | 0,111 | 0,376 | 72 % | 257× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 232 | 459 | 0,5× | 17,3 | 13× | 27× | 1 | 1 | 5,4 | 1,09 | 4.190 |
| chess | 0,45 | 2,83 M | 485 | 881 | 0,6× | 33,7 | 14× | 26× | 1 | 1 | 5,2 | 1,06 | 8.594 |
| chess | 0,4 | 6,44 M | 1.162 | 2.841 | 0,4× | 133 | 8,7× | 21× | 2 | 2 | 4,0 | 1,02 | 35.632 |
| chess | 0,35 | 15,11 M | 2.440 | 6.074 | 0,4× | 281 | 8,7× | 22× | 2 | 2 | 4,4 | 1,01 | 76.406 |
| mushroom | 0,05 | 3,76 M | 257 | 239 | 1,1× | 22,3 | 12× | 11× | 2 | 2 | 10,7 | 2,80 | 5.066 |
| mushroom | 0,03 | 9,99 M | 817 | 374 | 2,2× | 28,1 | 29× | 13× | 2 | 2 | 8,1 | 1,66 | 10.276 |
| mushroom | 0,02 | 22,56 M | 1.750 | 979 | 1,8× | 41,8 | 42× | 23× | 2 | 2 | 10,8 | 1,11 | 21.104 |
| mushroom | 0,01 | 90,75 M | 6.541 | 5.971 | 1,1× | 229 | 29× | 26× | 2 (lotes) | 2 (lotes) | 7,9 | 4,78 | 67.780 |
| accidents | 0,3 | 149,5 k | 148 | 97,0 | 1,5× | 50,5 | 2,9× | 1,9× | 1 | 1 | 3,4 | 10,41 | 2.917 |
| accidents | 0,2 | 889,9 k | 689 | 536 | 1,3× | 140 | 4,9× | 3,8× | 1 | 1 | 5,6 | 5,02 | 15.754 |
| accidents | 0,15 | 2,68 M | 1.635 | 1.074 | 1,5× | 219 | 7,5× | 4,9× | 1 | 1 | 5,2 | 3,16 | 44.497 |
| accidents | 0,1 | 10,69 M | 4.999 | 9.510 | 0,5× | 853 | 5,9× | 11× | 2 | 2 | 8,5 | 1,47 | 308.920 |
| T10I4D100K | 0,0002 | 129,9 k | 188 | 5,98 | 31× | 5,98 | 31× | 1,0× | 1 | 1 | 4,8 | 1,51 | 4.297 |
| T10I4D100K | 0,0001 | 411,4 k | 328 | 16,1 | 20× | 11,5 | 29× | 1,4× | 1 | 1 | 6,5 | 1,26 | 9.759 |
| T10I4D100K | 0,00005 | 1,92 M | 770 | 53,3 | 14× | 30,8 | 25× | 1,7× | 1 | 1 | 6,2 | 1,05 | 24.483 |
| T10I4D100K | 0,00003 | 6,17 M | 1.643 | 283 | 5,8× | 133 | 12× | 2,1× | 2 | 2 | 7,3 | 1,02 | 82.196 |
| retail | 0,0002 | 67,2 k | 99,3 | 3,84 | 26× | 4,94 | 20× | 0,8× | 1 | 1 | 22,8 | 1,27 | 3.909 |
| retail | 0,0001 | 240,9 k | 189 | 30,6 | 6,2× | 9,78 | 19× | 3,1× | 1 | 1 | 209,8 | 1,30 | 5.690 |
| retail | 0,00005 | 1,51 M | 511 | 401 | 1,3× | 29,8 | 17× | 13× | 1 | 1 | 1.019,2 | 1,36 | 9.041 |
| retail | 0,00003 | 20,65 M | 3.162 | 5.642 | 0,6× | 420 | 7,5× | 13× | 2 | 2 | 1.640,8 | 2,31 | 32.156 |
| kosarak | 0,002 | 39,5 k | 377 | 37,9 | 9,9× | 14,3 | 26× | 2,6× | 1 | 1 | 16,5 | 1,63 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.163 | 522 | 2,2× | 26,6 | 44× | 20× | 1 | 1 | 134,5 | 1,01 | 21.462 |
| kosarak | 0,0009 | 1,79 M | 1.913 | 931 | 2,1× | 47,8 | 40× | 19× | 1 | 1 | 137,1 | 1,00 | 58.292 |
| kosarak | 0,00085 | 6,46 M | 5.661 | 9.479 | 0,6× | 288 | 20× | 33× | 2 | 2 | 222,1 | 1,00 | 537.648 |
