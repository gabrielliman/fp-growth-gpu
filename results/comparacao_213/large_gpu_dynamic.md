Comparação `results/pre_213/large/raw.csv` (gpu_dynamic) → `results/large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 447,70 | 447,54 | 1,00× | -0,16 | ruído |
| T10I4D10M | 0.0002 | 321,30 | 320,85 | 1,00× | -0,45 | ruído |
| T10I4D10M | 0.001 | 155,86 | 155,62 | 1,00× | -0,24 | ruído |
| T40I10D1M | 0.0025 | 1.996,78 | 1.667,67 | 1,20× | -329,10 | melhor |
| T40I10D1M | 0.005 | 671,42 | 665,88 | 1,01× | -5,54 | ruído |
| T40I10D1M | 0.01 | 303,92 | 302,96 | 1,00× | -0,96 | ruído |
| kosarak | 0.00085 | 312,89 | 225,96 | 1,38× | -86,94 | melhor |
| kosarak | 0.001 | 28,13 | 28,76 | 0,98× | 0,63 | ruído |
| kosarak | 0.002 | 14,48 | 14,26 | 1,02× | -0,22 | ruído |
| kosarak_x2 | 0.00085 | 311,75 | 226,65 | 1,38× | -85,09 | melhor |
| kosarak_x2 | 0.001 | 28,02 | 28,09 | 1,00× | 0,08 | ruído |
| kosarak_x2 | 0.002 | 14,87 | 14,33 | 1,04× | -0,54 | ruído |
| kosarak_x4 | 0.00085 | 314,33 | 225,39 | 1,39× | -88,94 | melhor |
| kosarak_x4 | 0.001 | 27,58 | 28,18 | 0,98× | 0,61 | ruído |
| kosarak_x4 | 0.002 | 14,20 | 14,44 | 0,98× | 0,24 | ruído |
| kosarak_x8 | 0.00085 | 311,45 | 225,81 | 1,38× | -85,64 | melhor |
| kosarak_x8 | 0.001 | 27,32 | 27,14 | 1,01× | -0,19 | ruído |
| kosarak_x8 | 0.002 | 14,22 | 14,03 | 1,01× | -0,19 | ruído |
| webdocs | 0.08 | 10.979,65 | 3.510,02 | 3,13× | -7.469,63 | melhor |
| webdocs | 0.1 | 3.326,11 | 1.544,35 | 2,15× | -1.781,76 | melhor |
| webdocs | 0.2 | 89,95 | 90,46 | 0,99× | 0,51 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,18× (mín. 0,98×, máx. 3,13×); soma 19.711,9 → 9.778,4 ms; 7 melhores, 0 piores, 14 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 507,56 | 507,48 | 1,00× | -0,08 | ruído |
| T10I4D10M | 0.0002 | 381,22 | 380,71 | 1,00× | -0,50 | ruído |
| T10I4D10M | 0.001 | 215,61 | 215,35 | 1,00× | -0,26 | ruído |
| T40I10D1M | 0.0025 | 2.022,63 | 1.693,55 | 1,19× | -329,07 | melhor |
| T40I10D1M | 0.005 | 697,12 | 691,61 | 1,01× | -5,51 | ruído |
| T40I10D1M | 0.01 | 329,01 | 328,08 | 1,00× | -0,93 | ruído |
| kosarak | 0.00085 | 318,52 | 231,59 | 1,38× | -86,93 | melhor |
| kosarak | 0.001 | 33,72 | 34,30 | 0,98× | 0,58 | ruído |
| kosarak | 0.002 | 19,15 | 18,88 | 1,01× | -0,27 | ruído |
| kosarak_x2 | 0.00085 | 325,15 | 240,04 | 1,35× | -85,11 | melhor |
| kosarak_x2 | 0.001 | 40,88 | 40,94 | 1,00× | 0,06 | ruído |
| kosarak_x2 | 0.002 | 25,58 | 25,03 | 1,02× | -0,55 | ruído |
| kosarak_x4 | 0.00085 | 338,16 | 249,20 | 1,36× | -88,96 | melhor |
| kosarak_x4 | 0.001 | 50,44 | 51,05 | 0,99× | 0,61 | ruído |
| kosarak_x4 | 0.002 | 33,09 | 33,35 | 0,99× | 0,27 | ruído |
| kosarak_x8 | 0.00085 | 357,22 | 271,57 | 1,32× | -85,65 | melhor |
| kosarak_x8 | 0.001 | 71,49 | 71,29 | 1,00× | -0,20 | ruído |
| kosarak_x8 | 0.002 | 49,30 | 49,17 | 1,00× | -0,13 | ruído |
| webdocs | 0.08 | 11.075,80 | 3.606,12 | 3,07× | -7.469,68 | melhor |
| webdocs | 0.1 | 3.406,41 | 1.624,60 | 2,10× | -1.781,81 | melhor |
| webdocs | 0.2 | 130,34 | 130,79 | 1,00× | 0,44 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,17× (mín. 0,98×, máx. 3,07×); soma 20.428,4 → 10.494,7 ms; 7 melhores, 0 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 665,83 | 677,08 | 0,98× | 11,25 | pior |
| T10I4D10M | 0.0002 | 535,83 | 532,84 | 1,01× | -2,99 | ruído |
| T10I4D10M | 0.001 | 366,23 | 368,52 | 0,99× | 2,29 | ruído |
| T40I10D1M | 0.0025 | 2.172,64 | 1.845,47 | 1,18× | -327,17 | melhor |
| T40I10D1M | 0.005 | 773,60 | 765,74 | 1,01× | -7,86 | ruído |
| T40I10D1M | 0.01 | 383,19 | 384,53 | 1,00× | 1,33 | ruído |
| kosarak | 0.00085 | 434,34 | 350,31 | 1,24× | -84,03 | melhor |
| kosarak | 0.001 | 64,37 | 64,51 | 1,00× | 0,13 | ruído |
| kosarak | 0.002 | 40,79 | 39,08 | 1,04× | -1,71 | ruído |
| kosarak_x2 | 0.00085 | 459,57 | 376,75 | 1,22× | -82,82 | melhor |
| kosarak_x2 | 0.001 | 87,76 | 87,68 | 1,00× | -0,07 | ruído |
| kosarak_x2 | 0.002 | 63,32 | 62,49 | 1,01× | -0,83 | ruído |
| kosarak_x4 | 0.00085 | 501,79 | 418,71 | 1,20× | -83,08 | melhor |
| kosarak_x4 | 0.001 | 129,91 | 129,15 | 1,01× | -0,76 | ruído |
| kosarak_x4 | 0.002 | 102,32 | 102,94 | 0,99× | 0,62 | ruído |
| kosarak_x8 | 0.00085 | 585,23 | 500,67 | 1,17× | -84,55 | melhor |
| kosarak_x8 | 0.001 | 213,57 | 214,65 | 0,99× | 1,08 | ruído |
| kosarak_x8 | 0.002 | 183,26 | 181,37 | 1,01× | -1,89 | ruído |
| webdocs | 0.08 | 11.592,76 | 4.033,51 | 2,87× | -7.559,25 | melhor |
| webdocs | 0.1 | 3.782,25 | 2.009,83 | 1,88× | -1.772,41 | melhor |
| webdocs | 0.2 | 454,19 | 466,16 | 0,97× | 11,96 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,13× (mín. 0,97×, máx. 2,87×); soma 23.592,7 → 13.612,0 ms; 7 melhores, 1 piores, 13 dentro do ruído.

