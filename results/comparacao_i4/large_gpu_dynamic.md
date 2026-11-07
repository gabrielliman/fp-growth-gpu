Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/gi4_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 436,19 | 381,99 | 1,14× | -54,20 | melhor |
| T10I4D10M | 0.0002 | 311,13 | 274,56 | 1,13× | -36,57 | melhor |
| T10I4D10M | 0.001 | 128,03 | 126,22 | 1,01× | -1,80 | ruído |
| T40I10D1M | 0.0025 | 1.633,57 | 1.496,60 | 1,09× | -136,97 | melhor |
| T40I10D1M | 0.005 | 638,20 | 553,52 | 1,15× | -84,68 | melhor |
| T40I10D1M | 0.01 | 263,16 | 233,99 | 1,12× | -29,17 | melhor |
| kosarak | 0.00085 | 226,72 | 224,87 | 1,01× | -1,85 | ruído |
| kosarak | 0.001 | 27,88 | 28,11 | 0,99× | 0,23 | ruído |
| kosarak | 0.002 | 14,27 | 14,27 | 1,00× | -0,00 | ruído |
| kosarak_x2 | 0.00085 | 228,52 | 227,72 | 1,00× | -0,80 | ruído |
| kosarak_x2 | 0.001 | 27,86 | 27,81 | 1,00× | -0,05 | ruído |
| kosarak_x2 | 0.002 | 14,38 | 14,48 | 0,99× | 0,10 | ruído |
| kosarak_x4 | 0.00085 | 225,86 | 226,46 | 1,00× | 0,59 | ruído |
| kosarak_x4 | 0.001 | 27,88 | 27,57 | 1,01× | -0,31 | ruído |
| kosarak_x4 | 0.002 | 14,49 | 14,08 | 1,03× | -0,41 | ruído |
| kosarak_x8 | 0.00085 | 227,40 | 228,27 | 1,00× | 0,86 | ruído |
| kosarak_x8 | 0.001 | 27,06 | 27,23 | 0,99× | 0,17 | ruído |
| kosarak_x8 | 0.002 | 14,13 | 14,21 | 0,99× | 0,08 | ruído |
| webdocs | 0.08 | 1.773,33 | 1.580,13 | 1,12× | -193,20 | melhor |
| webdocs | 0.1 | 686,33 | 634,57 | 1,08× | -51,76 | melhor |
| webdocs | 0.2 | 28,03 | 27,86 | 1,01× | -0,17 | melhor |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,04× (mín. 0,99×, máx. 1,15×); soma 6.974,4 → 6.384,5 ms; 8 melhores, 0 piores, 13 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 496,07 | 441,85 | 1,12× | -54,22 | melhor |
| T10I4D10M | 0.0002 | 371,04 | 334,45 | 1,11× | -36,59 | melhor |
| T10I4D10M | 0.001 | 187,79 | 186,02 | 1,01× | -1,77 | ruído |
| T40I10D1M | 0.0025 | 1.659,45 | 1.522,47 | 1,09× | -136,98 | melhor |
| T40I10D1M | 0.005 | 663,93 | 579,25 | 1,15× | -84,68 | melhor |
| T40I10D1M | 0.01 | 288,28 | 259,16 | 1,11× | -29,12 | melhor |
| kosarak | 0.00085 | 232,37 | 230,52 | 1,01× | -1,85 | ruído |
| kosarak | 0.001 | 33,44 | 33,66 | 0,99× | 0,23 | ruído |
| kosarak | 0.002 | 18,92 | 18,90 | 1,00× | -0,02 | ruído |
| kosarak_x2 | 0.00085 | 241,91 | 241,12 | 1,00× | -0,79 | ruído |
| kosarak_x2 | 0.001 | 40,74 | 40,68 | 1,00× | -0,06 | ruído |
| kosarak_x2 | 0.002 | 25,08 | 25,19 | 1,00× | 0,12 | ruído |
| kosarak_x4 | 0.00085 | 249,68 | 250,26 | 1,00× | 0,58 | ruído |
| kosarak_x4 | 0.001 | 50,76 | 50,43 | 1,01× | -0,32 | ruído |
| kosarak_x4 | 0.002 | 33,52 | 33,01 | 1,02× | -0,51 | ruído |
| kosarak_x8 | 0.00085 | 273,14 | 274,00 | 1,00× | 0,86 | ruído |
| kosarak_x8 | 0.001 | 71,24 | 71,39 | 1,00× | 0,15 | ruído |
| kosarak_x8 | 0.002 | 49,25 | 49,32 | 1,00× | 0,07 | ruído |
| webdocs | 0.08 | 1.869,47 | 1.676,30 | 1,12× | -193,18 | melhor |
| webdocs | 0.1 | 766,61 | 714,89 | 1,07× | -51,71 | melhor |
| webdocs | 0.2 | 68,31 | 68,17 | 1,00× | -0,13 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,04× (mín. 0,99×, máx. 1,15×); soma 7.691,0 → 7.101,1 ms; 7 melhores, 0 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 658,27 | 610,37 | 1,08× | -47,90 | melhor |
| T10I4D10M | 0.0002 | 522,89 | 491,49 | 1,06× | -31,40 | melhor |
| T10I4D10M | 0.001 | 333,35 | 332,41 | 1,00× | -0,95 | ruído |
| T40I10D1M | 0.0025 | 1.807,20 | 1.682,65 | 1,07× | -124,54 | melhor |
| T40I10D1M | 0.005 | 739,51 | 657,88 | 1,12× | -81,62 | melhor |
| T40I10D1M | 0.01 | 341,48 | 314,48 | 1,09× | -26,99 | melhor |
| kosarak | 0.00085 | 351,27 | 350,65 | 1,00× | -0,63 | ruído |
| kosarak | 0.001 | 63,59 | 64,00 | 0,99× | 0,41 | ruído |
| kosarak | 0.002 | 39,35 | 39,70 | 0,99× | 0,35 | ruído |
| kosarak_x2 | 0.00085 | 380,71 | 379,26 | 1,00× | -1,45 | ruído |
| kosarak_x2 | 0.001 | 87,66 | 87,53 | 1,00× | -0,13 | ruído |
| kosarak_x2 | 0.002 | 61,78 | 62,94 | 0,98× | 1,16 | ruído |
| kosarak_x4 | 0.00085 | 416,89 | 419,18 | 0,99× | 2,30 | ruído |
| kosarak_x4 | 0.001 | 127,65 | 128,22 | 1,00× | 0,57 | ruído |
| kosarak_x4 | 0.002 | 102,41 | 103,13 | 0,99× | 0,72 | ruído |
| kosarak_x8 | 0.00085 | 502,28 | 508,79 | 0,99× | 6,51 | ruído |
| kosarak_x8 | 0.001 | 211,86 | 213,54 | 0,99× | 1,67 | ruído |
| kosarak_x8 | 0.002 | 181,07 | 183,24 | 0,99× | 2,17 | ruído |
| webdocs | 0.08 | 2.228,16 | 2.036,26 | 1,09× | -191,90 | melhor |
| webdocs | 0.1 | 1.099,57 | 1.071,61 | 1,03× | -27,96 | ruído |
| webdocs | 0.2 | 400,57 | 402,70 | 0,99× | 2,12 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,02× (mín. 0,98×, máx. 1,12×); soma 10.657,5 → 10.140,0 ms; 6 melhores, 0 piores, 15 dentro do ruído.

