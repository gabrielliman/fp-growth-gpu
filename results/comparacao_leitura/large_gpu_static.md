Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/read_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 821,78 | 196,83 | 4,17× | -624,95 | melhor |
| T10I4D10M | 0.0002 | 812,71 | 185,42 | 4,38× | -627,29 | melhor |
| T10I4D10M | 0.001 | 825,31 | 195,20 | 4,23× | -630,11 | melhor |
| T40I10D1M | 0.0025 | 325,72 | 62,67 | 5,20× | -263,05 | melhor |
| T40I10D1M | 0.005 | 325,15 | 63,42 | 5,13× | -261,73 | melhor |
| T40I10D1M | 0.01 | 320,68 | 62,30 | 5,15× | -258,38 | melhor |
| kosarak | 0.00085 | 152,11 | 21,70 | 7,01× | -130,41 | melhor |
| kosarak | 0.001 | 151,51 | 22,04 | 6,87× | -129,46 | melhor |
| kosarak | 0.002 | 151,65 | 21,64 | 7,01× | -130,01 | melhor |
| kosarak_x2 | 0.00085 | 304,04 | 41,20 | 7,38× | -262,83 | melhor |
| kosarak_x2 | 0.001 | 301,52 | 41,34 | 7,29× | -260,18 | melhor |
| kosarak_x2 | 0.002 | 301,47 | 41,05 | 7,34× | -260,43 | melhor |
| kosarak_x4 | 0.00085 | 602,95 | 81,30 | 7,42× | -521,65 | melhor |
| kosarak_x4 | 0.001 | 604,31 | 81,18 | 7,44× | -523,14 | melhor |
| kosarak_x4 | 0.002 | 606,15 | 77,42 | 7,83× | -528,73 | melhor |
| kosarak_x8 | 0.00085 | 1.213,53 | 159,63 | 7,60× | -1.053,90 | melhor |
| kosarak_x8 | 0.001 | 1.210,69 | 161,46 | 7,50× | -1.049,23 | melhor |
| kosarak_x8 | 0.002 | 1.207,98 | 161,94 | 7,46× | -1.046,04 | melhor |
| webdocs | 0.08 | 2.904,55 | 397,54 | 7,31× | -2.507,01 | melhor |
| webdocs | 0.1 | 2.872,05 | 417,80 | 6,87× | -2.454,25 | melhor |
| webdocs | 0.2 | 2.898,42 | 426,65 | 6,79× | -2.471,76 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 6,41× (mín. 4,17×, máx. 7,83×); soma 18.914,3 → 2.919,7 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.698,43 | 2.700,12 | 1,00× | 1,69 | ruído |
| T10I4D10M | 0.0002 | 1.097,81 | 1.097,07 | 1,00× | -0,73 | ruído |
| T10I4D10M | 0.001 | 233,22 | 232,98 | 1,00× | -0,24 | ruído |
| T40I10D1M | 0.0025 | 8.670,01 | 8.674,42 | 1,00× | 4,41 | ruído |
| T40I10D1M | 0.005 | 2.562,67 | 2.563,99 | 1,00× | 1,32 | ruído |
| T40I10D1M | 0.01 | 589,93 | 593,02 | 0,99× | 3,09 | ruído |
| kosarak | 0.00085 | 9.466,87 | 9.466,05 | 1,00× | -0,82 | ruído |
| kosarak | 0.001 | 527,21 | 529,70 | 1,00× | 2,49 | ruído |
| kosarak | 0.002 | 46,34 | 46,03 | 1,01× | -0,31 | ruído |
| kosarak_x2 | 0.00085 | 9.473,53 | 9.423,72 | 1,01× | -49,81 | ruído |
| kosarak_x2 | 0.001 | 532,26 | 533,22 | 1,00× | 0,96 | ruído |
| kosarak_x2 | 0.002 | 53,10 | 52,91 | 1,00× | -0,19 | ruído |
| kosarak_x4 | 0.00085 | 9.445,03 | 9.500,01 | 0,99× | 54,98 | ruído |
| kosarak_x4 | 0.001 | 548,26 | 549,08 | 1,00× | 0,83 | ruído |
| kosarak_x4 | 0.002 | 66,71 | 62,78 | 1,06× | -3,93 | ruído |
| kosarak_x8 | 0.00085 | 9.507,83 | 9.486,80 | 1,00× | -21,03 | ruído |
| kosarak_x8 | 0.001 | 590,61 | 575,16 | 1,03× | -15,45 | melhor |
| kosarak_x8 | 0.002 | 87,97 | 87,53 | 1,00× | -0,43 | ruído |
| webdocs | 0.08 | 11.181,48 | 11.238,71 | 0,99× | 57,23 | pior |
| webdocs | 0.1 | 3.734,28 | 3.736,13 | 1,00× | 1,86 | ruído |
| webdocs | 0.2 | 184,26 | 183,78 | 1,00× | -0,48 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,06×); soma 71.297,8 → 71.333,2 ms; 1 melhores, 1 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 3.678,72 | 3.051,85 | 1,21× | -626,87 | melhor |
| T10I4D10M | 0.0002 | 1.995,87 | 1.370,89 | 1,46× | -624,97 | melhor |
| T10I4D10M | 0.001 | 1.086,90 | 454,72 | 2,39× | -632,18 | melhor |
| T40I10D1M | 0.0025 | 10.885,29 | 10.616,27 | 1,03× | -269,02 | melhor |
| T40I10D1M | 0.005 | 3.395,45 | 3.147,37 | 1,08× | -248,08 | melhor |
| T40I10D1M | 0.01 | 956,92 | 702,26 | 1,36× | -254,66 | melhor |
| kosarak | 0.00085 | 11.920,23 | 11.805,13 | 1,01× | -115,10 | melhor |
| kosarak | 0.001 | 867,62 | 741,92 | 1,17× | -125,70 | melhor |
| kosarak | 0.002 | 208,31 | 77,90 | 2,67× | -130,41 | melhor |
| kosarak_x2 | 0.00085 | 12.072,97 | 11.774,02 | 1,03× | -298,95 | melhor |
| kosarak_x2 | 0.001 | 1.026,55 | 767,16 | 1,34× | -259,39 | melhor |
| kosarak_x2 | 0.002 | 366,99 | 106,33 | 3,45× | -260,66 | melhor |
| kosarak_x4 | 0.00085 | 12.355,49 | 11.895,05 | 1,04× | -460,43 | melhor |
| kosarak_x4 | 0.001 | 1.347,02 | 826,99 | 1,63× | -520,03 | melhor |
| kosarak_x4 | 0.002 | 685,62 | 155,95 | 4,40× | -529,67 | melhor |
| kosarak_x8 | 0.00085 | 13.042,32 | 11.941,59 | 1,09× | -1.100,73 | melhor |
| kosarak_x8 | 0.001 | 1.999,51 | 936,78 | 2,13× | -1.062,73 | melhor |
| kosarak_x8 | 0.002 | 1.318,18 | 271,64 | 4,85× | -1.046,54 | melhor |
| webdocs | 0.08 | 14.784,68 | 12.327,92 | 1,20× | -2.456,75 | melhor |
| webdocs | 0.1 | 6.806,39 | 4.355,88 | 1,56× | -2.450,51 | melhor |
| webdocs | 0.2 | 3.152,03 | 683,76 | 4,61× | -2.468,27 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,70× (mín. 1,01×, máx. 4,85×); soma 103.953,1 → 88.011,4 ms; 21 melhores, 0 piores, 0 dentro do ruído.

