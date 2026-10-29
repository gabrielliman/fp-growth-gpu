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

Na tabela, **speedup = tempo do sequencial / tempo da versão final em GPU** (mineração dinâmica, `grain` 64). Faixa e média geométrica sobre as 24 configurações (6 datasets × 4 suportes).

| Fase | Ideia final | Speedup mín. | Speedup mediano | Speedup máx. | Média geométrica |
| --- | --- | ---: | ---: | ---: | ---: |
| Contagem de suporte | histograma por bloco em memória compartilhada | 3,8× | 17× | 131× | 18× |
| Pré-processamento | scans + ordenação segmentada | 3,2× | 23× | 55× | 15× |
| Construção da FP-tree | ordenação + LCP + scan + sparse table | 0,9× | 41× | 78× | 14× |
| Mineração | fila global dinâmica + blocos persistentes | 3,1× | 19× | 45× | 16× |
| **Núcleo** (as 4 fases acima) | — | **5,9×** | **20×** | **47×** | **17×** |
| Núcleo + transferências | — | 5,3× | 9,8× | 34× | 12× |
| **Ponta a ponta** (com leitura e escrita) | — | **4,3×** | **13×** | **25×** | **12×** |

Somando as 24 configurações: o núcleo do algoritmo cai de **40,72 s para 3,09 s (13×)**, e o tempo total cai de **71,45 s para 5,86 s (12×)**.

Leituras principais:

- **Com os suportes reduzidos, todas as configurações têm trabalho de sobra.** A mineração sequencial leva de 100 ms a 6.524 ms e o tempo total sequencial de 169 ms a 17.863 ms.
- **Construção:** ganha 19×–78× nas árvores com 100 mil nós ou mais (16 configurações) e perde (0,9×–0,9×) nas 1 configurações de chess e mushroom, cujas árvores têm até 15,7 k nós.
- **Mineração:** a dinâmica é mais rápida que a CPU em 24 das 24 configurações. A fila dinâmica só faz diferença onde há carga grande e desigual: até 33× sobre a estática; nas configurações leves fica empatada ou um pouco atrás (em 1 delas).
- **Custo fixo corrigido:** na primeira rodada, a preparação da mineração (reserva e zeragem de 6–9 GB de arenas e pool) ficava fora do cronômetro de qualquer etapa e custava dezenas de ms por execução. A memória deixou de ser zerada e a preparação passou a ser medida dentro da mineração: agora custa 0,9–9,6 ms (seção 11).
- **Ponta a ponta:** 4,3×–25×. A GPU é mais rápida que o sequencial em todas as configurações.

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

**Inicialização da GPU.** Criação do contexto, carregamento dos kernels (`CUDA_MODULE_LOADING=EAGER`) e do memory pool custam 134–196 ms por processo. São medidos à parte (`inicializacao_gpu`) e ficam **fora do total**, como custo único de processo; um serviço que minera várias vezes os pagaria uma vez só. Com o carregamento preguiçoso padrão do CUDA 12, ~3 ms desse custo caíam dentro das etapas, no primeiro lançamento de cada kernel.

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
| chess (0,45) | 0,828 (0 %) | 0,046 (0 %) | 0,795 (0 %) | 1,57 (0 %) | 481 (59 %) | 334 (41 %) | 818 |
| mushroom (0,03) | 1,00 (0 %) | 0,074 (0 %) | 1,05 (0 %) | 2,42 (0 %) | 813 (43 %) | 1.068 (57 %) | 1.887 |
| accidents (0,2) | 17,1 (2 %) | 4,68 (0 %) | 84,4 (7 %) | 225 (20 %) | 692 (61 %) | 106 (9 %) | 1.130 |
| T10I4D100K (0,0001) | 3,90 (1 %) | 0,407 (0 %) | 8,56 (2 %) | 53,3 (13 %) | 332 (78 %) | 25,1 (6 %) | 423 |
| retail (0,0001) | 3,89 (1 %) | 0,393 (0 %) | 8,48 (3 %) | 49,2 (18 %) | 190 (70 %) | 18,0 (7 %) | 270 |
| kosarak (0,001) | 20,3 (1 %) | 4,23 (0 %) | 66,3 (4 %) | 317 (19 %) | 1.150 (69 %) | 102 (6 %) | 1.660 |

No conjunto inteiro (apêndice A):

- **Mineração:** 35 %–78 % do total.
- **Construção:** 0 %–29 %; pesa mais nos esparsos (T10I4D100K chega perto de metade do tempo).
- **Leitura:** 0 %–5 %; com saídas pequenas, a leitura passa a ser uma fatia grande do tempo nos datasets grandes (accidents em suporte alto, kosarak).
- **Escrita:** 1 %–64 %; só domina chess e mushroom nos suportes mais baixos.

---

## 4. Fase 1 — Leitura (CPU)

**Implementação original.** O arquivo inteiro é lido de uma vez (`fread`) e convertido em CSR por um único laço que acumula dígitos e fecha uma transação a cada `\n`. Itens repetidos dentro de uma transação são removidos. Código em `src/common/fimi.cpp`.

**Tempo:** 0,809–0,998 ms em chess e mushroom, 3,93–3,89 ms em T10I4D100K e retail, 17 ms em accidents e 20 ms em kosarak.

**Melhoria implementada: parsing paralelo** (etapa 3.1 do plano, `NOTES.md`). O arquivo é mapeado com `mmap` e dividido em pedaços de pelo menos 1 MB, um por thread; cada thread converte as linhas que começam no seu pedaço, e as partes são concatenadas em paralelo a partir de uma soma de prefixos dos tamanhos. Os vetores grandes não são zerados (alocador sem inicialização, com *huge pages*). É a mesma leitura em todas as nossas implementações (o Borgelt tem a sua). A saída é idêntica à da leitura sequencial, conferida em `tests` e por `fpg_read --check`. Leitura isolada, sequencial → 24 threads (`results/micro/leitura_threads.csv`): 7,6× em kosarak e 4,5× em accidents, mas só 1,1–1,9× nas bases de poucos MB, que têm poucos pedaços.

**Atenção:** as medições deste conjunto são anteriores à leitura paralela.

A leitura ainda chega a 5 % do tempo sequencial e a uma fração maior do tempo da GPU (seção 14). Próxima opção: parsing na GPU com um scan sobre os separadores.

---

## 5. Fase 2 — Contagem de suporte

### 5.1 Implementação original

Um vetor de contadores do tamanho do maior id e um laço sobre todos os itens: `++sup[x]`. É o melhor caso possível para a CPU: acesso sequencial e o vetor cabe no cache.

**Tempo original:** 0,046 ms (chess) a 4,65 ms (accidents). Independe do suporte e é sempre menos de 1 % do total.

### 5.2 Ideia 1 — `atomicAdd` global (kernel v1)

Uma thread por ocorrência executa `atomicAdd(&support[items[p]], 1)` na memória global. É a tradução direta do laço sequencial; os atômicos são resolvidos no L2, um por endereço de cada vez.

### 5.3 Ideia 2 — Histograma privado por bloco em memória compartilhada (kernel v2)

Cada bloco de 256 threads mantém um histograma de 12.288 contadores (48 KB) em memória compartilhada e, no fim, soma no vetor global um `atomicAdd` por contador não nulo. Se há mais ids que contadores, `gridDim.y` divide os ids em faixas e cada bloco relê a base (retail 2 faixas, kosarak 4). No máximo 4 blocos por SM.

**Desempenho** (kernel isolado, média de 50 lançamentos; independe do suporte):

| Dataset | Ocorrências | Sequencial (ms) | v1 (ms) | v2 (ms) | v2 vs. v1 | v2 vs. seq |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 118,3 k | 0,046 | 0,026 | 0,012 | 2,1× | 3,8× |
| mushroom | 186,9 k | 0,074 | 0,044 | 0,012 | 3,6× | 6,1× |
| accidents | 11,50 M | 4,65 | 1,89 | 0,036 | 53× | 129× |
| T10I4D100K | 1,01 M | 0,408 | 0,169 | 0,016 | 11× | 26× |
| retail | 908,6 k | 0,391 | 0,087 | 0,022 | 3,9× | 17× |
| kosarak | 8,02 M | 4,28 | 1,08 | 0,173 | 6,2× | 25× |

O maior ganho está onde a contenção era o problema (accidents). Estes números são os mesmos do relatório original, porque a contagem não depende do suporte.

### 5.4 Resultado da fase dentro do pipeline

Dentro do programa, a fase de contagem na GPU mede 0,011–0,117 ms, muito mais que o kernel, e o speedup da fase vai de 3,8× a 131× (média geométrica 18×). O custo extra é fixo (alocação do vetor e, provavelmente, carregamento preguiçoso do módulo CUDA no primeiro lançamento; **não medido isoladamente**). A fase vale menos de 1 % do tempo.

---

## 6. Fase 3 — Pré-processamento

### 6.1 Implementação original

Tabela de ranks (suporte decrescente, id crescente), filtragem e troca de id por rank, `std::sort` por transação e descarte das transações vazias.

### 6.2 Ideia — tudo como primitivas paralelas

`copy_if` + `thrust::sort` para os ranks; um kernel com uma thread por ocorrência para filtrar e remapear; `exclusive_scan` das flags; `cub::DeviceSegmentedReduce::Sum` para os novos tamanhos; *scatter*; `copy_if` + `inclusive_scan` para descartar as vazias; `cub::DeviceSegmentedSort::SortKeys` para ordenar cada transação. O trabalho é dividido por ocorrência, não por transação.

**Desempenho** (maior / menor suporte):

| Dataset | minsup | Sequencial (ms) | GPU (ms) | Speedup |
| --- | --- | ---: | ---: | ---: |
| chess | 0,5 / 0,35 | 0,844 / 0,732 | 0,231 / 0,231 | 3,6× / 3,2× |
| mushroom | 0,05 / 0,01 | 1,05 / 1,03 | 0,232 / 0,229 | 4,5× / 4,5× |
| accidents | 0,3 / 0,1 | 68,9 / 96,9 | 1,68 / 1,75 | 41× / 55× |
| T10I4D100K | 0,0002 / 0,00003 | 8,35 / 8,65 | 0,355 / 0,331 | 24× / 26× |
| retail | 0,0002 / 0,00003 | 8,42 / 8,82 | 0,393 / 0,388 | 21× / 23× |
| kosarak | 0,002 / 0,00085 | 55,9 / 68,8 | 1,96 / 2,20 | 29× / 31× |

Faixa: 3,2×–55×. Com suporte alto sobram poucos itens frequentes e a versão sequencial fica barata, então a GPU (dominada por ~10 chamadas de biblioteca com alocação e lançamento) ganha menos ou empata. O tráfego obrigatório em kosarak é de ~0,2 ms; a GPU leva ~2,5 ms.

---

## 7. Transferência CPU → GPU (H2D)

Dois `cudaMemcpy` (items e offsets) a partir de memória *pageable*.

| Dataset | Bytes | Tempo (ms) | Banda efetiva |
| --- | ---: | ---: | ---: |
| chess | 0,5 MB | 0,089 | 5,5 GB/s |
| mushroom | 0,8 MB | 0,117 | 6,7 GB/s |
| accidents | 47,4 MB | 2,46 | 19,2 GB/s |
| T10I4D100K | 4,4 MB | 0,283 | 15,7 GB/s |
| retail | 4,0 MB | 0,264 | 15,1 GB/s |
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
| chess | 0,5 | 15,7 k | 1,08 | 1,23 | 0,9× | 0,991 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0050 | 0,134 | 81 % | 4,5× |
| chess | 0,35 | 26,0 k | 1,65 | 1,27 | 1,3× | 1,04 | 0,017 | 0,015 | 0,033 | 0,030 | 0,0050 | 0,0050 | 0,135 | 81 % | 6,9× |
| mushroom | 0,05 | 22,3 k | 2,36 | 1,89 | 1,3× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,139 | 87 % | 9,9× |
| mushroom | 0,01 | 26,6 k | 2,34 | 1,91 | 1,2× | 1,67 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,138 | 88 % | 9,8× |
| accidents | 0,3 | 528,0 k | 96,6 | 5,06 | 19× | 4,66 | 0,060 | 0,018 | 0,058 | 0,077 | 0,014 | 0,012 | 0,165 | 92 % | 241× |
| accidents | 0,1 | 2,87 M | 399 | 5,89 | 68× | 5,08 | 0,095 | 0,018 | 0,252 | 0,074 | 0,054 | 0,045 | 0,278 | 86 % | 488× |
| T10I4D100K | 0,0002 | 714,6 k | 53,3 | 1,15 | 46× | 0,721 | 0,015 | 0,017 | 0,078 | 0,044 | 0,016 | 0,015 | 0,241 | 63 % | 125× |
| T10I4D100K | 0,00003 | 714,7 k | 54,3 | 1,07 | 51× | 0,665 | 0,014 | 0,015 | 0,074 | 0,043 | 0,015 | 0,014 | 0,229 | 62 % | 134× |
| retail | 0,0002 | 625,6 k | 48,5 | 1,28 | 38× | 0,855 | 0,014 | 0,017 | 0,079 | 0,044 | 0,015 | 0,014 | 0,239 | 67 % | 114× |
| retail | 0,00003 | 672,7 k | 51,6 | 1,21 | 43× | 0,796 | 0,014 | 0,015 | 0,079 | 0,042 | 0,015 | 0,013 | 0,231 | 66 % | 125× |
| kosarak | 0,002 | 1,99 M | 185 | 3,88 | 48× | 3,06 | 0,026 | 0,020 | 0,239 | 0,177 | 0,057 | 0,050 | 0,256 | 79 % | 223× |
| kosarak | 0,00085 | 3,08 M | 331 | 4,22 | 78× | 3,02 | 0,026 | 0,020 | 0,409 | 0,176 | 0,097 | 0,107 | 0,362 | 72 % | 275× |

**Leitura.**

- **Árvores com 100 mil nós ou mais** (16 configurações): 19×–78× mais rápida que a inserção sequencial, crescendo com o tamanho da árvore (kosarak vai de 48× com 1,99 M nós a 78× com 3,08 M).
- **Árvores pequenas** (abaixo de 100 mil nós, 8 configurações): 0,9×–1,3×. A GPU perde em 1 delas (chess 0,5): a construção sequencial leva 1,08–1,08 ms, menos que o custo fixo da ordenação na GPU (~2–3 ms).
- **A ordenação lexicográfica domina**: 62 %–92 % do tempo da fase. Sem ela, o resto seria 4,5×–503× mais rápido que o sequencial.
- **Pais e contadores** custam no máximo 0,107 ms mesmo com 3,08 M nós.

**Ganho ainda possível com uma ordenação melhor.** Com a ordenação no tempo de um radix sort de 64 bits do mesmo número de chaves (medido), a construção chegaria a até 390× sobre o sequencial (accidents 0,1), e a GPU passaria a ganhar em 1 das 1 configurações em que hoje perde.

---

## 9. Fase 5 — Mineração

### 9.1 Implementação original

Recursão clássica com atalho de caminho único; as árvores condicionais mantêm a ordem global de ranks. **Tempo original:** 100 ms a 6.524 ms.

### 9.2 Ideia 1 — Mineração estática: um bloco de threads por item

Um bloco de 256 threads por item frequente resolve toda a recursão do item com pilha explícita, arena de duas pontas, construção condicional em bloco (as mesmas funções da construção global), merge sort de bloco, histograma em shared, atalho de caminho único analítico, saída em passada única otimista e tratamento de estouro por projeção na GPU. (Tabela de mecanismos e motivos: seção 9.2 de `relatorio_fases.md`.)

**Desempenho:**

| Dataset | minsup | Itemsets | Seq. (ms) | Estática (ms) | Estática vs. seq. | Bloco mais lento / média |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 236 | 459 | **0,5×** | 5,4 |
| chess | 0,35 | 15,11 M | 2.484 | 6.061 | **0,4×** | 4,4 |
| mushroom | 0,05 | 3,76 M | 257 | 239 | 1,1× | 10,7 |
| mushroom | 0,01 | 90,75 M | 6.524 | 5.987 | 1,1× | 7,9 |
| accidents | 0,3 | 149,5 k | 149 | 97,0 | 1,5× | 3,4 |
| accidents | 0,1 | 10,69 M | 5.022 | 9.518 | **0,5×** | 8,5 |
| T10I4D100K | 0,0002 | 129,9 k | 191 | 6,00 | 32× | 4,8 |
| T10I4D100K | 0,00003 | 6,17 M | 1.657 | 284 | 5,8× | 7,3 |
| retail | 0,0002 | 67,2 k | 100 | 3,80 | 26× | 22,5 |
| retail | 0,00003 | 20,65 M | 3.205 | 5.636 | **0,6×** | 1.650,0 |
| kosarak | 0,002 | 39,5 k | 370 | 40,0 | 9,2× | 16,5 |
| kosarak | 0,00085 | 6,46 M | 5.729 | 9.420 | **0,6×** | 221,9 |

A estática é **mais lenta que a CPU em 7 das 24 configurações** (chess 0,5, chess 0,45, chess 0,4, chess 0,35, accidents 0,1, retail 0,00003, kosarak 0,00085), todas de datasets densos, onde há poucos itens (poucos blocos) e, nos suportes altos, pouquíssimo trabalho. Nos esparsos ela ganha de 0,6× a 32×, porque há centenas de itens com carga parecida; o pior caso é kosarak 0,00085, em que um único item domina o kernel (razão bloco mais lento / média de 222).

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
| chess | 0,5 | 236 | 459 | 16,4 | 14× | 28× | 5,4 → 1,09 | 4.190 |
| chess | 0,35 | 2.484 | 6.061 | 270 | 9,2× | 22× | 4,4 → 1,01 | 76.406 |
| mushroom | 0,05 | 257 | 239 | 22,0 | 12× | 11× | 10,7 → 2,77 | 5.066 |
| mushroom | 0,01 | 6.524 | 5.987 | 222 | 29× | 27× | 7,9 → 4,93 | 67.780 |
| accidents | 0,3 | 149 | 97,0 | 47,2 | 3,1× | 2,1× | 3,4 → 9,97 | 2.917 |
| accidents | 0,1 | 5.022 | 9.518 | 847 | 5,9× | 11× | 8,5 → 1,45 | 308.923 |
| T10I4D100K | 0,0002 | 191 | 6,00 | 5,95 | 32× | 1,0× | 4,8 → 1,51 | 4.297 |
| T10I4D100K | 0,00003 | 1.657 | 284 | 133 | 12× | 2,1× | 7,3 → 1,03 | 82.196 |
| retail | 0,0002 | 100 | 3,80 | 5,00 | 20× | 0,8× | 22,5 → 1,27 | 3.909 |
| retail | 0,00003 | 3.205 | 5.636 | 418 | 7,7× | 13× | 1.650,0 → 2,32 | 32.156 |
| kosarak | 0,002 | 370 | 40,0 | 14,4 | 26× | 2,8× | 16,5 → 1,59 | 1.262 |
| kosarak | 0,00085 | 5.729 | 9.420 | 287 | 20× | 33× | 221,9 → 1,00 | 537.648 |

Resumo: a dinâmica é mais rápida que a CPU em 24 das 24 configurações (3,1×–45×, média geométrica 16×) e 0,8×–33× em relação à estática.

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
| mushroom | 0,03 | 359 | 20,5 | **19,1** | 28,5 | 124 | 179 | 296 | 19× | 1,5× |
| accidents | 0,2 | 536 | 144 | 140 | 140 | **137** | 138 | 156 | 3,9× | 1,0× |
| T10I4D100K | 0,0001 | 16,2 | 12,0 | **11,2** | 11,5 | 11,7 | 11,9 | 14,6 | 1,4× | 1,0× |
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
- **Preparação:** mesmo dimensionada pela necessidade, ainda custa 0,9–9,6 ms por execução (estimativa, reserva de arenas e pool e liberação no fim).

---

## 10. Fase 6 — Retorno (D2H) e escrita da saída

**Escrita** (idêntica em todas as implementações, em uma thread): tradução rank → id, ordenação dos itens de cada itemset, formatação de todas as linhas num único buffer de texto (conversão de inteiros própria, sem `snprintf`) e ordenação das linhas por uma chave de 8 bytes, comparando o resto da linha só nos empates. Uma versão anterior criava um `std::string` por linha (~80 bytes por itemset) e era 1,5–2× mais lenta; a saída é a mesma, byte a byte.

**D2H** (só na GPU): a saída da mineração é compactada no dispositivo (scan dos tamanhos + gather) e copiada direto para o vetor de itemsets do host, em três cópias. Antes, os buffers eram copiados e montados itemset por itemset no host.

| Dataset | minsup | Itemsets | D2H, GPU (ms) | Escrita, seq. (ms) | Escrita, GPU (ms) |
| --- | --- | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 96,9 | 2.074 | 79,8 |
| mushroom | 0,01 | 90,75 M | 597 | 11.359 | 468 |
| accidents | 0,1 | 10,69 M | 75,6 | 2.454 | 58,1 |
| T10I4D100K | 0,00003 | 6,17 M | 23,2 | 625 | 21,1 |
| retail | 0,00003 | 20,65 M | 162 | 5.834 | 127 |
| kosarak | 0,00085 | 6,46 M | 57,4 | 1.426 | 47,9 |

Com os suportes reduzidos, a maior saída tem 90,75 M itemsets, e a escrita domina chess e mushroom nos menores suportes (mushroom 0,01: 11.359 de 17.863 ms no sequencial).

---

## 11. Custo fixo fora das etapas medidas (corrigido)

Na primeira rodada com a versão anterior apareceu um custo que o relatório original não mostrava: na GPU, a soma das etapas medidas era bem menor que o tempo total.

**De onde vinha.** A preparação da mineração reservava as arenas dos blocos (até 35 % da memória livre, 6 GB) e, na dinâmica, o pool (até 15 %, 3 GB) com `thrust::device_vector::resize`, que **zera** toda a memória, e esse trecho ficava fora do cronômetro da etapa "mineração", que media só os kernels. A memória não precisa ser zerada: a arena é sempre escrita antes de ser lida.

**Correção.** Arenas e pool passaram a ser reservados com `cudaMalloc` sem inicialização, e a reserva e a liberação entram na etapa de mineração, como a subetapa `mineracao_preparacao`. Todos os números deste relatório já são da versão corrigida.

| Dataset | minsup | Total dinâmica antes (ms) | Fora das etapas antes (ms) | Total dinâmica depois (ms) | Preparação, agora medida (ms) | Fora das etapas depois (ms) |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 867 | 21,0 | 34,1 | 1,59 | 1,03 |
| chess | 0,35 | 12.227 | 58,0 | 453 | 1,62 | 3,37 |
| mushroom | 0,05 | 2.240 | 32,0 | 67,5 | 1,05 | 2,00 |
| mushroom | 0,01 | 81.893 | 331 | 1.296 | 1,08 | 6,25 |
| accidents | 0,3 | 313 | 24,9 | 81,8 | 7,29 | 1,05 |
| accidents | 0,1 | 11.882 | 93,7 | 1.016 | 9,65 | 6,23 |
| T10I4D100K | 0,0002 | 101 | 24,5 | 19,1 | 1,15 | 0,859 |
| T10I4D100K | 0,00003 | 3.479 | 37,3 | 187 | 1,30 | 1,69 |
| retail | 0,0002 | 74,3 | 26,6 | 17,7 | 2,15 | 0,907 |
| retail | 0,00003 | 16.602 | 108 | 718 | 3,86 | 4,19 |
| kosarak | 0,002 | 227 | 24,3 | 47,8 | 5,97 | 1,06 |
| kosarak | 0,00085 | 5.452 | 54,2 | 424 | 6,01 | 2,60 |

Antes, 21–331 ms por execução da dinâmica ficavam fora de qualquer etapa. Agora a preparação custa 0,9–9,6 ms (só a reserva e a liberação da memória) e está dentro da mineração; o que sobra fora das etapas é -0,0–6,3 ms. O tempo total da dinâmica caiu até 80.596 ms por execução (mediana 1.681 ms; nas execuções longas a diferença fica dentro do ruído), e o número de configurações em que a GPU perde ponta a ponta foi de 4 para 0.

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
| chess | 0,5 | 238 | 17,9 | 372 | 305 | FP dinâmica | 17× |
| chess | 0,45 | 483 | 34,7 | 987 | 592 | FP dinâmica | 17× |
| chess | 0,4 | 1.169 | 126 | 3.635 | 1.286 | FP dinâmica | 10× |
| chess | 0,35 | 2.486 | 272 | 12.731 | 3.217 | FP dinâmica | 12× |
| mushroom | 0,05 | 260 | 24,2 | 1.266 | 727 | FP dinâmica | 30× |
| mushroom | 0,03 | 816 | 31,0 | 6.208 | 2.282 | FP dinâmica | 74× |
| mushroom | 0,02 | 1.745 | 41,3 | 18.472 | 5.093 | FP dinâmica | 123× |
| mushroom | 0,01 | 6.527 | 224 | 93.401 | 20.144 | FP dinâmica | 90× |
| accidents | 0,3 | 319 | 54,0 | 114 | 116 | FP dinâmica | 2,1× |
| accidents | 0,2 | 1.006 | 142 | 371 | 319 | FP dinâmica | 2,3× |
| accidents | 0,15 | 2.097 | 212 | 1.154 | 822 | FP dinâmica | 3,9× |
| accidents | 0,1 | 5.523 | 855 | 8.497 | 3.128 | FP dinâmica | 3,7× |
| T10I4D100K | 0,0002 | 253 | 7,47 | 268 | 139 | FP dinâmica | 19× |
| T10I4D100K | 0,0001 | 394 | 12,9 | 730 | 512 | FP dinâmica | 40× |
| T10I4D100K | 0,00005 | 845 | 32,2 | 2.508 | 2.606 | FP dinâmica | 78× |
| T10I4D100K | 0,00003 | 1.720 | 135 | 10.047 | 8.769 | FP dinâmica | 65× |
| retail | 0,0002 | 158 | 6,71 | 1.088 | 646 | FP dinâmica | 96× |
| retail | 0,0001 | 248 | 11,5 | 3.023 | 1.313 | FP dinâmica | 114× |
| retail | 0,00005 | 572 | 29,5 | 7.111 | 2.480 | FP dinâmica | 84× |
| retail | 0,00003 | 3.266 | 420 | 40.697 | 8.305 | FP dinâmica | 20× |
| kosarak | 0,002 | 615 | 20,1 | 121 | 158 | FP dinâmica | 6,0× |
| kosarak | 0,001 | 1.538 | 33,1 | 533 | 841 | FP dinâmica | 16× |
| kosarak | 0,0009 | 2.311 | 53,5 | 948 | 1.498 | FP dinâmica | 18× |
| kosarak | 0,00085 | 6.133 | 294 | 3.701 | 4.607 | FP dinâmica | 13× |

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | FP dinâmica | Apriori GPU | Eclat GPU | Mais rápido |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| chess | 0,5 | 374 | 34,1 | 546 | 490 | FP dinâmica |
| chess | 0,45 | 818 | 67,3 | 1.450 | 1.081 | FP dinâmica |
| chess | 0,4 | 1.969 | 201 | 4.781 | 2.474 | FP dinâmica |
| chess | 0,35 | 4.561 | 453 | 15.875 | 6.041 | FP dinâmica |
| mushroom | 0,05 | 646 | 67,5 | 1.919 | 1.362 | FP dinâmica |
| mushroom | 0,03 | 1.887 | 144 | 8.141 | 4.081 | FP dinâmica |
| mushroom | 0,02 | 4.306 | 297 | 23.010 | 9.612 | FP dinâmica |
| mushroom | 0,01 | 17.863 | 1.296 | 113.855 | 39.413 | FP dinâmica |
| accidents | 0,3 | 354 | 81,8 | 149 | 152 | FP dinâmica |
| accidents | 0,2 | 1.130 | 183 | 489 | 449 | FP dinâmica |
| accidents | 0,15 | 2.581 | 263 | 1.601 | 1.367 | FP dinâmica |
| accidents | 0,1 | 8.017 | 1.016 | 10.351 | 5.519 | FP dinâmica |
| T10I4D100K | 0,0002 | 270 | 19,1 | 288 | 158 | FP dinâmica |
| T10I4D100K | 0,0001 | 423 | 27,7 | 773 | 544 | FP dinâmica |
| T10I4D100K | 0,00005 | 1.006 | 54,6 | 2.732 | 2.780 | FP dinâmica |
| T10I4D100K | 0,00003 | 2.358 | 187 | 10.927 | 9.450 | FP dinâmica |
| retail | 0,0002 | 169 | 17,7 | 1.127 | 669 | FP dinâmica |
| retail | 0,0001 | 270 | 24,3 | 3.090 | 1.352 | FP dinâmica |
| retail | 0,00005 | 809 | 54,0 | 7.353 | 2.701 | FP dinâmica |
| retail | 0,00003 | 9.108 | 718 | 44.321 | 12.490 | FP dinâmica |
| kosarak | 0,002 | 647 | 47,8 | 156 | 195 | FP dinâmica |
| kosarak | 0,001 | 1.660 | 79,2 | 660 | 976 | FP dinâmica |
| kosarak | 0,0009 | 2.645 | 104 | 1.266 | 1.817 | FP dinâmica |
| kosarak | 0,00085 | 7.582 | 424 | 5.091 | 6.145 | FP dinâmica |

**Leitura (núcleo).**

- **FP dinâmica** é a mais rápida em 24 configurações: chess 0,5, chess 0,45, chess 0,4, chess 0,35, mushroom 0,05, mushroom 0,03, mushroom 0,02, mushroom 0,01, accidents 0,3, accidents 0,2, accidents 0,15, accidents 0,1, T10I4D100K 0,0002, T10I4D100K 0,0001, T10I4D100K 0,00005, T10I4D100K 0,00003, retail 0,0002, retail 0,0001, retail 0,00005, retail 0,00003, kosarak 0,002, kosarak 0,001, kosarak 0,0009, kosarak 0,00085.
- O FP-Growth dinâmico é mais rápido que o melhor baseline em 24 das 24 configurações (até 123×) e mais lento em 0.
- Por dataset (FP dinâmica vs. melhor baseline, faixa nos 4 suportes): chess 10×–17×; mushroom 30×–123×; accidents 2,1×–3,9×; T10I4D100K 19×–78×; retail 20×–114×; kosarak 6,0×–18×.

**Leitura (tempo total).** FP dinâmica vence em 24.

---

## 13. Comparação com a CPU: Borgelt e OpenMP

O speedup das seções anteriores é sobre o **nosso** sequencial, que usa 1 dos 24 threads da CPU. Esta seção mede a GPU contra duas referências mais fortes:

- **Borgelt** (`cpu_borgelt`): o `fpgrowth` de Christian Borgelt, versão 6.21, a implementação de CPU de referência na área (`third_party/borgelt/`), compilado com as flags do autor mais `-march=native`. Um patch só de medição troca o `clock()` por relógio de parede e imprime as fases com resolução de 1 µs. O Borgelt escreve cada itemset durante a mineração e não ordena a saída, então a fase de mineração e escrita dele não se separa, e a escrita dele faz menos trabalho que a nossa, que ordena as linhas para a forma canônica (a saída é convertida para a forma canônica fora do tempo medido, só para validar). Por isso a comparação com ele é pelo **tempo total**.
- **OpenMP** (`cpu_omp`, `src/seq/main_omp.cpp`): o nosso sequencial com contagem, pré-processamento e mineração em paralelo, com as 24 threads da CPU (Ryzen 9 7900, 12 núcleos físicos com SMT). A mineração dá um item do cabeçalho por vez a cada thread, em ordem de custo estimado decrescente. Leitura, construção e escrita são as do sequencial. A saída é idêntica, byte a byte.

**Tempo total, ms** (mediana):

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU dinâmica | GPU vs. Sequencial | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 374 | 43,7 | 202 | 34,1 | 11× | 1,3× | 5,9× |
| chess | 0,45 | 818 | 88,2 | 488 | 67,3 | 12× | 1,3× | 7,2× |
| chess | 0,4 | 1.969 | 186 | 1.061 | 201 | 9,8× | 0,9× | 5,3× |
| chess | 0,35 | 4.561 | 413 | 2.572 | 453 | 10× | 0,9× | 5,7× |
| mushroom | 0,05 | 646 | 83,5 | 520 | 67,5 | 9,6× | 1,2× | 7,7× |
| mushroom | 0,03 | 1.887 | 210 | 1.332 | 144 | 13× | 1,5× | 9,3× |
| mushroom | 0,02 | 4.306 | 456 | 3.145 | 297 | 14× | 1,5× | 11× |
| mushroom | 0,01 | 17.863 | 1.808 | 13.522 | 1.296 | 14× | 1,4× | 10× |
| accidents | 0,3 | 354 | 438 | 156 | 81,8 | 4,3× | 5,4× | 1,9× |
| accidents | 0,2 | 1.130 | 870 | 459 | 183 | 6,2× | 4,8× | 2,5× |
| accidents | 0,15 | 2.581 | 1.336 | 1.055 | 263 | 9,8× | 5,1× | 4,0× |
| accidents | 0,1 | 8.017 | 2.479 | 3.624 | 1.016 | 7,9× | 2,4× | 3,6× |
| T10I4D100K | 0,0002 | 270 | 209 | 87,9 | 19,1 | 14× | 11× | 4,6× |
| T10I4D100K | 0,0001 | 423 | 281 | 117 | 27,7 | 15× | 10× | 4,2× |
| T10I4D100K | 0,00005 | 1.006 | 414 | 320 | 54,6 | 18× | 7,6× | 5,9× |
| T10I4D100K | 0,00003 | 2.358 | 660 | 882 | 187 | 13× | 3,5× | 4,7× |
| retail | 0,0002 | 169 | 126 | 76,4 | 17,7 | 9,6× | 7,1× | 4,3× |
| retail | 0,0001 | 270 | 168 | 98,6 | 24,3 | 11× | 6,9× | 4,1× |
| retail | 0,00005 | 809 | 272 | 384 | 54,0 | 15× | 5,0× | 7,1× |
| retail | 0,00003 | 9.108 | 861 | 6.596 | 718 | 13× | 1,2× | 9,2× |
| kosarak | 0,002 | 647 | 968 | 250 | 47,8 | 14× | 20× | 5,2× |
| kosarak | 0,001 | 1.660 | 1.610 | 550 | 79,2 | 21× | 20× | 6,9× |
| kosarak | 0,0009 | 2.645 | 1.794 | 883 | 104 | 25× | 17× | 8,5× |
| kosarak | 0,00085 | 7.582 | 2.118 | 2.909 | 424 | 18× | 5,0× | 6,9× |

| Speedup do tempo total da GPU dinâmica sobre | mín. | mediano | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: | ---: |
| Sequencial | 4,3× | 13× | 25× | 12× | 0 de 24 |
| Borgelt | 0,9× | 4,9× | 20× | 3,7× | 2 de 24 |
| OpenMP | 1,9× | 5,8× | 11× | 5,6× | 0 de 24 |

A CPU mais rápida em cada configuração: Borgelt em 13; OpenMP em 11.

**Núcleo (contagem → mineração), ms** (mediana), sequencial e OpenMP:

| Dataset | minsup | Sequencial | OpenMP | GPU dinâmica | OpenMP vs. seq. | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 238 | 67,3 | 17,9 | 3,5× | 3,8× |
| chess | 0,45 | 483 | 143 | 34,7 | 3,4× | 4,1× |
| chess | 0,4 | 1.169 | 265 | 126 | 4,4× | 2,1× |
| chess | 0,35 | 2.486 | 572 | 272 | 4,3× | 2,1× |
| mushroom | 0,05 | 260 | 130 | 24,2 | 2,0× | 5,4× |
| mushroom | 0,03 | 816 | 299 | 31,0 | 2,7× | 9,7× |
| mushroom | 0,02 | 1.745 | 642 | 41,3 | 2,7× | 16× |
| mushroom | 0,01 | 6.527 | 2.363 | 224 | 2,8× | 11× |
| accidents | 0,3 | 319 | 123 | 54,0 | 2,6× | 2,3× |
| accidents | 0,2 | 1.006 | 324 | 142 | 3,1× | 2,3× |
| accidents | 0,15 | 2.097 | 565 | 212 | 3,7× | 2,7× |
| accidents | 0,1 | 5.523 | 1.191 | 855 | 4,6× | 1,4× |
| T10I4D100K | 0,0002 | 253 | 70,1 | 7,47 | 3,6× | 9,4× |
| T10I4D100K | 0,0001 | 394 | 83,6 | 12,9 | 4,7× | 6,5× |
| T10I4D100K | 0,00005 | 845 | 137 | 32,2 | 6,2× | 4,2× |
| T10I4D100K | 0,00003 | 1.720 | 252 | 135 | 6,8× | 1,9× |
| retail | 0,0002 | 158 | 62,2 | 6,71 | 2,5× | 9,3× |
| retail | 0,0001 | 248 | 71,7 | 11,5 | 3,5× | 6,2× |
| retail | 0,00005 | 572 | 152 | 29,5 | 3,8× | 5,1× |
| retail | 0,00003 | 3.266 | 893 | 420 | 3,7× | 2,1× |
| kosarak | 0,002 | 615 | 220 | 20,1 | 2,8× | 11× |
| kosarak | 0,001 | 1.538 | 424 | 33,1 | 3,6× | 13× |
| kosarak | 0,0009 | 2.311 | 550 | 53,5 | 4,2× | 10× |
| kosarak | 0,00085 | 6.133 | 1.484 | 294 | 4,1× | 5,1× |

No núcleo, a GPU dinâmica fica 1,4×–16× em relação ao OpenMP (média geométrica 4,8×); o OpenMP sozinho fica 3,6× mais rápido que o sequencial (média geométrica).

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
| chess | 0,5 | 4,1× | 3,6× | 0,9× | 14× | 238 → 17,9 | **13×** | 9,6× | 374 → 34,1 | **11×** | 2,8× |
| chess | 0,45 | 3,8× | 3,5× | 1,2× | 15× | 483 → 34,7 | **14×** | 9,6× | 818 → 67,3 | **12×** | 2,4× |
| chess | 0,4 | 4,1× | 3,5× | 1,2× | 9,4× | 1.169 → 126 | **9,3×** | 7,1× | 1.969 → 201 | **9,8×** | 2,5× |
| chess | 0,35 | 4,1× | 3,2× | 1,3× | 9,2× | 2.486 → 272 | **9,2×** | 6,7× | 4.561 → 453 | **10×** | 2,2× |
| mushroom | 0,05 | 6,1× | 4,5× | 1,2× | 12× | 260 → 24,2 | **11×** | 5,8× | 646 → 67,5 | **9,6×** | 1,7× |
| mushroom | 0,03 | 6,1× | 4,5× | 1,2× | 28× | 816 → 31,0 | **26×** | 9,2× | 1.887 → 144 | **13×** | 1,8× |
| mushroom | 0,02 | 6,1× | 4,5× | 1,3× | 45× | 1.745 → 41,3 | **42×** | 10,0× | 4.306 → 297 | **14×** | 1,7× |
| mushroom | 0,01 | 6,4× | 4,5× | 1,2× | 29× | 6.527 → 224 | **29×** | 7,9× | 17.863 → 1.296 | **14×** | 1,6× |
| accidents | 0,3 | 131× | 41× | 19× | 3,1× | 319 → 54,0 | **5,9×** | 5,3× | 354 → 81,8 | **4,3×** | 10× |
| accidents | 0,2 | 121× | 50× | 41× | 5,1× | 1.006 → 142 | **7,1×** | 6,3× | 1.130 → 183 | **6,2×** | 9,2× |
| accidents | 0,15 | 120× | 53× | 60× | 8,1× | 2.097 → 212 | **9,9×** | 9,1× | 2.581 → 263 | **9,8×** | 5,4× |
| accidents | 0,1 | 125× | 55× | 68× | 5,9× | 5.523 → 855 | **6,5×** | 5,9× | 8.017 → 1.016 | **7,9×** | 3,2× |
| T10I4D100K | 0,0002 | 21× | 24× | 47× | 32× | 253 → 7,47 | **34×** | 25× | 270 → 19,1 | **14×** | 17× |
| T10I4D100K | 0,0001 | 21× | 25× | 46× | 29× | 394 → 12,9 | **31×** | 22× | 423 → 27,7 | **15×** | 15× |
| T10I4D100K | 0,00005 | 22× | 24× | 46× | 25× | 845 → 32,2 | **26×** | 21× | 1.006 → 54,6 | **18×** | 6,1× |
| T10I4D100K | 0,00003 | 21× | 26× | 50× | 12× | 1.720 → 135 | **13×** | 11× | 2.358 → 187 | **13×** | 3,7× |
| retail | 0,0002 | 13× | 21× | 38× | 20× | 158 → 6,71 | **23×** | 20× | 169 → 17,7 | **9,6×** | 13× |
| retail | 0,0001 | 13× | 20× | 38× | 19× | 248 → 11,5 | **21×** | 16× | 270 → 24,3 | **11×** | 12× |
| retail | 0,00005 | 14× | 22× | 42× | 18× | 572 → 29,5 | **19×** | 15× | 809 → 54,0 | **15×** | 3,4× |
| retail | 0,00003 | 14× | 23× | 42× | 7,7× | 3.266 → 420 | **7,8×** | 5,6× | 9.108 → 718 | **13×** | 1,6× |
| kosarak | 0,002 | 35× | 29× | 51× | 26× | 615 → 20,1 | **31×** | 26× | 647 → 47,8 | **14×** | 23× |
| kosarak | 0,001 | 37× | 31× | 75× | 43× | 1.538 → 33,1 | **47×** | 31× | 1.660 → 79,2 | **21×** | 14× |
| kosarak | 0,0009 | 37× | 30× | 77× | 41× | 2.311 → 53,5 | **43×** | 34× | 2.645 → 104 | **25×** | 8,1× |
| kosarak | 0,00085 | 42× | 31× | 78× | 20× | 6.133 → 294 | **21×** | 17× | 7.582 → 424 | **18×** | 5,2× |

### 14.2 Agregado

| Medida | Mín. | Mediana | Máx. | Média geométrica |
| --- | ---: | ---: | ---: | ---: |
| Contagem | 3,8× | 17× | 131× | 18× |
| Pré-processamento | 3,2× | 23× | 55× | 15× |
| Construção | 0,9× | 41× | 78× | 14× |
| Mineração | 3,1× | 19× | 45× | 16× |
| **Núcleo** | 5,9× | 20× | 47× | 17× |
| Núcleo + transferências | 5,3× | 9,8× | 34× | 12× |
| **Total ponta a ponta** | 4,3× | 13× | 25× | 12× |
| Teto de Amdahl (núcleo = 0) | 1,6× | 4,5× | 23× | — |

Soma das 24 configurações:

| Versão | Núcleo (s) | Total (s) |
| --- | ---: | ---: |
| Sequencial | 40,722 | 71,452 |
| GPU estática | 46,423 | 49,179 |
| **GPU dinâmica (final)** | 3,089 | 5,861 |
| Speedup final | **13×** | **12×** |

Do total somado da GPU dinâmica, 0,05 s (1 %) ficam fora das etapas medidas.

### 14.3 Onde o tempo está na versão final (suporte intermediário)

| Dataset | Leitura | H2D | Núcleo (GPU) | D2H | Escrita | Fora das etapas | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess 0,45 | 1 % | 0 % | 52 % | 23 % | 22 % | 1 % | 67,3 ms |
| mushroom 0,03 | 1 % | 0 % | 22 % | 40 % | 36 % | 2 % | 144 ms |
| accidents 0,2 | 10 % | 1 % | 77 % | 8 % | 3 % | 0 % | 183 ms |
| T10I4D100K 0,0001 | 22 % | 1 % | 47 % | 17 % | 10 % | 3 % | 27,7 ms |
| retail 0,0001 | 21 % | 1 % | 48 % | 14 % | 10 % | 7 % | 24,3 ms |
| kosarak 0,001 | 27 % | 2 % | 42 % | 19 % | 8 % | 2 % | 79,2 ms |

O resto do tempo, fora do núcleo do algoritmo, é leitura e escrita na CPU e transferências.

---

## 15. O que falta e o ganho que ainda é possível

Em ordem de impacto esperado no tempo total, **com os suportes reduzidos**:

| # | Melhoria | Fase | Ganho esperado |
| --- | --- | --- | --- |
| 1 | Reduzir o que resta da preparação da mineração (estimativa, reservas, liberação) | mineração | hoje 0,9–9,6 ms por execução, a maior parte nas configurações pequenas |
| 2 | Dividir entre blocos a construção das árvores condicionais gigantes (accidents) | mineração | balanceamento de accidents está muito abaixo dos outros datasets |
| 3 | Parsing na GPU (o paralelo na CPU já foi feito) | leitura | leitura continua a maior fase restante em kosarak e accidents |
| 4 | Ordenação lexicográfica por radix híbrido | construção | a ordenação ainda domina a construção nas árvores médias e grandes |
| 5 | Escrita paralela ou na GPU | escrita | decisiva só em chess e mushroom nos menores suportes |
| 6 | Memória *pinned* + sobreposição | H2D | ~1–3 ms |

---

## 16. Comparação com o relatório de suportes padrão

| Medida (média geométrica, dinâmica sobre o sequencial) | Suportes reduzidos | Suportes padrão |
| --- | ---: | ---: |
| Contagem de suporte | 18× | 17× |
| Pré-processamento | 15× | 12× |
| Construção da FP-tree | 14× | 6,1× |
| Mineração | 16× | 5,1× |
| Núcleo | 17× | 8,6× |
| Ponta a ponta | 12× | 4,1× |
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
| chess | 0,5 | 0,806 (0 %) | 0,046 (0 %) | 0,844 (0 %) | 1,08 (0 %) | 236 (63 %) | 133 (36 %) | 374 |
| chess | 0,45 | 0,828 (0 %) | 0,046 (0 %) | 0,795 (0 %) | 1,57 (0 %) | 481 (59 %) | 334 (41 %) | 818 |
| chess | 0,4 | 0,808 (0 %) | 0,046 (0 %) | 0,804 (0 %) | 1,58 (0 %) | 1.166 (59 %) | 799 (41 %) | 1.969 |
| chess | 0,35 | 0,810 (0 %) | 0,046 (0 %) | 0,732 (0 %) | 1,65 (0 %) | 2.484 (54 %) | 2.074 (45 %) | 4.561 |
| mushroom | 0,05 | 1,01 (0 %) | 0,074 (0 %) | 1,05 (0 %) | 2,36 (0 %) | 257 (40 %) | 385 (59 %) | 646 |
| mushroom | 0,03 | 1,00 (0 %) | 0,074 (0 %) | 1,05 (0 %) | 2,42 (0 %) | 813 (43 %) | 1.068 (57 %) | 1.887 |
| mushroom | 0,02 | 0,989 (0 %) | 0,074 (0 %) | 1,04 (0 %) | 2,40 (0 %) | 1.742 (40 %) | 2.547 (59 %) | 4.306 |
| mushroom | 0,01 | 0,992 (0 %) | 0,075 (0 %) | 1,03 (0 %) | 2,34 (0 %) | 6.524 (37 %) | 11.359 (64 %) | 17.863 |
| accidents | 0,3 | 17,2 (5 %) | 4,61 (1 %) | 68,9 (19 %) | 96,6 (27 %) | 149 (42 %) | 17,5 (5 %) | 354 |
| accidents | 0,2 | 17,1 (2 %) | 4,68 (0 %) | 84,4 (7 %) | 225 (20 %) | 692 (61 %) | 106 (9 %) | 1.130 |
| accidents | 0,15 | 17,4 (1 %) | 4,87 (0 %) | 92,9 (4 %) | 343 (13 %) | 1.656 (64 %) | 464 (18 %) | 2.581 |
| accidents | 0,1 | 17,2 (0 %) | 4,53 (0 %) | 96,9 (1 %) | 399 (5 %) | 5.022 (63 %) | 2.454 (31 %) | 8.017 |
| T10I4D100K | 0,0002 | 3,88 (1 %) | 0,403 (0 %) | 8,35 (3 %) | 53,3 (20 %) | 191 (71 %) | 12,3 (5 %) | 270 |
| T10I4D100K | 0,0001 | 3,90 (1 %) | 0,407 (0 %) | 8,56 (2 %) | 53,3 (13 %) | 332 (78 %) | 25,1 (6 %) | 423 |
| T10I4D100K | 0,00005 | 3,97 (0 %) | 0,409 (0 %) | 8,33 (1 %) | 52,7 (5 %) | 783 (78 %) | 161 (16 %) | 1.006 |
| T10I4D100K | 0,00003 | 3,97 (0 %) | 0,410 (0 %) | 8,65 (0 %) | 54,3 (2 %) | 1.657 (70 %) | 625 (27 %) | 2.358 |
| retail | 0,0002 | 3,93 (2 %) | 0,390 (0 %) | 8,42 (5 %) | 48,5 (29 %) | 100 (59 %) | 8,78 (5 %) | 169 |
| retail | 0,0001 | 3,89 (1 %) | 0,393 (0 %) | 8,48 (3 %) | 49,2 (18 %) | 190 (70 %) | 18,0 (7 %) | 270 |
| retail | 0,00005 | 3,70 (0 %) | 0,392 (0 %) | 8,45 (1 %) | 50,3 (6 %) | 513 (63 %) | 233 (29 %) | 809 |
| retail | 0,00003 | 3,89 (0 %) | 0,391 (0 %) | 8,82 (0 %) | 51,6 (1 %) | 3.205 (35 %) | 5.834 (64 %) | 9.108 |
| kosarak | 0,002 | 20,7 (3 %) | 4,11 (1 %) | 55,9 (9 %) | 185 (29 %) | 370 (57 %) | 7,05 (1 %) | 647 |
| kosarak | 0,001 | 20,3 (1 %) | 4,23 (0 %) | 66,3 (4 %) | 317 (19 %) | 1.150 (69 %) | 102 (6 %) | 1.660 |
| kosarak | 0,0009 | 20,6 (1 %) | 4,34 (0 %) | 66,1 (2 %) | 322 (12 %) | 1.919 (73 %) | 307 (12 %) | 2.645 |
| kosarak | 0,00085 | 20,2 (0 %) | 4,32 (0 %) | 68,8 (1 %) | 331 (4 %) | 5.729 (76 %) | 1.426 (19 %) | 7.582 |

## Apêndice B — Construção (todas as configurações)

| Dataset | minsup | Nós | Seq. | GPU | Speedup | sort | LCP | scan | nós | sparse | pais | cont. | cabeç. | % sort | Speedup sem o sort |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 15,7 k | 1,08 | 1,23 | 0,9× | 0,991 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0050 | 0,134 | 81 % | 4,5× |
| chess | 0,45 | 18,6 k | 1,57 | 1,25 | 1,3× | 1,02 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0051 | 0,0051 | 0,133 | 81 % | 6,7× |
| chess | 0,4 | 20,0 k | 1,58 | 1,26 | 1,3× | 1,02 | 0,017 | 0,015 | 0,032 | 0,030 | 0,0050 | 0,0050 | 0,135 | 81 % | 6,7× |
| chess | 0,35 | 26,0 k | 1,65 | 1,27 | 1,3× | 1,04 | 0,017 | 0,015 | 0,033 | 0,030 | 0,0050 | 0,0050 | 0,135 | 81 % | 6,9× |
| mushroom | 0,05 | 22,3 k | 2,36 | 1,89 | 1,3× | 1,65 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,139 | 87 % | 9,9× |
| mushroom | 0,03 | 25,3 k | 2,42 | 1,90 | 1,3× | 1,66 | 0,015 | 0,015 | 0,029 | 0,030 | 0,0051 | 0,0051 | 0,138 | 87 % | 10× |
| mushroom | 0,02 | 26,1 k | 2,40 | 1,90 | 1,3× | 1,66 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,137 | 87 % | 10× |
| mushroom | 0,01 | 26,6 k | 2,34 | 1,91 | 1,2× | 1,67 | 0,015 | 0,015 | 0,030 | 0,030 | 0,0051 | 0,0051 | 0,138 | 88 % | 9,8× |
| accidents | 0,3 | 528,0 k | 96,6 | 5,06 | 19× | 4,66 | 0,060 | 0,018 | 0,058 | 0,077 | 0,014 | 0,012 | 0,165 | 92 % | 241× |
| accidents | 0,2 | 1,59 M | 225 | 5,47 | 41× | 4,91 | 0,079 | 0,018 | 0,127 | 0,075 | 0,031 | 0,028 | 0,197 | 90 % | 401× |
| accidents | 0,15 | 2,27 M | 343 | 5,68 | 60× | 5,00 | 0,088 | 0,018 | 0,189 | 0,075 | 0,043 | 0,037 | 0,233 | 88 % | 503× |
| accidents | 0,1 | 2,87 M | 399 | 5,89 | 68× | 5,08 | 0,095 | 0,018 | 0,252 | 0,074 | 0,054 | 0,045 | 0,278 | 86 % | 488× |
| T10I4D100K | 0,0002 | 714,6 k | 53,3 | 1,15 | 46× | 0,721 | 0,015 | 0,017 | 0,078 | 0,044 | 0,016 | 0,015 | 0,241 | 63 % | 125× |
| T10I4D100K | 0,0001 | 714,7 k | 53,3 | 1,14 | 47× | 0,715 | 0,015 | 0,017 | 0,079 | 0,045 | 0,016 | 0,014 | 0,240 | 63 % | 125× |
| T10I4D100K | 0,00005 | 714,7 k | 52,7 | 1,15 | 46× | 0,720 | 0,014 | 0,016 | 0,079 | 0,045 | 0,017 | 0,015 | 0,245 | 63 % | 123× |
| T10I4D100K | 0,00003 | 714,7 k | 54,3 | 1,07 | 51× | 0,665 | 0,014 | 0,015 | 0,074 | 0,043 | 0,015 | 0,014 | 0,229 | 62 % | 134× |
| retail | 0,0002 | 625,6 k | 48,5 | 1,28 | 38× | 0,855 | 0,014 | 0,017 | 0,079 | 0,044 | 0,015 | 0,014 | 0,239 | 67 % | 114× |
| retail | 0,0001 | 653,2 k | 49,2 | 1,28 | 38× | 0,857 | 0,014 | 0,016 | 0,083 | 0,045 | 0,015 | 0,014 | 0,235 | 67 % | 116× |
| retail | 0,00005 | 666,2 k | 50,3 | 1,20 | 42× | 0,792 | 0,014 | 0,016 | 0,079 | 0,042 | 0,014 | 0,013 | 0,228 | 66 % | 123× |
| retail | 0,00003 | 672,7 k | 51,6 | 1,21 | 43× | 0,796 | 0,014 | 0,015 | 0,079 | 0,042 | 0,015 | 0,013 | 0,231 | 66 % | 125× |
| kosarak | 0,002 | 1,99 M | 185 | 3,88 | 48× | 3,06 | 0,026 | 0,020 | 0,239 | 0,177 | 0,057 | 0,050 | 0,256 | 79 % | 223× |
| kosarak | 0,001 | 2,90 M | 317 | 4,20 | 75× | 3,02 | 0,026 | 0,020 | 0,408 | 0,175 | 0,092 | 0,097 | 0,352 | 72 % | 269× |
| kosarak | 0,0009 | 3,02 M | 322 | 4,16 | 77× | 2,99 | 0,026 | 0,020 | 0,383 | 0,174 | 0,097 | 0,103 | 0,358 | 72 % | 275× |
| kosarak | 0,00085 | 3,08 M | 331 | 4,22 | 78× | 3,02 | 0,026 | 0,020 | 0,409 | 0,176 | 0,097 | 0,107 | 0,362 | 72 % | 275× |

## Apêndice C — Mineração (todas as configurações)

ms; "Passadas" = passadas de mineração (1 = passada única; 2 = retentativa com o tamanho exato; 2 (lotes) = contagem por raiz + escrita em lotes).

| Dataset | minsup | Itemsets | Seq. | Estática | Est. vs. seq. | Dinâmica | Din. vs. seq. | Din. vs. est. | Passadas est. | Passadas din. | Mais lento / média est. | Mais lento / média din. | Na fila |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 236 | 459 | 0,5× | 16,4 | 14× | 28× | 1 | 1 | 5,4 | 1,09 | 4.190 |
| chess | 0,45 | 2,83 M | 481 | 881 | 0,5× | 33,2 | 15× | 27× | 1 | 1 | 5,2 | 1,04 | 8.594 |
| chess | 0,4 | 6,44 M | 1.166 | 2.823 | 0,4× | 124 | 9,4× | 23× | 2 | 2 | 4,0 | 1,02 | 35.632 |
| chess | 0,35 | 15,11 M | 2.484 | 6.061 | 0,4× | 270 | 9,2× | 22× | 2 | 2 | 4,4 | 1,01 | 76.406 |
| mushroom | 0,05 | 3,76 M | 257 | 239 | 1,1× | 22,0 | 12× | 11× | 2 | 2 | 10,7 | 2,77 | 5.066 |
| mushroom | 0,03 | 9,99 M | 813 | 359 | 2,3× | 28,7 | 28× | 13× | 2 | 2 | 8,1 | 1,67 | 10.276 |
| mushroom | 0,02 | 22,56 M | 1.742 | 964 | 1,8× | 39,1 | 45× | 25× | 2 | 2 | 10,8 | 1,11 | 21.104 |
| mushroom | 0,01 | 90,75 M | 6.524 | 5.987 | 1,1× | 222 | 29× | 27× | 2 (lotes) | 2 (lotes) | 7,9 | 4,93 | 67.780 |
| accidents | 0,3 | 149,5 k | 149 | 97,0 | 1,5× | 47,2 | 3,1× | 2,1× | 1 | 1 | 3,4 | 9,97 | 2.917 |
| accidents | 0,2 | 889,9 k | 692 | 536 | 1,3× | 134 | 5,1× | 4,0× | 1 | 1 | 5,6 | 4,93 | 15.754 |
| accidents | 0,15 | 2,68 M | 1.656 | 1.074 | 1,5× | 205 | 8,1× | 5,2× | 1 | 1 | 5,2 | 3,16 | 44.496 |
| accidents | 0,1 | 10,69 M | 5.022 | 9.518 | 0,5× | 847 | 5,9× | 11× | 2 | 2 | 8,5 | 1,45 | 308.923 |
| T10I4D100K | 0,0002 | 129,9 k | 191 | 6,00 | 32× | 5,95 | 32× | 1,0× | 1 | 1 | 4,8 | 1,51 | 4.297 |
| T10I4D100K | 0,0001 | 411,4 k | 332 | 16,2 | 20× | 11,4 | 29× | 1,4× | 1 | 1 | 6,5 | 1,25 | 9.759 |
| T10I4D100K | 0,00005 | 1,92 M | 783 | 53,4 | 15× | 30,7 | 25× | 1,7× | 1 | 1 | 6,3 | 1,05 | 24.483 |
| T10I4D100K | 0,00003 | 6,17 M | 1.657 | 284 | 5,8× | 133 | 12× | 2,1× | 2 | 2 | 7,3 | 1,03 | 82.196 |
| retail | 0,0002 | 67,2 k | 100 | 3,80 | 26× | 5,00 | 20× | 0,8× | 1 | 1 | 22,5 | 1,27 | 3.909 |
| retail | 0,0001 | 240,9 k | 190 | 30,6 | 6,2× | 9,82 | 19× | 3,1× | 1 | 1 | 209,2 | 1,30 | 5.690 |
| retail | 0,00005 | 1,51 M | 513 | 401 | 1,3× | 27,9 | 18× | 14× | 1 | 1 | 1.018,9 | 1,36 | 9.041 |
| retail | 0,00003 | 20,65 M | 3.205 | 5.636 | 0,6× | 418 | 7,7× | 13× | 2 | 2 | 1.650,0 | 2,32 | 32.156 |
| kosarak | 0,002 | 39,5 k | 370 | 40,0 | 9,2× | 14,4 | 26× | 2,8× | 1 | 1 | 16,5 | 1,59 | 1.262 |
| kosarak | 0,001 | 759,4 k | 1.150 | 522 | 2,2× | 26,6 | 43× | 20× | 1 | 1 | 135,0 | 1,01 | 21.462 |
| kosarak | 0,0009 | 1,79 M | 1.919 | 932 | 2,1× | 47,1 | 41× | 20× | 1 | 1 | 136,8 | 1,00 | 58.292 |
| kosarak | 0,00085 | 6,46 M | 5.729 | 9.420 | 0,6× | 287 | 20× | 33× | 2 | 2 | 221,9 | 1,00 | 537.648 |
