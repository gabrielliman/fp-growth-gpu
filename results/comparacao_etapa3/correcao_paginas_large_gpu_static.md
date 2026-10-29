Comparação `results/tmp/e3_large/raw.csv` (gpu_static) → `results/tmp/e3b_large/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 24,11 | 24,12 | 1,00× | 0,01 | ruído |
| T10I4D10M | 0.0002 | 13,59 | 13,40 | 1,01× | -0,19 | ruído |
| T10I4D10M | 0.001 | 1,05 | 1,10 | 0,95× | 0,05 | pior |
| T40I10D1M | 0.0025 | 63,94 | 64,19 | 1,00× | 0,25 | ruído |
| T40I10D1M | 0.005 | 31,05 | 30,92 | 1,00× | -0,13 | ruído |
| T40I10D1M | 0.01 | 9,42 | 8,95 | 1,05× | -0,47 | ruído |
| kosarak | 0.00085 | 35,16 | 35,42 | 0,99× | 0,26 | pior |
| kosarak | 0.001 | 3,87 | 3,96 | 0,98× | 0,09 | ruído |
| kosarak | 0.002 | 1,11 | 1,14 | 0,97× | 0,03 | ruído |
| kosarak_x2 | 0.00085 | 35,48 | 35,64 | 1,00× | 0,16 | pior |
| kosarak_x2 | 0.001 | 3,77 | 3,96 | 0,95× | 0,18 | pior |
| kosarak_x2 | 0.002 | 1,11 | 1,19 | 0,94× | 0,08 | ruído |
| kosarak_x4 | 0.00085 | 35,61 | 35,91 | 0,99× | 0,30 | pior |
| kosarak_x4 | 0.001 | 3,81 | 3,84 | 0,99× | 0,03 | ruído |
| kosarak_x4 | 0.002 | 1,13 | 1,12 | 1,01× | -0,01 | ruído |
| kosarak_x8 | 0.00085 | 35,52 | 35,76 | 0,99× | 0,24 | pior |
| kosarak_x8 | 0.001 | 3,74 | 3,85 | 0,97× | 0,11 | pior |
| kosarak_x8 | 0.002 | 1,09 | 1,13 | 0,96× | 0,04 | pior |
| webdocs | 0.08 | 62,39 | 62,17 | 1,00× | -0,22 | ruído |
| webdocs | 0.1 | 23,76 | 23,95 | 0,99× | 0,19 | ruído |
| webdocs | 0.2 | 0,58 | 0,60 | 0,97× | 0,02 | ruído |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,05×); soma 391,3 → 392,3 ms; 0 melhores, 8 piores, 13 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 4,08 | 4,00 | 1,02× | -0,08 | ruído |
| T10I4D10M | 0.0002 | 1,47 | 1,39 | 1,06× | -0,09 | ruído |
| T10I4D10M | 0.001 | 0,72 | 0,71 | 1,01× | -0,00 | ruído |
| T40I10D1M | 0.0025 | 51,69 | 39,66 | 1,30× | -12,03 | melhor |
| T40I10D1M | 0.005 | 19,29 | 11,12 | 1,73× | -8,17 | melhor |
| T40I10D1M | 0.01 | 0,52 | 0,46 | 1,14× | -0,07 | melhor |
| kosarak | 0.00085 | 68,86 | 53,57 | 1,29× | -15,29 | melhor |
| kosarak | 0.001 | 14,12 | 7,23 | 1,95× | -6,89 | melhor |
| kosarak | 0.002 | 1,24 | 0,84 | 1,48× | -0,40 | melhor |
| kosarak_x2 | 0.00085 | 69,99 | 55,80 | 1,25× | -14,20 | melhor |
| kosarak_x2 | 0.001 | 14,23 | 7,16 | 1,99× | -7,07 | melhor |
| kosarak_x2 | 0.002 | 1,19 | 1,05 | 1,14× | -0,15 | melhor |
| kosarak_x4 | 0.00085 | 68,45 | 55,80 | 1,23× | -12,65 | melhor |
| kosarak_x4 | 0.001 | 13,50 | 6,50 | 2,08× | -7,00 | melhor |
| kosarak_x4 | 0.002 | 0,86 | 0,75 | 1,15× | -0,11 | ruído |
| kosarak_x8 | 0.00085 | 69,40 | 55,07 | 1,26× | -14,33 | melhor |
| kosarak_x8 | 0.001 | 12,86 | 6,64 | 1,94× | -6,22 | melhor |
| kosarak_x8 | 0.002 | 1,13 | 1,07 | 1,05× | -0,06 | melhor |
| webdocs | 0.08 | 17,90 | 10,67 | 1,68× | -7,23 | melhor |
| webdocs | 0.1 | 4,93 | 4,66 | 1,06× | -0,28 | ruído |
| webdocs | 0.2 | 0,17 | 0,25 | 0,68× | 0,08 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,31× (mín. 0,68×, máx. 2,08×); soma 436,6 → 324,4 ms; 15 melhores, 0 piores, 6 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.911,66 | 2.902,95 | 1,00× | -8,71 | ruído |
| T10I4D10M | 0.0002 | 1.289,36 | 1.266,79 | 1,02× | -22,57 | melhor |
| T10I4D10M | 0.001 | 376,16 | 374,98 | 1,00× | -1,18 | ruído |
| T40I10D1M | 0.0025 | 8.980,74 | 8.873,57 | 1,01× | -107,17 | ruído |
| T40I10D1M | 0.005 | 2.705,37 | 2.686,78 | 1,01× | -18,59 | melhor |
| T40I10D1M | 0.01 | 715,12 | 664,57 | 1,08× | -50,55 | ruído |
| kosarak | 0.00085 | 9.643,06 | 9.567,93 | 1,01× | -75,13 | ruído |
| kosarak | 0.001 | 563,12 | 557,27 | 1,01× | -5,85 | melhor |
| kosarak | 0.002 | 63,70 | 63,69 | 1,00× | -0,00 | ruído |
| kosarak_x2 | 0.00085 | 9.561,72 | 9.583,59 | 1,00× | 21,87 | ruído |
| kosarak_x2 | 0.001 | 588,00 | 575,62 | 1,02× | -12,38 | melhor |
| kosarak_x2 | 0.002 | 87,68 | 89,42 | 0,98× | 1,73 | ruído |
| kosarak_x4 | 0.00085 | 9.612,01 | 9.537,99 | 1,01× | -74,03 | ruído |
| kosarak_x4 | 0.001 | 634,92 | 624,08 | 1,02× | -10,83 | melhor |
| kosarak_x4 | 0.002 | 135,47 | 131,21 | 1,03× | -4,26 | ruído |
| kosarak_x8 | 0.00085 | 9.703,14 | 9.703,93 | 1,00× | 0,79 | ruído |
| kosarak_x8 | 0.001 | 722,95 | 713,33 | 1,01× | -9,62 | melhor |
| kosarak_x8 | 0.002 | 221,38 | 216,55 | 1,02× | -4,82 | ruído |
| webdocs | 0.08 | 11.730,73 | 11.668,95 | 1,01× | -61,78 | melhor |
| webdocs | 0.1 | 4.139,12 | 4.109,07 | 1,01× | -30,05 | melhor |
| webdocs | 0.2 | 523,83 | 508,06 | 1,03× | -15,78 | melhor |

**Resumo (total):** 21 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,08×); soma 74.909,2 → 74.420,3 ms; 9 melhores, 0 piores, 12 dentro do ruído.

