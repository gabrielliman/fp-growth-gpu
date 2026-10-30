Comparação `results/pre_lote/low_support/raw.csv` (gpu_static) → `results/low_support/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 193,25 | 195,28 | 0,99× | 2,04 | pior |
| T10I4D100K | 5e-05 | 54,92 | 55,61 | 0,99× | 0,69 | pior |
| T10I4D100K | 0.0001 | 16,25 | 16,55 | 0,98× | 0,31 | ruído |
| T10I4D100K | 0.0002 | 6,10 | 6,14 | 0,99× | 0,04 | ruído |
| accidents | 0.1 | 5.623,38 | 5.683,82 | 0,99× | 60,44 | pior |
| accidents | 0.15 | 1.103,34 | 1.116,16 | 0,99× | 12,82 | pior |
| accidents | 0.2 | 548,82 | 556,02 | 0,99× | 7,20 | pior |
| accidents | 0.3 | 99,46 | 100,78 | 0,99× | 1,32 | pior |
| chess | 0.35 | 3.467,40 | 3.504,37 | 0,99× | 36,98 | pior |
| chess | 0.4 | 1.801,52 | 1.809,92 | 1,00× | 8,40 | pior |
| chess | 0.45 | 907,05 | 916,80 | 0,99× | 9,75 | pior |
| chess | 0.5 | 472,94 | 478,45 | 0,99× | 5,51 | pior |
| kosarak | 0.00085 | 5.418,14 | 5.470,91 | 0,99× | 52,77 | ruído |
| kosarak | 0.0009 | 954,21 | 960,92 | 0,99× | 6,72 | pior |
| kosarak | 0.001 | 531,51 | 534,85 | 0,99× | 3,34 | ruído |
| kosarak | 0.002 | 38,47 | 41,30 | 0,93× | 2,83 | ruído |
| mushroom | 0.01 | 4.754,98 | 4.805,53 | 0,99× | 50,55 | pior |
| mushroom | 0.02 | 781,80 | 788,67 | 0,99× | 6,87 | pior |
| mushroom | 0.03 | 196,66 | 198,52 | 0,99× | 1,86 | pior |
| mushroom | 0.05 | 149,73 | 151,36 | 0,99× | 1,63 | pior |
| retail | 3e-05 | 3.053,59 | 3.068,80 | 1,00× | 15,20 | ruído |
| retail | 5e-05 | 412,93 | 417,02 | 0,99× | 4,08 | ruído |
| retail | 0.0001 | 31,56 | 32,04 | 0,99× | 0,48 | pior |
| retail | 0.0002 | 4,01 | 3,98 | 1,01× | -0,03 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,93×, máx. 1,01×); soma 30.622,0 → 30.913,8 ms; 0 melhores, 16 piores, 8 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 194,68 | 196,73 | 0,99× | 2,04 | pior |
| T10I4D100K | 5e-05 | 56,47 | 57,12 | 0,99× | 0,65 | pior |
| T10I4D100K | 0.0001 | 17,80 | 18,07 | 0,98× | 0,28 | ruído |
| T10I4D100K | 0.0002 | 7,63 | 7,65 | 1,00× | 0,02 | ruído |
| accidents | 0.1 | 5.628,00 | 5.688,44 | 0,99× | 60,44 | pior |
| accidents | 0.15 | 1.107,51 | 1.120,34 | 0,99× | 12,83 | pior |
| accidents | 0.2 | 552,77 | 559,98 | 0,99× | 7,21 | pior |
| accidents | 0.3 | 102,87 | 104,18 | 0,99× | 1,31 | pior |
| chess | 0.35 | 3.468,93 | 3.505,91 | 0,99× | 36,98 | pior |
| chess | 0.4 | 1.803,07 | 1.811,45 | 1,00× | 8,39 | pior |
| chess | 0.45 | 908,59 | 918,34 | 0,99× | 9,75 | pior |
| chess | 0.5 | 474,48 | 479,99 | 0,99× | 5,51 | pior |
| kosarak | 0.00085 | 5.423,75 | 5.476,52 | 0,99× | 52,77 | ruído |
| kosarak | 0.0009 | 959,72 | 966,53 | 0,99× | 6,81 | pior |
| kosarak | 0.001 | 537,05 | 540,43 | 0,99× | 3,38 | ruído |
| kosarak | 0.002 | 43,12 | 46,15 | 0,93× | 3,03 | ruído |
| mushroom | 0.01 | 4.756,36 | 4.806,92 | 0,99× | 50,56 | pior |
| mushroom | 0.02 | 783,18 | 790,05 | 0,99× | 6,87 | pior |
| mushroom | 0.03 | 198,04 | 199,91 | 0,99× | 1,87 | pior |
| mushroom | 0.05 | 151,12 | 152,75 | 0,99× | 1,63 | pior |
| retail | 3e-05 | 3.055,24 | 3.070,44 | 1,00× | 15,21 | ruído |
| retail | 5e-05 | 414,58 | 418,64 | 0,99× | 4,06 | ruído |
| retail | 0.0001 | 33,29 | 33,76 | 0,99× | 0,48 | pior |
| retail | 0.0002 | 5,73 | 5,69 | 1,01× | -0,04 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,93×, máx. 1,01×); soma 30.684,0 → 30.976,0 ms; 0 melhores, 16 piores, 8 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 243,10 | 247,32 | 0,98× | 4,22 | ruído |
| T10I4D100K | 5e-05 | 75,59 | 78,12 | 0,97× | 2,54 | ruído |
| T10I4D100K | 0.0001 | 30,72 | 33,18 | 0,93× | 2,45 | pior |
| T10I4D100K | 0.0002 | 17,95 | 16,79 | 1,07× | -1,16 | ruído |
| accidents | 0.1 | 5.762,38 | 5.824,69 | 0,99× | 62,30 | pior |
| accidents | 0.15 | 1.150,42 | 1.163,86 | 0,99× | 13,44 | pior |
| accidents | 0.2 | 578,49 | 585,25 | 0,99× | 6,76 | pior |
| accidents | 0.3 | 122,00 | 124,18 | 0,98× | 2,18 | ruído |
| chess | 0.35 | 3.633,86 | 3.669,11 | 0,99× | 35,24 | pior |
| chess | 0.4 | 1.872,31 | 1.880,81 | 1,00× | 8,50 | pior |
| chess | 0.45 | 937,81 | 947,56 | 0,99× | 9,75 | pior |
| chess | 0.5 | 489,60 | 495,02 | 0,99× | 5,43 | pior |
| kosarak | 0.00085 | 5.540,97 | 5.594,71 | 0,99× | 53,74 | ruído |
| kosarak | 0.0009 | 1.002,46 | 1.009,90 | 0,99× | 7,44 | ruído |
| kosarak | 0.001 | 566,46 | 574,04 | 0,99× | 7,59 | ruído |
| kosarak | 0.002 | 63,70 | 66,33 | 0,96× | 2,63 | ruído |
| mushroom | 0.01 | 5.732,81 | 5.771,54 | 0,99× | 38,73 | pior |
| mushroom | 0.02 | 1.019,90 | 1.027,33 | 0,99× | 7,42 | pior |
| mushroom | 0.03 | 301,22 | 303,09 | 0,99× | 1,87 | ruído |
| mushroom | 0.05 | 192,04 | 193,56 | 0,99× | 1,52 | ruído |
| retail | 3e-05 | 3.329,39 | 3.347,08 | 0,99× | 17,69 | ruído |
| retail | 5e-05 | 436,23 | 442,33 | 0,99× | 6,09 | pior |
| retail | 0.0001 | 44,09 | 44,45 | 0,99× | 0,36 | ruído |
| retail | 0.0002 | 12,80 | 14,56 | 0,88× | 1,75 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,98× (mín. 0,88×, máx. 1,07×); soma 33.156,3 → 33.454,8 ms; 0 melhores, 11 piores, 13 dentro do ruído.

