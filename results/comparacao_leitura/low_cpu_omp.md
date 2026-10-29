Comparação `results/pre_read/low_support/raw.csv` (cpu_omp) → `results/low_support/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 9,07 | 5,61 | 1,62× | -3,46 | melhor |
| T10I4D100K | 5e-05 | 8,68 | 5,87 | 1,48× | -2,81 | melhor |
| T10I4D100K | 0.0001 | 8,86 | 5,88 | 1,51× | -2,98 | melhor |
| T10I4D100K | 0.0002 | 9,15 | 5,88 | 1,56× | -3,27 | melhor |
| accidents | 0.1 | 87,45 | 16,88 | 5,18× | -70,56 | melhor |
| accidents | 0.15 | 88,46 | 17,25 | 5,13× | -71,21 | melhor |
| accidents | 0.2 | 88,43 | 17,11 | 5,17× | -71,32 | melhor |
| accidents | 0.3 | 88,35 | 17,03 | 5,19× | -71,32 | melhor |
| chess | 0.35 | 1,02 | 0,82 | 1,25× | -0,21 | melhor |
| chess | 0.4 | 1,04 | 0,80 | 1,30× | -0,24 | ruído |
| chess | 0.45 | 1,02 | 0,80 | 1,27× | -0,22 | melhor |
| chess | 0.5 | 1,03 | 0,81 | 1,27× | -0,22 | melhor |
| kosarak | 0.00085 | 155,14 | 20,43 | 7,59× | -134,70 | melhor |
| kosarak | 0.0009 | 156,19 | 20,33 | 7,68× | -135,85 | melhor |
| kosarak | 0.001 | 154,66 | 20,29 | 7,62× | -134,37 | melhor |
| kosarak | 0.002 | 154,42 | 20,83 | 7,41× | -133,59 | melhor |
| mushroom | 0.01 | 1,30 | 0,98 | 1,32× | -0,32 | melhor |
| mushroom | 0.02 | 1,32 | 1,00 | 1,32× | -0,32 | ruído |
| mushroom | 0.03 | 1,33 | 0,99 | 1,34× | -0,34 | ruído |
| mushroom | 0.05 | 1,32 | 0,99 | 1,34× | -0,34 | melhor |
| retail | 3e-05 | 9,96 | 5,77 | 1,73× | -4,20 | melhor |
| retail | 5e-05 | 9,90 | 5,95 | 1,66× | -3,95 | melhor |
| retail | 0.0001 | 10,08 | 5,68 | 1,77× | -4,40 | melhor |
| retail | 0.0002 | 9,99 | 5,94 | 1,68× | -4,05 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,36× (mín. 1,25×, máx. 7,68×); soma 1.058,2 → 203,9 ms; 21 melhores, 0 piores, 3 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 247,93 | 249,09 | 1,00× | 1,16 | ruído |
| T10I4D100K | 5e-05 | 138,60 | 137,26 | 1,01× | -1,34 | ruído |
| T10I4D100K | 0.0001 | 85,29 | 87,35 | 0,98× | 2,06 | ruído |
| T10I4D100K | 0.0002 | 71,81 | 82,47 | 0,87× | 10,66 | ruído |
| accidents | 0.1 | 1.219,91 | 1.196,86 | 1,02× | -23,06 | ruído |
| accidents | 0.15 | 578,95 | 564,72 | 1,03× | -14,23 | ruído |
| accidents | 0.2 | 332,80 | 322,86 | 1,03× | -9,94 | ruído |
| accidents | 0.3 | 137,63 | 128,80 | 1,07× | -8,82 | ruído |
| chess | 0.35 | 593,96 | 623,72 | 0,95× | 29,76 | pior |
| chess | 0.4 | 258,56 | 267,64 | 0,97× | 9,08 | pior |
| chess | 0.45 | 136,08 | 139,26 | 0,98× | 3,18 | ruído |
| chess | 0.5 | 74,42 | 87,96 | 0,85× | 13,54 | ruído |
| kosarak | 0.00085 | 1.474,65 | 1.484,12 | 0,99× | 9,47 | ruído |
| kosarak | 0.0009 | 548,00 | 546,95 | 1,00× | -1,04 | ruído |
| kosarak | 0.001 | 423,47 | 432,63 | 0,98× | 9,16 | ruído |
| kosarak | 0.002 | 229,64 | 221,42 | 1,04× | -8,22 | ruído |
| mushroom | 0.01 | 2.351,87 | 2.358,19 | 1,00× | 6,32 | ruído |
| mushroom | 0.02 | 625,41 | 651,41 | 0,96× | 26,00 | pior |
| mushroom | 0.03 | 284,94 | 307,27 | 0,93× | 22,33 | pior |
| mushroom | 0.05 | 132,49 | 131,98 | 1,00× | -0,51 | ruído |
| retail | 3e-05 | 880,23 | 892,61 | 0,99× | 12,38 | ruído |
| retail | 5e-05 | 156,51 | 149,95 | 1,04× | -6,56 | ruído |
| retail | 0.0001 | 77,85 | 72,23 | 1,08× | -5,61 | ruído |
| retail | 0.0002 | 62,23 | 66,86 | 0,93× | 4,63 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,98× (mín. 0,85×, máx. 1,08×); soma 11.123,2 → 11.203,6 ms; 0 melhores, 4 piores, 20 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.620,94 | 1.629,46 | 0,99× | 8,52 | ruído |
| T10I4D100K | 5e-05 | 509,48 | 503,18 | 1,01× | -6,30 | ruído |
| T10I4D100K | 0.0001 | 162,11 | 149,66 | 1,08× | -12,45 | ruído |
| T10I4D100K | 0.0002 | 104,08 | 105,44 | 0,99× | 1,37 | ruído |
| accidents | 0.1 | 5.949,71 | 5.935,30 | 1,00× | -14,42 | ruído |
| accidents | 0.15 | 1.586,34 | 1.533,30 | 1,03× | -53,03 | ruído |
| accidents | 0.2 | 675,47 | 607,07 | 1,11× | -68,41 | melhor |
| accidents | 0.3 | 263,21 | 183,25 | 1,44× | -79,96 | melhor |
| chess | 0.35 | 5.509,97 | 5.651,92 | 0,97× | 141,95 | pior |
| chess | 0.4 | 2.183,92 | 2.254,95 | 0,97× | 71,03 | pior |
| chess | 0.45 | 925,21 | 946,99 | 0,98× | 21,78 | ruído |
| chess | 0.5 | 399,60 | 422,01 | 0,95× | 22,41 | ruído |
| kosarak | 0.00085 | 4.690,40 | 4.625,59 | 1,01× | -64,81 | melhor |
| kosarak | 0.0009 | 1.429,89 | 1.331,82 | 1,07× | -98,08 | melhor |
| kosarak | 0.001 | 844,68 | 722,61 | 1,17× | -122,07 | melhor |
| kosarak | 0.002 | 393,27 | 250,23 | 1,57× | -143,04 | melhor |
| mushroom | 0.01 | 46.199,07 | 33.789,54 | 1,37× | -12.409,53 | melhor |
| mushroom | 0.02 | 7.370,32 | 7.534,63 | 0,98× | 164,31 | pior |
| mushroom | 0.03 | 3.049,33 | 3.155,76 | 0,97× | 106,43 | pior |
| mushroom | 0.05 | 1.136,86 | 1.172,71 | 0,97× | 35,85 | pior |
| retail | 3e-05 | 11.292,42 | 11.413,15 | 0,99× | 120,73 | pior |
| retail | 5e-05 | 607,85 | 607,74 | 1,00× | -0,12 | ruído |
| retail | 0.0001 | 122,71 | 115,35 | 1,06× | -7,36 | ruído |
| retail | 0.0002 | 80,74 | 81,35 | 0,99× | 0,61 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,06× (mín. 0,95×, máx. 1,57×); soma 97.107,6 → 84.723,0 ms; 7 melhores, 6 piores, 11 dentro do ruído.

