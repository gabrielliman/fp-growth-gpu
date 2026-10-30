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
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 505 | 454 | 13× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 3.931 | 3.782 | 16× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 11.426 | 11.593 | 9,4× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 328 | 366 | 80× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.225 | 536 | 77× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.851 | 666 | 76× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 668 | 383 | 93× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.692 | 774 | 84× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 8.876 | 2.173 | 49× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 63,2 | 40,8 | 16× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 556 | 64,4 | 26× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 9.573 | 434 | 18× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 86,6 | 63,3 | 13× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 583 | 87,8 | 23× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 9.596 | 460 | 17× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 126 | 102 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 625 | 130 | 20× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 9.590 | 502 | 17× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 206 | 183 | 11× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 706 | 214 | 19× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 9.715 | 585 | 17× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 166 | 130 | 42× | 16× | 6,6× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.523 | 3.406 | 18× | 3,2× | 0,5× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 10.929 | 11.076 | 9,8× | 1,5× | 0,3× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 181 | 216 | 135× | 49× | 7,6× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.044 | 381 | 108× | 32× | 13× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.641 | 508 | 99× | 27× | 25× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 589 | 329 | 108× | 24× | 1,8× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.555 | 697 | 93× | 19× | 2,0× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 8.652 | 2.023 | 52× | 10,0× | 2,1× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 42,5 | 19,1 | 33× | 12× | 6,3× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 525 | 33,7 | 46× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 9.462 | 319 | 19× | 4,7× | 12× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 48,9 | 25,6 | 31× | 15× | 8,5× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 535 | 40,9 | 45× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 9.468 | 325 | 20× | 5,5× | 16× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 56,8 | 33,1 | 36× | 20× | 13× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 546 | 50,4 | 49× | 24× | 30× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 9.430 | 338 | 21× | 6,9× | 25× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 72,6 | 49,3 | 39× | 25× | 17× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 565 | 71,5 | 52× | 32× | 40× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 9.492 | 357 | 23× | 9,6× | 43× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 9,8× | 135× | 41× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 1,5× | 49× | 13× | 0 de 21 |
| Apriori GPU | 0,3× | 43× | 8,2× | 2 de 21 |
| Eclat GPU | 0,5× | 104× | 13× | 2 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 308 | 5,30 | 11,5 | 20,2 | 8,74 | 90,0 | 0,589 | 0,220 | 454 | 68% | 0 | 1,2 k | 10.624 |
| webdocs | 0,1 | 319 | 5,30 | 11,5 | 32,9 | 35,9 | 3.326 | 17,0 | 4,51 | 3.782 | 9% | 209 | 163,0 k | 12.256 |
| webdocs | 0,08 | 312 | 5,31 | 11,5 | 40,0 | 44,6 | 10.980 | 59,0 | 10,3 | 11.593 | 3% | 678 | 1,09 M | 16.224 |
| T10I4D10M | 0,001 | 143 | 2,10 | 1,03 | 21,0 | 37,7 | 156 | 1,09 | 0,258 | 366 | 39% | 0 | 24,8 k | 11.168 |
| T10I4D10M | 0,0002 | 144 | 2,10 | 1,03 | 21,1 | 37,8 | 321 | 1,19 | 0,628 | 536 | 27% | 0 | 100,5 k | 12.960 |
| T10I4D10M | 0,0001 | 135 | 2,11 | 1,03 | 21,0 | 37,8 | 448 | 1,51 | 1,81 | 666 | 21% | 0 | 322,5 k | 14.112 |
| T40I10D1M | 0,01 | 50,2 | 0,892 | 0,428 | 5,10 | 19,6 | 304 | 1,07 | 0,229 | 383 | 13% | 0 | 24,5 k | 11.744 |
| T40I10D1M | 0,005 | 50,4 | 0,883 | 0,431 | 5,07 | 20,2 | 671 | 6,35 | 12,2 | 774 | 8% | 0 | 1,22 M | 15.744 |
| T40I10D1M | 0,0025 | 52,0 | 0,879 | 0,433 | 5,10 | 20,3 | 1.997 | 26,4 | 46,3 | 2.173 | 5% | 0 | 4,58 M | 22.272 |
| kosarak | 0,002 | 17,3 | 0,305 | 0,150 | 1,86 | 2,65 | 14,5 | 1,12 | 0,990 | 40,8 | 45% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 17,0 | 0,303 | 0,152 | 2,03 | 3,40 | 28,1 | 3,99 | 7,68 | 64,4 | 38% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 16,8 | 0,313 | 0,150 | 2,04 | 3,44 | 313 | 36,2 | 59,4 | 434 | 18% | 0 | 4,78 M | 6.240 |
| kosarak_x2 | 0,002 | 33,5 | 0,486 | 0,281 | 3,84 | 6,59 | 14,9 | 1,14 | 1,17 | 63,3 | 55% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 33,3 | 0,491 | 0,281 | 4,23 | 8,36 | 28,0 | 3,98 | 7,75 | 87,8 | 47% | 0 | 414,4 k | 6.048 |
| kosarak_x2 | 0,00085 | 33,7 | 0,493 | 0,281 | 4,32 | 8,79 | 312 | 36,6 | 60,9 | 460 | 21% | 0 | 4,78 M | 6.272 |
| kosarak_x4 | 0,002 | 65,2 | 0,786 | 0,864 | 7,48 | 10,5 | 14,2 | 1,13 | 1,00 | 102 | 65% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 66,1 | 0,776 | 0,865 | 8,24 | 13,8 | 27,6 | 3,99 | 7,19 | 130 | 56% | 0 | 414,4 k | 6.144 |
| kosarak_x4 | 0,00085 | 65,4 | 0,794 | 0,866 | 8,47 | 14,5 | 314 | 36,6 | 59,3 | 502 | 25% | 0 | 4,78 M | 6.432 |
| kosarak_x8 | 0,002 | 129 | 1,47 | 1,65 | 14,7 | 18,7 | 14,2 | 1,12 | 0,791 | 183 | 71% | 0 | 26,1 k | 6.272 |
| kosarak_x8 | 0,001 | 129 | 1,48 | 1,65 | 16,2 | 26,3 | 27,3 | 3,95 | 6,82 | 214 | 63% | 0 | 414,4 k | 6.400 |
| kosarak_x8 | 0,00085 | 128 | 1,46 | 1,65 | 16,6 | 27,5 | 311 | 36,6 | 59,6 | 585 | 32% | 0 | 4,78 M | 6.656 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 17,3 | 40,0 / 33,5 | 78,3 / 65,2 | 157 / 129 | 7,8× | 7,5× |
| contagem | 4,18 / 0,150 | 7,27 / 0,281 | 15,1 / 0,864 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,86 | 101 / 3,84 | 203 / 7,48 | 402 / 14,7 | 7,1× | 7,9× |
| construção | 187 / 2,65 | 318 / 6,59 | 580 / 10,5 | 1.126 / 18,7 | 6,0× | 7,0× |
| mineração | 375 / 14,5 | 373 / 14,9 | 385 / 14,2 | 381 / 14,2 | 1,0× | 1,0× |
| escrita | 8,61 / 0,990 | 8,86 / 1,17 | 8,91 / 1,00 | 8,82 / 0,791 | 1,0× | 0,8× |
| núcleo | 623 / 19,1 | 799 / 25,6 | 1.183 / 33,1 | 1.938 / 49,3 | 3,1× | 2,6× |
| total | 653 / 40,8 | 851 / 63,3 | 1.274 / 102 | 2.102 / 183 | 3,2× | 4,5× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 17,0 | 39,7 / 33,3 | 80,6 / 66,1 | 157 / 129 | 7,7× | 7,6× |
| contagem | 4,05 / 0,152 | 7,15 / 0,281 | 14,5 / 0,865 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,03 | 117 / 4,23 | 235 / 8,24 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 3,40 | 568 / 8,36 | 1.055 / 13,8 | 2.038 / 26,3 | 6,5× | 7,7× |
| mineração | 1.172 / 28,1 | 1.145 / 28,0 | 1.160 / 27,6 | 1.154 / 27,3 | 1,0× | 1,0× |
| escrita | 103 / 7,68 | 101 / 7,75 | 102 / 7,19 | 109 / 6,82 | 1,1× | 0,9× |
| núcleo | 1.557 / 33,7 | 1.838 / 40,9 | 2.463 / 50,4 | 3.690 / 71,5 | 2,4× | 2,1× |
| total | 1.679 / 64,4 | 1.976 / 87,8 | 2.651 / 130 | 3.964 / 214 | 2,4× | 3,3× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 16,8 | 39,9 / 33,7 | 79,2 / 65,4 | 158 / 128 | 7,9× | 7,6× |
| contagem | 4,07 / 0,150 | 7,39 / 0,281 | 14,5 / 0,866 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,04 | 122 / 4,32 | 240 / 8,47 | 481 / 16,6 | 7,1× | 8,1× |
| construção | 333 / 3,44 | 593 / 8,79 | 1.117 / 14,5 | 2.150 / 27,5 | 6,4× | 8,0× |
| mineração | 5.786 / 313 | 5.764 / 312 | 5.744 / 314 | 5.711 / 311 | 1,0× | 1,0× |
| escrita | 1.415 / 59,4 | 1.429 / 60,9 | 1.436 / 59,3 | 1.427 / 59,6 | 1,0× | 1,0× |
| núcleo | 6.191 / 319 | 6.486 / 325 | 7.115 / 338 | 8.371 / 357 | 1,4× | 1,1× |
| total | 7.612 / 434 | 7.972 / 460 | 8.636 / 502 | 9.965 / 585 | 1,3× | 1,3× |

