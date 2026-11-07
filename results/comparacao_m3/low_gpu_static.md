Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/gm3_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 195,09 | 193,12 | 1,01× | -1,97 | ruído |
| T10I4D100K | 5e-05 | 55,59 | 54,85 | 1,01× | -0,74 | ruído |
| T10I4D100K | 0.0001 | 16,50 | 16,29 | 1,01× | -0,21 | ruído |
| T10I4D100K | 0.0002 | 6,19 | 6,05 | 1,02× | -0,13 | ruído |
| accidents | 0.1 | 5.684,51 | 5.612,40 | 1,01× | -72,11 | melhor |
| accidents | 0.15 | 1.116,18 | 1.101,41 | 1,01× | -14,77 | melhor |
| accidents | 0.2 | 555,62 | 547,46 | 1,01× | -8,16 | melhor |
| accidents | 0.3 | 99,59 | 98,03 | 1,02× | -1,57 | melhor |
| chess | 0.35 | 3.504,82 | 3.461,42 | 1,01× | -43,39 | melhor |
| chess | 0.4 | 1.804,25 | 1.784,24 | 1,01× | -20,01 | melhor |
| chess | 0.45 | 917,51 | 901,03 | 1,02× | -16,48 | melhor |
| chess | 0.5 | 478,43 | 469,34 | 1,02× | -9,09 | melhor |
| kosarak | 0.00085 | 5.472,66 | 5.408,67 | 1,01× | -63,99 | ruído |
| kosarak | 0.0009 | 961,62 | 953,66 | 1,01× | -7,95 | ruído |
| kosarak | 0.001 | 536,61 | 530,38 | 1,01× | -6,23 | melhor |
| kosarak | 0.002 | 39,12 | 38,32 | 1,02× | -0,80 | ruído |
| mushroom | 0.01 | 4.802,11 | 4.765,87 | 1,01× | -36,24 | melhor |
| mushroom | 0.02 | 788,93 | 522,48 | 1,51× | -266,45 | melhor |
| mushroom | 0.03 | 198,39 | 196,46 | 1,01× | -1,93 | melhor |
| mushroom | 0.05 | 151,52 | 149,83 | 1,01× | -1,69 | melhor |
| retail | 3e-05 | 3.079,35 | 3.058,52 | 1,01× | -20,83 | ruído |
| retail | 5e-05 | 418,16 | 411,97 | 1,02× | -6,19 | ruído |
| retail | 0.0001 | 31,87 | 31,58 | 1,01× | -0,29 | ruído |
| retail | 0.0002 | 3,94 | 3,99 | 0,99× | 0,05 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,03× (mín. 0,99×, máx. 1,51×); soma 30.918,6 → 30.317,4 ms; 13 melhores, 0 piores, 11 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 196,53 | 194,57 | 1,01× | -1,96 | ruído |
| T10I4D100K | 5e-05 | 57,10 | 56,40 | 1,01× | -0,70 | melhor |
| T10I4D100K | 0.0001 | 18,02 | 17,80 | 1,01× | -0,21 | ruído |
| T10I4D100K | 0.0002 | 7,70 | 7,58 | 1,02× | -0,13 | ruído |
| accidents | 0.1 | 5.689,14 | 5.617,05 | 1,01× | -72,09 | melhor |
| accidents | 0.15 | 1.120,37 | 1.105,61 | 1,01× | -14,76 | melhor |
| accidents | 0.2 | 559,58 | 551,42 | 1,01× | -8,16 | melhor |
| accidents | 0.3 | 102,98 | 101,44 | 1,02× | -1,54 | melhor |
| chess | 0.35 | 3.506,35 | 3.462,97 | 1,01× | -43,38 | melhor |
| chess | 0.4 | 1.805,79 | 1.785,78 | 1,01× | -20,00 | melhor |
| chess | 0.45 | 919,06 | 902,57 | 1,02× | -16,49 | melhor |
| chess | 0.5 | 479,96 | 470,89 | 1,02× | -9,07 | melhor |
| kosarak | 0.00085 | 5.478,30 | 5.414,34 | 1,01× | -63,96 | ruído |
| kosarak | 0.0009 | 967,19 | 959,23 | 1,01× | -7,96 | ruído |
| kosarak | 0.001 | 542,14 | 535,93 | 1,01× | -6,21 | melhor |
| kosarak | 0.002 | 43,81 | 43,10 | 1,02× | -0,71 | ruído |
| mushroom | 0.01 | 4.803,49 | 4.767,26 | 1,01× | -36,23 | melhor |
| mushroom | 0.02 | 790,31 | 523,88 | 1,51× | -266,44 | melhor |
| mushroom | 0.03 | 199,78 | 197,85 | 1,01× | -1,94 | melhor |
| mushroom | 0.05 | 152,91 | 151,22 | 1,01× | -1,69 | melhor |
| retail | 3e-05 | 3.081,00 | 3.060,18 | 1,01× | -20,83 | ruído |
| retail | 5e-05 | 419,79 | 413,64 | 1,01× | -6,15 | ruído |
| retail | 0.0001 | 33,62 | 33,31 | 1,01× | -0,31 | ruído |
| retail | 0.0002 | 5,65 | 5,71 | 0,99× | 0,06 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,03× (mín. 0,99×, máx. 1,51×); soma 30.980,6 → 30.379,7 ms; 14 melhores, 0 piores, 10 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 245,20 | 245,41 | 1,00× | 0,21 | ruído |
| T10I4D100K | 5e-05 | 76,19 | 76,34 | 1,00× | 0,14 | ruído |
| T10I4D100K | 0.0001 | 33,15 | 32,36 | 1,02× | -0,80 | ruído |
| T10I4D100K | 0.0002 | 18,24 | 17,89 | 1,02× | -0,35 | ruído |
| accidents | 0.1 | 5.817,61 | 5.753,00 | 1,01× | -64,61 | melhor |
| accidents | 0.15 | 1.163,22 | 1.148,53 | 1,01× | -14,69 | melhor |
| accidents | 0.2 | 584,74 | 576,87 | 1,01× | -7,88 | melhor |
| accidents | 0.3 | 122,53 | 120,55 | 1,02× | -1,97 | melhor |
| chess | 0.35 | 3.662,61 | 3.628,94 | 1,01× | -33,67 | melhor |
| chess | 0.4 | 1.872,42 | 1.857,45 | 1,01× | -14,97 | melhor |
| chess | 0.45 | 947,60 | 932,62 | 1,02× | -14,98 | melhor |
| chess | 0.5 | 494,98 | 486,40 | 1,02× | -8,58 | melhor |
| kosarak | 0.00085 | 5.591,43 | 5.531,53 | 1,01× | -59,90 | ruído |
| kosarak | 0.0009 | 1.010,03 | 1.002,32 | 1,01× | -7,71 | ruído |
| kosarak | 0.001 | 573,60 | 565,92 | 1,01× | -7,68 | melhor |
| kosarak | 0.002 | 64,03 | 63,14 | 1,01× | -0,89 | ruído |
| mushroom | 0.01 | 5.747,37 | 5.738,46 | 1,00× | -8,92 | ruído |
| mushroom | 0.02 | 1.015,48 | 759,03 | 1,34× | -256,45 | melhor |
| mushroom | 0.03 | 297,36 | 302,98 | 0,98× | 5,62 | pior |
| mushroom | 0.05 | 192,15 | 193,19 | 0,99× | 1,04 | ruído |
| retail | 3e-05 | 3.339,48 | 3.339,12 | 1,00× | -0,36 | ruído |
| retail | 5e-05 | 443,57 | 436,24 | 1,02× | -7,34 | ruído |
| retail | 0.0001 | 46,16 | 46,37 | 1,00× | 0,21 | ruído |
| retail | 0.0002 | 15,40 | 14,35 | 1,07× | -1,05 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,98×, máx. 1,34×); soma 33.374,6 → 32.869,0 ms; 10 melhores, 1 piores, 13 dentro do ruído.

