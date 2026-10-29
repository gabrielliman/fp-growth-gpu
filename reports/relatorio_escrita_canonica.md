# Escrita canônica: ordem na GPU e formatação paralela no host

Etapa 3.2, passos 1 e 2, de `docs/plano_proximos_passos.md`. **GPU:** cada passada de escrita formata as linhas canônicas na GPU (subetapa `transferencia_d2h_formatacao`); no fim, a GPU ordena todas as linhas pela ordem de bytes (radix sort por rodadas de 16 bytes, só nas linhas que ainda empatam; subetapa `transferencia_d2h_ordenacao`) e copia o texto pronto, que o host só grava (etapa `escrita`). Antes, a GPU só deixava a saída quase em ordem (chave de 16 bytes) e o host formatava e ordenava. **Host** (sequencial, OpenMP, Apriori e Eclat): formatação e ordenação em 24 threads (faixas ordenadas e fundidas duas a duas).

**Validação.** A saída continua idêntica, byte a byte, à do sequencial: o benchmark compara o sha256 do arquivo; todas as execuções abaixo são válidas.

**Antes e depois.** Antes: rodada canônica do mesmo conjunto, já com a leitura paralela (etapa 3.1), guardada em `results/pre_write/`. Depois: rodadas canônicas atuais (`results/`, `results/low_support/`, `results/large/`). Mediana de 5 execuções na RTX 4090 do slot x16. O Borgelt não muda e serve de controle da deriva entre as rodadas. Gerado por `scripts/relatorio_escrita.py canonica`.

## 1. Custo da saída (escrita + D2H), antes → depois

Escrita mais, na GPU, a transferência D2H, onde ficam a formatação e a ordenação na GPU. Cada célula: média geométrica da razão antes/depois e soma das medianas das configurações do conjunto.

| Conjunto | Sequencial | OpenMP | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| suportes padrão | 1,2× (1,84 → 0,77 s) | 1,3× (1,96 → 0,78 s) | 1,2× (2,16 → 1,08 s) | 1,2× (2,32 → 1,06 s) | 2,0× (1,53 → 0,15 s) | 2,0× (1,54 → 0,15 s) |
| suportes reduzidos | 2,1× (73,95 → 30,50 s) | 2,1× (73,29 → 29,92 s) | 1,9× (84,10 → 41,28 s) | 2,0× (91,95 → 41,04 s) | 13× (60,66 → 2,48 s) | 13× (61,98 → 2,49 s) |
| bases grandes | 1,6× (16,31 → 7,47 s) | 1,7× (17,33 → 7,45 s) | 1,5× (14,45 → 7,35 s) | 1,7× (16,95 → 7,83 s) | 5,6× (13,03 → 0,84 s) | 5,9× (13,94 → 0,85 s) |

## 2. Tempo total: GPU dinâmica × Borgelt

### Suportes padrão

| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 7,39 | 7,15 | 1,0× | 2,65 | 0,4× | **0,4×** | 0,9× |
| chess | 0,7 | 48,7 k | 14,4 | 9,23 | 1,6× | 4,70 | 0,3× | **0,5×** | 2,3× |
| chess | 0,6 | 254,9 k | 53,7 | 16,3 | 3,3× | 12,9 | 0,2× | **0,8×** | 4,7× |
| chess | 0,5 | 1,27 M | 286 | 34,6 | 8,3× | 45,3 | 0,2× | **1,3×** | 11× |
| mushroom | 0,3 | 2,7 k | 7,28 | 7,48 | 1,0× | 5,01 | 0,7× | **0,7×** | 0,7× |
| mushroom | 0,2 | 53,6 k | 18,7 | 12,4 | 1,5× | 6,99 | 0,4× | **0,6×** | 1,5× |
| mushroom | 0,1 | 574,4 k | 125 | 26,1 | 4,8× | 17,1 | 0,1× | **0,7×** | 3,8× |
| mushroom | 0,05 | 3,76 M | 864 | 67,3 | 13× | 83,0 | 0,10× | **1,2×** | 9,6× |
| accidents | 0,8 | 149 | 28,8 | 28,7 | 1,0× | 248 | 8,6× | **8,6×** | 2,2× |
| accidents | 0,6 | 2,1 k | 37,0 | 36,8 | 1,0× | 301 | 8,1× | **8,2×** | 2,9× |
| accidents | 0,4 | 32,5 k | 61,4 | 56,7 | 1,1× | 394 | 6,4× | **7,0×** | 4,0× |
| accidents | 0,3 | 149,5 k | 104 | 88,6 | 1,2× | 447 | 4,3× | **5,0×** | 4,0× |
| T10I4D100K | 0,01 | 385 | 12,7 | 10,6 | 1,2× | 56,9 | 4,5× | **5,4×** | 6,1× |
| T10I4D100K | 0,005 | 1,1 k | 11,7 | 12,6 | 0,9× | 74,3 | 6,3× | **5,9×** | 7,9× |
| T10I4D100K | 0,002 | 13,3 k | 15,2 | 12,9 | 1,2× | 88,6 | 5,8× | **6,9×** | 9,3× |
| T10I4D100K | 0,001 | 27,5 k | 15,5 | 14,2 | 1,1× | 107 | 6,9× | **7,5×** | 9,8× |
| retail | 0,01 | 159 | 10,5 | 9,78 | 1,1× | 40,6 | 3,9× | **4,2×** | 1,3× |
| retail | 0,005 | 580 | 12,2 | 12,6 | 1,0× | 41,1 | 3,4× | **3,3×** | 1,7× |
| retail | 0,002 | 2,7 k | 11,5 | 12,4 | 0,9× | 59,1 | 5,2× | **4,8×** | 4,1× |
| retail | 0,001 | 7,6 k | 13,6 | 11,5 | 1,2× | 74,9 | 5,5× | **6,5×** | 6,2× |
| kosarak | 0,01 | 383 | 35,5 | 36,3 | 1,0× | 418 | 12× | **12×** | 3,2× |
| kosarak | 0,005 | 1,6 k | 38,2 | 38,5 | 1,0× | 521 | 14× | **14×** | 6,3× |
| kosarak | 0,002 | 39,5 k | 52,4 | 48,2 | 1,1× | 966 | 18× | **20×** | 14× |
| kosarak | 0,001 | 759,4 k | 254 | 79,7 | 3,2× | 1.599 | 6,3× | **20×** | 21× |

GPU dinâmica mais lenta que o Borgelt ponta a ponta: **8 → 6 de 24** configurações; razão Borgelt / GPU (média geométrica) 2,2× → **3,4×**.

### Suportes reduzidos

| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 299 | 34,1 | 8,8× | 43,7 | 0,1× | **1,3×** | 11× |
| chess | 0,45 | 2,83 M | 709 | 67,3 | 11× | 88,2 | 0,1× | **1,3×** | 12× |
| chess | 0,4 | 6,44 M | 1.811 | 201 | 9,0× | 186 | 0,1× | **0,9×** | 9,8× |
| chess | 0,35 | 15,11 M | 4.531 | 453 | 10× | 413 | 0,09× | **0,9×** | 10× |
| mushroom | 0,05 | 3,76 M | 919 | 67,5 | 14× | 83,5 | 0,09× | **1,2×** | 9,6× |
| mushroom | 0,03 | 9,99 M | 2.500 | 144 | 17× | 210 | 0,08× | **1,5×** | 13× |
| mushroom | 0,02 | 22,56 M | 6.016 | 297 | 20× | 456 | 0,08× | **1,5×** | 14× |
| mushroom | 0,01 | 90,75 M | 30.203 | 1.296 | 23× | 1.808 | 0,06× | **1,4×** | 14× |
| accidents | 0,3 | 149,5 k | 107 | 81,8 | 1,3× | 438 | 4,1× | **5,4×** | 4,3× |
| accidents | 0,2 | 889,9 k | 370 | 183 | 2,0× | 870 | 2,4× | **4,8×** | 6,2× |
| accidents | 0,15 | 2,68 M | 929 | 263 | 3,5× | 1.336 | 1,4× | **5,1×** | 9,8× |
| accidents | 0,1 | 10,69 M | 4.511 | 1.016 | 4,4× | 2.479 | 0,5× | **2,4×** | 7,9× |
| T10I4D100K | 0,0002 | 129,9 k | 27,7 | 19,1 | 1,5× | 209 | 7,5× | **11×** | 14× |
| T10I4D100K | 0,0001 | 411,4 k | 61,4 | 27,7 | 2,2× | 281 | 4,6× | **10×** | 15× |
| T10I4D100K | 0,00005 | 1,92 M | 261 | 54,6 | 4,8× | 414 | 1,6× | **7,6×** | 18× |
| T10I4D100K | 0,00003 | 6,17 M | 971 | 187 | 5,2× | 660 | 0,7× | **3,5×** | 13× |
| retail | 0,0002 | 67,2 k | 21,1 | 17,7 | 1,2× | 126 | 6,0× | **7,1×** | 9,6× |
| retail | 0,0001 | 240,9 k | 44,9 | 24,3 | 1,8× | 168 | 3,7× | **6,9×** | 11× |
| retail | 0,00005 | 1,51 M | 329 | 54,0 | 6,1× | 272 | 0,8× | **5,0×** | 15× |
| retail | 0,00003 | 20,65 M | 6.885 | 718 | 9,6× | 861 | 0,1× | **1,2×** | 13× |
| kosarak | 0,002 | 39,5 k | 52,3 | 47,8 | 1,1× | 968 | 19× | **20×** | 14× |
| kosarak | 0,001 | 759,4 k | 265 | 79,2 | 3,3× | 1.610 | 6,1× | **20×** | 21× |
| kosarak | 0,0009 | 1,79 M | 645 | 104 | 6,2× | 1.794 | 2,8× | **17×** | 25× |
| kosarak | 0,00085 | 6,46 M | 2.925 | 424 | 6,9× | 2.118 | 0,7× | **5,0×** | 18× |

GPU dinâmica mais lenta que o Borgelt ponta a ponta: **13 → 2 de 24** configurações; razão Borgelt / GPU (média geométrica) 0,7× → **3,7×**.

### Bases grandes

| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 1,6 k | 814 | 787 | 1,0× | 17.924 | 22× | **23×** | 7,4× |
| webdocs | 0,1 | 217,8 k | 4.422 | 4.341 | 1,0× | 67.050 | 15× | **15×** | 14× |
| webdocs | 0,08 | 1,48 M | 12.958 | 12.248 | 1,1× | 104.446 | 8,1× | **8,5×** | 8,8× |
| T10I4D10M | 0,001 | 32,0 k | 457 | 451 | 1,0× | 19.000 | 42× | **42×** | 64× |
| T10I4D10M | 0,0002 | 116,7 k | 1.378 | 1.371 | 1,0× | 28.986 | 21× | **21×** | 30× |
| T10I4D10M | 0,0001 | 371,3 k | 2.860 | 2.802 | 1,0× | 34.615 | 12× | **12×** | 18× |
| T40I10D1M | 0,01 | 27,2 k | 724 | 718 | 1,0× | 28.579 | 39× | **40×** | 49× |
| T40I10D1M | 0,005 | 1,57 M | 2.512 | 2.083 | 1,2× | 44.926 | 18× | **22×** | 31× |
| T40I10D1M | 0,0025 | 6,05 M | 6.152 | 4.350 | 1,4× | 69.754 | 11× | **16×** | 24× |
| kosarak | 0,002 | 39,5 k | 52,9 | 48,0 | 1,1× | 957 | 18× | **20×** | 13× |
| kosarak | 0,001 | 759,4 k | 256 | 80,1 | 3,2× | 1.595 | 6,2× | **20×** | 21× |
| kosarak | 0,00085 | 6,46 M | 2.807 | 426 | 6,6× | 2.093 | 0,7× | **4,9×** | 18× |
| kosarak_x2 | 0,002 | 39,5 k | 80,8 | 76,3 | 1,1× | 1.435 | 18× | **19×** | 11× |
| kosarak_x2 | 0,001 | 759,4 k | 287 | 109 | 2,6× | 2.095 | 7,3× | **19×** | 18× |
| kosarak_x2 | 0,00085 | 6,46 M | 2.832 | 457 | 6,2× | 2.590 | 0,9× | **5,7×** | 17× |
| kosarak_x4 | 0,002 | 39,5 k | 137 | 135 | 1,0× | 2.385 | 17× | **18×** | 9,2× |
| kosarak_x4 | 0,001 | 759,4 k | 344 | 166 | 2,1× | 3.060 | 8,9× | **18×** | 16× |
| kosarak_x4 | 0,00085 | 6,46 M | 2.896 | 518 | 5,6× | 3.576 | 1,2× | **6,9×** | 17× |
| kosarak_x8 | 0,002 | 39,5 k | 250 | 248 | 1,0× | 4.318 | 17× | **17×** | 8,7× |
| kosarak_x8 | 0,001 | 759,4 k | 459 | 280 | 1,6× | 5.088 | 11× | **18×** | 15× |
| kosarak_x8 | 0,00085 | 6,46 M | 3.018 | 632 | 4,8× | 5.598 | 1,9× | **8,9×** | 16× |

GPU dinâmica mais lenta que o Borgelt ponta a ponta: **2 → 0 de 21** configurações; razão Borgelt / GPU (média geométrica) 9,1× → **16×**.

## 3. Onde fica o tempo da saída na GPU agora

Configurações com mais itemsets do conjunto reduzido. Na saída canônica, a subetapa `transferencia_d2h_ordenacao` inclui a cópia do texto ordenado para o host ("ordenação + cópia"); "resto do D2H" = `transferencia_d2h` − formatação − ordenação + cópia (na saída em qualquer ordem, é a cópia do texto).

| Dataset | minsup | Itemsets | Mineração | Formatação na GPU | Ordenação + cópia | Resto do D2H | Escrita (`fwrite`) | Total | D2H + escrita antes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| mushroom | 0,01 | 90,75 M | 222 | 66,0 | 521 | 9,95 | 468 | 1.296 | 29.963 |
| mushroom | 0,02 | 22,56 M | 39,1 | 15,5 | 118 | -0,0042 | 118 | 297 | 5.967 |
| retail | 0,00003 | 20,65 M | 418 | 16,8 | 145 | 0,018 | 127 | 718 | 6.460 |
| chess | 0,35 | 15,11 M | 270 | 10,4 | 86,5 | 0,0099 | 79,8 | 453 | 4.245 |
| accidents | 0,1 | 10,69 M | 847 | 7,97 | 62,2 | 5,43 | 58,1 | 1.016 | 3.638 |
| mushroom | 0,03 | 9,99 M | 28,7 | 6,92 | 50,4 | -0,059 | 51,9 | 144 | 2.465 |
| kosarak | 0,00085 | 6,46 M | 287 | 6,58 | 50,8 | -0,0081 | 47,9 | 424 | 2.608 |
| chess | 0,4 | 6,44 M | 124 | 4,23 | 33,5 | 0,015 | 34,3 | 201 | 1.678 |

A formatação e a ordenação na GPU são pequenas. O que sobra é copiar o texto para memória paginável (sem *pinned*: ~8 GB/s quando o buffer usa páginas enormes, ≥ 32 MB, e 2–3 GB/s abaixo disso, por causa das faltas de página na primeira escrita) e gravá-lo no cache de páginas. Os dois são o alvo da etapa 3.3 (memória *pinned*).

## 4. Leituras

- **Suportes padrão:** a GPU dinâmica perde do Borgelt ponta a ponta em 6 configurações: chess 0,8 (7,15 contra 2,65 ms), chess 0,7 (9,23 contra 4,70 ms), chess 0,6 (16,3 contra 12,9 ms), mushroom 0,3 (7,48 contra 5,01 ms), mushroom 0,2 (12,4 contra 6,99 ms), mushroom 0,1 (26,1 contra 17,1 ms).
- **Suportes reduzidos:** a GPU dinâmica perde do Borgelt ponta a ponta em 2 configurações: chess 0,4 (201 contra 186 ms), chess 0,35 (453 contra 413 ms).
- **Bases grandes:** a GPU dinâmica perde do Borgelt ponta a ponta em 0 configurações.
- Nas configurações em que o Borgelt leva poucos ms, o que pesa na GPU são custos fixos (leitura, alocação, lançamentos), não a saída.
- Nas configurações grandes em que a GPU perde na saída canônica, a diferença é a própria ordenação canônica, que o Borgelt não faz (ele escreve na ordem da busca): compare com `reports/relatorio_saida_qualquer_ordem.md`, em que a GPU não perde nelas.
- Nas saídas pequenas, a ordenação na GPU tem um custo fixo de 0,2–0,8 ms (várias rodadas de kernels e alocações), e a escrita no host em várias threads custa 0,1–0,5 ms a mais (criação das threads): somam pouco, mas aparecem como "pior" nas comparações por configuração (`results/comparacao_escrita/`).

