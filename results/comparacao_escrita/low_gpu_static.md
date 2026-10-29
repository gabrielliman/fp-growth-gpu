Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/write_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 754,78 | 21,01 | 35,93× | -733,77 | melhor |
| T10I4D100K | 5e-05 | 201,05 | 7,35 | 27,37× | -193,70 | melhor |
| T10I4D100K | 0.0001 | 36,99 | 2,89 | 12,81× | -34,11 | melhor |
| T10I4D100K | 0.0002 | 11,89 | 2,06 | 5,77× | -9,83 | melhor |
| accidents | 0.1 | 2.925,40 | 58,52 | 49,99× | -2.866,87 | melhor |
| accidents | 0.15 | 615,90 | 14,61 | 42,16× | -601,29 | melhor |
| accidents | 0.2 | 177,20 | 5,52 | 32,11× | -171,68 | melhor |
| accidents | 0.3 | 24,34 | 2,29 | 10,62× | -22,05 | melhor |
| chess | 0.35 | 3.812,57 | 79,69 | 47,84× | -3.732,88 | melhor |
| chess | 0.4 | 1.497,85 | 34,08 | 43,95× | -1.463,77 | melhor |
| chess | 0.45 | 609,42 | 14,96 | 40,75× | -594,46 | melhor |
| chess | 0.5 | 250,98 | 7,32 | 34,29× | -243,66 | melhor |
| kosarak | 0.00085 | 2.308,08 | 47,73 | 48,36× | -2.260,36 | melhor |
| kosarak | 0.0009 | 498,83 | 12,50 | 39,89× | -486,33 | melhor |
| kosarak | 0.001 | 183,48 | 5,87 | 31,26× | -177,61 | melhor |
| kosarak | 0.002 | 6,75 | 1,78 | 3,79× | -4,97 | melhor |
| mushroom | 0.01 | 26.358,68 | 467,21 | 56,42× | -25.891,47 | melhor |
| mushroom | 0.02 | 5.524,92 | 118,70 | 46,54× | -5.406,22 | melhor |
| mushroom | 0.03 | 2.289,68 | 50,88 | 45,00× | -2.238,80 | melhor |
| mushroom | 0.05 | 821,92 | 19,87 | 41,37× | -802,06 | melhor |
| retail | 3e-05 | 5.996,36 | 126,55 | 47,38× | -5.869,81 | melhor |
| retail | 5e-05 | 265,26 | 8,04 | 33,01× | -257,22 | melhor |
| retail | 0.0001 | 23,12 | 2,37 | 9,76× | -20,75 | melhor |
| retail | 0.0002 | 6,04 | 1,84 | 3,28× | -4,20 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 25,93× (mín. 3,28×, máx. 56,42×); soma 55.201,5 → 1.113,6 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 73,26 | 23,15 | 3,17× | -50,12 | melhor |
| T10I4D100K | 5e-05 | 20,85 | 7,06 | 2,95× | -13,79 | melhor |
| T10I4D100K | 0.0001 | 4,00 | 4,59 | 0,87× | 0,59 | pior |
| T10I4D100K | 0.0002 | 1,20 | 2,17 | 0,55× | 0,97 | pior |
| accidents | 0.1 | 207,68 | 70,19 | 2,96× | -137,48 | melhor |
| accidents | 0.15 | 45,92 | 14,75 | 3,11× | -31,17 | melhor |
| accidents | 0.2 | 14,72 | 13,99 | 1,05× | -0,73 | ruído |
| accidents | 0.3 | 2,31 | 3,16 | 0,73× | 0,85 | pior |
| chess | 0.35 | 305,17 | 95,26 | 3,20× | -209,91 | melhor |
| chess | 0.4 | 125,82 | 37,41 | 3,36× | -88,41 | melhor |
| chess | 0.45 | 50,21 | 15,15 | 3,31× | -35,06 | melhor |
| chess | 0.5 | 21,87 | 6,85 | 3,19× | -15,02 | melhor |
| kosarak | 0.00085 | 121,32 | 56,62 | 2,14× | -64,70 | melhor |
| kosarak | 0.0009 | 32,00 | 13,20 | 2,42× | -18,80 | melhor |
| kosarak | 0.001 | 12,96 | 15,86 | 0,82× | 2,91 | pior |
| kosarak | 0.002 | 0,56 | 1,30 | 0,43× | 0,74 | pior |
| mushroom | 0.01 | 3.346,02 | 598,34 | 5,59× | -2.747,69 | melhor |
| mushroom | 0.02 | 436,12 | 133,02 | 3,28× | -303,10 | melhor |
| mushroom | 0.03 | 189,26 | 56,58 | 3,35× | -132,69 | melhor |
| mushroom | 0.05 | 68,12 | 20,10 | 3,39× | -48,02 | melhor |
| retail | 3e-05 | 355,95 | 161,26 | 2,21× | -194,70 | melhor |
| retail | 5e-05 | 19,40 | 8,90 | 2,18× | -10,50 | melhor |
| retail | 0.0001 | 2,83 | 3,55 | 0,80× | 0,72 | pior |
| retail | 0.0002 | 0,73 | 0,82 | 0,88× | 0,10 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,90× (mín. 0,43×, máx. 5,59×); soma 5.458,3 → 1.363,3 ms; 16 melhores, 7 piores, 1 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.121,19 | 337,13 | 3,33× | -784,06 | melhor |
| T10I4D100K | 5e-05 | 283,04 | 76,39 | 3,71× | -206,65 | melhor |
| T10I4D100K | 0.0001 | 66,26 | 32,94 | 2,01× | -33,32 | melhor |
| T10I4D100K | 0.0002 | 27,32 | 17,80 | 1,54× | -9,53 | melhor |
| accidents | 0.1 | 12.677,09 | 9.676,06 | 1,31× | -3.001,04 | melhor |
| accidents | 0.15 | 1.764,99 | 1.132,59 | 1,56× | -632,40 | melhor |
| accidents | 0.2 | 756,19 | 584,99 | 1,29× | -171,19 | melhor |
| accidents | 0.3 | 152,43 | 131,11 | 1,16× | -21,31 | melhor |
| chess | 0.35 | 10.198,17 | 6.240,73 | 1,63× | -3.957,44 | melhor |
| chess | 0.4 | 4.467,18 | 2.898,26 | 1,54× | -1.568,92 | melhor |
| chess | 0.45 | 1.543,45 | 913,81 | 1,69× | -629,64 | melhor |
| chess | 0.5 | 735,39 | 477,00 | 1,54× | -258,39 | melhor |
| kosarak | 0.00085 | 11.942,90 | 9.556,37 | 1,25× | -2.386,54 | melhor |
| kosarak | 0.0009 | 1.492,25 | 989,28 | 1,51× | -502,97 | melhor |
| kosarak | 0.001 | 749,11 | 574,56 | 1,30× | -174,55 | melhor |
| kosarak | 0.002 | 75,87 | 74,03 | 1,02× | -1,84 | ruído |
| mushroom | 0.01 | 35.688,37 | 7.061,24 | 5,05× | -28.627,14 | melhor |
| mushroom | 0.02 | 6.947,43 | 1.222,16 | 5,68× | -5.725,27 | melhor |
| mushroom | 0.03 | 2.860,43 | 471,78 | 6,06× | -2.388,64 | melhor |
| mushroom | 0.05 | 1.134,49 | 283,43 | 4,00× | -851,06 | melhor |
| retail | 3e-05 | 12.001,97 | 5.934,88 | 2,02× | -6.067,09 | melhor |
| retail | 5e-05 | 695,48 | 429,43 | 1,62× | -266,04 | melhor |
| retail | 0.0001 | 65,64 | 45,94 | 1,43× | -19,71 | melhor |
| retail | 0.0002 | 19,03 | 17,24 | 1,10× | -1,78 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,93× (mín. 1,02×, máx. 6,06×); soma 107.465,7 → 49.179,2 ms; 22 melhores, 0 piores, 2 dentro do ruído.

