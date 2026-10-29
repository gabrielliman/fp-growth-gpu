# Bases grandes: como o ganho da GPU escala com o tamanho da base

Etapa 2.2 de `docs/plano_proximos_passos.md`. Gerado por `scripts/relatorio_bases_grandes.py` a partir de `results/large/` (`FPG_SET=large`); mediana de 5 execuções na RTX 4090 do slot x16, na mesma rodada (exceto a GPU no webdocs, ver abaixo). Todas as execuções têm saída idêntica à do sequencial (Borgelt: mesma contagem; ver o relatório por fase). Apriori e Eclat em GPU com limite de 300 s; as demais com 600 s. A GPU estática e a dinâmica no webdocs foram medidas de novo depois da contagem automática (`--count=auto`: o kernel v2 relia a base uma vez para cada faixa de 12 k ids, 432 vezes no webdocs, e a contagem caiu de 623 para 12 ms); a medida anterior está em `results/pre_count_auto/`.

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
| webdocs | 0,2 | 1,6 k | 5.812 | 17.924 | 2.475 | 1.233 | 1.211 | 653 | 787 | 7,4× |
| webdocs | 0,1 | 217,8 k | 59.687 | 67.050 | 10.996 | 2.218 | 2.520 | 4.252 | 4.341 | 14× |
| webdocs | 0,08 | 1,48 M | 108.291 | 104.446 | 17.446 | 3.545 | 5.752 | 11.875 | 12.248 | 8,8× |
| T10I4D10M | 0,001 | 32,0 k | 28.990 | 19.000 | 10.744 | 1.869 | 2.523 | 454 | 451 | 64× |
| T10I4D10M | 0,0002 | 116,7 k | 41.296 | 28.986 | 12.354 | 5.077 | 9.369 | 1.354 | 1.371 | 30× |
| T10I4D10M | 0,0001 | 371,3 k | 50.178 | 34.615 | 13.763 | 12.983 | 34.391 | 2.983 | 2.802 | 18× |
| T40I10D1M | 0,01 | 27,2 k | 35.116 | 28.579 | 7.795 | 661 | 751 | 690 | 718 | 49× |
| T40I10D1M | 0,005 | 1,57 M | 63.949 | 44.926 | 13.193 | 1.669 | 2.021 | 2.718 | 2.083 | 31× |
| T40I10D1M | 0,0025 | 6,05 M | 105.725 | 69.754 | 21.014 | 5.357 | 6.334 | 8.917 | 4.350 | 24× |
| kosarak | 0,002 | 39,5 k | 645 | 957 | 258 | 156 | 195 | 71,1 | 48,0 | 13× |
| kosarak | 0,001 | 759,4 k | 1.657 | 1.595 | 551 | 662 | 974 | 572 | 80,1 | 21× |
| kosarak | 0,00085 | 6,46 M | 7.604 | 2.093 | 2.910 | 5.082 | 6.137 | 9.559 | 426 | 18× |
| kosarak_x2 | 0,002 | 39,5 k | 841 | 1.435 | 409 | 277 | 351 | 99,1 | 76,3 | 11× |
| kosarak_x2 | 0,001 | 759,4 k | 1.985 | 2.095 | 836 | 1.044 | 1.738 | 602 | 109 | 18× |
| kosarak_x2 | 0,00085 | 6,46 M | 7.961 | 2.590 | 3.223 | 6.672 | 9.554 | 9.547 | 457 | 17× |
| kosarak_x4 | 0,002 | 39,5 k | 1.244 | 2.385 | 733 | 531 | 680 | 159 | 135 | 9,2× |
| kosarak_x4 | 0,001 | 759,4 k | 2.615 | 3.060 | 1.373 | 1.740 | 3.153 | 657 | 166 | 16× |
| kosarak_x4 | 0,00085 | 6,46 M | 8.580 | 3.576 | 3.795 | 10.005 | 18.488 | 9.626 | 518 | 17× |
| kosarak_x8 | 0,002 | 39,5 k | 2.150 | 4.318 | 1.456 | 1.042 | 1.343 | 269 | 248 | 8,7× |
| kosarak_x8 | 0,001 | 759,4 k | 4.082 | 5.088 | 2.564 | 3.228 | 6.094 | 774 | 280 | 15× |
| kosarak_x8 | 0,00085 | 6,46 M | 10.081 | 5.598 | 4.989 | 16.954 | 38.776 | 9.770 | 632 | 16× |

## 3. Núcleo (contagem → mineração), ms

Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, pré-processamento e mineração.

| Base | minsup | Sequencial (CPU) | OpenMP (CPU, 24 threads) | Apriori GPU | Eclat GPU | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 5.438 | 2.120 | 861 | 866 | 183 | 308 | 18× | 6,9× | 2,8× |
| webdocs | 0,1 | 59.285 | 10.645 | 1.827 | 2.144 | 3.733 | 3.793 | 16× | 2,8× | 0,5× |
| webdocs | 0,08 | 107.706 | 16.870 | 2.978 | 5.174 | 11.243 | 11.557 | 9,3× | 1,5× | 0,3× |
| T10I4D10M | 0,001 | 28.772 | 10.565 | 1.594 | 2.259 | 234 | 236 | 122× | 45× | 6,8× |
| T10I4D10M | 0,0002 | 41.100 | 12.178 | 4.782 | 9.074 | 1.098 | 1.103 | 37× | 11× | 4,3× |
| T10I4D10M | 0,0001 | 49.916 | 13.553 | 12.673 | 34.094 | 2.699 | 2.493 | 20× | 5,4× | 5,1× |
| T40I10D1M | 0,01 | 35.055 | 7.745 | 591 | 682 | 591 | 612 | 57× | 13× | 1,0× |
| T40I10D1M | 0,005 | 63.689 | 12.939 | 1.355 | 1.734 | 2.561 | 1.907 | 33× | 6,8× | 0,7× |
| T40I10D1M | 0,0025 | 104.812 | 20.153 | 4.181 | 5.301 | 8.662 | 4.072 | 26× | 4,9× | 1,0× |
| kosarak | 0,002 | 619 | 233 | 120 | 159 | 44,0 | 20,1 | 31× | 12× | 6,0× |
| kosarak | 0,001 | 1.534 | 427 | 539 | 841 | 528 | 33,2 | 46× | 13× | 16× |
| kosarak | 0,00085 | 6.150 | 1.489 | 3.726 | 4.604 | 9.427 | 295 | 21× | 5,1× | 13× |
| kosarak_x2 | 0,002 | 790 | 357 | 216 | 291 | 49,8 | 26,3 | 30× | 14× | 8,2× |
| kosarak_x2 | 0,001 | 1.844 | 685 | 883 | 1.571 | 534 | 40,2 | 46× | 17× | 22× |
| kosarak_x2 | 0,00085 | 6.475 | 1.771 | 5.250 | 7.989 | 9.393 | 302 | 21× | 5,9× | 17× |
| kosarak_x4 | 0,002 | 1.156 | 644 | 425 | 572 | 66,4 | 39,4 | 29× | 16× | 11× |
| kosarak_x4 | 0,001 | 2.436 | 1.192 | 1.509 | 2.919 | 547 | 55,2 | 44× | 22× | 27× |
| kosarak_x4 | 0,00085 | 7.072 | 2.292 | 8.497 | 16.837 | 9.432 | 318 | 22× | 7,2× | 27× |
| kosarak_x8 | 0,002 | 1.986 | 1.289 | 832 | 1.137 | 87,7 | 64,6 | 31× | 20× | 13× |
| kosarak_x8 | 0,001 | 3.816 | 2.303 | 2.866 | 5.731 | 579 | 83,5 | 46× | 28× | 34× |
| kosarak_x8 | 0,00085 | 8.481 | 3.424 | 15.313 | 36.988 | 9.489 | 346 | 24× | 9,9× | 44× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial (CPU) | 9,3× | 122× | 30× | 0 de 21 |
| OpenMP (CPU, 24 threads) | 1,5× | 45× | 9,6× | 0 de 21 |
| Apriori GPU | 0,3× | 44× | 6,0× | 4 de 21 |
| Eclat GPU | 0,4× | 107× | 9,2× | 3 de 21 |

## 4. Onde vai o tempo da GPU dinâmica, ms

| Base | minsup | leitura | transferencia_h2d | contagem | preprocessamento | construcao | mineracao | transferencia_d2h | escrita | total | leitura + escrita / total | estouros | tarefas | pico de memória (MB) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| webdocs | 0,2 | 395 | 61,6 | 12,3 | 19,9 | 25,5 | 250 | 3,06 | 1,64 | 787 | 50% | 37 | 1,2 k | 10.688 |
| webdocs | 0,1 | 386 | 61,1 | 12,4 | 32,7 | 53,0 | 3.695 | 26,0 | 1,53 | 4.341 | 9% | 291 | 163,0 k | 12.256 |
| webdocs | 0,08 | 402 | 60,9 | 12,5 | 40,0 | 61,7 | 11.443 | 66,2 | 7,76 | 12.248 | 3% | 757 | 1,09 M | 14.176 |
| T10I4D10M | 0,001 | 186 | 22,6 | 0,530 | 21,5 | 89,7 | 124 | 1,12 | 1,14 | 451 | 42% | 0 | 24,8 k | 11.200 |
| T10I4D10M | 0,0002 | 203 | 22,6 | 0,534 | 21,6 | 90,0 | 991 | 13,6 | 1,14 | 1.371 | 15% | 159 | 100,5 k | 12.864 |
| T10I4D10M | 0,0001 | 201 | 22,9 | 0,533 | 21,6 | 90,0 | 2.381 | 24,5 | 2,38 | 2.802 | 7% | 273 | 322,5 k | 15.136 |
| T40I10D1M | 0,01 | 64,3 | 8,31 | 0,222 | 5,35 | 23,9 | 583 | 9,15 | 0,902 | 718 | 9% | 115 | 24,5 k | 11.424 |
| T40I10D1M | 0,005 | 64,3 | 8,21 | 0,213 | 5,37 | 24,6 | 1.877 | 35,3 | 8,98 | 2.083 | 4% | 285 | 1,22 M | 17.664 |
| T40I10D1M | 0,0025 | 63,3 | 8,24 | 0,221 | 5,38 | 24,7 | 4.041 | 80,3 | 36,0 | 4.350 | 2% | 431 | 4,58 M | 19.264 |
| kosarak | 0,002 | 21,4 | 1,90 | 0,117 | 1,97 | 3,64 | 14,4 | 1,41 | 1,80 | 48,0 | 48% | 0 | 26,1 k | 5.824 |
| kosarak | 0,001 | 21,8 | 1,93 | 0,107 | 2,14 | 4,21 | 26,7 | 15,7 | 6,07 | 80,1 | 35% | 0 | 414,4 k | 5.984 |
| kosarak | 0,00085 | 21,6 | 1,92 | 0,115 | 2,19 | 4,23 | 288 | 57,2 | 48,0 | 426 | 16% | 0 | 4,78 M | 6.240 |
| kosarak_x2 | 0,002 | 41,3 | 3,79 | 0,181 | 4,01 | 7,77 | 14,4 | 1,57 | 1,82 | 76,3 | 56% | 0 | 26,1 k | 5.856 |
| kosarak_x2 | 0,001 | 40,9 | 3,82 | 0,180 | 4,38 | 8,92 | 26,8 | 15,8 | 6,11 | 109 | 43% | 0 | 414,4 k | 6.016 |
| kosarak_x2 | 0,00085 | 40,9 | 3,85 | 0,182 | 4,53 | 9,20 | 288 | 58,3 | 49,4 | 457 | 20% | 0 | 4,78 M | 6.272 |
| kosarak_x4 | 0,002 | 83,1 | 7,29 | 0,676 | 7,66 | 16,7 | 14,3 | 1,43 | 1,59 | 135 | 63% | 0 | 26,1 k | 6.016 |
| kosarak_x4 | 0,001 | 80,8 | 7,38 | 0,678 | 8,44 | 19,4 | 26,7 | 15,5 | 5,96 | 166 | 52% | 0 | 414,4 k | 6.176 |
| kosarak_x4 | 0,00085 | 80,8 | 7,41 | 0,667 | 8,68 | 20,1 | 288 | 59,3 | 49,7 | 518 | 25% | 0 | 4,78 M | 6.464 |
| kosarak_x8 | 0,002 | 165 | 14,9 | 1,32 | 15,1 | 33,8 | 14,4 | 1,18 | 1,32 | 248 | 67% | 0 | 26,1 k | 6.240 |
| kosarak_x8 | 0,001 | 160 | 14,8 | 1,32 | 16,6 | 39,0 | 26,5 | 15,6 | 5,27 | 280 | 59% | 0 | 414,4 k | 6.400 |
| kosarak_x8 | 0,00085 | 163 | 15,1 | 1,32 | 17,0 | 40,1 | 288 | 58,7 | 48,5 | 632 | 33% | 0 | 4,78 M | 6.656 |

## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8

![speedup por etapa × tamanho](../results/large/fig_escala_kosarak.png)

**minsup 0,002** (39,5 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,4 / 21,4 | 38,7 / 41,3 | 76,2 / 83,1 | 152 / 165 | 7,4× | 7,7× |
| contagem | 4,44 / 0,117 | 7,71 / 0,181 | 14,9 / 0,676 | 30,0 / 1,32 | 6,7× | 11× |
| pré-processamento | 56,5 / 1,97 | 101 / 4,01 | 202 / 7,66 | 403 / 15,1 | 7,1× | 7,7× |
| construção | 187 / 3,64 | 310 / 7,77 | 561 / 16,7 | 1.146 / 33,8 | 6,1× | 9,3× |
| mineração | 371 / 14,4 | 372 / 14,4 | 378 / 14,3 | 407 / 14,4 | 1,1× | 1,0× |
| escrita | 6,93 / 1,80 | 7,85 / 1,82 | 6,67 / 1,59 | 8,98 / 1,32 | 1,3× | 0,7× |
| núcleo | 619 / 20,1 | 790 / 26,3 | 1.156 / 39,4 | 1.986 / 64,6 | 3,2× | 3,2× |
| total | 645 / 48,0 | 841 / 76,3 | 1.244 / 135 | 2.150 / 248 | 3,3× | 5,2× |

**minsup 0,001** (759,4 k itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,6 / 21,8 | 38,9 / 40,9 | 76,3 / 80,8 | 152 / 160 | 7,4× | 7,3× |
| contagem | 4,08 / 0,107 | 7,46 / 0,180 | 14,4 / 0,678 | 29,0 / 1,32 | 7,1× | 12× |
| pré-processamento | 65,3 / 2,14 | 118 / 4,38 | 234 / 8,44 | 470 / 16,6 | 7,2× | 7,8× |
| construção | 318 / 4,21 | 560 / 8,92 | 1.039 / 19,4 | 2.133 / 39,0 | 6,7× | 9,3× |
| mineração | 1.147 / 26,7 | 1.159 / 26,8 | 1.149 / 26,7 | 1.184 / 26,5 | 1,0× | 1,0× |
| escrita | 101 / 6,07 | 99,9 / 6,11 | 98,8 / 5,96 | 112 / 5,27 | 1,1× | 0,9× |
| núcleo | 1.534 / 33,2 | 1.844 / 40,2 | 2.436 / 55,2 | 3.816 / 83,5 | 2,5× | 2,5× |
| total | 1.657 / 80,1 | 1.985 / 109 | 2.615 / 166 | 4.082 / 280 | 2,5× | 3,5× |

**minsup 0,00085** (6,46 M itemsets): tempo da etapa (ms), sequencial / GPU dinâmica

| Etapa | ×1 | ×2 | ×4 | ×8 | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| leitura | 20,1 / 21,6 | 38,7 / 40,9 | 76,4 / 80,8 | 153 / 163 | 7,6× | 7,5× |
| contagem | 4,14 / 0,115 | 7,45 / 0,182 | 15,0 / 0,667 | 29,6 / 1,32 | 7,1× | 12× |
| pré-processamento | 67,8 / 2,19 | 120 / 4,53 | 240 / 8,68 | 481 / 17,0 | 7,1× | 7,8× |
| construção | 328 / 4,23 | 588 / 9,20 | 1.095 / 20,1 | 2.213 / 40,1 | 6,7× | 9,5× |
| mineração | 5.750 / 288 | 5.759 / 288 | 5.722 / 288 | 5.757 / 288 | 1,0× | 1,0× |
| escrita | 1.430 / 48,0 | 1.441 / 49,4 | 1.434 / 49,7 | 1.431 / 48,5 | 1,0× | 1,0× |
| núcleo | 6.150 / 295 | 6.475 / 302 | 7.072 / 318 | 8.481 / 346 | 1,4× | 1,2× |
| total | 7.604 / 426 | 7.961 / 457 | 8.580 / 518 | 10.081 / 632 | 1,3× | 1,5× |

