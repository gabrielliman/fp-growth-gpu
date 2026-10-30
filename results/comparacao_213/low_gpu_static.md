Comparação `results/pre_213/low_support/raw.csv` (gpu_static) → `results/low_support/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 286,93 | 193,25 | 1,48× | -93,68 | melhor |
| T10I4D100K | 5e-05 | 54,18 | 54,92 | 0,99× | 0,74 | pior |
| T10I4D100K | 0.0001 | 16,57 | 16,25 | 1,02× | -0,32 | ruído |
| T10I4D100K | 0.0002 | 6,17 | 6,10 | 1,01× | -0,06 | ruído |
| accidents | 0.1 | 9.541,66 | 5.623,38 | 1,70× | -3.918,28 | melhor |
| accidents | 0.15 | 1.079,42 | 1.103,34 | 0,98× | 23,92 | pior |
| accidents | 0.2 | 536,68 | 548,82 | 0,98× | 12,14 | pior |
| accidents | 0.3 | 97,26 | 99,46 | 0,98× | 2,20 | pior |
| chess | 0.35 | 6.099,30 | 3.467,40 | 1,76× | -2.631,90 | melhor |
| chess | 0.4 | 2.855,35 | 1.801,52 | 1,58× | -1.053,82 | melhor |
| chess | 0.45 | 885,75 | 907,05 | 0,98× | 21,30 | pior |
| chess | 0.5 | 461,38 | 472,94 | 0,98× | 11,56 | pior |
| kosarak | 0.00085 | 9.391,79 | 5.418,14 | 1,73× | -3.973,65 | melhor |
| kosarak | 0.0009 | 935,91 | 954,21 | 0,98× | 18,29 | pior |
| kosarak | 0.001 | 522,94 | 531,51 | 0,98× | 8,57 | pior |
| kosarak | 0.002 | 37,79 | 38,47 | 0,98× | 0,67 | ruído |
| mushroom | 0.01 | 5.944,98 | 4.754,98 | 1,25× | -1.190,00 | melhor |
| mushroom | 0.02 | 963,49 | 781,80 | 1,23× | -181,69 | melhor |
| mushroom | 0.03 | 358,15 | 196,66 | 1,82× | -161,49 | melhor |
| mushroom | 0.05 | 239,06 | 149,73 | 1,60× | -89,33 | melhor |
| retail | 3e-05 | 5.688,32 | 3.053,59 | 1,86× | -2.634,73 | melhor |
| retail | 5e-05 | 403,71 | 412,93 | 0,98× | 9,23 | pior |
| retail | 0.0001 | 30,84 | 31,56 | 0,98× | 0,72 | pior |
| retail | 0.0002 | 3,84 | 4,01 | 0,96× | 0,17 | pior |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,20× (mín. 0,96×, máx. 1,86×); soma 46.441,5 → 30.622,0 ms; 10 melhores, 11 piores, 3 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 288,39 | 194,68 | 1,48× | -93,71 | melhor |
| T10I4D100K | 5e-05 | 55,72 | 56,47 | 0,99× | 0,75 | pior |
| T10I4D100K | 0.0001 | 18,10 | 17,80 | 1,02× | -0,30 | ruído |
| T10I4D100K | 0.0002 | 7,70 | 7,63 | 1,01× | -0,07 | ruído |
| accidents | 0.1 | 9.546,29 | 5.628,00 | 1,70× | -3.918,29 | melhor |
| accidents | 0.15 | 1.083,63 | 1.107,51 | 0,98× | 23,88 | pior |
| accidents | 0.2 | 540,65 | 552,77 | 0,98× | 12,12 | pior |
| accidents | 0.3 | 100,70 | 102,87 | 0,98× | 2,17 | pior |
| chess | 0.35 | 6.100,83 | 3.468,93 | 1,76× | -2.631,90 | melhor |
| chess | 0.4 | 2.856,87 | 1.803,07 | 1,58× | -1.053,81 | melhor |
| chess | 0.45 | 887,29 | 908,59 | 0,98× | 21,30 | pior |
| chess | 0.5 | 462,91 | 474,48 | 0,98× | 11,57 | pior |
| kosarak | 0.00085 | 9.397,47 | 5.423,75 | 1,73× | -3.973,72 | melhor |
| kosarak | 0.0009 | 941,54 | 959,72 | 0,98× | 18,18 | pior |
| kosarak | 0.001 | 528,52 | 537,05 | 0,98× | 8,53 | pior |
| kosarak | 0.002 | 42,43 | 43,12 | 0,98× | 0,69 | ruído |
| mushroom | 0.01 | 5.946,37 | 4.756,36 | 1,25× | -1.190,01 | melhor |
| mushroom | 0.02 | 964,88 | 783,18 | 1,23× | -181,70 | melhor |
| mushroom | 0.03 | 359,53 | 198,04 | 1,82× | -161,49 | melhor |
| mushroom | 0.05 | 240,44 | 151,12 | 1,59× | -89,32 | melhor |
| retail | 3e-05 | 5.689,97 | 3.055,24 | 1,86× | -2.634,73 | melhor |
| retail | 5e-05 | 405,34 | 414,58 | 0,98× | 9,24 | pior |
| retail | 0.0001 | 32,57 | 33,29 | 0,98× | 0,72 | pior |
| retail | 0.0002 | 5,56 | 5,73 | 0,97× | 0,18 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,20× (mín. 0,97×, máx. 1,86×); soma 46.503,7 → 30.684,0 ms; 10 melhores, 10 piores, 4 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 335,46 | 243,10 | 1,38× | -92,36 | melhor |
| T10I4D100K | 5e-05 | 76,46 | 75,59 | 1,01× | -0,87 | ruído |
| T10I4D100K | 0.0001 | 32,53 | 30,72 | 1,06× | -1,81 | melhor |
| T10I4D100K | 0.0002 | 18,82 | 17,95 | 1,05× | -0,86 | ruído |
| accidents | 0.1 | 9.674,84 | 5.762,38 | 1,68× | -3.912,46 | melhor |
| accidents | 0.15 | 1.127,68 | 1.150,42 | 0,98× | 22,74 | pior |
| accidents | 0.2 | 567,15 | 578,49 | 0,98× | 11,34 | pior |
| accidents | 0.3 | 121,22 | 122,00 | 0,99× | 0,78 | ruído |
| chess | 0.35 | 6.254,97 | 3.633,86 | 1,72× | -2.621,11 | melhor |
| chess | 0.4 | 2.921,91 | 1.872,31 | 1,56× | -1.049,60 | melhor |
| chess | 0.45 | 916,02 | 937,81 | 0,98× | 21,79 | pior |
| chess | 0.5 | 478,08 | 489,60 | 0,98× | 11,52 | pior |
| kosarak | 0.00085 | 9.509,89 | 5.540,97 | 1,72× | -3.968,92 | melhor |
| kosarak | 0.0009 | 985,35 | 1.002,46 | 0,98× | 17,11 | pior |
| kosarak | 0.001 | 558,96 | 566,46 | 0,99× | 7,50 | pior |
| kosarak | 0.002 | 62,67 | 63,70 | 0,98× | 1,03 | ruído |
| mushroom | 0.01 | 6.890,31 | 5.732,81 | 1,20× | -1.157,50 | melhor |
| mushroom | 0.02 | 1.185,08 | 1.019,90 | 1,16× | -165,18 | melhor |
| mushroom | 0.03 | 454,71 | 301,22 | 1,51× | -153,49 | melhor |
| mushroom | 0.05 | 278,20 | 192,04 | 1,45× | -86,17 | melhor |
| retail | 3e-05 | 5.951,66 | 3.329,39 | 1,79× | -2.622,28 | melhor |
| retail | 5e-05 | 428,07 | 436,23 | 0,98× | 8,17 | pior |
| retail | 0.0001 | 43,20 | 44,09 | 0,98× | 0,89 | ruído |
| retail | 0.0002 | 13,35 | 12,80 | 1,04× | -0,54 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,18× (mín. 0,98×, máx. 1,79×); soma 48.886,6 → 33.156,3 ms; 11 melhores, 7 piores, 6 dentro do ruído.

