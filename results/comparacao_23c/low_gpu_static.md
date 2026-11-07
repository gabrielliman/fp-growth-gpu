Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/g23c_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 195,28 | 195,09 | 1,00× | -0,19 | ruído |
| T10I4D100K | 5e-05 | 55,61 | 55,59 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.0001 | 16,55 | 16,50 | 1,00× | -0,06 | ruído |
| T10I4D100K | 0.0002 | 6,14 | 6,19 | 0,99× | 0,05 | ruído |
| accidents | 0.1 | 5.683,82 | 5.684,51 | 1,00× | 0,69 | ruído |
| accidents | 0.15 | 1.116,16 | 1.116,18 | 1,00× | 0,02 | ruído |
| accidents | 0.2 | 556,02 | 555,62 | 1,00× | -0,40 | melhor |
| accidents | 0.3 | 100,78 | 99,59 | 1,01× | -1,19 | melhor |
| chess | 0.35 | 3.504,37 | 3.504,82 | 1,00× | 0,44 | ruído |
| chess | 0.4 | 1.809,92 | 1.804,25 | 1,00× | -5,68 | melhor |
| chess | 0.45 | 916,80 | 917,51 | 1,00× | 0,71 | pior |
| chess | 0.5 | 478,45 | 478,43 | 1,00× | -0,02 | ruído |
| kosarak | 0.00085 | 5.470,91 | 5.472,66 | 1,00× | 1,76 | ruído |
| kosarak | 0.0009 | 960,92 | 961,62 | 1,00× | 0,69 | ruído |
| kosarak | 0.001 | 534,85 | 536,61 | 1,00× | 1,76 | ruído |
| kosarak | 0.002 | 41,30 | 39,12 | 1,06× | -2,18 | ruído |
| mushroom | 0.01 | 4.805,53 | 4.802,11 | 1,00× | -3,42 | melhor |
| mushroom | 0.02 | 788,67 | 788,93 | 1,00× | 0,26 | ruído |
| mushroom | 0.03 | 198,52 | 198,39 | 1,00× | -0,13 | ruído |
| mushroom | 0.05 | 151,36 | 151,52 | 1,00× | 0,16 | pior |
| retail | 3e-05 | 3.068,80 | 3.079,35 | 1,00× | 10,55 | ruído |
| retail | 5e-05 | 417,02 | 418,16 | 1,00× | 1,14 | ruído |
| retail | 0.0001 | 32,04 | 31,87 | 1,01× | -0,17 | ruído |
| retail | 0.0002 | 3,98 | 3,94 | 1,01× | -0,04 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,06×); soma 30.913,8 → 30.918,6 ms; 4 melhores, 2 piores, 18 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 196,73 | 196,53 | 1,00× | -0,20 | ruído |
| T10I4D100K | 5e-05 | 57,12 | 57,10 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.0001 | 18,07 | 18,02 | 1,00× | -0,06 | ruído |
| T10I4D100K | 0.0002 | 7,65 | 7,70 | 0,99× | 0,05 | ruído |
| accidents | 0.1 | 5.688,44 | 5.689,14 | 1,00× | 0,70 | ruído |
| accidents | 0.15 | 1.120,34 | 1.120,37 | 1,00× | 0,03 | ruído |
| accidents | 0.2 | 559,98 | 559,58 | 1,00× | -0,41 | melhor |
| accidents | 0.3 | 104,18 | 102,98 | 1,01× | -1,20 | melhor |
| chess | 0.35 | 3.505,91 | 3.506,35 | 1,00× | 0,44 | ruído |
| chess | 0.4 | 1.811,45 | 1.805,79 | 1,00× | -5,66 | melhor |
| chess | 0.45 | 918,34 | 919,06 | 1,00× | 0,72 | pior |
| chess | 0.5 | 479,99 | 479,96 | 1,00× | -0,03 | ruído |
| kosarak | 0.00085 | 5.476,52 | 5.478,30 | 1,00× | 1,79 | ruído |
| kosarak | 0.0009 | 966,53 | 967,19 | 1,00× | 0,66 | ruído |
| kosarak | 0.001 | 540,43 | 542,14 | 1,00× | 1,71 | ruído |
| kosarak | 0.002 | 46,15 | 43,81 | 1,05× | -2,35 | ruído |
| mushroom | 0.01 | 4.806,92 | 4.803,49 | 1,00× | -3,42 | melhor |
| mushroom | 0.02 | 790,05 | 790,31 | 1,00× | 0,26 | ruído |
| mushroom | 0.03 | 199,91 | 199,78 | 1,00× | -0,12 | ruído |
| mushroom | 0.05 | 152,75 | 152,91 | 1,00× | 0,16 | pior |
| retail | 3e-05 | 3.070,44 | 3.081,00 | 1,00× | 10,56 | ruído |
| retail | 5e-05 | 418,64 | 419,79 | 1,00× | 1,15 | ruído |
| retail | 0.0001 | 33,76 | 33,62 | 1,00× | -0,14 | ruído |
| retail | 0.0002 | 5,69 | 5,65 | 1,01× | -0,04 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,05×); soma 30.976,0 → 30.980,6 ms; 4 melhores, 2 piores, 18 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 247,32 | 245,20 | 1,01× | -2,12 | ruído |
| T10I4D100K | 5e-05 | 78,12 | 76,19 | 1,03× | -1,93 | ruído |
| T10I4D100K | 0.0001 | 33,18 | 33,15 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.0002 | 16,79 | 18,24 | 0,92× | 1,45 | ruído |
| accidents | 0.1 | 5.824,69 | 5.817,61 | 1,00× | -7,08 | melhor |
| accidents | 0.15 | 1.163,86 | 1.163,22 | 1,00× | -0,64 | ruído |
| accidents | 0.2 | 585,25 | 584,74 | 1,00× | -0,51 | ruído |
| accidents | 0.3 | 124,18 | 122,53 | 1,01× | -1,65 | ruído |
| chess | 0.35 | 3.669,11 | 3.662,61 | 1,00× | -6,50 | melhor |
| chess | 0.4 | 1.880,81 | 1.872,42 | 1,00× | -8,39 | melhor |
| chess | 0.45 | 947,56 | 947,60 | 1,00× | 0,04 | ruído |
| chess | 0.5 | 495,02 | 494,98 | 1,00× | -0,05 | ruído |
| kosarak | 0.00085 | 5.594,71 | 5.591,43 | 1,00× | -3,28 | ruído |
| kosarak | 0.0009 | 1.009,90 | 1.010,03 | 1,00× | 0,13 | ruído |
| kosarak | 0.001 | 574,04 | 573,60 | 1,00× | -0,45 | ruído |
| kosarak | 0.002 | 66,33 | 64,03 | 1,04× | -2,30 | ruído |
| mushroom | 0.01 | 5.771,54 | 5.747,37 | 1,00× | -24,17 | melhor |
| mushroom | 0.02 | 1.027,33 | 1.015,48 | 1,01× | -11,85 | melhor |
| mushroom | 0.03 | 303,09 | 297,36 | 1,02× | -5,73 | melhor |
| mushroom | 0.05 | 193,56 | 192,15 | 1,01× | -1,41 | ruído |
| retail | 3e-05 | 3.347,08 | 3.339,48 | 1,00× | -7,60 | ruído |
| retail | 5e-05 | 442,33 | 443,57 | 1,00× | 1,25 | ruído |
| retail | 0.0001 | 44,45 | 46,16 | 0,96× | 1,72 | ruído |
| retail | 0.0002 | 14,56 | 15,40 | 0,95× | 0,84 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,92×, máx. 1,04×); soma 33.454,8 → 33.374,6 ms; 6 melhores, 0 piores, 18 dentro do ruído.

