Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/any_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 39,57 | 1,23 | 32,16× | -38,34 | melhor |
| T10I4D10M | 0.0002 | 11,69 | 0,42 | 28,01× | -11,27 | melhor |
| T10I4D10M | 0.001 | 3,63 | 0,22 | 16,47× | -3,41 | melhor |
| T40I10D1M | 0.0025 | 1.523,83 | 36,17 | 42,13× | -1.487,66 | melhor |
| T40I10D1M | 0.005 | 366,29 | 8,86 | 41,35× | -357,43 | melhor |
| T40I10D1M | 0.01 | 3,84 | 0,17 | 22,41× | -3,66 | melhor |
| kosarak | 0.00085 | 2.177,36 | 45,64 | 47,71× | -2.131,73 | melhor |
| kosarak | 0.001 | 173,41 | 4,37 | 39,71× | -169,04 | melhor |
| kosarak | 0.002 | 6,52 | 0,27 | 24,28× | -6,26 | melhor |
| kosarak_x2 | 0.00085 | 2.180,12 | 45,73 | 47,67× | -2.134,39 | melhor |
| kosarak_x2 | 0.001 | 174,56 | 4,40 | 39,71× | -170,16 | melhor |
| kosarak_x2 | 0.002 | 6,74 | 0,39 | 17,41× | -6,35 | melhor |
| kosarak_x4 | 0.00085 | 2.178,05 | 45,22 | 48,16× | -2.132,82 | melhor |
| kosarak_x4 | 0.001 | 173,86 | 4,17 | 41,66× | -169,68 | melhor |
| kosarak_x4 | 0.002 | 6,51 | 0,25 | 25,96× | -6,26 | melhor |
| kosarak_x8 | 0.00085 | 2.186,16 | 46,33 | 47,18× | -2.139,82 | melhor |
| kosarak_x8 | 0.001 | 172,27 | 4,17 | 41,27× | -168,10 | melhor |
| kosarak_x8 | 0.002 | 6,16 | 0,26 | 23,92× | -5,90 | melhor |
| webdocs | 0.08 | 338,31 | 7,32 | 46,21× | -330,99 | melhor |
| webdocs | 0.1 | 40,15 | 0,97 | 41,52× | -39,18 | melhor |
| webdocs | 0.2 | 1,75 | 0,20 | 8,66× | -1,55 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 31,79× (mín. 8,66×, máx. 48,16×); soma 11.770,8 → 256,8 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 51,67 | 21,35 | 2,42× | -30,32 | melhor |
| T10I4D10M | 0.0002 | 26,18 | 9,34 | 2,80× | -16,84 | melhor |
| T10I4D10M | 0.001 | 0,36 | 0,13 | 2,83× | -0,23 | melhor |
| T40I10D1M | 0.0025 | 282,00 | 61,61 | 4,58× | -220,39 | melhor |
| T40I10D1M | 0.005 | 101,99 | 25,76 | 3,96× | -76,24 | melhor |
| T40I10D1M | 0.01 | 17,96 | 6,29 | 2,86× | -11,67 | melhor |
| kosarak | 0.00085 | 122,79 | 29,00 | 4,23× | -93,80 | melhor |
| kosarak | 0.001 | 13,07 | 12,11 | 1,08× | -0,96 | ruído |
| kosarak | 0.002 | 0,56 | 0,29 | 1,98× | -0,28 | melhor |
| kosarak_x2 | 0.00085 | 122,93 | 29,22 | 4,21× | -93,71 | melhor |
| kosarak_x2 | 0.001 | 13,18 | 12,67 | 1,04× | -0,51 | ruído |
| kosarak_x2 | 0.002 | 0,77 | 0,46 | 1,66× | -0,30 | melhor |
| kosarak_x4 | 0.00085 | 119,56 | 29,50 | 4,05× | -90,06 | melhor |
| kosarak_x4 | 0.001 | 12,91 | 12,15 | 1,06× | -0,76 | melhor |
| kosarak_x4 | 0.002 | 0,50 | 0,17 | 3,00× | -0,33 | melhor |
| kosarak_x8 | 0.00085 | 118,90 | 29,72 | 4,00× | -89,18 | melhor |
| kosarak_x8 | 0.001 | 12,54 | 12,63 | 0,99× | 0,09 | ruído |
| kosarak_x8 | 0.002 | 0,42 | 0,17 | 2,51× | -0,26 | melhor |
| webdocs | 0.08 | 186,72 | 68,20 | 2,74× | -118,52 | melhor |
| webdocs | 0.1 | 53,74 | 22,18 | 2,42× | -31,56 | melhor |
| webdocs | 0.2 | 0,19 | 0,07 | 2,74× | -0,12 | melhor |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 2,45× (mín. 0,99×, máx. 4,58×); soma 1.258,9 → 383,0 ms; 18 melhores, 0 piores, 3 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 3.051,85 | 2.984,78 | 1,02× | -67,07 | melhor |
| T10I4D10M | 0.0002 | 1.370,89 | 1.348,62 | 1,02× | -22,28 | ruído |
| T10I4D10M | 0.001 | 454,72 | 458,10 | 0,99× | 3,37 | ruído |
| T40I10D1M | 0.0025 | 10.616,27 | 8.895,30 | 1,19× | -1.720,97 | melhor |
| T40I10D1M | 0.005 | 3.147,37 | 2.710,66 | 1,16× | -436,71 | melhor |
| T40I10D1M | 0.01 | 702,26 | 682,50 | 1,03× | -19,75 | melhor |
| kosarak | 0.00085 | 11.805,13 | 9.563,69 | 1,23× | -2.241,44 | melhor |
| kosarak | 0.001 | 741,92 | 567,75 | 1,31× | -174,17 | melhor |
| kosarak | 0.002 | 77,90 | 71,35 | 1,09× | -6,55 | melhor |
| kosarak_x2 | 0.00085 | 11.774,02 | 9.528,56 | 1,24× | -2.245,46 | melhor |
| kosarak_x2 | 0.001 | 767,16 | 597,24 | 1,28× | -169,92 | melhor |
| kosarak_x2 | 0.002 | 106,33 | 96,45 | 1,10× | -9,88 | melhor |
| kosarak_x4 | 0.00085 | 11.895,05 | 9.659,97 | 1,23× | -2.235,08 | melhor |
| kosarak_x4 | 0.001 | 826,99 | 655,26 | 1,26× | -171,73 | melhor |
| kosarak_x4 | 0.002 | 155,95 | 154,02 | 1,01× | -1,93 | ruído |
| kosarak_x8 | 0.00085 | 11.941,59 | 9.771,39 | 1,22× | -2.170,20 | melhor |
| kosarak_x8 | 0.001 | 936,78 | 770,58 | 1,22× | -166,20 | melhor |
| kosarak_x8 | 0.002 | 271,64 | 266,74 | 1,02× | -4,90 | melhor |
| webdocs | 0.08 | 12.327,92 | 11.854,46 | 1,04× | -473,46 | melhor |
| webdocs | 0.1 | 4.355,88 | 4.269,07 | 1,02× | -86,81 | melhor |
| webdocs | 0.2 | 683,76 | 651,00 | 1,05× | -32,76 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,13× (mín. 0,99×, máx. 1,31×); soma 88.011,4 → 75.557,5 ms; 18 melhores, 0 piores, 3 dentro do ruído.

