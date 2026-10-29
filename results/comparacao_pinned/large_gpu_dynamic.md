Comparação `results/large/raw.csv` (gpu_dynamic) → `results/tmp/pin_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 200,68 | 179,09 | 1,12× | -21,59 | ruído |
| T10I4D10M | 0.0002 | 203,39 | 180,99 | 1,12× | -22,41 | melhor |
| T10I4D10M | 0.001 | 186,12 | 180,85 | 1,03× | -5,26 | ruído |
| T40I10D1M | 0.0025 | 63,33 | 59,42 | 1,07× | -3,91 | ruído |
| T40I10D1M | 0.005 | 64,31 | 59,54 | 1,08× | -4,76 | melhor |
| T40I10D1M | 0.01 | 64,28 | 59,42 | 1,08× | -4,85 | ruído |
| kosarak | 0.00085 | 21,62 | 20,13 | 1,07× | -1,49 | ruído |
| kosarak | 0.001 | 21,83 | 19,94 | 1,09× | -1,89 | melhor |
| kosarak | 0.002 | 21,41 | 20,41 | 1,05× | -1,00 | ruído |
| kosarak_x2 | 0.00085 | 40,94 | 40,11 | 1,02× | -0,83 | ruído |
| kosarak_x2 | 0.001 | 40,91 | 40,99 | 1,00× | 0,09 | ruído |
| kosarak_x2 | 0.002 | 41,26 | 40,48 | 1,02× | -0,78 | ruído |
| kosarak_x4 | 0.00085 | 80,84 | 78,70 | 1,03× | -2,14 | ruído |
| kosarak_x4 | 0.001 | 80,76 | 78,00 | 1,04× | -2,76 | ruído |
| kosarak_x4 | 0.002 | 83,05 | 79,77 | 1,04× | -3,28 | ruído |
| kosarak_x8 | 0.00085 | 162,56 | 153,84 | 1,06× | -8,72 | ruído |
| kosarak_x8 | 0.001 | 159,68 | 156,48 | 1,02× | -3,20 | ruído |
| kosarak_x8 | 0.002 | 165,21 | 154,61 | 1,07× | -10,60 | melhor |
| webdocs | 0.08 | 401,51 | 351,88 | 1,14× | -49,63 | melhor |
| webdocs | 0.1 | 385,50 | 361,76 | 1,07× | -23,74 | ruído |
| webdocs | 0.2 | 395,18 | 362,60 | 1,09× | -32,58 | melhor |

**Resumo (leitura):** 21 configurações; média geométrica da razão 1,06× (mín. 1,00×, máx. 1,14×); soma 2.884,4 → 2.679,0 ms; 6 melhores, 0 piores, 15 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 24,46 | 24,38 | 1,00× | -0,08 | ruído |
| T10I4D10M | 0.0002 | 13,63 | 13,57 | 1,00× | -0,05 | ruído |
| T10I4D10M | 0.001 | 1,12 | 1,05 | 1,06× | -0,06 | melhor |
| T40I10D1M | 0.0025 | 80,34 | 64,39 | 1,25× | -15,95 | melhor |
| T40I10D1M | 0.005 | 35,33 | 31,91 | 1,11× | -3,42 | melhor |
| T40I10D1M | 0.01 | 9,15 | 9,25 | 0,99× | 0,10 | ruído |
| kosarak | 0.00085 | 57,15 | 35,87 | 1,59× | -21,29 | melhor |
| kosarak | 0.001 | 15,72 | 3,73 | 4,21× | -11,99 | melhor |
| kosarak | 0.002 | 1,41 | 1,07 | 1,32× | -0,34 | melhor |
| kosarak_x2 | 0.00085 | 58,30 | 36,20 | 1,61× | -22,10 | melhor |
| kosarak_x2 | 0.001 | 15,84 | 3,80 | 4,16× | -12,03 | melhor |
| kosarak_x2 | 0.002 | 1,57 | 1,09 | 1,44× | -0,48 | melhor |
| kosarak_x4 | 0.00085 | 59,26 | 36,29 | 1,63× | -22,97 | melhor |
| kosarak_x4 | 0.001 | 15,50 | 3,80 | 4,08× | -11,70 | melhor |
| kosarak_x4 | 0.002 | 1,43 | 1,08 | 1,32× | -0,35 | melhor |
| kosarak_x8 | 0.00085 | 58,66 | 36,26 | 1,62× | -22,40 | melhor |
| kosarak_x8 | 0.001 | 15,60 | 3,83 | 4,07× | -11,76 | melhor |
| kosarak_x8 | 0.002 | 1,18 | 1,08 | 1,09× | -0,10 | melhor |
| webdocs | 0.08 | 66,23 | 63,11 | 1,05× | -3,12 | melhor |
| webdocs | 0.1 | 25,99 | 24,47 | 1,06× | -1,52 | melhor |
| webdocs | 0.2 | 3,06 | 3,16 | 0,97× | 0,10 | ruído |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 1,54× (mín. 0,97×, máx. 4,21×); soma 560,9 → 399,4 ms; 17 melhores, 0 piores, 4 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2,38 | 3,07 | 0,78× | 0,68 | pior |
| T10I4D10M | 0.0002 | 1,14 | 1,37 | 0,83× | 0,23 | pior |
| T10I4D10M | 0.001 | 1,14 | 0,54 | 2,12× | -0,60 | melhor |
| T40I10D1M | 0.0025 | 35,98 | 46,94 | 0,77× | 10,96 | pior |
| T40I10D1M | 0.005 | 8,98 | 13,39 | 0,67× | 4,41 | pior |
| T40I10D1M | 0.01 | 0,90 | 0,45 | 2,00× | -0,45 | melhor |
| kosarak | 0.00085 | 48,00 | 58,75 | 0,82× | 10,75 | pior |
| kosarak | 0.001 | 6,07 | 11,20 | 0,54× | 5,13 | pior |
| kosarak | 0.002 | 1,80 | 1,02 | 1,77× | -0,78 | melhor |
| kosarak_x2 | 0.00085 | 49,44 | 59,47 | 0,83× | 10,02 | pior |
| kosarak_x2 | 0.001 | 6,11 | 10,99 | 0,56× | 4,88 | pior |
| kosarak_x2 | 0.002 | 1,82 | 1,17 | 1,55× | -0,64 | melhor |
| kosarak_x4 | 0.00085 | 49,68 | 59,34 | 0,84× | 9,66 | pior |
| kosarak_x4 | 0.001 | 5,96 | 11,09 | 0,54× | 5,13 | pior |
| kosarak_x4 | 0.002 | 1,59 | 1,01 | 1,57× | -0,58 | melhor |
| kosarak_x8 | 0.00085 | 48,47 | 59,53 | 0,81× | 11,06 | pior |
| kosarak_x8 | 0.001 | 5,27 | 9,68 | 0,54× | 4,41 | pior |
| kosarak_x8 | 0.002 | 1,32 | 0,79 | 1,66× | -0,53 | melhor |
| webdocs | 0.08 | 7,76 | 12,73 | 0,61× | 4,96 | pior |
| webdocs | 0.1 | 1,53 | 3,47 | 0,44× | 1,93 | pior |
| webdocs | 0.2 | 1,64 | 0,23 | 7,28× | -1,42 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 0,99× (mín. 0,44×, máx. 7,28×); soma 287,0 → 366,2 ms; 7 melhores, 14 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.802,29 | 2.781,70 | 1,01× | -20,59 | ruído |
| T10I4D10M | 0.0002 | 1.370,72 | 1.352,64 | 1,01× | -18,08 | ruído |
| T10I4D10M | 0.001 | 450,55 | 442,05 | 1,02× | -8,50 | melhor |
| T40I10D1M | 0.0025 | 4.350,30 | 4.357,51 | 1,00× | 7,21 | ruído |
| T40I10D1M | 0.005 | 2.083,33 | 2.080,37 | 1,00× | -2,97 | ruído |
| T40I10D1M | 0.01 | 717,69 | 718,21 | 1,00× | 0,52 | ruído |
| kosarak | 0.00085 | 426,44 | 413,68 | 1,03× | -12,76 | melhor |
| kosarak | 0.001 | 80,06 | 74,02 | 1,08× | -6,04 | ruído |
| kosarak | 0.002 | 47,95 | 46,31 | 1,04× | -1,64 | ruído |
| kosarak_x2 | 0.00085 | 457,25 | 444,10 | 1,03× | -13,15 | melhor |
| kosarak_x2 | 0.001 | 108,69 | 104,00 | 1,05× | -4,69 | melhor |
| kosarak_x2 | 0.002 | 76,26 | 75,36 | 1,01× | -0,90 | ruído |
| kosarak_x4 | 0.00085 | 517,92 | 504,23 | 1,03× | -13,69 | melhor |
| kosarak_x4 | 0.001 | 166,44 | 158,81 | 1,05× | -7,63 | ruído |
| kosarak_x4 | 0.002 | 134,83 | 131,25 | 1,03× | -3,58 | ruído |
| kosarak_x8 | 0.00085 | 632,19 | 611,50 | 1,03× | -20,68 | ruído |
| kosarak_x8 | 0.001 | 279,65 | 271,32 | 1,03× | -8,32 | melhor |
| kosarak_x8 | 0.002 | 248,36 | 237,66 | 1,05× | -10,70 | ruído |
| webdocs | 0.08 | 12.247,65 | 12.140,83 | 1,01× | -106,82 | ruído |
| webdocs | 0.1 | 4.341,44 | 4.319,25 | 1,01× | -22,19 | ruído |
| webdocs | 0.2 | 786,64 | 761,75 | 1,03× | -24,89 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,03× (mín. 1,00×, máx. 1,08×); soma 32.326,6 → 32.026,5 ms; 6 melhores, 0 piores, 15 dentro do ruído.

