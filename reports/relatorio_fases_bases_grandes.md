# Bases grandes: como o ganho da GPU escala com o tamanho da base

Etapa 2.2 de `docs/plano_proximos_passos.md`. Gerado por `scripts/relatorio_bases_grandes.py` a partir de `results/large/` (`FPG_SET=large`); mediana de 5 execuções na RTX 4090 do slot x16. Todas as execuções têm saída idêntica à do sequencial (Borgelt: mesma contagem; ver o relatório por fase). Apriori e Eclat em GPU com limite de 300 s; as demais com 600 s. Versão da etapa 3 (leitura paralela direto para a GPU, texto da saída gerado na GPU): as CPUs e as baselines vêm da rodada consolidada da etapa 3; a GPU estática e a dinâmica, de uma rodada focada logo depois, com a correção das páginas grandes nos buffers da saída (ver NOTES.md, etapa 3.3). As medidas anteriores estão em `results/pre_e3/large/`.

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
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 508 | 646 | 9,1× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 4.109 | 4.169 | 14× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 11.669 | 12.080 | 9,1× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 375 | 375 | 78× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.267 | 1.279 | 32× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.903 | 2.705 | 19× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 665 | 690 | 52× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.687 | 2.045 | 32× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 8.874 | 4.329 | 25× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 63,7 | 41,4 | 16× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 557 | 62,7 | 27× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 9.568 | 403 | 19× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 89,4 | 64,1 | 13× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 576 | 87,7 | 23× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 9.584 | 429 | 19× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 131 | 109 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 624 | 132 | 20× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 9.538 | 512 | 17× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 217 | 196 | 11× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 713 | 220 | 18× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 9.704 | 566 | 18× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 182 | 308 | 18× | 6,9× | 2,8× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.720 | 3.764 | 16× | 2,9× | 0,5× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 11.174 | 11.542 | 9,4× | 1,5× | 0,3× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 236 | 237 | 123× | 45× | 6,9× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.093 | 1.103 | 37× | 11× | 4,4× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.700 | 2.486 | 20× | 5,5× | 5,1× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 588 | 608 | 59× | 13× | 1,0× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.553 | 1.895 | 34× | 7,0× | 0,7× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 8.649 | 4.083 | 26× | 5,0× | 1,0× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 43,5 | 20,4 | 31× | 11× | 5,9× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 528 | 33,1 | 47× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 9.458 | 294 | 21× | 5,1× | 13× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 52,8 | 26,3 | 30× | 14× | 8,3× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 532 | 40,3 | 46× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 9.457 | 301 | 22× | 6,0× | 18× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 62,9 | 39,7 | 30× | 17× | 11× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 548 | 55,1 | 45× | 22× | 28× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 9.373 | 317 | 22× | 7,4× | 27× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 87,6 | 65,0 | 30× | 19× | 13× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 575 | 82,6 | 45× | 27× | 35× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 9.482 | 345 | 24× | 9,9× | 44× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 9,4× | 123× | 30× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 1,5× | 45× | 9,7× | 0 de 21 |
| Apriori GPU | 0,3× | 44× | 6,0× | 4 de 21 |
| Eclat GPU | 0,4× | 107× | 9,3× | 3 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 314 | 5,30 | 11,2 | 20,1 | 25,9 | 251 | 3,10 | 0,219 | 646 | 49% | 37 | 1,2 k | 10.720 |
| webdocs | 0,1 | 300 | 5,31 | 11,2 | 32,9 | 53,2 | 3.667 | 24,1 | 3,38 | 4.169 | 7% | 291 | 163,0 k | 12.256 |
| webdocs | 0,08 | 311 | 5,33 | 11,2 | 40,2 | 62,1 | 11.428 | 63,3 | 9,39 | 12.080 | 3% | 757 | 1,09 M | 14.208 |
| T10I4D10M | 0,001 | 134 | 2,09 | 1,03 | 21,1 | 89,8 | 125 | 1,10 | 0,739 | 375 | 36% | 0 | 24,8 k | 11.136 |
| T10I4D10M | 0,0002 | 135 | 2,10 | 1,03 | 21,1 | 90,2 | 990 | 13,5 | 1,37 | 1.279 | 11% | 159 | 100,5 k | 12.864 |
| T10I4D10M | 0,0001 | 132 | 2,11 | 1,03 | 21,1 | 90,2 | 2.374 | 24,5 | 2,94 | 2.705 | 5% | 273 | 322,5 k | 15.136 |
| T40I10D1M | 0,01 | 49,3 | 0,868 | 0,427 | 5,10 | 23,8 | 578 | 9,08 | 0,442 | 690 | 7% | 115 | 24,5 k | 11.424 |
| T40I10D1M | 0,005 | 48,0 | 0,873 | 0,426 | 5,08 | 24,6 | 1.865 | 31,3 | 10,9 | 2.045 | 3% | 285 | 1,22 M | 17.664 |
| T40I10D1M | 0,0025 | 49,5 | 0,893 | 0,429 | 5,09 | 24,7 | 4.053 | 64,8 | 41,3 | 4.329 | 2% | 431 | 4,58 M | 19.264 |
| kosarak | 0,002 | 17,0 | 0,306 | 0,150 | 1,86 | 3,63 | 14,7 | 1,15 | 1,02 | 41,4 | 44% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 16,5 | 0,284 | 0,147 | 2,02 | 4,20 | 26,8 | 3,90 | 7,25 | 62,7 | 38% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 16,9 | 0,300 | 0,146 | 2,04 | 4,20 | 287 | 36,1 | 53,7 | 403 | 17% | 0 | 4,78 M | 6.240 |
| kosarak_x2 | 0,002 | 32,8 | 0,491 | 0,280 | 3,85 | 7,78 | 14,4 | 1,13 | 1,16 | 64,1 | 53% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 32,2 | 0,488 | 0,280 | 4,24 | 8,93 | 26,8 | 3,95 | 7,14 | 87,7 | 45% | 0 | 414,4 k | 6.016 |
| kosarak_x2 | 0,00085 | 32,7 | 0,485 | 0,280 | 4,30 | 9,19 | 287 | 36,5 | 55,1 | 429 | 20% | 0 | 4,78 M | 6.272 |
| kosarak_x4 | 0,002 | 64,8 | 0,777 | 0,864 | 7,50 | 16,7 | 14,6 | 1,13 | 0,968 | 109 | 60% | 0 | 26,1 k | 6.048 |
| kosarak_x4 | 0,001 | 63,7 | 0,770 | 0,865 | 8,24 | 19,4 | 26,6 | 3,92 | 6,84 | 132 | 53% | 0 | 414,4 k | 6.176 |
| kosarak_x4 | 0,00085 | 63,7 | 0,777 | 0,863 | 8,43 | 20,1 | 287 | 36,6 | 55,0 | 512 | 23% | 0 | 4,78 M | 6.464 |
| kosarak_x8 | 0,002 | 124 | 1,47 | 1,65 | 14,7 | 33,7 | 14,8 | 1,14 | 1,11 | 196 | 64% | 0 | 26,1 k | 6.240 |
| kosarak_x8 | 0,001 | 124 | 1,47 | 1,65 | 16,2 | 38,8 | 26,0 | 3,85 | 6,81 | 220 | 59% | 0 | 414,4 k | 6.432 |
| kosarak_x8 | 0,00085 | 126 | 1,47 | 1,65 | 16,6 | 40,1 | 287 | 36,5 | 54,7 | 566 | 32% | 0 | 4,78 M | 6.688 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 17,0 | 40,0 / 32,8 | 78,3 / 64,8 | 157 / 124 | 7,8× | 7,3× |
| contagem | 4,18 / 0,150 | 7,27 / 0,280 | 15,1 / 0,864 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,86 | 101 / 3,85 | 203 / 7,50 | 402 / 14,7 | 7,1× | 7,9× |
| construção | 187 / 3,63 | 318 / 7,78 | 580 / 16,7 | 1.126 / 33,7 | 6,0× | 9,3× |
| mineração | 375 / 14,7 | 373 / 14,4 | 385 / 14,6 | 381 / 14,8 | 1,0× | 1,0× |
| escrita | 8,61 / 1,02 | 8,86 / 1,16 | 8,91 / 0,968 | 8,82 / 1,11 | 1,0× | 1,1× |
| núcleo | 623 / 20,4 | 799 / 26,3 | 1.183 / 39,7 | 1.938 / 65,0 | 3,1× | 3,2× |
| total | 653 / 41,4 | 851 / 64,1 | 1.274 / 109 | 2.102 / 196 | 3,2× | 4,7× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 16,5 | 39,7 / 32,2 | 80,6 / 63,7 | 157 / 124 | 7,7× | 7,5× |
| contagem | 4,05 / 0,147 | 7,15 / 0,280 | 14,5 / 0,865 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,02 | 117 / 4,24 | 235 / 8,24 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 4,20 | 568 / 8,93 | 1.055 / 19,4 | 2.038 / 38,8 | 6,5× | 9,2× |
| mineração | 1.172 / 26,8 | 1.145 / 26,8 | 1.160 / 26,6 | 1.154 / 26,0 | 1,0× | 1,0× |
| escrita | 103 / 7,25 | 101 / 7,14 | 102 / 6,84 | 109 / 6,81 | 1,1× | 0,9× |
| núcleo | 1.557 / 33,1 | 1.838 / 40,3 | 2.463 / 55,1 | 3.690 / 82,6 | 2,4× | 2,5× |
| total | 1.679 / 62,7 | 1.976 / 87,7 | 2.651 / 132 | 3.964 / 220 | 2,4× | 3,5× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 16,9 | 39,9 / 32,7 | 79,2 / 63,7 | 158 / 126 | 7,9× | 7,5× |
| contagem | 4,07 / 0,146 | 7,39 / 0,280 | 14,5 / 0,863 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,04 | 122 / 4,30 | 240 / 8,43 | 481 / 16,6 | 7,1× | 8,1× |
| construção | 333 / 4,20 | 593 / 9,19 | 1.117 / 20,1 | 2.150 / 40,1 | 6,4× | 9,5× |
| mineração | 5.786 / 287 | 5.764 / 287 | 5.744 / 287 | 5.711 / 287 | 1,0× | 1,0× |
| escrita | 1.415 / 53,7 | 1.429 / 55,1 | 1.436 / 55,0 | 1.427 / 54,7 | 1,0× | 1,0× |
| núcleo | 6.191 / 294 | 6.486 / 301 | 7.115 / 317 | 8.371 / 345 | 1,4× | 1,2× |
| total | 7.612 / 403 | 7.972 / 429 | 8.636 / 512 | 9.965 / 566 | 1,3× | 1,4× |

