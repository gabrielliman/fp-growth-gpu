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
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 510 | 423 | 14× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 3.629 | 1.107 | 54× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 9.952 | 2.205 | 50× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 328 | 343 | 85× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.232 | 519 | 80× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.860 | 652 | 77× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 659 | 352 | 101× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.725 | 735 | 89× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 7.473 | 1.821 | 59× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 66,1 | 39,7 | 16× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 572 | 64,2 | 26× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 5.596 | 351 | 22× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 89,0 | 62,4 | 14× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 598 | 87,9 | 22× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 5.606 | 380 | 21× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 128 | 103 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 638 | 130 | 20× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 5.636 | 421 | 20× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 209 | 184 | 11× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 722 | 214 | 19× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 5.739 | 506 | 20× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 166 | 84,1 | 65× | 25× | 10× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.225 | 765 | 78× | 14× | 2,4× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 9.436 | 1.862 | 58× | 9,1× | 1,6× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 183 | 202 | 144× | 53× | 8,1× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.043 | 367 | 112× | 34× | 13× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.649 | 492 | 102× | 28× | 26× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 582 | 297 | 120× | 27× | 2,0× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.587 | 660 | 98× | 20× | 2,1× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 7.242 | 1.668 | 64× | 12× | 2,5× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 46,2 | 18,9 | 33× | 12× | 6,4× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 541 | 33,6 | 46× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 5.478 | 233 | 27× | 6,4× | 16× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 50,3 | 24,9 | 32× | 15× | 8,7× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 551 | 40,9 | 45× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 5.471 | 241 | 27× | 7,5× | 22× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 58,2 | 33,6 | 35× | 20× | 13× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 560 | 50,6 | 49× | 24× | 30× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 5.469 | 254 | 28× | 9,2× | 34× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 73,7 | 49,2 | 39× | 25× | 17× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 579 | 71,3 | 52× | 32× | 40× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 5.509 | 273 | 31× | 13× | 56× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 27× | 144× | 53× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 6,4× | 53× | 17× | 0 de 21 |
| Apriori GPU | 1,6× | 56× | 11× | 0 de 21 |
| Eclat GPU | 2,3× | 135× | 16× | 0 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 324 | 5,31 | 11,5 | 20,1 | 8,73 | 43,8 | 0,587 | 0,156 | 423 | 77% | 0 | 1,2 k | 10.624 |
| webdocs | 0,1 | 326 | 5,31 | 11,5 | 32,9 | 35,9 | 685 | 1,75 | 4,70 | 1.107 | 30% | 209 | 163,0 k | 13.440 |
| webdocs | 0,08 | 322 | 5,30 | 11,5 | 40,1 | 44,6 | 1.766 | 5,85 | 11,0 | 2.205 | 15% | 680 | 1,09 M | 15.040 |
| T10I4D10M | 0,001 | 137 | 2,12 | 1,03 | 21,0 | 37,7 | 142 | 1,08 | 0,258 | 343 | 40% | 0 | 24,8 k | 11.168 |
| T10I4D10M | 0,0002 | 143 | 2,11 | 1,03 | 21,0 | 37,8 | 307 | 1,19 | 0,635 | 519 | 28% | 0 | 100,5 k | 12.960 |
| T10I4D10M | 0,0001 | 136 | 2,11 | 1,03 | 21,0 | 37,8 | 432 | 1,51 | 1,79 | 652 | 21% | 0 | 322,5 k | 14.112 |
| T40I10D1M | 0,01 | 50,4 | 0,867 | 0,430 | 5,10 | 19,6 | 271 | 1,08 | 0,226 | 352 | 14% | 0 | 24,5 k | 11.744 |
| T40I10D1M | 0,005 | 51,1 | 0,863 | 0,429 | 5,07 | 20,2 | 634 | 6,40 | 11,8 | 735 | 9% | 0 | 1,22 M | 15.744 |
| T40I10D1M | 0,0025 | 53,6 | 0,876 | 0,430 | 5,10 | 20,4 | 1.642 | 26,2 | 45,7 | 1.821 | 5% | 0 | 4,58 M | 22.272 |
| kosarak | 0,002 | 17,0 | 0,297 | 0,151 | 1,85 | 2,64 | 14,2 | 1,12 | 0,980 | 39,7 | 45% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 17,3 | 0,294 | 0,150 | 2,02 | 3,37 | 28,0 | 4,00 | 7,56 | 64,2 | 39% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 16,7 | 0,291 | 0,149 | 2,03 | 3,46 | 227 | 36,2 | 60,2 | 351 | 22% | 0 | 4,78 M | 7.168 |
| kosarak_x2 | 0,002 | 33,2 | 0,508 | 0,281 | 3,84 | 6,58 | 14,2 | 1,14 | 1,14 | 62,4 | 55% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 33,4 | 0,486 | 0,280 | 4,23 | 8,33 | 28,1 | 3,99 | 7,61 | 87,9 | 47% | 0 | 414,4 k | 6.048 |
| kosarak_x2 | 0,00085 | 34,2 | 0,501 | 0,280 | 4,33 | 8,79 | 228 | 36,5 | 61,5 | 380 | 25% | 0 | 4,78 M | 7.232 |
| kosarak_x4 | 0,002 | 65,7 | 0,775 | 0,866 | 7,50 | 10,6 | 14,7 | 1,13 | 1,00 | 103 | 65% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 66,7 | 0,773 | 0,868 | 8,24 | 13,8 | 27,8 | 4,00 | 6,98 | 130 | 57% | 0 | 414,4 k | 6.144 |
| kosarak_x4 | 0,00085 | 65,7 | 0,774 | 0,864 | 8,47 | 14,5 | 231 | 36,6 | 60,7 | 421 | 30% | 0 | 4,78 M | 7.360 |
| kosarak_x8 | 0,002 | 130 | 1,47 | 1,65 | 14,8 | 18,7 | 14,1 | 1,12 | 0,777 | 184 | 71% | 0 | 26,1 k | 6.272 |
| kosarak_x8 | 0,001 | 129 | 1,47 | 1,65 | 16,2 | 26,3 | 27,2 | 3,96 | 6,61 | 214 | 63% | 0 | 414,4 k | 6.400 |
| kosarak_x8 | 0,00085 | 130 | 1,46 | 1,65 | 16,6 | 27,5 | 227 | 36,6 | 60,8 | 506 | 38% | 0 | 4,78 M | 7.648 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 17,0 | 40,0 / 33,2 | 78,3 / 65,7 | 157 / 130 | 7,8× | 7,6× |
| contagem | 4,18 / 0,151 | 7,27 / 0,281 | 15,1 / 0,866 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,85 | 101 / 3,84 | 203 / 7,50 | 402 / 14,8 | 7,1× | 8,0× |
| construção | 187 / 2,64 | 318 / 6,58 | 580 / 10,6 | 1.126 / 18,7 | 6,0× | 7,1× |
| mineração | 375 / 14,2 | 373 / 14,2 | 385 / 14,7 | 381 / 14,1 | 1,0× | 1,0× |
| escrita | 8,61 / 0,980 | 8,86 / 1,14 | 8,91 / 1,00 | 8,82 / 0,777 | 1,0× | 0,8× |
| núcleo | 623 / 18,9 | 799 / 24,9 | 1.183 / 33,6 | 1.938 / 49,2 | 3,1× | 2,6× |
| total | 653 / 39,7 | 851 / 62,4 | 1.274 / 103 | 2.102 / 184 | 3,2× | 4,6× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 17,3 | 39,7 / 33,4 | 80,6 / 66,7 | 157 / 129 | 7,7× | 7,5× |
| contagem | 4,05 / 0,150 | 7,15 / 0,280 | 14,5 / 0,868 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,02 | 117 / 4,23 | 235 / 8,24 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 3,37 | 568 / 8,33 | 1.055 / 13,8 | 2.038 / 26,3 | 6,5× | 7,8× |
| mineração | 1.172 / 28,0 | 1.145 / 28,1 | 1.160 / 27,8 | 1.154 / 27,2 | 1,0× | 1,0× |
| escrita | 103 / 7,56 | 101 / 7,61 | 102 / 6,98 | 109 / 6,61 | 1,1× | 0,9× |
| núcleo | 1.557 / 33,6 | 1.838 / 40,9 | 2.463 / 50,6 | 3.690 / 71,3 | 2,4× | 2,1× |
| total | 1.679 / 64,2 | 1.976 / 87,9 | 2.651 / 130 | 3.964 / 214 | 2,4× | 3,3× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 16,7 | 39,9 / 34,2 | 79,2 / 65,7 | 158 / 130 | 7,9× | 7,7× |
| contagem | 4,07 / 0,149 | 7,39 / 0,280 | 14,5 / 0,864 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,03 | 122 / 4,33 | 240 / 8,47 | 481 / 16,6 | 7,1× | 8,2× |
| construção | 333 / 3,46 | 593 / 8,79 | 1.117 / 14,5 | 2.150 / 27,5 | 6,4× | 8,0× |
| mineração | 5.786 / 227 | 5.764 / 228 | 5.744 / 231 | 5.711 / 227 | 1,0× | 1,0× |
| escrita | 1.415 / 60,2 | 1.429 / 61,5 | 1.436 / 60,7 | 1.427 / 60,8 | 1,0× | 1,0× |
| núcleo | 6.191 / 233 | 6.486 / 241 | 7.115 / 254 | 8.371 / 273 | 1,4× | 1,2× |
| total | 7.612 / 351 | 7.972 / 380 | 8.636 / 421 | 9.965 / 506 | 1,3× | 1,4× |

