Comparação `results/pre_213/large/raw.csv` (gpu_dynamic) → rodada das correções 1 e 2 (large, não versionada) (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 447,70 | 447,12 | 1,00× | -0,58 | ruído |
| T10I4D10M | 0.0002 | 321,30 | 321,89 | 1,00× | 0,59 | ruído |
| T10I4D10M | 0.001 | 155,86 | 158,76 | 0,98× | 2,90 | ruído |
| T40I10D1M | 0.0025 | 1.996,78 | 1.978,14 | 1,01× | -18,63 | melhor |
| T40I10D1M | 0.005 | 671,42 | 663,50 | 1,01× | -7,92 | melhor |
| T40I10D1M | 0.01 | 303,92 | 302,01 | 1,01× | -1,91 | melhor |
| kosarak | 0.00085 | 312,89 | 308,95 | 1,01× | -3,94 | ruído |
| kosarak | 0.001 | 28,13 | 27,79 | 1,01× | -0,34 | ruído |
| kosarak | 0.002 | 14,48 | 14,16 | 1,02× | -0,32 | ruído |
| kosarak_x2 | 0.00085 | 311,75 | 312,61 | 1,00× | 0,86 | ruído |
| kosarak_x2 | 0.001 | 28,02 | 27,95 | 1,00× | -0,07 | ruído |
| kosarak_x2 | 0.002 | 14,87 | 14,17 | 1,05× | -0,71 | melhor |
| kosarak_x4 | 0.00085 | 314,33 | 309,16 | 1,02× | -5,17 | ruído |
| kosarak_x4 | 0.001 | 27,58 | 27,46 | 1,00× | -0,12 | ruído |
| kosarak_x4 | 0.002 | 14,20 | 14,10 | 1,01× | -0,09 | ruído |
| kosarak_x8 | 0.00085 | 311,45 | 314,25 | 0,99× | 2,80 | ruído |
| kosarak_x8 | 0.001 | 27,32 | 26,75 | 1,02× | -0,57 | ruído |
| kosarak_x8 | 0.002 | 14,22 | 13,90 | 1,02× | -0,32 | ruído |
| webdocs | 0.08 | 10.979,65 | 3.516,18 | 3,12× | -7.463,47 | melhor |
| webdocs | 0.1 | 3.326,11 | 1.545,56 | 2,15× | -1.780,55 | melhor |
| webdocs | 0.2 | 89,95 | 89,90 | 1,00× | -0,05 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,10× (mín. 0,98×, máx. 3,12×); soma 19.711,9 → 10.434,3 ms; 6 melhores, 0 piores, 15 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 507,56 | 507,03 | 1,00× | -0,52 | ruído |
| T10I4D10M | 0.0002 | 381,22 | 381,73 | 1,00× | 0,51 | ruído |
| T10I4D10M | 0.001 | 215,61 | 218,49 | 0,99× | 2,89 | ruído |
| T40I10D1M | 0.0025 | 2.022,63 | 2.004,03 | 1,01× | -18,60 | melhor |
| T40I10D1M | 0.005 | 697,12 | 689,26 | 1,01× | -7,86 | melhor |
| T40I10D1M | 0.01 | 329,01 | 327,07 | 1,01× | -1,94 | melhor |
| kosarak | 0.00085 | 318,52 | 314,58 | 1,01× | -3,94 | ruído |
| kosarak | 0.001 | 33,72 | 33,33 | 1,01× | -0,38 | ruído |
| kosarak | 0.002 | 19,15 | 18,81 | 1,02× | -0,34 | ruído |
| kosarak_x2 | 0.00085 | 325,15 | 326,01 | 1,00× | 0,87 | ruído |
| kosarak_x2 | 0.001 | 40,88 | 40,79 | 1,00× | -0,09 | ruído |
| kosarak_x2 | 0.002 | 25,58 | 24,87 | 1,03× | -0,71 | melhor |
| kosarak_x4 | 0.00085 | 338,16 | 332,98 | 1,02× | -5,18 | ruído |
| kosarak_x4 | 0.001 | 50,44 | 50,33 | 1,00× | -0,11 | ruído |
| kosarak_x4 | 0.002 | 33,09 | 33,00 | 1,00× | -0,09 | ruído |
| kosarak_x8 | 0.00085 | 357,22 | 360,01 | 0,99× | 2,80 | ruído |
| kosarak_x8 | 0.001 | 71,49 | 70,91 | 1,01× | -0,58 | ruído |
| kosarak_x8 | 0.002 | 49,30 | 49,00 | 1,01× | -0,30 | ruído |
| webdocs | 0.08 | 11.075,80 | 3.612,42 | 3,07× | -7.463,38 | melhor |
| webdocs | 0.1 | 3.406,41 | 1.625,75 | 2,10× | -1.780,66 | melhor |
| webdocs | 0.2 | 130,34 | 130,14 | 1,00× | -0,21 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,10× (mín. 0,99×, máx. 3,07×); soma 20.428,4 → 11.150,5 ms; 6 melhores, 0 piores, 15 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 665,83 | 667,80 | 1,00× | 1,97 | ruído |
| T10I4D10M | 0.0002 | 535,83 | 527,66 | 1,02× | -8,17 | ruído |
| T10I4D10M | 0.001 | 366,23 | 360,32 | 1,02× | -5,91 | ruído |
| T40I10D1M | 0.0025 | 2.172,64 | 2.154,68 | 1,01× | -17,95 | melhor |
| T40I10D1M | 0.005 | 773,60 | 764,58 | 1,01× | -9,02 | melhor |
| T40I10D1M | 0.01 | 383,19 | 380,23 | 1,01× | -2,96 | ruído |
| kosarak | 0.00085 | 434,34 | 431,08 | 1,01× | -3,26 | ruído |
| kosarak | 0.001 | 64,37 | 63,20 | 1,02× | -1,18 | ruído |
| kosarak | 0.002 | 40,79 | 40,50 | 1,01× | -0,29 | ruído |
| kosarak_x2 | 0.00085 | 459,57 | 459,82 | 1,00× | 0,26 | ruído |
| kosarak_x2 | 0.001 | 87,76 | 87,24 | 1,01× | -0,52 | ruído |
| kosarak_x2 | 0.002 | 63,32 | 62,10 | 1,02× | -1,22 | ruído |
| kosarak_x4 | 0.00085 | 501,79 | 496,74 | 1,01× | -5,06 | ruído |
| kosarak_x4 | 0.001 | 129,91 | 126,78 | 1,02× | -3,13 | ruído |
| kosarak_x4 | 0.002 | 102,32 | 101,38 | 1,01× | -0,93 | ruído |
| kosarak_x8 | 0.00085 | 585,23 | 587,09 | 1,00× | 1,87 | ruído |
| kosarak_x8 | 0.001 | 213,57 | 210,80 | 1,01× | -2,77 | ruído |
| kosarak_x8 | 0.002 | 183,26 | 180,82 | 1,01× | -2,44 | ruído |
| webdocs | 0.08 | 11.592,76 | 4.041,11 | 2,87× | -7.551,66 | melhor |
| webdocs | 0.1 | 3.782,25 | 2.012,66 | 1,88× | -1.769,58 | melhor |
| webdocs | 0.2 | 454,19 | 462,64 | 0,98× | 8,45 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,09× (mín. 0,98×, máx. 2,87×); soma 23.592,7 → 14.219,2 ms; 4 melhores, 0 piores, 17 dentro do ruído.

