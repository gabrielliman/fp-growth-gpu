# Bases grandes: como o ganho da GPU escala com o tamanho da base

Etapa 2.2 de `docs/plano_proximos_passos.md`. Gerado por `scripts/relatorio_bases_grandes.py` a partir de `results/large/` (`FPG_SET=large`); mediana de 5 execuções na RTX 4090 do slot x16. Todas as execuções têm saída idêntica à do sequencial (Borgelt: mesma contagem; ver o relatório por fase). Apriori e Eclat em GPU com limite de 300 s; as demais com 600 s. Versão da etapa 3 (leitura paralela direto para a GPU, texto da saída gerado na GPU): as CPUs e as baselines vêm da rodada consolidada da etapa 3; a GPU estática e a dinâmica, da rodada das etapas 4.1 e 4.2 (construção por radix e pré-construção das árvores condicionais gigantes; ver NOTES.md). As medidas anteriores da GPU estão em `results/pre_e4/large/`.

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
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 505 | 461 | 13× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 3.931 | 3.812 | 16× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 11.426 | 11.636 | 9,4× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 328 | 364 | 80× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.225 | 532 | 78× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.851 | 673 | 75× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 668 | 381 | 94× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.692 | 770 | 85× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 8.876 | 2.172 | 49× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 63,2 | 39,7 | 16× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 556 | 64,1 | 26× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 9.573 | 430 | 18× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 86,6 | 63,0 | 14× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 583 | 88,5 | 22× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 9.596 | 460 | 17× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 126 | 102 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 625 | 131 | 20× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 9.590 | 501 | 17× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 206 | 181 | 12× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 706 | 214 | 19× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 9.715 | 580 | 17× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 166 | 130 | 42× | 16× | 6,6× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.523 | 3.415 | 18× | 3,2× | 0,5× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 10.929 | 11.088 | 9,8× | 1,5× | 0,3× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 181 | 217 | 134× | 49× | 7,5× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.044 | 382 | 108× | 32× | 13× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.641 | 508 | 99× | 27× | 25× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 589 | 328 | 109× | 24× | 1,8× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.555 | 694 | 93× | 19× | 2,0× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 8.652 | 2.022 | 52× | 10,0× | 2,1× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 42,5 | 19,2 | 32× | 12× | 6,3× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 525 | 33,3 | 47× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 9.462 | 314 | 20× | 4,8× | 12× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 48,9 | 25,5 | 31× | 15× | 8,5× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 535 | 41,1 | 45× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 9.468 | 326 | 20× | 5,5× | 16× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 56,8 | 33,4 | 35× | 20× | 13× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 546 | 50,6 | 49× | 24× | 30× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 9.430 | 336 | 21× | 7,0× | 25× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 72,6 | 49,4 | 39× | 25× | 17× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 565 | 71,4 | 52× | 32× | 40× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 9.492 | 354 | 24× | 9,7× | 43× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 9,8× | 134× | 41× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 1,5× | 49× | 13× | 0 de 21 |
| Apriori GPU | 0,3× | 43× | 8,2× | 2 de 21 |
| Eclat GPU | 0,5× | 104× | 13× | 2 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 315 | 5,30 | 11,5 | 20,1 | 8,73 | 89,9 | 0,593 | 0,153 | 461 | 68% | 0 | 1,2 k | 10.624 |
| webdocs | 0,1 | 318 | 5,31 | 11,5 | 33,0 | 35,9 | 3.335 | 17,1 | 4,50 | 3.812 | 8% | 209 | 163,0 k | 12.256 |
| webdocs | 0,08 | 316 | 5,29 | 11,5 | 40,1 | 44,6 | 10.992 | 59,0 | 10,4 | 11.636 | 3% | 678 | 1,09 M | 16.224 |
| T10I4D10M | 0,001 | 143 | 2,10 | 1,03 | 21,0 | 37,7 | 157 | 1,10 | 0,261 | 364 | 39% | 0 | 24,8 k | 11.168 |
| T10I4D10M | 0,0002 | 140 | 2,11 | 1,03 | 21,1 | 37,8 | 322 | 1,19 | 0,620 | 532 | 26% | 0 | 100,5 k | 12.960 |
| T10I4D10M | 0,0001 | 141 | 2,10 | 1,03 | 21,0 | 37,8 | 448 | 1,51 | 1,81 | 673 | 21% | 0 | 322,5 k | 14.112 |
| T40I10D1M | 0,01 | 50,2 | 0,897 | 0,431 | 5,09 | 19,6 | 303 | 1,09 | 0,231 | 381 | 13% | 0 | 24,5 k | 11.744 |
| T40I10D1M | 0,005 | 50,3 | 0,865 | 0,430 | 5,07 | 20,2 | 669 | 6,36 | 12,2 | 770 | 8% | 0 | 1,22 M | 15.744 |
| T40I10D1M | 0,0025 | 51,7 | 0,883 | 0,431 | 5,07 | 20,3 | 1.996 | 26,4 | 45,7 | 2.172 | 4% | 0 | 4,58 M | 22.272 |
| kosarak | 0,002 | 17,1 | 0,275 | 0,149 | 1,85 | 2,66 | 14,6 | 1,13 | 0,983 | 39,7 | 45% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 17,3 | 0,305 | 0,149 | 2,01 | 3,37 | 27,7 | 3,98 | 7,70 | 64,1 | 39% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 17,2 | 0,301 | 0,148 | 2,04 | 3,46 | 308 | 36,2 | 58,8 | 430 | 18% | 0 | 4,78 M | 6.240 |
| kosarak_x2 | 0,002 | 33,3 | 0,488 | 0,280 | 3,85 | 6,57 | 14,8 | 1,14 | 1,14 | 63,0 | 55% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 33,5 | 0,484 | 0,281 | 4,25 | 8,35 | 28,2 | 3,98 | 7,85 | 88,5 | 47% | 0 | 414,4 k | 6.048 |
| kosarak_x2 | 0,00085 | 34,0 | 0,500 | 0,280 | 4,30 | 8,81 | 312 | 36,6 | 60,7 | 460 | 21% | 0 | 4,78 M | 6.272 |
| kosarak_x4 | 0,002 | 65,0 | 0,793 | 0,865 | 7,48 | 10,5 | 14,5 | 1,12 | 0,980 | 102 | 65% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 66,2 | 0,772 | 0,865 | 8,24 | 13,8 | 27,7 | 4,00 | 7,17 | 131 | 56% | 0 | 414,4 k | 6.144 |
| kosarak_x4 | 0,00085 | 65,0 | 0,777 | 0,864 | 8,44 | 14,5 | 312 | 36,6 | 60,0 | 501 | 25% | 0 | 4,78 M | 6.432 |
| kosarak_x8 | 0,002 | 127 | 1,46 | 1,65 | 14,7 | 18,7 | 14,3 | 1,12 | 0,790 | 181 | 70% | 0 | 26,1 k | 6.272 |
| kosarak_x8 | 0,001 | 129 | 1,48 | 1,65 | 16,2 | 26,4 | 27,2 | 3,97 | 6,70 | 214 | 63% | 0 | 414,4 k | 6.400 |
| kosarak_x8 | 0,00085 | 128 | 1,46 | 1,65 | 16,6 | 27,5 | 308 | 36,6 | 58,9 | 580 | 32% | 0 | 4,78 M | 6.656 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 17,1 | 40,0 / 33,3 | 78,3 / 65,0 | 157 / 127 | 7,8× | 7,4× |
| contagem | 4,18 / 0,149 | 7,27 / 0,280 | 15,1 / 0,865 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,85 | 101 / 3,85 | 203 / 7,48 | 402 / 14,7 | 7,1× | 8,0× |
| construção | 187 / 2,66 | 318 / 6,57 | 580 / 10,5 | 1.126 / 18,7 | 6,0× | 7,0× |
| mineração | 375 / 14,6 | 373 / 14,8 | 385 / 14,5 | 381 / 14,3 | 1,0× | 1,0× |
| escrita | 8,61 / 0,983 | 8,86 / 1,14 | 8,91 / 0,980 | 8,82 / 0,790 | 1,0× | 0,8× |
| núcleo | 623 / 19,2 | 799 / 25,5 | 1.183 / 33,4 | 1.938 / 49,4 | 3,1× | 2,6× |
| total | 653 / 39,7 | 851 / 63,0 | 1.274 / 102 | 2.102 / 181 | 3,2× | 4,6× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 17,3 | 39,7 / 33,5 | 80,6 / 66,2 | 157 / 129 | 7,7× | 7,4× |
| contagem | 4,05 / 0,149 | 7,15 / 0,281 | 14,5 / 0,865 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,01 | 117 / 4,25 | 235 / 8,24 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 3,37 | 568 / 8,35 | 1.055 / 13,8 | 2.038 / 26,4 | 6,5× | 7,8× |
| mineração | 1.172 / 27,7 | 1.145 / 28,2 | 1.160 / 27,7 | 1.154 / 27,2 | 1,0× | 1,0× |
| escrita | 103 / 7,70 | 101 / 7,85 | 102 / 7,17 | 109 / 6,70 | 1,1× | 0,9× |
| núcleo | 1.557 / 33,3 | 1.838 / 41,1 | 2.463 / 50,6 | 3.690 / 71,4 | 2,4× | 2,1× |
| total | 1.679 / 64,1 | 1.976 / 88,5 | 2.651 / 131 | 3.964 / 214 | 2,4× | 3,3× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 17,2 | 39,9 / 34,0 | 79,2 / 65,0 | 158 / 128 | 7,9× | 7,4× |
| contagem | 4,07 / 0,148 | 7,39 / 0,280 | 14,5 / 0,864 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,04 | 122 / 4,30 | 240 / 8,44 | 481 / 16,6 | 7,1× | 8,1× |
| construção | 333 / 3,46 | 593 / 8,81 | 1.117 / 14,5 | 2.150 / 27,5 | 6,4× | 7,9× |
| mineração | 5.786 / 308 | 5.764 / 312 | 5.744 / 312 | 5.711 / 308 | 1,0× | 1,0× |
| escrita | 1.415 / 58,8 | 1.429 / 60,7 | 1.436 / 60,0 | 1.427 / 58,9 | 1,0× | 1,0× |
| núcleo | 6.191 / 314 | 6.486 / 326 | 7.115 / 336 | 8.371 / 354 | 1,4× | 1,1× |
| total | 7.612 / 430 | 7.972 / 460 | 8.636 / 501 | 9.965 / 580 | 1,3× | 1,3× |

