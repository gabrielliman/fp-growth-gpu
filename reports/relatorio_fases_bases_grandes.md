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
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 510 | 430 | 14× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 3.629 | 1.129 | 53× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 9.952 | 2.240 | 49× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 328 | 356 | 82× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.232 | 522 | 79× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.860 | 667 | 76× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 659 | 356 | 100× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.725 | 743 | 88× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 7.473 | 1.820 | 59× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 66,1 | 40,0 | 16× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 572 | 65,0 | 26× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 5.596 | 351 | 22× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 89,0 | 62,9 | 14× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 598 | 88,4 | 22× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 5.606 | 379 | 21× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 128 | 103 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 638 | 130 | 20× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 5.636 | 421 | 21× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 209 | 184 | 11× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 722 | 218 | 18× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 5.739 | 505 | 20× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 166 | 84,8 | 65× | 25× | 10× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.225 | 786 | 76× | 14× | 2,3× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 9.436 | 1.880 | 58× | 9,1× | 1,6× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 183 | 203 | 143× | 52× | 8,0× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.043 | 371 | 111× | 33× | 13× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.649 | 495 | 101× | 27× | 26× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 582 | 302 | 118× | 26× | 2,0× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.587 | 666 | 97× | 20× | 2,0× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 7.242 | 1.670 | 64× | 12× | 2,5× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 46,2 | 19,2 | 32× | 12× | 6,3× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 541 | 33,9 | 46× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 5.478 | 232 | 27× | 6,4× | 16× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 50,3 | 25,2 | 32× | 15× | 8,6× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 551 | 41,0 | 45× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 5.471 | 243 | 27× | 7,4× | 22× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 58,2 | 33,2 | 36× | 20× | 13× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 560 | 50,4 | 49× | 24× | 30× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 5.469 | 251 | 28× | 9,3× | 34× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 73,7 | 49,0 | 40× | 26× | 17× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 579 | 71,4 | 52× | 32× | 40× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 5.509 | 271 | 31× | 13× | 56× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 27× | 143× | 53× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 6,4× | 52× | 17× | 0 de 21 |
| Apriori GPU | 1,6× | 56× | 11× | 0 de 21 |
| Eclat GPU | 2,2× | 136× | 16× | 0 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 330 | 5,35 | 11,5 | 20,1 | 8,74 | 44,5 | 0,588 | 0,148 | 430 | 77% | 0 | 1,2 k | 10.624 |
| webdocs | 0,1 | 332 | 5,28 | 11,5 | 32,9 | 35,9 | 706 | 1,75 | 4,64 | 1.129 | 30% | 209 | 163,0 k | 13.408 |
| webdocs | 0,08 | 326 | 5,33 | 11,5 | 40,1 | 44,6 | 1.784 | 5,88 | 11,0 | 2.240 | 15% | 680 | 1,09 M | 15.008 |
| T10I4D10M | 0,001 | 144 | 2,12 | 1,03 | 21,1 | 37,7 | 144 | 1,10 | 0,257 | 356 | 41% | 0 | 24,8 k | 11.168 |
| T10I4D10M | 0,0002 | 142 | 2,12 | 1,03 | 21,0 | 37,8 | 311 | 1,20 | 0,611 | 522 | 27% | 0 | 100,5 k | 12.960 |
| T10I4D10M | 0,0001 | 148 | 2,12 | 1,03 | 21,1 | 37,8 | 435 | 1,52 | 1,81 | 667 | 22% | 0 | 322,5 k | 14.112 |
| T40I10D1M | 0,01 | 49,9 | 0,878 | 0,428 | 5,11 | 19,6 | 277 | 1,09 | 0,225 | 356 | 14% | 0 | 24,5 k | 11.744 |
| T40I10D1M | 0,005 | 51,9 | 0,878 | 0,432 | 5,06 | 20,2 | 641 | 6,37 | 11,8 | 743 | 9% | 0 | 1,22 M | 15.744 |
| T40I10D1M | 0,0025 | 50,1 | 0,874 | 0,428 | 5,06 | 20,4 | 1.644 | 26,2 | 46,3 | 1.820 | 5% | 0 | 4,58 M | 22.272 |
| kosarak | 0,002 | 17,1 | 0,304 | 0,148 | 1,85 | 2,65 | 14,6 | 1,12 | 0,991 | 40,0 | 45% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 17,4 | 0,302 | 0,148 | 2,02 | 3,38 | 28,3 | 3,99 | 7,52 | 65,0 | 38% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 17,1 | 0,308 | 0,149 | 2,04 | 3,44 | 227 | 36,2 | 60,1 | 351 | 22% | 0 | 4,78 M | 7.168 |
| kosarak_x2 | 0,002 | 33,6 | 0,487 | 0,281 | 3,85 | 6,59 | 14,5 | 1,14 | 1,14 | 62,9 | 55% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 33,7 | 0,497 | 0,281 | 4,23 | 8,36 | 28,1 | 3,99 | 7,59 | 88,4 | 47% | 0 | 414,4 k | 6.048 |
| kosarak_x2 | 0,00085 | 33,6 | 0,485 | 0,279 | 4,30 | 8,80 | 229 | 36,5 | 61,4 | 379 | 25% | 0 | 4,78 M | 7.232 |
| kosarak_x4 | 0,002 | 64,8 | 0,768 | 0,864 | 7,47 | 10,6 | 14,3 | 1,13 | 0,968 | 103 | 64% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 66,0 | 0,786 | 0,864 | 8,23 | 13,8 | 27,6 | 4,00 | 6,97 | 130 | 56% | 0 | 414,4 k | 6.144 |
| kosarak_x4 | 0,00085 | 65,3 | 0,785 | 0,866 | 8,45 | 14,5 | 227 | 36,6 | 61,5 | 421 | 30% | 0 | 4,78 M | 7.360 |
| kosarak_x8 | 0,002 | 130 | 1,47 | 1,65 | 14,7 | 18,7 | 13,9 | 1,13 | 0,782 | 184 | 71% | 0 | 26,1 k | 6.272 |
| kosarak_x8 | 0,001 | 133 | 1,49 | 1,65 | 16,2 | 26,3 | 27,2 | 3,94 | 6,51 | 218 | 64% | 0 | 414,4 k | 6.400 |
| kosarak_x8 | 0,00085 | 130 | 1,47 | 1,65 | 16,6 | 27,5 | 225 | 36,6 | 60,5 | 505 | 38% | 0 | 4,78 M | 7.648 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 17,1 | 40,0 / 33,6 | 78,3 / 64,8 | 157 / 130 | 7,8× | 7,6× |
| contagem | 4,18 / 0,148 | 7,27 / 0,281 | 15,1 / 0,864 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,85 | 101 / 3,85 | 203 / 7,47 | 402 / 14,7 | 7,1× | 8,0× |
| construção | 187 / 2,65 | 318 / 6,59 | 580 / 10,6 | 1.126 / 18,7 | 6,0× | 7,1× |
| mineração | 375 / 14,6 | 373 / 14,5 | 385 / 14,3 | 381 / 13,9 | 1,0× | 1,0× |
| escrita | 8,61 / 0,991 | 8,86 / 1,14 | 8,91 / 0,968 | 8,82 / 0,782 | 1,0× | 0,8× |
| núcleo | 623 / 19,2 | 799 / 25,2 | 1.183 / 33,2 | 1.938 / 49,0 | 3,1× | 2,5× |
| total | 653 / 40,0 | 851 / 62,9 | 1.274 / 103 | 2.102 / 184 | 3,2× | 4,6× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 17,4 | 39,7 / 33,7 | 80,6 / 66,0 | 157 / 133 | 7,7× | 7,6× |
| contagem | 4,05 / 0,148 | 7,15 / 0,281 | 14,5 / 0,864 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,02 | 117 / 4,23 | 235 / 8,23 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 3,38 | 568 / 8,36 | 1.055 / 13,8 | 2.038 / 26,3 | 6,5× | 7,8× |
| mineração | 1.172 / 28,3 | 1.145 / 28,1 | 1.160 / 27,6 | 1.154 / 27,2 | 1,0× | 1,0× |
| escrita | 103 / 7,52 | 101 / 7,59 | 102 / 6,97 | 109 / 6,51 | 1,1× | 0,9× |
| núcleo | 1.557 / 33,9 | 1.838 / 41,0 | 2.463 / 50,4 | 3.690 / 71,4 | 2,4× | 2,1× |
| total | 1.679 / 65,0 | 1.976 / 88,4 | 2.651 / 130 | 3.964 / 218 | 2,4× | 3,4× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 17,1 | 39,9 / 33,6 | 79,2 / 65,3 | 158 / 130 | 7,9× | 7,6× |
| contagem | 4,07 / 0,149 | 7,39 / 0,279 | 14,5 / 0,866 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,04 | 122 / 4,30 | 240 / 8,45 | 481 / 16,6 | 7,1× | 8,1× |
| construção | 333 / 3,44 | 593 / 8,80 | 1.117 / 14,5 | 2.150 / 27,5 | 6,4× | 8,0× |
| mineração | 5.786 / 227 | 5.764 / 229 | 5.744 / 227 | 5.711 / 225 | 1,0× | 1,0× |
| escrita | 1.415 / 60,1 | 1.429 / 61,4 | 1.436 / 61,5 | 1.427 / 60,5 | 1,0× | 1,0× |
| núcleo | 6.191 / 232 | 6.486 / 243 | 7.115 / 251 | 8.371 / 271 | 1,4× | 1,2× |
| total | 7.612 / 351 | 7.972 / 379 | 8.636 / 421 | 9.965 / 505 | 1,3× | 1,4× |

