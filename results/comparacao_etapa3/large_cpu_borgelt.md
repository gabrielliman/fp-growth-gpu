Comparação `results/large/raw.csv` (cpu_borgelt) → `results/tmp/e3_large/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 1.759,34 | 1.773,47 | 0,99× | 14,12 | ruído |
| T10I4D10M | 0.0002 | 1.767,67 | 1.757,32 | 1,01× | -10,35 | ruído |
| T10I4D10M | 0.001 | 1.772,03 | 1.784,24 | 0,99× | 12,21 | pior |
| T40I10D1M | 0.0025 | 594,89 | 599,60 | 0,99× | 4,71 | ruído |
| T40I10D1M | 0.005 | 595,26 | 603,93 | 0,99× | 8,67 | pior |
| T40I10D1M | 0.01 | 600,72 | 606,61 | 0,99× | 5,89 | ruído |
| kosarak | 0.00085 | 236,97 | 237,92 | 1,00× | 0,96 | ruído |
| kosarak | 0.001 | 237,57 | 237,29 | 1,00× | -0,28 | ruído |
| kosarak | 0.002 | 231,90 | 238,09 | 0,97× | 6,18 | ruído |
| kosarak_x2 | 0.00085 | 452,28 | 461,52 | 0,98× | 9,24 | ruído |
| kosarak_x2 | 0.001 | 458,97 | 463,90 | 0,99× | 4,93 | ruído |
| kosarak_x2 | 0.002 | 455,00 | 458,94 | 0,99× | 3,94 | ruído |
| kosarak_x4 | 0.00085 | 908,60 | 915,99 | 0,99× | 7,39 | ruído |
| kosarak_x4 | 0.001 | 899,99 | 914,51 | 0,98× | 14,51 | pior |
| kosarak_x4 | 0.002 | 905,03 | 918,66 | 0,99× | 13,63 | ruído |
| kosarak_x8 | 0.00085 | 1.798,66 | 1.818,42 | 0,99× | 19,76 | pior |
| kosarak_x8 | 0.001 | 1.813,17 | 1.827,12 | 0,99× | 13,94 | ruído |
| kosarak_x8 | 0.002 | 1.806,68 | 1.820,19 | 0,99× | 13,51 | ruído |
| webdocs | 0.08 | 12.294,78 | 12.321,28 | 1,00× | 26,50 | ruído |
| webdocs | 0.1 | 12.194,59 | 12.408,53 | 0,98× | 213,94 | ruído |
| webdocs | 0.2 | 12.207,98 | 12.415,52 | 0,98× | 207,54 | ruído |

**Resumo (leitura):** 21 configurações; média geométrica da razão 0,99× (mín. 0,97×, máx. 1,01×); soma 53.992,1 → 54.583,1 ms; 0 melhores, 4 piores, 17 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### escrita

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 34.615,26 | 34.965,49 | 0,99× | 350,23 | ruído |
| T10I4D10M | 0.0002 | 28.985,98 | 29.387,69 | 0,99× | 401,71 | pior |
| T10I4D10M | 0.001 | 18.999,88 | 19.117,22 | 0,99× | 117,34 | ruído |
| T40I10D1M | 0.0025 | 69.753,55 | 70.010,61 | 1,00× | 257,06 | ruído |
| T40I10D1M | 0.005 | 44.926,17 | 44.893,71 | 1,00× | -32,46 | ruído |
| T40I10D1M | 0.01 | 28.579,08 | 28.736,97 | 0,99× | 157,89 | ruído |
| kosarak | 0.00085 | 2.092,79 | 2.122,82 | 0,99× | 30,03 | ruído |
| kosarak | 0.001 | 1.595,27 | 1.621,31 | 0,98× | 26,04 | ruído |
| kosarak | 0.002 | 957,36 | 977,99 | 0,98× | 20,63 | pior |
| kosarak_x2 | 0.00085 | 2.590,19 | 2.641,14 | 0,98× | 50,95 | pior |
| kosarak_x2 | 0.001 | 2.095,13 | 2.118,56 | 0,99× | 23,43 | ruído |
| kosarak_x2 | 0.002 | 1.435,45 | 1.454,14 | 0,99× | 18,70 | pior |
| kosarak_x4 | 0.00085 | 3.575,89 | 3.637,90 | 0,98× | 62,02 | pior |
| kosarak_x4 | 0.001 | 3.060,09 | 3.088,35 | 0,99× | 28,27 | ruído |
| kosarak_x4 | 0.002 | 2.385,38 | 2.414,74 | 0,99× | 29,37 | pior |
| kosarak_x8 | 0.00085 | 5.597,84 | 5.629,46 | 0,99× | 31,62 | ruído |
| kosarak_x8 | 0.001 | 5.087,71 | 5.097,31 | 1,00× | 9,60 | ruído |
| kosarak_x8 | 0.002 | 4.318,26 | 4.298,51 | 1,00× | -19,75 | ruído |
| webdocs | 0.08 | 104.445,61 | 106.452,22 | 0,98× | 2.006,61 | ruído |
| webdocs | 0.1 | 67.049,58 | 67.707,16 | 0,99× | 657,58 | ruído |
| webdocs | 0.2 | 17.924,02 | 18.246,82 | 0,98× | 322,79 | pior |

**Resumo (total):** 21 configurações; média geométrica da razão 0,99× (mín. 0,98×, máx. 1,00×); soma 450.070,5 → 454.620,1 ms; 0 melhores, 7 piores, 14 dentro do ruído.

