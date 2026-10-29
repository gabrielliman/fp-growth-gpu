Comparação `results/tmp/read_low/raw.csv` (gpu_dynamic) → `results/tmp/any_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 756,13 | 19,39 | 39,00× | -736,74 | melhor |
| T10I4D100K | 5e-05 | 201,46 | 5,51 | 36,56× | -195,95 | melhor |
| T10I4D100K | 0.0001 | 37,24 | 1,15 | 32,50× | -36,10 | melhor |
| T10I4D100K | 0.0002 | 11,89 | 0,44 | 27,27× | -11,46 | melhor |
| accidents | 0.1 | 3.210,70 | 56,80 | 56,52× | -3.153,89 | melhor |
| accidents | 0.15 | 634,89 | 12,81 | 49,58× | -622,09 | melhor |
| accidents | 0.2 | 181,21 | 3,95 | 45,86× | -177,26 | melhor |
| accidents | 0.3 | 24,37 | 0,68 | 35,80× | -23,69 | melhor |
| chess | 0.35 | 3.935,12 | 77,89 | 50,52× | -3.857,24 | melhor |
| chess | 0.4 | 1.550,99 | 32,72 | 47,40× | -1.518,27 | melhor |
| chess | 0.45 | 618,98 | 13,68 | 45,26× | -605,31 | melhor |
| chess | 0.5 | 255,41 | 5,89 | 43,36× | -249,52 | melhor |
| kosarak | 0.00085 | 2.484,45 | 46,35 | 53,60× | -2.438,10 | melhor |
| kosarak | 0.0009 | 535,26 | 10,73 | 49,90× | -524,53 | melhor |
| kosarak | 0.001 | 193,80 | 4,09 | 47,43× | -189,71 | melhor |
| kosarak | 0.002 | 6,99 | 0,27 | 25,71× | -6,72 | melhor |
| mushroom | 0.01 | 26.625,68 | 472,98 | 56,29× | -26.152,70 | melhor |
| mushroom | 0.02 | 5.530,19 | 110,59 | 50,00× | -5.419,60 | melhor |
| mushroom | 0.03 | 2.275,71 | 51,52 | 44,17× | -2.224,19 | melhor |
| mushroom | 0.05 | 821,03 | 18,57 | 44,22× | -802,46 | melhor |
| retail | 3e-05 | 6.100,60 | 125,49 | 48,62× | -5.975,11 | melhor |
| retail | 5e-05 | 271,13 | 6,18 | 43,88× | -264,95 | melhor |
| retail | 0.0001 | 23,23 | 0,74 | 31,49× | -22,49 | melhor |
| retail | 0.0002 | 6,05 | 0,28 | 21,29× | -5,77 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 41,55× (mín. 21,29×, máx. 56,52×); soma 56.292,5 → 1.078,7 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 71,97 | 11,95 | 6,02× | -60,03 | melhor |
| T10I4D100K | 5e-05 | 20,71 | 4,51 | 4,59× | -16,20 | melhor |
| T10I4D100K | 0.0001 | 4,08 | 3,28 | 1,24× | -0,79 | melhor |
| T10I4D100K | 0.0002 | 1,22 | 1,10 | 1,11× | -0,12 | melhor |
| accidents | 0.1 | 427,64 | 60,54 | 7,06× | -367,11 | melhor |
| accidents | 0.15 | 46,16 | 8,16 | 5,66× | -38,00 | melhor |
| accidents | 0.2 | 15,67 | 12,09 | 1,30× | -3,57 | melhor |
| accidents | 0.3 | 2,57 | 1,96 | 1,31× | -0,61 | melhor |
| chess | 0.35 | 309,83 | 47,83 | 6,48× | -262,00 | melhor |
| chess | 0.4 | 127,37 | 19,38 | 6,57× | -107,99 | melhor |
| chess | 0.45 | 52,08 | 8,68 | 6,00× | -43,39 | melhor |
| chess | 0.5 | 22,12 | 3,91 | 5,66× | -18,21 | melhor |
| kosarak | 0.00085 | 123,62 | 28,65 | 4,31× | -94,97 | melhor |
| kosarak | 0.0009 | 30,83 | 7,01 | 4,40× | -23,82 | melhor |
| kosarak | 0.001 | 13,16 | 12,56 | 1,05× | -0,61 | ruído |
| kosarak | 0.002 | 0,65 | 0,41 | 1,59× | -0,24 | melhor |
| mushroom | 0.01 | 3.336,97 | 491,30 | 6,79× | -2.845,67 | melhor |
| mushroom | 0.02 | 436,48 | 70,06 | 6,23× | -366,42 | melhor |
| mushroom | 0.03 | 188,79 | 30,73 | 6,14× | -158,05 | melhor |
| mushroom | 0.05 | 69,62 | 11,49 | 6,06× | -58,14 | melhor |
| retail | 3e-05 | 359,31 | 75,48 | 4,76× | -283,83 | melhor |
| retail | 5e-05 | 19,58 | 5,05 | 3,87× | -14,53 | melhor |
| retail | 0.0001 | 2,59 | 2,04 | 1,27× | -0,55 | melhor |
| retail | 0.0002 | 0,52 | 0,16 | 3,22× | -0,36 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 3,53× (mín. 1,05×, máx. 7,06×); soma 5.683,5 → 918,3 ms; 23 melhores, 0 piores, 1 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 970,68 | 173,51 | 5,59× | -797,17 | melhor |
| T10I4D100K | 5e-05 | 260,94 | 49,87 | 5,23× | -211,07 | melhor |
| T10I4D100K | 0.0001 | 61,36 | 24,16 | 2,54× | -37,20 | melhor |
| T10I4D100K | 0.0002 | 27,74 | 16,56 | 1,67× | -11,17 | melhor |
| accidents | 0.1 | 4.511,47 | 981,61 | 4,60× | -3.529,85 | melhor |
| accidents | 0.15 | 928,53 | 261,12 | 3,56× | -667,42 | melhor |
| accidents | 0.2 | 370,40 | 181,46 | 2,04× | -188,94 | melhor |
| accidents | 0.3 | 106,63 | 78,65 | 1,36× | -27,98 | melhor |
| chess | 0.35 | 4.531,40 | 401,04 | 11,30× | -4.130,36 | melhor |
| chess | 0.4 | 1.810,78 | 180,16 | 10,05× | -1.630,62 | melhor |
| chess | 0.45 | 709,45 | 59,39 | 11,95× | -650,06 | melhor |
| chess | 0.5 | 298,77 | 30,39 | 9,83× | -268,38 | melhor |
| kosarak | 0.00085 | 2.925,08 | 394,99 | 7,41× | -2.530,10 | melhor |
| kosarak | 0.0009 | 645,12 | 96,95 | 6,65× | -548,17 | melhor |
| kosarak | 0.001 | 265,37 | 75,11 | 3,53× | -190,25 | melhor |
| kosarak | 0.002 | 52,32 | 45,67 | 1,15× | -6,65 | melhor |
| mushroom | 0.01 | 30.202,64 | 1.203,09 | 25,10× | -28.999,55 | melhor |
| mushroom | 0.02 | 6.016,01 | 227,81 | 26,41× | -5.788,21 | melhor |
| mushroom | 0.03 | 2.500,08 | 116,53 | 21,45× | -2.383,54 | melhor |
| mushroom | 0.05 | 919,36 | 57,34 | 16,03× | -862,01 | melhor |
| retail | 3e-05 | 6.885,03 | 628,94 | 10,95× | -6.256,09 | melhor |
| retail | 5e-05 | 329,06 | 48,34 | 6,81× | -280,73 | melhor |
| retail | 0.0001 | 44,94 | 21,45 | 2,09× | -23,48 | melhor |
| retail | 0.0002 | 21,07 | 14,43 | 1,46× | -6,64 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 5,56× (mín. 1,15×, máx. 26,41×); soma 65.394,2 → 5.368,6 ms; 24 melhores, 0 piores, 0 dentro do ruído.

