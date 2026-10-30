Comparação `results/large/raw.csv` (gpu_static) → `results/tmp/e4_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 90,16 | 37,81 | 2,38× | -52,35 | melhor |
| T10I4D10M | 0.0002 | 90,17 | 37,89 | 2,38× | -52,29 | melhor |
| T10I4D10M | 0.001 | 89,86 | 37,68 | 2,38× | -52,18 | melhor |
| T40I10D1M | 0.0025 | 24,76 | 20,35 | 1,22× | -4,41 | melhor |
| T40I10D1M | 0.005 | 24,59 | 20,23 | 1,22× | -4,36 | melhor |
| T40I10D1M | 0.01 | 23,82 | 19,59 | 1,22× | -4,24 | melhor |
| kosarak | 0.00085 | 4,24 | 3,46 | 1,23× | -0,78 | melhor |
| kosarak | 0.001 | 4,20 | 3,38 | 1,24× | -0,82 | melhor |
| kosarak | 0.002 | 3,65 | 2,63 | 1,39× | -1,01 | melhor |
| kosarak_x2 | 0.00085 | 9,17 | 8,79 | 1,04× | -0,37 | melhor |
| kosarak_x2 | 0.001 | 8,92 | 8,34 | 1,07× | -0,58 | melhor |
| kosarak_x2 | 0.002 | 8,30 | 6,59 | 1,26× | -1,70 | melhor |
| kosarak_x4 | 0.00085 | 20,10 | 14,53 | 1,38× | -5,57 | melhor |
| kosarak_x4 | 0.001 | 19,39 | 13,75 | 1,41× | -5,65 | melhor |
| kosarak_x4 | 0.002 | 16,82 | 10,57 | 1,59× | -6,26 | melhor |
| kosarak_x8 | 0.00085 | 40,14 | 27,53 | 1,46× | -12,61 | melhor |
| kosarak_x8 | 0.001 | 38,85 | 26,35 | 1,47× | -12,51 | melhor |
| kosarak_x8 | 0.002 | 33,79 | 18,70 | 1,81× | -15,10 | melhor |
| webdocs | 0.08 | 62,08 | 44,61 | 1,39× | -17,47 | melhor |
| webdocs | 0.1 | 53,23 | 35,93 | 1,48× | -17,29 | melhor |
| webdocs | 0.2 | 25,85 | 8,72 | 2,96× | -17,13 | melhor |

**Resumo (construcao):** 21 configurações; média geométrica da razão 1,50× (mín. 1,04×, máx. 2,96×); soma 692,1 → 407,4 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.588,04 | 2.580,99 | 1,00× | -7,05 | ruído |
| T10I4D10M | 0.0002 | 981,10 | 983,82 | 1,00× | 2,72 | ruído |
| T10I4D10M | 0.001 | 123,66 | 121,49 | 1,02× | -2,17 | ruído |
| T40I10D1M | 0.0025 | 8.618,83 | 8.626,10 | 1,00× | 7,27 | ruído |
| T40I10D1M | 0.005 | 2.523,24 | 2.529,22 | 1,00× | 5,98 | ruído |
| T40I10D1M | 0.01 | 558,40 | 563,46 | 0,99× | 5,06 | ruído |
| kosarak | 0.00085 | 9.451,51 | 9.456,25 | 1,00× | 4,73 | ruído |
| kosarak | 0.001 | 521,60 | 519,86 | 1,00× | -1,74 | ruído |
| kosarak | 0.002 | 37,88 | 37,91 | 1,00× | 0,04 | ruído |
| kosarak_x2 | 0.00085 | 9.442,77 | 9.454,48 | 1,00× | 11,70 | ruído |
| kosarak_x2 | 0.001 | 518,57 | 522,02 | 0,99× | 3,45 | ruído |
| kosarak_x2 | 0.002 | 40,26 | 38,20 | 1,05× | -2,06 | ruído |
| kosarak_x4 | 0.00085 | 9.343,19 | 9.405,70 | 0,99× | 62,51 | ruído |
| kosarak_x4 | 0.001 | 519,72 | 523,15 | 0,99× | 3,43 | ruído |
| kosarak_x4 | 0.002 | 37,66 | 37,81 | 1,00× | 0,15 | ruído |
| kosarak_x8 | 0.00085 | 9.423,31 | 9.446,11 | 1,00× | 22,81 | ruído |
| kosarak_x8 | 0.001 | 518,57 | 521,09 | 1,00× | 2,52 | ruído |
| kosarak_x8 | 0.002 | 37,36 | 37,48 | 1,00× | 0,12 | ruído |
| webdocs | 0.08 | 11.060,83 | 10.833,05 | 1,02× | -227,77 | melhor |
| webdocs | 0.1 | 3.622,36 | 3.442,66 | 1,05× | -179,71 | melhor |
| webdocs | 0.2 | 125,34 | 126,03 | 0,99× | 0,70 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,05×); soma 70.094,2 → 69.806,9 ms; 2 melhores, 0 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.902,95 | 2.850,99 | 1,02× | -51,96 | melhor |
| T10I4D10M | 0.0002 | 1.266,79 | 1.225,15 | 1,03× | -41,64 | melhor |
| T10I4D10M | 0.001 | 374,98 | 327,55 | 1,14× | -47,43 | melhor |
| T40I10D1M | 0.0025 | 8.873,57 | 8.875,53 | 1,00× | 1,96 | ruído |
| T40I10D1M | 0.005 | 2.686,78 | 2.691,73 | 1,00× | 4,96 | ruído |
| T40I10D1M | 0.01 | 664,57 | 668,08 | 0,99× | 3,51 | ruído |
| kosarak | 0.00085 | 9.567,93 | 9.572,90 | 1,00× | 4,97 | ruído |
| kosarak | 0.001 | 557,27 | 556,38 | 1,00× | -0,88 | ruído |
| kosarak | 0.002 | 63,69 | 63,21 | 1,01× | -0,48 | ruído |
| kosarak_x2 | 0.00085 | 9.583,59 | 9.596,19 | 1,00× | 12,61 | ruído |
| kosarak_x2 | 0.001 | 575,62 | 582,80 | 0,99× | 7,18 | pior |
| kosarak_x2 | 0.002 | 89,42 | 86,61 | 1,03× | -2,81 | ruído |
| kosarak_x4 | 0.00085 | 9.537,99 | 9.590,17 | 0,99× | 52,19 | ruído |
| kosarak_x4 | 0.001 | 624,08 | 625,23 | 1,00× | 1,15 | ruído |
| kosarak_x4 | 0.002 | 131,21 | 126,39 | 1,04× | -4,82 | ruído |
| kosarak_x8 | 0.00085 | 9.703,93 | 9.715,12 | 1,00× | 11,19 | ruído |
| kosarak_x8 | 0.001 | 713,33 | 706,22 | 1,01× | -7,11 | melhor |
| kosarak_x8 | 0.002 | 216,55 | 206,01 | 1,05× | -10,54 | melhor |
| webdocs | 0.08 | 11.668,95 | 11.425,88 | 1,02× | -243,07 | melhor |
| webdocs | 0.1 | 4.109,07 | 3.930,70 | 1,05× | -178,36 | melhor |
| webdocs | 0.2 | 508,06 | 504,88 | 1,01× | -3,18 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,02× (mín. 0,99×, máx. 1,14×); soma 74.420,3 → 73.927,7 ms; 7 melhores, 1 piores, 13 dentro do ruído.

