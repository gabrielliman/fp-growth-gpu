Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/write_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 39,57 | 2,51 | 15,78× | -37,06 | melhor |
| T10I4D10M | 0.0002 | 11,69 | 1,72 | 6,80× | -9,97 | melhor |
| T10I4D10M | 0.001 | 3,63 | 0,89 | 4,09× | -2,74 | melhor |
| T40I10D1M | 0.0025 | 1.523,83 | 35,92 | 42,43× | -1.487,91 | melhor |
| T40I10D1M | 0.005 | 366,29 | 9,32 | 39,31× | -356,97 | melhor |
| T40I10D1M | 0.01 | 3,84 | 1,42 | 2,70× | -2,41 | melhor |
| kosarak | 0.00085 | 2.177,36 | 48,26 | 45,12× | -2.129,11 | melhor |
| kosarak | 0.001 | 173,41 | 5,93 | 29,26× | -167,48 | melhor |
| kosarak | 0.002 | 6,52 | 1,82 | 3,58× | -4,70 | melhor |
| kosarak_x2 | 0.00085 | 2.180,12 | 49,37 | 44,16× | -2.130,75 | melhor |
| kosarak_x2 | 0.001 | 174,56 | 5,89 | 29,63× | -168,67 | melhor |
| kosarak_x2 | 0.002 | 6,74 | 1,83 | 3,67× | -4,90 | melhor |
| kosarak_x4 | 0.00085 | 2.178,05 | 48,26 | 45,13× | -2.129,79 | melhor |
| kosarak_x4 | 0.001 | 173,86 | 5,62 | 30,95× | -168,24 | melhor |
| kosarak_x4 | 0.002 | 6,51 | 1,62 | 4,03× | -4,90 | melhor |
| kosarak_x8 | 0.00085 | 2.186,16 | 47,57 | 45,96× | -2.138,59 | melhor |
| kosarak_x8 | 0.001 | 172,27 | 4,91 | 35,10× | -167,36 | melhor |
| kosarak_x8 | 0.002 | 6,16 | 1,09 | 5,67× | -5,07 | melhor |
| webdocs | 0.08 | 338,31 | 9,04 | 37,42× | -329,27 | melhor |
| webdocs | 0.1 | 40,15 | 2,67 | 15,02× | -37,48 | melhor |
| webdocs | 0.2 | 1,75 | 1,61 | 1,09× | -0,14 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 14,13× (mín. 1,09×, máx. 45,96×); soma 11.770,8 → 287,2 ms; 20 melhores, 0 piores, 1 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 51,67 | 25,26 | 2,05× | -26,41 | melhor |
| T10I4D10M | 0.0002 | 26,18 | 13,38 | 1,96× | -12,80 | melhor |
| T10I4D10M | 0.001 | 0,36 | 1,11 | 0,33× | 0,74 | pior |
| T40I10D1M | 0.0025 | 282,00 | 79,74 | 3,54× | -202,27 | melhor |
| T40I10D1M | 0.005 | 101,99 | 35,03 | 2,91× | -66,96 | melhor |
| T40I10D1M | 0.01 | 17,96 | 9,05 | 1,98× | -8,90 | melhor |
| kosarak | 0.00085 | 122,79 | 56,54 | 2,17× | -66,25 | melhor |
| kosarak | 0.001 | 13,07 | 15,17 | 0,86× | 2,10 | pior |
| kosarak | 0.002 | 0,56 | 1,28 | 0,44× | 0,71 | pior |
| kosarak_x2 | 0.00085 | 122,93 | 57,47 | 2,14× | -65,46 | melhor |
| kosarak_x2 | 0.001 | 13,18 | 15,32 | 0,86× | 2,14 | pior |
| kosarak_x2 | 0.002 | 0,77 | 1,45 | 0,53× | 0,68 | pior |
| kosarak_x4 | 0.00085 | 119,56 | 57,66 | 2,07× | -61,90 | melhor |
| kosarak_x4 | 0.001 | 12,91 | 15,71 | 0,82× | 2,81 | pior |
| kosarak_x4 | 0.002 | 0,50 | 1,22 | 0,41× | 0,72 | pior |
| kosarak_x8 | 0.00085 | 118,90 | 57,60 | 2,06× | -61,30 | melhor |
| kosarak_x8 | 0.001 | 12,54 | 15,34 | 0,82× | 2,81 | pior |
| kosarak_x8 | 0.002 | 0,42 | 1,19 | 0,36× | 0,76 | pior |
| webdocs | 0.08 | 186,72 | 66,23 | 2,82× | -120,49 | melhor |
| webdocs | 0.1 | 53,74 | 25,79 | 2,08× | -27,94 | melhor |
| webdocs | 0.2 | 0,19 | 0,60 | 0,32× | 0,41 | pior |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 1,14× (mín. 0,32×, máx. 3,54×); soma 1.258,9 → 552,1 ms; 11 melhores, 10 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 3.051,85 | 2.983,35 | 1,02× | -68,50 | melhor |
| T10I4D10M | 0.0002 | 1.370,89 | 1.353,81 | 1,01× | -17,08 | ruído |
| T10I4D10M | 0.001 | 454,72 | 454,36 | 1,00× | -0,36 | ruído |
| T40I10D1M | 0.0025 | 10.616,27 | 8.916,68 | 1,19× | -1.699,59 | melhor |
| T40I10D1M | 0.005 | 3.147,37 | 2.718,48 | 1,16× | -428,89 | melhor |
| T40I10D1M | 0.01 | 702,26 | 689,54 | 1,02× | -12,72 | melhor |
| kosarak | 0.00085 | 11.805,13 | 9.558,66 | 1,24× | -2.246,47 | melhor |
| kosarak | 0.001 | 741,92 | 572,37 | 1,30× | -169,55 | melhor |
| kosarak | 0.002 | 77,90 | 71,13 | 1,10× | -6,77 | melhor |
| kosarak_x2 | 0.00085 | 11.774,02 | 9.546,60 | 1,23× | -2.227,42 | melhor |
| kosarak_x2 | 0.001 | 767,16 | 601,84 | 1,27× | -165,32 | melhor |
| kosarak_x2 | 0.002 | 106,33 | 99,12 | 1,07× | -7,21 | ruído |
| kosarak_x4 | 0.00085 | 11.895,05 | 9.626,33 | 1,24× | -2.268,72 | melhor |
| kosarak_x4 | 0.001 | 826,99 | 657,22 | 1,26× | -169,77 | melhor |
| kosarak_x4 | 0.002 | 155,95 | 158,85 | 0,98× | 2,90 | ruído |
| kosarak_x8 | 0.00085 | 11.941,59 | 9.770,08 | 1,22× | -2.171,51 | melhor |
| kosarak_x8 | 0.001 | 936,78 | 774,14 | 1,21× | -162,64 | melhor |
| kosarak_x8 | 0.002 | 271,64 | 268,79 | 1,01× | -2,84 | ruído |
| webdocs | 0.08 | 12.327,92 | 11.874,93 | 1,04× | -452,99 | melhor |
| webdocs | 0.1 | 4.355,88 | 4.251,99 | 1,02× | -103,89 | melhor |
| webdocs | 0.2 | 683,76 | 652,99 | 1,05× | -30,78 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,12× (mín. 0,98×, máx. 1,30×); soma 88.011,4 → 75.601,3 ms; 15 melhores, 0 piores, 6 dentro do ruído.

