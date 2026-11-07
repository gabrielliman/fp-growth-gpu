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
| webdocs | 0,2 | 1,6 k | 5.848 | 18.247 | 2.504 | 1.246 | 1.231 | 494 | 401 | 15× |
| webdocs | 0,1 | 217,8 k | 60.327 | 67.707 | 11.211 | 2.228 | 2.516 | 3.613 | 1.100 | 55× |
| webdocs | 0,08 | 1,48 M | 109.387 | 106.452 | 17.598 | 3.561 | 5.779 | 9.946 | 2.228 | 49× |
| T10I4D10M | 0,001 | 32,0 k | 29.276 | 19.117 | 10.844 | 1.928 | 2.577 | 326 | 333 | 88× |
| T10I4D10M | 0,0002 | 116,7 k | 41.403 | 29.388 | 12.513 | 5.118 | 9.395 | 1.218 | 523 | 79× |
| T10I4D10M | 0,0001 | 371,3 k | 50.381 | 34.965 | 13.813 | 13.088 | 34.437 | 2.850 | 658 | 77× |
| T40I10D1M | 0,01 | 27,2 k | 35.722 | 28.737 | 7.993 | 665 | 749 | 659 | 341 | 105× |
| T40I10D1M | 0,005 | 1,57 M | 65.139 | 44.894 | 13.510 | 1.677 | 2.027 | 2.706 | 740 | 88× |
| T40I10D1M | 0,0025 | 6,05 M | 107.039 | 70.011 | 21.138 | 5.379 | 6.356 | 7.408 | 1.807 | 59× |
| kosarak | 0,002 | 39,5 k | 653 | 978 | 259 | 155 | 194 | 63,6 | 39,4 | 17× |
| kosarak | 0,001 | 759,4 k | 1.679 | 1.621 | 568 | 668 | 979 | 569 | 63,6 | 26× |
| kosarak | 0,00085 | 6,46 M | 7.612 | 2.123 | 2.923 | 5.138 | 6.181 | 5.540 | 351 | 22× |
| kosarak_x2 | 0,002 | 39,5 k | 851 | 1.454 | 428 | 280 | 353 | 85,9 | 61,8 | 14× |
| kosarak_x2 | 0,001 | 759,4 k | 1.976 | 2.119 | 850 | 1.062 | 1.753 | 588 | 87,7 | 23× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.972 | 2.641 | 3.271 | 6.707 | 9.603 | 5.570 | 381 | 21× |
| kosarak_x4 | 0,002 | 39,5 k | 1.274 | 2.415 | 763 | 541 | 691 | 125 | 102 | 12× |
| kosarak_x4 | 0,001 | 759,4 k | 2.651 | 3.088 | 1.417 | 1.769 | 3.181 | 632 | 128 | 21× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.636 | 3.638 | 3.825 | 10.014 | 18.554 | 5.613 | 417 | 21× |
| kosarak_x8 | 0,002 | 39,5 k | 2.102 | 4.299 | 1.393 | 1.042 | 1.342 | 203 | 181 | 12× |
| kosarak_x8 | 0,001 | 759,4 k | 3.964 | 5.097 | 2.526 | 3.212 | 6.092 | 716 | 212 | 19× |
| kosarak_x8 | 0,00085 | 6,46 M | 9.965 | 5.629 | 5.003 | 16.937 | 38.805 | 5.705 | 502 | 20× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.480 | 2.118 | 856 | 859 | 167 | 68,3 | 80× | 31× | 13× |
| webdocs | 0,1 | 59.931 | 10.883 | 1.814 | 2.122 | 3.214 | 767 | 78× | 14× | 2,4× |
| webdocs | 0,08 | 108.787 | 17.016 | 2.971 | 5.180 | 9.435 | 1.869 | 58× | 9,1× | 1,6× |
| T10I4D10M | 0,001 | 29.099 | 10.648 | 1.633 | 2.283 | 183 | 188 | 155× | 57× | 8,7× |
| T10I4D10M | 0,0002 | 41.197 | 12.349 | 4.809 | 9.098 | 1.042 | 371 | 111× | 33× | 13× |
| T10I4D10M | 0,0001 | 50.128 | 13.592 | 12.756 | 34.129 | 2.641 | 496 | 101× | 27× | 26× |
| T40I10D1M | 0,01 | 35.654 | 7.882 | 590 | 676 | 584 | 288 | 124× | 27× | 2,0× |
| T40I10D1M | 0,005 | 64.884 | 13.239 | 1.362 | 1.730 | 2.571 | 664 | 98× | 20× | 2,1× |
| T40I10D1M | 0,0025 | 106.110 | 20.217 | 4.213 | 5.309 | 7.182 | 1.659 | 64× | 12× | 2,5× |
| kosarak | 0,002 | 623 | 231 | 120 | 159 | 43,1 | 18,9 | 33× | 12× | 6,4× |
| kosarak | 0,001 | 1.557 | 432 | 545 | 844 | 539 | 33,4 | 47× | 13× | 16× |
| kosarak | 0,00085 | 6.191 | 1.495 | 3.765 | 4.616 | 5.423 | 232 | 27× | 6,4× | 16× |
| kosarak_x2 | 0,002 | 799 | 374 | 218 | 292 | 49,1 | 25,1 | 32× | 15× | 8,7× |
| kosarak_x2 | 0,001 | 1.838 | 698 | 893 | 1.576 | 541 | 40,7 | 45× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.486 | 1.797 | 5.290 | 7.992 | 5.432 | 242 | 27× | 7,4× | 22× |
| kosarak_x4 | 0,002 | 1.183 | 672 | 429 | 576 | 57,5 | 33,5 | 35× | 20× | 13× |
| kosarak_x4 | 0,001 | 2.463 | 1.222 | 1.528 | 2.931 | 554 | 50,8 | 49× | 24× | 30× |
| kosarak_x4 | 0,00085 | 7.115 | 2.334 | 8.523 | 16.862 | 5.446 | 250 | 28× | 9,3× | 34× |
| kosarak_x8 | 0,002 | 1.938 | 1.249 | 831 | 1.132 | 73,3 | 49,3 | 39× | 25× | 17× |
| kosarak_x8 | 0,001 | 3.690 | 2.255 | 2.853 | 5.725 | 574 | 71,2 | 52× | 32× | 40× |
| kosarak_x8 | 0,00085 | 8.371 | 3.419 | 15.307 | 36.990 | 5.472 | 273 | 31× | 13× | 56× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 27× | 155× | 54× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 6,4× | 57× | 17× | 0 de 21 |
| Apriori GPU | 1,6× | 56× | 11× | 0 de 21 |
| Eclat GPU | 2,3× | 135× | 17× | 0 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 317 | 5,34 | 11,5 | 20,1 | 8,73 | 28,0 | 0,592 | 0,281 | 401 | 79% | 0 | 1,2 k | 5.056 |
| webdocs | 0,1 | 319 | 5,33 | 11,5 | 32,8 | 35,9 | 686 | 1,75 | 4,79 | 1.100 | 29% | 209 | 163,0 k | 13.408 |
| webdocs | 0,08 | 316 | 5,31 | 11,5 | 40,1 | 44,6 | 1.773 | 5,85 | 11,0 | 2.228 | 15% | 680 | 1,09 M | 15.072 |
| T10I4D10M | 0,001 | 140 | 2,11 | 1,03 | 21,0 | 37,7 | 128 | 1,08 | 0,537 | 333 | 42% | 0 | 24,8 k | 11.168 |
| T10I4D10M | 0,0002 | 140 | 2,11 | 1,03 | 21,1 | 37,8 | 311 | 1,19 | 0,644 | 523 | 27% | 0 | 100,5 k | 12.960 |
| T10I4D10M | 0,0001 | 137 | 2,12 | 1,03 | 21,1 | 37,8 | 436 | 1,52 | 1,80 | 658 | 21% | 0 | 322,5 k | 14.112 |
| T40I10D1M | 0,01 | 49,4 | 0,888 | 0,431 | 5,10 | 19,6 | 263 | 1,06 | 0,248 | 341 | 15% | 0 | 24,5 k | 11.744 |
| T40I10D1M | 0,005 | 48,3 | 0,872 | 0,429 | 5,07 | 20,2 | 638 | 6,39 | 12,0 | 740 | 8% | 0 | 1,22 M | 15.712 |
| T40I10D1M | 0,0025 | 48,5 | 0,882 | 0,428 | 5,06 | 20,4 | 1.634 | 26,2 | 46,4 | 1.807 | 5% | 0 | 4,58 M | 22.272 |
| kosarak | 0,002 | 17,0 | 0,301 | 0,148 | 1,85 | 2,65 | 14,3 | 1,13 | 1,01 | 39,4 | 46% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 17,0 | 0,274 | 0,149 | 2,01 | 3,39 | 27,9 | 3,94 | 7,43 | 63,6 | 38% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 17,1 | 0,303 | 0,147 | 2,04 | 3,47 | 227 | 36,3 | 61,6 | 351 | 22% | 0 | 4,78 M | 7.424 |
| kosarak_x2 | 0,002 | 32,7 | 0,488 | 0,281 | 3,83 | 6,58 | 14,4 | 1,13 | 1,16 | 61,8 | 55% | 0 | 26,1 k | 5.888 |
| kosarak_x2 | 0,001 | 32,6 | 0,494 | 0,281 | 4,24 | 8,36 | 27,9 | 3,94 | 7,82 | 87,7 | 46% | 0 | 414,4 k | 6.048 |
| kosarak_x2 | 0,00085 | 32,9 | 0,508 | 0,281 | 4,30 | 8,81 | 229 | 36,5 | 62,4 | 381 | 25% | 0 | 4,78 M | 7.488 |
| kosarak_x4 | 0,002 | 64,6 | 0,793 | 0,864 | 7,57 | 10,6 | 14,5 | 1,12 | 1,01 | 102 | 64% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 63,9 | 0,779 | 0,865 | 8,25 | 13,8 | 27,9 | 4,00 | 7,02 | 128 | 56% | 0 | 414,4 k | 6.144 |
| kosarak_x4 | 0,00085 | 63,7 | 0,774 | 0,865 | 8,43 | 14,5 | 226 | 36,6 | 61,3 | 417 | 30% | 0 | 4,78 M | 7.616 |
| kosarak_x8 | 0,002 | 128 | 1,48 | 1,65 | 14,8 | 18,7 | 14,1 | 1,12 | 0,790 | 181 | 71% | 0 | 26,1 k | 6.240 |
| kosarak_x8 | 0,001 | 127 | 1,48 | 1,65 | 16,2 | 26,3 | 27,1 | 4,01 | 6,61 | 212 | 63% | 0 | 414,4 k | 6.368 |
| kosarak_x8 | 0,00085 | 126 | 1,47 | 1,65 | 16,6 | 27,5 | 227 | 36,7 | 61,2 | 502 | 37% | 0 | 4,78 M | 7.872 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,2 / 17,0 | 40,0 / 32,7 | 78,3 / 64,6 | 157 / 128 | 7,8× | 7,5× |
| contagem | 4,18 / 0,148 | 7,27 / 0,281 | 15,1 / 0,864 | 29,2 / 1,65 | 7,0× | 11× |
| pré-processamento | 56,4 / 1,85 | 101 / 3,83 | 203 / 7,57 | 402 / 14,8 | 7,1× | 8,0× |
| construção | 187 / 2,65 | 318 / 6,58 | 580 / 10,6 | 1.126 / 18,7 | 6,0× | 7,1× |
| mineração | 375 / 14,3 | 373 / 14,4 | 385 / 14,5 | 381 / 14,1 | 1,0× | 1,0× |
| escrita | 8,61 / 1,01 | 8,86 / 1,16 | 8,91 / 1,01 | 8,82 / 0,790 | 1,0× | 0,8× |
| núcleo | 623 / 18,9 | 799 / 25,1 | 1.183 / 33,5 | 1.938 / 49,3 | 3,1× | 2,6× |
| total | 653 / 39,4 | 851 / 61,8 | 1.274 / 102 | 2.102 / 181 | 3,2× | 4,6× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 17,0 | 39,7 / 32,6 | 80,6 / 63,9 | 157 / 127 | 7,7× | 7,5× |
| contagem | 4,05 / 0,149 | 7,15 / 0,281 | 14,5 / 0,865 | 29,4 / 1,65 | 7,3× | 11× |
| pré-processamento | 65,7 / 2,01 | 117 / 4,24 | 235 / 8,25 | 469 / 16,2 | 7,1× | 8,0× |
| construção | 316 / 3,39 | 568 / 8,36 | 1.055 / 13,8 | 2.038 / 26,3 | 6,5× | 7,8× |
| mineração | 1.172 / 27,9 | 1.145 / 27,9 | 1.160 / 27,9 | 1.154 / 27,1 | 1,0× | 1,0× |
| escrita | 103 / 7,43 | 101 / 7,82 | 102 / 7,02 | 109 / 6,61 | 1,1× | 0,9× |
| núcleo | 1.557 / 33,4 | 1.838 / 40,7 | 2.463 / 50,8 | 3.690 / 71,2 | 2,4× | 2,1× |
| total | 1.679 / 63,6 | 1.976 / 87,7 | 2.651 / 128 | 3.964 / 212 | 2,4× | 3,3× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,0 / 17,1 | 39,9 / 32,9 | 79,2 / 63,7 | 158 / 126 | 7,9× | 7,4× |
| contagem | 4,07 / 0,147 | 7,39 / 0,281 | 14,5 / 0,865 | 29,0 / 1,65 | 7,1× | 11× |
| pré-processamento | 67,7 / 2,04 | 122 / 4,30 | 240 / 8,43 | 481 / 16,6 | 7,1× | 8,1× |
| construção | 333 / 3,47 | 593 / 8,81 | 1.117 / 14,5 | 2.150 / 27,5 | 6,4× | 7,9× |
| mineração | 5.786 / 227 | 5.764 / 229 | 5.744 / 226 | 5.711 / 227 | 1,0× | 1,0× |
| escrita | 1.415 / 61,6 | 1.429 / 62,4 | 1.436 / 61,3 | 1.427 / 61,2 | 1,0× | 1,0× |
| núcleo | 6.191 / 232 | 6.486 / 242 | 7.115 / 250 | 8.371 / 273 | 1,4× | 1,2× |
| total | 7.612 / 351 | 7.972 / 381 | 8.636 / 417 | 9.965 / 502 | 1,3× | 1,4× |

