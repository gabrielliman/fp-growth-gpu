# Bases grandes: como o ganho da GPU escala com o tamanho da base

Etapa 2.2 de `docs/plano_proximos_passos.md`. Gerado por `scripts/relatorio_bases_grandes.py` a partir de `results/large/` (`FPG_SET=large`); mediana de 5 execuções na RTX 4090 do slot x16. Todas as execuções têm saída idêntica à do sequencial (Borgelt: mesma contagem; ver o relatório por fase). Apriori e Eclat em GPU com limite de 300 s; as demais com 600 s. Versão da etapa 3 (leitura paralela direto para a GPU, texto da saída gerado na GPU): as CPUs e as baselines vêm da rodada consolidada da etapa 3; a GPU estática e a dinâmica, da rodada do TODO 2.13 (etapas 4.1–4.3 mais falha antecipada na construção condicional, pré-construção também nas árvores dos estouros, passada única abortável e estouros em lote; ver NOTES.md). As medidas anteriores da GPU estão em `results/pre_lote2/large/`, `results/pre_lote/large/` e `results/pre_213/large/` (e, antes da etapa 4, em `results/pre_e4/large/`).

## 1. Bases

| Base | Tipo | Transações | Itens distintos | Tamanho médio | Arquivo |
| --- | --- | ---: | ---: | ---: | ---: |
| webdocs | real, transações longas | 1,69 M | 5,27 M | 177 | 1.413 MB |
| T10I4D10M | sintética, esparsa | 10,00 M | 843 | 10,1 | 376 MB |
| T40I10D1M | sintética, densa | 1,00 M | 930 | 39,6 | 147 MB |
| kosarak | real, esparsa | 990,0 k | 41,3 k | 8,10 | 31 MB |
| kosarak_x2 | kosarak ×2 | 1,98 M | 41,3 k | 8,10 | 61 MB |
| kosarak_x4 | kosarak ×4 | 3,96 M | 41,3 k | 8,10 | 122 MB |
| kosarak_x8 | kosarak ×8 | 7,92 M | 41,3 k | 8,10 | 244 MB |

webdocs vem do repositório FIMI; T10I4D10M e T40I10D1M do gerador IBM Quest (`scripts/build_ibmgen.sh`, semente fixa); kosarak ×k é o kosarak repetido k vezes (`scripts/replicate.py`). As réplicas usam os mesmos suportes relativos, então têm os mesmos itemsets (suportes ×k, conferido com `scripts/check_replicated.py`) e **a mesma FP-tree**, só com contadores ×k: a mineração faz o mesmo trabalho em todas as réplicas, e o que cresce com k é a leitura, a contagem, o pré-processamento e a construção.

## 2. Tempo total (leitura → escrita), ms

| Base | minsup | Itemsets | Sequencial (CPU) | Borgelt (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU dinâmica vs. seq. |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 503 | 407 | 14× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 3.625 | 1.104 | 55× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 9.939 | 2.210 | 49× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 332 | 330 | 89× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.225 | 525 | 79× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.864 | 657 | 77× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 667 | 342 | 104× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.721 | 739 | 88× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 7.463 | 1.821 | 59× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 64,8 | 39,8 | 16× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 571 | 65,2 | 26× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 5.622 | 348 | 22× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 87,0 | 63,1 | 13× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 597 | 87,5 | 23× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 5.628 | 374 | 21× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 127 | 103 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 638 | 128 | 21× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 5.676 | 414 | 21× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 207 | 183 | 12× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 723 | 214 | 19× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 5.775 | 500 | 20× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 167 | 68,3 | 80× | 31× | 13× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.216 | 765 | 78× | 14× | 2,4× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 9.439 | 1.851 | 59× | 9,2× | 1,6× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 181 | 187 | 155× | 57× | 8,7× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.042 | 371 | 111× | 33× | 13× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.650 | 494 | 102× | 28× | 26× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 588 | 288 | 124× | 27× | 2,1× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.586 | 664 | 98× | 20× | 2,0× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 7.238 | 1.672 | 63× | 12× | 2,5× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 44,4 | 18,9 | 33× | 12× | 6,4× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 541 | 33,4 | 47× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 5.508 | 233 | 27× | 6,4× | 16× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 49,5 | 25,1 | 32× | 15× | 8,7× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 549 | 40,7 | 45× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 5.497 | 240 | 27× | 7,5× | 22× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 57,7 | 33,0 | 36× | 20× | 13× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 559 | 50,4 | 49× | 24× | 30× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 5.511 | 251 | 28× | 9,3× | 34× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 73,8 | 49,2 | 39× | 25× | 17× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 580 | 71,1 | 52× | 32× | 40× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 5.548 | 272 | 31× | 13× | 56× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 27× | 155× | 54× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 6,4× | 57× | 17× | 0 de 21 |
| Apriori GPU | 1,6× | 56× | 11× | 0 de 21 |
| Eclat GPU | 2,4× | 136× | 17× | 0 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 324 | 5,33 | 11,5 | 20,1 | 8,73 | 28,0 | 0,587 | 0,215 | 407 | 80% | 0 | 1,2 k | 5.056 |
| webdocs | 0,1 | 324 | 5,33 | 11,5 | 32,9 | 35,9 | 685 | 1,73 | 4,65 | 1.104 | 30% | 209 | 163,0 k | 13.408 |
| webdocs | 0,08 | 324 | 5,31 | 11,5 | 40,0 | 44,6 | 1.755 | 5,86 | 11,5 | 2.210 | 15% | 680 | 1,09 M | 14.912 |
| T10I4D10M | 0,001 | 138 | 2,12 | 1,03 | 21,0 | 37,7 | 127 | 1,08 | 0,539 | 330 | 42% | 0 | 24,8 k | 11.168 |
| T10I4D10M | 0,0002 | 143 | 2,12 | 1,03 | 21,1 | 37,8 | 311 | 1,19 | 0,654 | 525 | 27% | 0 | 100,5 k | 12.960 |
| T10I4D10M | 0,0001 | 141 | 2,12 | 1,03 | 21,0 | 37,8 | 434 | 1,52 | 1,84 | 657 | 22% | 0 | 322,5 k | 14.112 |
| T40I10D1M | 0,01 | 50,4 | 0,860 | 0,427 | 5,09 | 19,6 | 263 | 1,07 | 0,242 | 342 | 15% | 0 | 24,5 k | 11.744 |
| T40I10D1M | 0,005 | 49,7 | 0,880 | 0,430 | 5,07 | 20,2 | 639 | 6,37 | 12,3 | 739 | 8% | 0 | 1,22 M | 15.712 |
| T40I10D1M | 0,0025 | 50,5 | 0,873 | 0,428 | 5,07 | 20,4 | 1.647 | 26,2 | 43,1 | 1.821 | 5% | 0 | 4,58 M | 22.272 |
| kosarak | 0,002 | 16,9 | 0,294 | 0,150 | 1,86 | 2,65 | 14,2 | 1,12 | 1,01 | 39,8 | 45% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 17,9 | 0,278 | 0,147 | 2,02 | 3,38 | 27,8 | 3,94 | 8,17 | 65,2 | 40% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 17,2 | 0,305 | 0,147 | 2,04 | 3,44 | 227 | 36,2 | 55,8 | 348 | 21% | 0 | 4,78 M | 7.168 |
| kosarak_x2 | 0,002 | 33,6 | 0,487 | 0,280 | 3,84 | 6,56 | 14,4 | 1,13 | 1,15 | 63,1 | 55% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 33,1 | 0,503 | 0,279 | 4,23 | 8,36 | 27,8 | 3,93 | 7,81 | 87,5 | 47% | 0 | 414,4 k | 6.048 |
| kosarak_x2 | 0,00085 | 32,8 | 0,487 | 0,280 | 4,29 | 8,79 | 227 | 36,5 | 58,1 | 374 | 24% | 0 | 4,78 M | 7.232 |
| kosarak_x4 | 0,002 | 65,8 | 0,786 | 0,863 | 7,48 | 10,6 | 14,1 | 1,12 | 0,995 | 103 | 65% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 64,3 | 0,776 | 0,865 | 8,24 | 13,8 | 27,6 | 4,00 | 7,17 | 128 | 56% | 0 | 414,4 k | 6.144 |
| kosarak_x4 | 0,00085 | 64,6 | 0,772 | 0,864 | 8,44 | 14,5 | 228 | 36,6 | 57,3 | 414 | 29% | 0 | 4,78 M | 7.360 |
| kosarak_x8 | 0,002 | 129 | 1,47 | 1,65 | 14,8 | 18,7 | 14,1 | 1,13 | 0,775 | 183 | 71% | 0 | 26,1 k | 6.240 |
| kosarak_x8 | 0,001 | 128 | 1,46 | 1,65 | 16,2 | 26,3 | 27,0 | 4,00 | 6,67 | 214 | 63% | 0 | 414,4 k | 6.368 |
| kosarak_x8 | 0,00085 | 128 | 1,47 | 1,65 | 16,6 | 27,5 | 226 | 36,7 | 57,3 | 500 | 37% | 0 | 4,78 M | 7.616 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 16,9 | 40,0 / 33,6 | 78,3 / 65,8 | 157 / 129 | 7,8× | 7,6× |
| contagem | 4,18 / 0,150 | 7,27 / 0,280 | 15,1 / 0,863 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,86 | 101 / 3,84 | 203 / 7,48 | 402 / 14,8 | 7,1× | 8,0× |
| construção | 187 / 2,65 | 318 / 6,56 | 580 / 10,6 | 1.126 / 18,7 | 6,0× | 7,1× |
| mineração | 375 / 14,2 | 373 / 14,4 | 385 / 14,1 | 381 / 14,1 | 1,0× | 1,0× |
| escrita | 8,61 / 1,01 | 8,86 / 1,15 | 8,91 / 0,995 | 8,82 / 0,775 | 1,0× | 0,8× |
| núcleo | 623 / 18,9 | 799 / 25,1 | 1.183 / 33,0 | 1.938 / 49,2 | 3,1× | 2,6× |
| total | 653 / 39,8 | 851 / 63,1 | 1.274 / 103 | 2.102 / 183 | 3,2× | 4,6× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 17,9 | 39,7 / 33,1 | 80,6 / 64,3 | 157 / 128 | 7,7× | 7,2× |
| contagem | 4,05 / 0,147 | 7,15 / 0,279 | 14,5 / 0,865 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,02 | 117 / 4,23 | 235 / 8,24 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 3,38 | 568 / 8,36 | 1.055 / 13,8 | 2.038 / 26,3 | 6,5× | 7,8× |
| mineração | 1.172 / 27,8 | 1.145 / 27,8 | 1.160 / 27,6 | 1.154 / 27,0 | 1,0× | 1,0× |
| escrita | 103 / 8,17 | 101 / 7,81 | 102 / 7,17 | 109 / 6,67 | 1,1× | 0,8× |
| núcleo | 1.557 / 33,4 | 1.838 / 40,7 | 2.463 / 50,4 | 3.690 / 71,1 | 2,4× | 2,1× |
| total | 1.679 / 65,2 | 1.976 / 87,5 | 2.651 / 128 | 3.964 / 214 | 2,4× | 3,3× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 17,2 | 39,9 / 32,8 | 79,2 / 64,6 | 158 / 128 | 7,9× | 7,4× |
| contagem | 4,07 / 0,147 | 7,39 / 0,280 | 14,5 / 0,864 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,04 | 122 / 4,29 | 240 / 8,44 | 481 / 16,6 | 7,1× | 8,1× |
| construção | 333 / 3,44 | 593 / 8,79 | 1.117 / 14,5 | 2.150 / 27,5 | 6,4× | 8,0× |
| mineração | 5.786 / 227 | 5.764 / 227 | 5.744 / 228 | 5.711 / 226 | 1,0× | 1,0× |
| escrita | 1.415 / 55,8 | 1.429 / 58,1 | 1.436 / 57,3 | 1.427 / 57,3 | 1,0× | 1,0× |
| núcleo | 6.191 / 233 | 6.486 / 240 | 7.115 / 251 | 8.371 / 272 | 1,4× | 1,2× |
| total | 7.612 / 348 | 7.972 / 374 | 8.636 / 414 | 9.965 / 500 | 1,3× | 1,4× |

