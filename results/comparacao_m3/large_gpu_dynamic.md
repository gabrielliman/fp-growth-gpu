Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/gm3_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 433,98 | 436,19 | 0,99× | 2,21 | pior |
| T10I4D10M | 0.0002 | 311,48 | 311,13 | 1,00× | -0,35 | ruído |
| T10I4D10M | 0.001 | 127,40 | 128,03 | 1,00× | 0,63 | ruído |
| T40I10D1M | 0.0025 | 1.646,55 | 1.633,57 | 1,01× | -12,97 | melhor |
| T40I10D1M | 0.005 | 638,68 | 638,20 | 1,00× | -0,48 | ruído |
| T40I10D1M | 0.01 | 262,51 | 263,16 | 1,00× | 0,66 | ruído |
| kosarak | 0.00085 | 227,00 | 226,72 | 1,00× | -0,28 | ruído |
| kosarak | 0.001 | 27,81 | 27,88 | 1,00× | 0,07 | ruído |
| kosarak | 0.002 | 14,22 | 14,27 | 1,00× | 0,05 | ruído |
| kosarak_x2 | 0.00085 | 227,10 | 228,52 | 0,99× | 1,43 | ruído |
| kosarak_x2 | 0.001 | 27,79 | 27,86 | 1,00× | 0,07 | ruído |
| kosarak_x2 | 0.002 | 14,37 | 14,38 | 1,00× | 0,01 | ruído |
| kosarak_x4 | 0.00085 | 227,58 | 225,86 | 1,01× | -1,72 | ruído |
| kosarak_x4 | 0.001 | 27,56 | 27,88 | 0,99× | 0,32 | ruído |
| kosarak_x4 | 0.002 | 14,12 | 14,49 | 0,97× | 0,37 | ruído |
| kosarak_x8 | 0.00085 | 226,47 | 227,40 | 1,00× | 0,94 | ruído |
| kosarak_x8 | 0.001 | 26,97 | 27,06 | 1,00× | 0,10 | ruído |
| kosarak_x8 | 0.002 | 14,13 | 14,13 | 1,00× | -0,01 | ruído |
| webdocs | 0.08 | 1.754,67 | 1.773,33 | 0,99× | 18,66 | ruído |
| webdocs | 0.1 | 685,11 | 686,33 | 1,00× | 1,22 | ruído |
| webdocs | 0.2 | 28,02 | 28,03 | 1,00× | 0,02 | ruído |

**Resumo (mineracao):** 21 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,01×); soma 6.963,5 → 6.974,4 ms; 1 melhores, 1 piores, 19 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 493,85 | 496,07 | 1,00× | 2,22 | pior |
| T10I4D10M | 0.0002 | 371,39 | 371,04 | 1,00× | -0,36 | ruído |
| T10I4D10M | 0.001 | 187,14 | 187,79 | 1,00× | 0,65 | ruído |
| T40I10D1M | 0.0025 | 1.672,42 | 1.659,45 | 1,01× | -12,97 | melhor |
| T40I10D1M | 0.005 | 664,39 | 663,93 | 1,00× | -0,46 | ruído |
| T40I10D1M | 0.01 | 287,62 | 288,28 | 1,00× | 0,66 | ruído |
| kosarak | 0.00085 | 232,62 | 232,37 | 1,00× | -0,25 | ruído |
| kosarak | 0.001 | 33,35 | 33,44 | 1,00× | 0,08 | ruído |
| kosarak | 0.002 | 18,88 | 18,92 | 1,00× | 0,04 | ruído |
| kosarak_x2 | 0.00085 | 240,46 | 241,91 | 0,99× | 1,45 | ruído |
| kosarak_x2 | 0.001 | 40,66 | 40,74 | 1,00× | 0,08 | ruído |
| kosarak_x2 | 0.002 | 25,05 | 25,08 | 1,00× | 0,02 | ruído |
| kosarak_x4 | 0.00085 | 251,39 | 249,68 | 1,01× | -1,71 | ruído |
| kosarak_x4 | 0.001 | 50,43 | 50,76 | 0,99× | 0,33 | ruído |
| kosarak_x4 | 0.002 | 33,02 | 33,52 | 0,99× | 0,50 | ruído |
| kosarak_x8 | 0.00085 | 272,25 | 273,14 | 1,00× | 0,89 | ruído |
| kosarak_x8 | 0.001 | 71,13 | 71,24 | 1,00× | 0,12 | ruído |
| kosarak_x8 | 0.002 | 49,24 | 49,25 | 1,00× | 0,02 | ruído |
| webdocs | 0.08 | 1.850,79 | 1.869,47 | 0,99× | 18,68 | ruído |
| webdocs | 0.1 | 765,38 | 766,61 | 1,00× | 1,23 | ruído |
| webdocs | 0.2 | 68,29 | 68,31 | 1,00× | 0,02 | ruído |

**Resumo (nucleo):** 21 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,01×); soma 7.679,7 → 7.691,0 ms; 1 melhores, 1 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 657,43 | 658,27 | 1,00× | 0,84 | ruído |
| T10I4D10M | 0.0002 | 525,12 | 522,89 | 1,00× | -2,23 | ruído |
| T10I4D10M | 0.001 | 330,30 | 333,35 | 0,99× | 3,05 | ruído |
| T40I10D1M | 0.0025 | 1.820,59 | 1.807,20 | 1,01× | -13,39 | melhor |
| T40I10D1M | 0.005 | 738,89 | 739,51 | 1,00× | 0,62 | ruído |
| T40I10D1M | 0.01 | 341,96 | 341,48 | 1,00× | -0,48 | ruído |
| kosarak | 0.00085 | 347,50 | 351,27 | 0,99× | 3,77 | ruído |
| kosarak | 0.001 | 65,16 | 63,59 | 1,02× | -1,57 | ruído |
| kosarak | 0.002 | 39,83 | 39,35 | 1,01× | -0,48 | ruído |
| kosarak_x2 | 0.00085 | 374,45 | 380,71 | 0,98× | 6,26 | pior |
| kosarak_x2 | 0.001 | 87,53 | 87,66 | 1,00× | 0,13 | ruído |
| kosarak_x2 | 0.002 | 63,11 | 61,78 | 1,02× | -1,33 | ruído |
| kosarak_x4 | 0.00085 | 414,23 | 416,89 | 0,99× | 2,66 | ruído |
| kosarak_x4 | 0.001 | 128,41 | 127,65 | 1,01× | -0,76 | ruído |
| kosarak_x4 | 0.002 | 103,39 | 102,41 | 1,01× | -0,98 | ruído |
| kosarak_x8 | 0.00085 | 499,59 | 502,28 | 0,99× | 2,69 | ruído |
| kosarak_x8 | 0.001 | 213,55 | 211,86 | 1,01× | -1,68 | ruído |
| kosarak_x8 | 0.002 | 182,59 | 181,07 | 1,01× | -1,51 | ruído |
| webdocs | 0.08 | 2.210,00 | 2.228,16 | 0,99× | 18,16 | ruído |
| webdocs | 0.1 | 1.103,62 | 1.099,57 | 1,00× | -4,05 | ruído |
| webdocs | 0.2 | 406,58 | 400,57 | 1,02× | -6,01 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 10.653,8 → 10.657,5 ms; 1 melhores, 1 piores, 19 dentro do ruído.

