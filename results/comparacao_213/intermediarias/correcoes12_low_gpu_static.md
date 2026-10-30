Comparação `results/pre_213/low_support/raw.csv` (gpu_static) → rodada das correções 1 e 2 (low, não versionada) (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 286,93 | 291,52 | 0,98× | 4,59 | pior |
| T10I4D100K | 5e-05 | 54,18 | 54,37 | 1,00× | 0,19 | ruído |
| T10I4D100K | 0.0001 | 16,57 | 16,59 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.0002 | 6,17 | 6,04 | 1,02× | -0,12 | ruído |
| accidents | 0.1 | 9.541,66 | 9.654,43 | 0,99× | 112,77 | pior |
| accidents | 0.15 | 1.079,42 | 1.091,95 | 0,99× | 12,53 | pior |
| accidents | 0.2 | 536,68 | 543,24 | 0,99× | 6,56 | pior |
| accidents | 0.3 | 97,26 | 98,50 | 0,99× | 1,24 | pior |
| chess | 0.35 | 6.099,30 | 6.186,42 | 0,99× | 87,12 | pior |
| chess | 0.4 | 2.855,35 | 2.881,03 | 0,99× | 25,68 | pior |
| chess | 0.45 | 885,75 | 893,00 | 0,99× | 7,24 | pior |
| chess | 0.5 | 461,38 | 465,41 | 0,99× | 4,03 | pior |
| kosarak | 0.00085 | 9.391,79 | 9.481,83 | 0,99× | 90,04 | pior |
| kosarak | 0.0009 | 935,91 | 943,72 | 0,99× | 7,81 | ruído |
| kosarak | 0.001 | 522,94 | 525,85 | 0,99× | 2,91 | ruído |
| kosarak | 0.002 | 37,79 | 38,10 | 0,99× | 0,30 | ruído |
| mushroom | 0.01 | 5.944,98 | 6.027,31 | 0,99× | 82,33 | pior |
| mushroom | 0.02 | 963,49 | 977,45 | 0,99× | 13,96 | pior |
| mushroom | 0.03 | 358,15 | 363,41 | 0,99× | 5,26 | pior |
| mushroom | 0.05 | 239,06 | 242,61 | 0,99× | 3,55 | pior |
| retail | 3e-05 | 5.688,32 | 5.751,34 | 0,99× | 63,02 | ruído |
| retail | 5e-05 | 403,71 | 407,68 | 0,99× | 3,97 | ruído |
| retail | 0.0001 | 30,84 | 31,25 | 0,99× | 0,41 | ruído |
| retail | 0.0002 | 3,84 | 3,88 | 0,99× | 0,04 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,98×, máx. 1,02×); soma 46.441,5 → 46.976,9 ms; 0 melhores, 14 piores, 10 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 288,39 | 292,96 | 0,98× | 4,57 | pior |
| T10I4D100K | 5e-05 | 55,72 | 55,89 | 1,00× | 0,17 | ruído |
| T10I4D100K | 0.0001 | 18,10 | 18,11 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.0002 | 7,70 | 7,56 | 1,02× | -0,14 | ruído |
| accidents | 0.1 | 9.546,29 | 9.659,06 | 0,99× | 112,77 | pior |
| accidents | 0.15 | 1.083,63 | 1.096,13 | 0,99× | 12,50 | pior |
| accidents | 0.2 | 540,65 | 547,20 | 0,99× | 6,55 | pior |
| accidents | 0.3 | 100,70 | 101,91 | 0,99× | 1,21 | pior |
| chess | 0.35 | 6.100,83 | 6.187,95 | 0,99× | 87,12 | pior |
| chess | 0.4 | 2.856,87 | 2.882,55 | 0,99× | 25,68 | pior |
| chess | 0.45 | 887,29 | 894,53 | 0,99× | 7,24 | pior |
| chess | 0.5 | 462,91 | 466,95 | 0,99× | 4,04 | pior |
| kosarak | 0.00085 | 9.397,47 | 9.487,46 | 0,99× | 89,99 | pior |
| kosarak | 0.0009 | 941,54 | 949,29 | 0,99× | 7,74 | ruído |
| kosarak | 0.001 | 528,52 | 531,39 | 0,99× | 2,87 | ruído |
| kosarak | 0.002 | 42,43 | 42,75 | 0,99× | 0,31 | ruído |
| mushroom | 0.01 | 5.946,37 | 6.028,69 | 0,99× | 82,32 | pior |
| mushroom | 0.02 | 964,88 | 978,84 | 0,99× | 13,96 | pior |
| mushroom | 0.03 | 359,53 | 364,79 | 0,99× | 5,25 | pior |
| mushroom | 0.05 | 240,44 | 243,99 | 0,99× | 3,55 | pior |
| retail | 3e-05 | 5.689,97 | 5.752,98 | 0,99× | 63,00 | ruído |
| retail | 5e-05 | 405,34 | 409,31 | 0,99× | 3,97 | ruído |
| retail | 0.0001 | 32,57 | 33,00 | 0,99× | 0,44 | ruído |
| retail | 0.0002 | 5,56 | 5,60 | 0,99× | 0,05 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,98×, máx. 1,02×); soma 46.503,7 → 47.038,9 ms; 0 melhores, 14 piores, 10 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 335,46 | 339,42 | 0,99× | 3,96 | pior |
| T10I4D100K | 5e-05 | 76,46 | 76,70 | 1,00× | 0,24 | ruído |
| T10I4D100K | 0.0001 | 32,53 | 32,53 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0002 | 18,82 | 18,32 | 1,03× | -0,49 | ruído |
| accidents | 0.1 | 9.674,84 | 9.792,85 | 0,99× | 118,01 | pior |
| accidents | 0.15 | 1.127,68 | 1.139,14 | 0,99× | 11,46 | pior |
| accidents | 0.2 | 567,15 | 572,34 | 0,99× | 5,18 | pior |
| accidents | 0.3 | 121,22 | 121,42 | 1,00× | 0,20 | ruído |
| chess | 0.35 | 6.254,97 | 6.351,46 | 0,98× | 96,49 | pior |
| chess | 0.4 | 2.921,91 | 2.949,79 | 0,99× | 27,88 | pior |
| chess | 0.45 | 916,02 | 924,16 | 0,99× | 8,14 | pior |
| chess | 0.5 | 478,08 | 482,09 | 0,99× | 4,01 | pior |
| kosarak | 0.00085 | 9.509,89 | 9.603,98 | 0,99× | 94,09 | pior |
| kosarak | 0.0009 | 985,35 | 991,34 | 0,99× | 5,99 | ruído |
| kosarak | 0.001 | 558,96 | 561,65 | 1,00× | 2,69 | ruído |
| kosarak | 0.002 | 62,67 | 62,74 | 1,00× | 0,07 | ruído |
| mushroom | 0.01 | 6.890,31 | 7.005,49 | 0,98× | 115,17 | pior |
| mushroom | 0.02 | 1.185,08 | 1.211,55 | 0,98× | 26,47 | pior |
| mushroom | 0.03 | 454,71 | 465,54 | 0,98× | 10,83 | pior |
| mushroom | 0.05 | 278,20 | 282,60 | 0,98× | 4,39 | pior |
| retail | 3e-05 | 5.951,66 | 6.025,62 | 0,99× | 73,95 | pior |
| retail | 5e-05 | 428,07 | 430,23 | 0,99× | 2,16 | ruído |
| retail | 0.0001 | 43,20 | 45,66 | 0,95× | 2,45 | ruído |
| retail | 0.0002 | 13,35 | 15,30 | 0,87× | 1,96 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,98× (mín. 0,87×, máx. 1,03×); soma 48.886,6 → 49.501,9 ms; 0 melhores, 14 piores, 10 dentro do ruído.

