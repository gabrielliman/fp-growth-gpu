# Saída em qualquer ordem (`--out-order any`)

Etapa 3.2, passo 0, de `docs/plano_proximos_passos.md`. Com `--out-order any`, as nossas implementações escrevem as linhas `i1 i2 … (suporte)` na ordem em que a mineração as produz e com os itens na ordem da busca, sem ordenar, como o Borgelt. Na GPU, a GPU formata as linhas (subetapa `transferencia_d2h_formatacao`), copia só o texto e o host faz um `fwrite` (etapa `escrita`). A saída canônica continua o padrão e a regra de corretude.

**Validação.** O benchmark compara o resumo do arquivo (`fpg_canon --summary`: contagem, soma dos suportes e hash independente da ordem), calculado depois do tempo medido, com o do sequencial no mesmo modo; todas as execuções abaixo são válidas. Fora do benchmark, `fpg_canon` converte a saída para a forma canônica, igual byte a byte à do sequencial, e a suíte de testes (seção 9) confere o mesmo nas bases à mão e aleatórias, com estouros de arena e raízes emitidas no host.

**Antes e depois.** Antes: rodada canônica do mesmo conjunto, já com a leitura paralela (etapa 3.1), guardada em `results/pre_write/`. Depois: `results/any_order/<conjunto>/`. Mediana de 5 execuções na RTX 4090 do slot x16. O Borgelt não muda e serve de controle da deriva entre as rodadas. Gerado por `scripts/relatorio_escrita.py qualquer`.

## 1. Custo da saída (escrita + D2H), antes → depois

Escrita mais, na GPU, a transferência D2H, onde ficam a formatação e a ordenação na GPU. Cada célula: média geométrica da razão antes/depois e soma das medianas das configurações do conjunto.

| Conjunto | Sequencial | OpenMP | GPU estática | GPU dinâmica |
| --- | ---: | ---: | ---: | ---: |
| suportes padrão | 7,6× (1,84 → 0,24 s) | 8,0× (1,96 → 0,25 s) | 12× (1,53 → 0,08 s) | 12× (1,54 → 0,08 s) |
| suportes reduzidos | 8,4× (73,95 → 7,42 s) | 7,8× (73,29 → 7,50 s) | 21× (60,66 → 1,97 s) | 21× (61,98 → 2,00 s) |
| bases grandes | 7,0× (16,31 → 1,75 s) | 6,5× (17,33 → 1,80 s) | 11× (13,03 → 0,64 s) | 11× (13,94 → 0,64 s) |

## 2. Tempo total: GPU dinâmica × Borgelt

### Suportes padrão

| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,8 | 8,2 k | 7,39 | 5,01 | 1,5× | 3,08 | 0,4× | **0,6×** | 0,9× |
| chess | 0,7 | 48,7 k | 14,4 | 6,25 | 2,3× | 4,75 | 0,3× | **0,8×** | 2,2× |
| chess | 0,6 | 254,9 k | 53,7 | 12,8 | 4,2× | 12,8 | 0,2× | **1,0×** | 4,9× |
| chess | 0,5 | 1,27 M | 286 | 30,3 | 9,4× | 45,0 | 0,2× | **1,5×** | 9,1× |
| mushroom | 0,3 | 2,7 k | 7,28 | 5,37 | 1,4× | 4,79 | 0,7× | **0,9×** | 0,6× |
| mushroom | 0,2 | 53,6 k | 18,7 | 9,62 | 1,9× | 7,11 | 0,4× | **0,7×** | 1,1× |
| mushroom | 0,1 | 574,4 k | 125 | 22,8 | 5,5× | 18,0 | 0,1× | **0,8×** | 3,1× |
| mushroom | 0,05 | 3,76 M | 864 | 56,6 | 15× | 84,3 | 0,10× | **1,5×** | 6,8× |
| accidents | 0,8 | 149 | 28,8 | 27,1 | 1,1× | 244 | 8,5× | **9,0×** | 2,4× |
| accidents | 0,6 | 2,1 k | 37,0 | 35,8 | 1,0× | 302 | 8,2× | **8,5×** | 3,0× |
| accidents | 0,4 | 32,5 k | 61,4 | 57,9 | 1,1× | 397 | 6,5× | **6,9×** | 3,9× |
| accidents | 0,3 | 149,5 k | 104 | 88,9 | 1,2× | 446 | 4,3× | **5,0×** | 3,8× |
| T10I4D100K | 0,01 | 385 | 12,7 | 9,64 | 1,3× | 57,8 | 4,6× | **6,0×** | 7,0× |
| T10I4D100K | 0,005 | 1,1 k | 11,7 | 10,6 | 1,1× | 74,2 | 6,3× | **7,0×** | 9,6× |
| T10I4D100K | 0,002 | 13,3 k | 15,2 | 9,64 | 1,6× | 90,6 | 6,0× | **9,4×** | 13× |
| T10I4D100K | 0,001 | 27,5 k | 15,5 | 10,4 | 1,5× | 108 | 7,0× | **10×** | 13× |
| retail | 0,01 | 159 | 10,5 | 8,98 | 1,2× | 39,5 | 3,7× | **4,4×** | 1,7× |
| retail | 0,005 | 580 | 12,2 | 9,63 | 1,3× | 43,9 | 3,6× | **4,6×** | 2,5× |
| retail | 0,002 | 2,7 k | 11,5 | 10,0 | 1,1× | 60,6 | 5,3× | **6,0×** | 5,5× |
| retail | 0,001 | 7,6 k | 13,6 | 13,1 | 1,0× | 76,4 | 5,6× | **5,8×** | 5,7× |
| kosarak | 0,01 | 383 | 35,5 | 34,6 | 1,0× | 421 | 12× | **12×** | 3,3× |
| kosarak | 0,005 | 1,6 k | 38,2 | 36,1 | 1,1× | 525 | 14× | **15×** | 6,6× |
| kosarak | 0,002 | 39,5 k | 52,4 | 46,0 | 1,1× | 971 | 19× | **21×** | 14× |
| kosarak | 0,001 | 759,4 k | 254 | 75,2 | 3,4× | 1.608 | 6,3× | **21×** | 21× |

GPU dinâmica mais lenta que o Borgelt ponta a ponta: **8 → 6 de 24** configurações; razão Borgelt / GPU (média geométrica) 2,3× → **4,0×**.

### Suportes reduzidos

| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,5 | 1,27 M | 299 | 30,4 | 9,8× | 43,8 | 0,1× | **1,4×** | 9,1× |
| chess | 0,45 | 2,83 M | 709 | 59,4 | 12× | 88,6 | 0,1× | **1,5×** | 10,0× |
| chess | 0,4 | 6,44 M | 1.811 | 180 | 10× | 187 | 0,1× | **1,0×** | 7,6× |
| chess | 0,35 | 15,11 M | 4.531 | 401 | 11× | 410 | 0,09× | **1,0×** | 7,5× |
| mushroom | 0,05 | 3,76 M | 919 | 57,3 | 16× | 82,9 | 0,09× | **1,4×** | 6,7× |
| mushroom | 0,03 | 9,99 M | 2.500 | 117 | 21× | 209 | 0,08× | **1,8×** | 9,9× |
| mushroom | 0,02 | 22,56 M | 6.016 | 228 | 26× | 450 | 0,07× | **2,0×** | 11× |
| mushroom | 0,01 | 90,75 M | 30.203 | 1.203 | 25× | 1.782 | 0,06× | **1,5×** | 8,1× |
| accidents | 0,3 | 149,5 k | 107 | 78,7 | 1,4× | 441 | 4,1× | **5,6×** | 4,3× |
| accidents | 0,2 | 889,9 k | 370 | 181 | 2,0× | 864 | 2,3× | **4,8×** | 5,8× |
| accidents | 0,15 | 2,68 M | 929 | 261 | 3,6× | 1.326 | 1,4× | **5,1×** | 8,3× |
| accidents | 0,1 | 10,69 M | 4.511 | 982 | 4,6× | 2.495 | 0,6× | **2,5×** | 6,0× |
| T10I4D100K | 0,0002 | 129,9 k | 27,7 | 16,6 | 1,7× | 211 | 7,6× | **13×** | 16× |
| T10I4D100K | 0,0001 | 411,4 k | 61,4 | 24,2 | 2,5× | 283 | 4,6× | **12×** | 17× |
| T10I4D100K | 0,00005 | 1,92 M | 261 | 49,9 | 5,2× | 418 | 1,6× | **8,4×** | 18× |
| T10I4D100K | 0,00003 | 6,17 M | 971 | 174 | 5,6× | 660 | 0,7× | **3,8×** | 11× |
| retail | 0,0002 | 67,2 k | 21,1 | 14,4 | 1,5× | 123 | 5,9× | **8,6×** | 12× |
| retail | 0,0001 | 240,9 k | 44,9 | 21,5 | 2,1× | 167 | 3,7× | **7,8×** | 12× |
| retail | 0,00005 | 1,51 M | 329 | 48,3 | 6,8× | 264 | 0,8× | **5,5×** | 13× |
| retail | 0,00003 | 20,65 M | 6.885 | 629 | 11× | 863 | 0,1× | **1,4×** | 6,6× |
| kosarak | 0,002 | 39,5 k | 52,3 | 45,7 | 1,1× | 963 | 18× | **21×** | 14× |
| kosarak | 0,001 | 759,4 k | 265 | 75,1 | 3,5× | 1.607 | 6,1× | **21×** | 21× |
| kosarak | 0,0009 | 1,79 M | 645 | 96,9 | 6,7× | 1.788 | 2,8× | **18×** | 25× |
| kosarak | 0,00085 | 6,46 M | 2.925 | 395 | 7,4× | 2.111 | 0,7× | **5,3×** | 16× |

GPU dinâmica mais lenta que o Borgelt ponta a ponta: **13 → 0 de 24** configurações; razão Borgelt / GPU (média geométrica) 0,7× → **4,1×**.

### Bases grandes

| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 1,6 k | 814 | 805 | 1,0× | 18.241 | 22× | **23×** | 7,2× |
| webdocs | 0,1 | 217,8 k | 4.422 | 4.334 | 1,0× | 64.561 | 15× | **15×** | 14× |
| webdocs | 0,08 | 1,48 M | 12.958 | 12.198 | 1,1× | 108.222 | 8,4× | **8,9×** | 8,9× |
| T10I4D10M | 0,001 | 32,0 k | 457 | 457 | 1,0× | 19.205 | 42× | **42×** | 64× |
| T10I4D10M | 0,0002 | 116,7 k | 1.378 | 1.373 | 1,0× | 29.268 | 21× | **21×** | 30× |
| T10I4D10M | 0,0001 | 371,3 k | 2.860 | 2.782 | 1,0× | 34.800 | 12× | **13×** | 18× |
| T40I10D1M | 0,01 | 27,2 k | 724 | 703 | 1,0× | 28.512 | 39× | **41×** | 51× |
| T40I10D1M | 0,005 | 1,57 M | 2.512 | 2.060 | 1,2× | 45.093 | 18× | **22×** | 31× |
| T40I10D1M | 0,0025 | 6,05 M | 6.152 | 4.327 | 1,4× | 69.864 | 11× | **16×** | 24× |
| kosarak | 0,002 | 39,5 k | 52,9 | 45,5 | 1,2× | 974 | 18× | **21×** | 14× |
| kosarak | 0,001 | 759,4 k | 256 | 74,8 | 3,4× | 1.617 | 6,3× | **22×** | 22× |
| kosarak | 0,00085 | 6,46 M | 2.807 | 394 | 7,1× | 2.111 | 0,8× | **5,4×** | 16× |
| kosarak_x2 | 0,002 | 39,5 k | 80,8 | 72,9 | 1,1× | 1.437 | 18× | **20×** | 11× |
| kosarak_x2 | 0,001 | 759,4 k | 287 | 104 | 2,8× | 2.115 | 7,4× | **20×** | 18× |
| kosarak_x2 | 0,00085 | 6,46 M | 2.832 | 423 | 6,7× | 2.618 | 0,9× | **6,2×** | 16× |
| kosarak_x4 | 0,002 | 39,5 k | 137 | 130 | 1,1× | 2.381 | 17× | **18×** | 9,5× |
| kosarak_x4 | 0,001 | 759,4 k | 344 | 163 | 2,1× | 3.080 | 9,0× | **19×** | 16× |
| kosarak_x4 | 0,00085 | 6,46 M | 2.896 | 484 | 6,0× | 3.615 | 1,2× | **7,5×** | 15× |
| kosarak_x8 | 0,002 | 39,5 k | 250 | 243 | 1,0× | 4.276 | 17× | **18×** | 8,5× |
| kosarak_x8 | 0,001 | 759,4 k | 459 | 279 | 1,6× | 5.057 | 11× | **18×** | 14× |
| kosarak_x8 | 0,00085 | 6,46 M | 3.018 | 601 | 5,0× | 5.600 | 1,9× | **9,3×** | 15× |

GPU dinâmica mais lenta que o Borgelt ponta a ponta: **2 → 0 de 21** configurações; razão Borgelt / GPU (média geométrica) 9,2× → **16×**.

## 3. Onde fica o tempo da saída na GPU agora

Configurações com mais itemsets do conjunto reduzido. Na saída canônica, a subetapa `transferencia_d2h_ordenacao` inclui a cópia do texto ordenado para o host ("ordenação + cópia"); "resto do D2H" = `transferencia_d2h` − formatação − ordenação + cópia (na saída em qualquer ordem, é a cópia do texto).

| Dataset | minsup | Itemsets | Mineração | Formatação na GPU | Ordenação + cópia | Resto do D2H | Escrita (`fwrite`) | Total | D2H + escrita antes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| mushroom | 0,01 | 90,75 M | 229 | 66,2 | — | 425 | 473 | 1.203 | 29.963 |
| mushroom | 0,02 | 22,56 M | 38,8 | 16,1 | — | 54,0 | 111 | 228 | 5.967 |
| retail | 0,00003 | 20,65 M | 417 | 18,3 | — | 57,2 | 125 | 629 | 6.460 |
| chess | 0,35 | 15,11 M | 269 | 10,8 | — | 37,0 | 77,9 | 401 | 4.245 |
| accidents | 0,1 | 10,69 M | 830 | 8,27 | — | 52,3 | 56,8 | 982 | 3.638 |
| mushroom | 0,03 | 9,99 M | 28,4 | 7,22 | — | 23,5 | 51,5 | 117 | 2.465 |
| kosarak | 0,00085 | 6,46 M | 288 | 6,99 | — | 21,7 | 46,4 | 395 | 2.608 |
| chess | 0,4 | 6,44 M | 124 | 4,42 | — | 15,0 | 32,7 | 180 | 1.678 |

A formatação e a ordenação na GPU são pequenas. O que sobra é copiar o texto para memória paginável (sem *pinned*: ~8 GB/s quando o buffer usa páginas enormes, ≥ 32 MB, e 2–3 GB/s abaixo disso, por causa das faltas de página na primeira escrita) e gravá-lo no cache de páginas. Os dois são o alvo da etapa 3.3 (memória *pinned*).

## 4. Leituras

- **Suportes padrão:** a GPU dinâmica perde do Borgelt ponta a ponta em 6 configurações: chess 0,8 (5,01 contra 3,08 ms), chess 0,7 (6,25 contra 4,75 ms), chess 0,6 (12,8 contra 12,8 ms), mushroom 0,3 (5,37 contra 4,79 ms), mushroom 0,2 (9,62 contra 7,11 ms), mushroom 0,1 (22,8 contra 18,0 ms).
- **Suportes reduzidos:** a GPU dinâmica perde do Borgelt ponta a ponta em 0 configurações.
- **Bases grandes:** a GPU dinâmica perde do Borgelt ponta a ponta em 0 configurações.
- Nas configurações em que o Borgelt leva poucos ms, o que pesa na GPU são custos fixos (leitura, alocação, lançamentos), não a saída.
- A escrita das implementações de CPU também fica mais rápida sem ordenar (seção 1), mas a mineração delas domina o total.

