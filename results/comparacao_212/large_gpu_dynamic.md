Comparação `results/pre_212/large/raw.csv` (gpu_dynamic) → `results/large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 448,03 | 447,70 | 1,00× | -0,32 | ruído |
| T10I4D10M | 0.0002 | 321,99 | 321,30 | 1,00× | -0,69 | ruído |
| T10I4D10M | 0.001 | 157,08 | 155,86 | 1,01× | -1,22 | ruído |
| T40I10D1M | 0.0025 | 1.996,43 | 1.996,78 | 1,00× | 0,35 | ruído |
| T40I10D1M | 0.005 | 668,61 | 671,42 | 1,00× | 2,81 | ruído |
| T40I10D1M | 0.01 | 302,77 | 303,92 | 1,00× | 1,15 | ruído |
| kosarak | 0.00085 | 307,98 | 312,89 | 0,98× | 4,91 | ruído |
| kosarak | 0.001 | 27,72 | 28,13 | 0,99× | 0,41 | ruído |
| kosarak | 0.002 | 14,58 | 14,48 | 1,01× | -0,10 | ruído |
| kosarak_x2 | 0.00085 | 312,12 | 311,75 | 1,00× | -0,38 | ruído |
| kosarak_x2 | 0.001 | 28,24 | 28,02 | 1,01× | -0,23 | ruído |
| kosarak_x2 | 0.002 | 14,83 | 14,87 | 1,00× | 0,04 | ruído |
| kosarak_x4 | 0.00085 | 311,73 | 314,33 | 0,99× | 2,61 | ruído |
| kosarak_x4 | 0.001 | 27,75 | 27,58 | 1,01× | -0,17 | ruído |
| kosarak_x4 | 0.002 | 14,48 | 14,20 | 1,02× | -0,29 | ruído |
| kosarak_x8 | 0.00085 | 308,41 | 311,45 | 0,99× | 3,04 | ruído |
| kosarak_x8 | 0.001 | 27,17 | 27,32 | 0,99× | 0,15 | ruído |
| kosarak_x8 | 0.002 | 14,29 | 14,22 | 1,00× | -0,07 | ruído |
| webdocs | 0.08 | 10.992,37 | 10.979,65 | 1,00× | -12,72 | ruído |
| webdocs | 0.1 | 3.334,93 | 3.326,11 | 1,00× | -8,82 | ruído |
| webdocs | 0.2 | 89,91 | 89,95 | 1,00× | 0,04 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 19.721,4 → 19.711,9 ms; 0 melhores, 0 piores, 21 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 507,89 | 507,56 | 1,00× | -0,34 | ruído |
| T10I4D10M | 0.0002 | 381,90 | 381,22 | 1,00× | -0,68 | ruído |
| T10I4D10M | 0.001 | 216,82 | 215,61 | 1,01× | -1,21 | ruído |
| T40I10D1M | 0.0025 | 2.022,23 | 2.022,63 | 1,00× | 0,40 | ruído |
| T40I10D1M | 0.005 | 694,33 | 697,12 | 1,00× | 2,80 | ruído |
| T40I10D1M | 0.01 | 327,86 | 329,01 | 1,00× | 1,15 | ruído |
| kosarak | 0.00085 | 313,63 | 318,52 | 0,98× | 4,89 | ruído |
| kosarak | 0.001 | 33,26 | 33,72 | 0,99× | 0,46 | ruído |
| kosarak | 0.002 | 19,24 | 19,15 | 1,00× | -0,09 | ruído |
| kosarak_x2 | 0.00085 | 325,52 | 325,15 | 1,00× | -0,37 | ruído |
| kosarak_x2 | 0.001 | 41,12 | 40,88 | 1,01× | -0,24 | ruído |
| kosarak_x2 | 0.002 | 25,53 | 25,58 | 1,00× | 0,06 | ruído |
| kosarak_x4 | 0.00085 | 335,53 | 338,16 | 0,99× | 2,63 | ruído |
| kosarak_x4 | 0.001 | 50,62 | 50,44 | 1,00× | -0,18 | ruído |
| kosarak_x4 | 0.002 | 33,38 | 33,09 | 1,01× | -0,29 | ruído |
| kosarak_x8 | 0.00085 | 354,13 | 357,22 | 0,99× | 3,08 | ruído |
| kosarak_x8 | 0.001 | 71,35 | 71,49 | 1,00× | 0,14 | ruído |
| kosarak_x8 | 0.002 | 49,37 | 49,30 | 1,00× | -0,07 | ruído |
| webdocs | 0.08 | 11.088,50 | 11.075,80 | 1,00× | -12,70 | ruído |
| webdocs | 0.1 | 3.415,32 | 3.406,41 | 1,00× | -8,91 | ruído |
| webdocs | 0.2 | 130,21 | 130,34 | 1,00× | 0,13 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,01×); soma 20.437,7 → 20.428,4 ms; 0 melhores, 0 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 673,42 | 665,83 | 1,01× | -7,59 | ruído |
| T10I4D10M | 0.0002 | 532,37 | 535,83 | 0,99× | 3,46 | ruído |
| T10I4D10M | 0.001 | 364,16 | 366,23 | 0,99× | 2,07 | ruído |
| T40I10D1M | 0.0025 | 2.172,08 | 2.172,64 | 1,00× | 0,55 | ruído |
| T40I10D1M | 0.005 | 770,45 | 773,60 | 1,00× | 3,15 | ruído |
| T40I10D1M | 0.01 | 380,90 | 383,19 | 0,99× | 2,29 | ruído |
| kosarak | 0.00085 | 430,03 | 434,34 | 0,99× | 4,32 | ruído |
| kosarak | 0.001 | 64,10 | 64,37 | 1,00× | 0,27 | ruído |
| kosarak | 0.002 | 39,73 | 40,79 | 0,97× | 1,06 | ruído |
| kosarak_x2 | 0.00085 | 460,05 | 459,57 | 1,00× | -0,48 | ruído |
| kosarak_x2 | 0.001 | 88,52 | 87,76 | 1,01× | -0,76 | ruído |
| kosarak_x2 | 0.002 | 62,99 | 63,32 | 0,99× | 0,33 | ruído |
| kosarak_x4 | 0.00085 | 501,16 | 501,79 | 1,00× | 0,63 | ruído |
| kosarak_x4 | 0.001 | 130,82 | 129,91 | 1,01× | -0,91 | ruído |
| kosarak_x4 | 0.002 | 102,18 | 102,32 | 1,00× | 0,14 | ruído |
| kosarak_x8 | 0.00085 | 579,65 | 585,23 | 0,99× | 5,57 | ruído |
| kosarak_x8 | 0.001 | 213,91 | 213,57 | 1,00× | -0,34 | ruído |
| kosarak_x8 | 0.002 | 181,34 | 183,26 | 0,99× | 1,93 | ruído |
| webdocs | 0.08 | 11.635,57 | 11.592,76 | 1,00× | -42,81 | ruído |
| webdocs | 0.1 | 3.812,33 | 3.782,25 | 1,01× | -30,09 | ruído |
| webdocs | 0.2 | 460,81 | 454,19 | 1,01× | -6,62 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,01×); soma 23.656,6 → 23.592,7 ms; 0 melhores, 0 piores, 21 dentro do ruído.

