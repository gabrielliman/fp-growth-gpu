Comparação `results/large/raw.csv` (gpu_apriori) → `results/tmp/read_large/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 827,74 | 176,09 | 4,70× | -651,65 | melhor |
| T10I4D10M | 0.0002 | 824,57 | 177,36 | 4,65× | -647,22 | melhor |
| T10I4D10M | 0.001 | 823,89 | 172,94 | 4,76× | -650,95 | melhor |
| T40I10D1M | 0.0025 | 311,92 | 55,36 | 5,63× | -256,55 | melhor |
| T40I10D1M | 0.005 | 307,97 | 56,81 | 5,42× | -251,16 | melhor |
| T40I10D1M | 0.01 | 310,59 | 57,71 | 5,38× | -252,88 | melhor |
| kosarak | 0.00085 | 150,18 | 19,84 | 7,57× | -130,34 | melhor |
| kosarak | 0.001 | 148,54 | 19,43 | 7,64× | -129,11 | melhor |
| kosarak | 0.002 | 148,62 | 19,91 | 7,46× | -128,70 | melhor |
| kosarak_x2 | 0.00085 | 297,19 | 38,13 | 7,80× | -259,06 | melhor |
| kosarak_x2 | 0.001 | 295,43 | 38,37 | 7,70× | -257,06 | melhor |
| kosarak_x2 | 0.002 | 295,28 | 38,66 | 7,64× | -256,62 | melhor |
| kosarak_x4 | 0.00085 | 591,86 | 73,66 | 8,04× | -518,20 | melhor |
| kosarak_x4 | 0.001 | 591,58 | 74,54 | 7,94× | -517,04 | melhor |
| kosarak_x4 | 0.002 | 591,83 | 74,99 | 7,89× | -516,84 | melhor |
| kosarak_x8 | 0.00085 | 1.188,21 | 147,92 | 8,03× | -1.040,29 | melhor |
| kosarak_x8 | 0.001 | 1.187,84 | 150,73 | 7,88× | -1.037,11 | melhor |
| kosarak_x8 | 0.002 | 1.182,81 | 148,95 | 7,94× | -1.033,86 | melhor |
| webdocs | 0.08 | 2.851,88 | 359,91 | 7,92× | -2.491,96 | melhor |
| webdocs | 0.1 | 2.851,78 | 358,87 | 7,95× | -2.492,91 | melhor |
| webdocs | 0.2 | 2.860,59 | 364,24 | 7,85× | -2.496,35 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 6,91× (mín. 4,65×, máx. 8,04×); soma 18.640,3 → 2.624,4 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 12.831,69 | 12.669,41 | 1,01× | -162,28 | melhor |
| T10I4D10M | 0.0002 | 4.877,03 | 4.762,73 | 1,02× | -114,30 | melhor |
| T10I4D10M | 0.001 | 1.719,82 | 1.594,07 | 1,08× | -125,75 | melhor |
| T40I10D1M | 0.0025 | 4.211,06 | 4.191,72 | 1,00× | -19,33 | ruído |
| T40I10D1M | 0.005 | 1.409,73 | 1.367,88 | 1,03× | -41,85 | melhor |
| T40I10D1M | 0.01 | 639,37 | 592,59 | 1,08× | -46,78 | melhor |
| kosarak | 0.00085 | 3.683,38 | 3.839,70 | 0,96× | 156,32 | ruído |
| kosarak | 0.001 | 536,82 | 534,04 | 1,01× | -2,78 | ruído |
| kosarak | 0.002 | 120,31 | 120,05 | 1,00× | -0,26 | ruído |
| kosarak_x2 | 0.00085 | 5.227,43 | 5.251,35 | 1,00× | 23,91 | pior |
| kosarak_x2 | 0.001 | 898,07 | 881,36 | 1,02× | -16,71 | melhor |
| kosarak_x2 | 0.002 | 229,60 | 216,34 | 1,06× | -13,27 | melhor |
| kosarak_x4 | 0.00085 | 8.487,21 | 8.513,47 | 1,00× | 26,26 | ruído |
| kosarak_x4 | 0.001 | 1.527,41 | 1.502,83 | 1,02× | -24,57 | melhor |
| kosarak_x4 | 0.002 | 452,05 | 424,98 | 1,06× | -27,07 | melhor |
| kosarak_x8 | 0.00085 | 15.294,15 | 15.290,09 | 1,00× | -4,06 | ruído |
| kosarak_x8 | 0.001 | 2.921,20 | 2.853,61 | 1,02× | -67,60 | melhor |
| kosarak_x8 | 0.002 | 889,90 | 833,55 | 1,07× | -56,35 | melhor |
| webdocs | 0.08 | 3.108,96 | 2.951,47 | 1,05× | -157,49 | melhor |
| webdocs | 0.1 | 1.947,92 | 1.815,42 | 1,07× | -132,50 | melhor |
| webdocs | 0.2 | 921,02 | 851,97 | 1,08× | -69,04 | melhor |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,03× (mín. 0,96×, máx. 1,08×); soma 71.934,1 → 71.058,6 ms; 14 melhores, 1 piores, 6 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 13.816,36 | 12.991,14 | 1,06× | -825,22 | melhor |
| T10I4D10M | 0.0002 | 5.809,74 | 5.060,99 | 1,15× | -748,74 | melhor |
| T10I4D10M | 0.001 | 2.644,40 | 1.872,89 | 1,41× | -771,52 | melhor |
| T40I10D1M | 0.0025 | 6.659,46 | 6.259,21 | 1,06× | -400,25 | melhor |
| T40I10D1M | 0.005 | 2.214,36 | 1.903,68 | 1,16× | -310,68 | melhor |
| T40I10D1M | 0.01 | 962,65 | 663,36 | 1,45× | -299,29 | melhor |
| kosarak | 0.00085 | 6.715,80 | 6.535,05 | 1,03× | -180,75 | ruído |
| kosarak | 0.001 | 918,00 | 768,88 | 1,19× | -149,13 | melhor |
| kosarak | 0.002 | 284,28 | 154,75 | 1,84× | -129,54 | melhor |
| kosarak_x2 | 0.00085 | 8.439,19 | 7.990,24 | 1,06× | -448,95 | melhor |
| kosarak_x2 | 0.001 | 1.441,72 | 1.150,84 | 1,25× | -290,89 | melhor |
| kosarak_x2 | 0.002 | 546,18 | 274,87 | 1,99× | -271,31 | melhor |
| kosarak_x4 | 0.00085 | 12.026,90 | 11.346,82 | 1,06× | -680,07 | melhor |
| kosarak_x4 | 0.001 | 2.393,31 | 1.838,45 | 1,30× | -554,85 | melhor |
| kosarak_x4 | 0.002 | 1.075,74 | 533,45 | 2,02× | -542,29 | melhor |
| kosarak_x8 | 0.00085 | 19.495,38 | 18.260,69 | 1,07× | -1.234,69 | melhor |
| kosarak_x8 | 0.001 | 4.442,06 | 3.324,93 | 1,34× | -1.117,13 | melhor |
| kosarak_x8 | 0.002 | 2.133,29 | 1.042,60 | 2,05× | -1.090,69 | melhor |
| webdocs | 0.08 | 6.381,99 | 3.733,87 | 1,71× | -2.648,12 | melhor |
| webdocs | 0.1 | 4.848,46 | 2.222,58 | 2,18× | -2.625,88 | melhor |
| webdocs | 0.2 | 3.777,08 | 1.219,18 | 3,10× | -2.557,91 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,43× (mín. 1,03×, máx. 3,10×); soma 107.026,4 → 89.148,5 ms; 20 melhores, 0 piores, 1 dentro do ruído.

