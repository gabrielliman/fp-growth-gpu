Comparação rodada das correções 1 e 2 (low, não versionada) (gpu_static) → rodada da correção 3 sem o ajuste (low, não versionada) (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 291,52 | 195,54 | 1,49× | -95,98 | melhor |
| T10I4D100K | 5e-05 | 54,37 | 55,77 | 0,97× | 1,40 | pior |
| T10I4D100K | 0.0001 | 16,59 | 16,80 | 0,99× | 0,21 | ruído |
| T10I4D100K | 0.0002 | 6,04 | 6,18 | 0,98× | 0,14 | ruído |
| accidents | 0.1 | 9.654,43 | 5.701,80 | 1,69× | -3.952,63 | melhor |
| accidents | 0.15 | 1.091,95 | 1.120,66 | 0,97× | 28,71 | pior |
| accidents | 0.2 | 543,24 | 560,53 | 0,97× | 17,29 | pior |
| accidents | 0.3 | 98,50 | 101,48 | 0,97× | 2,98 | pior |
| chess | 0.35 | 6.186,42 | 3.520,16 | 1,76× | -2.666,26 | melhor |
| chess | 0.4 | 2.881,03 | 1.815,44 | 1,59× | -1.065,59 | melhor |
| chess | 0.45 | 893,00 | 914,89 | 0,98× | 21,89 | pior |
| chess | 0.5 | 465,41 | 477,16 | 0,98× | 11,75 | pior |
| kosarak | 0.00085 | 9.481,83 | 5.472,35 | 1,73× | -4.009,47 | melhor |
| kosarak | 0.0009 | 943,72 | 960,23 | 0,98× | 16,51 | pior |
| kosarak | 0.001 | 525,85 | 539,06 | 0,98× | 13,21 | pior |
| kosarak | 0.002 | 38,10 | 41,48 | 0,92× | 3,38 | ruído |
| mushroom | 0.01 | 6.027,31 | 4.771,91 | 1,26× | -1.255,40 | melhor |
| mushroom | 0.02 | 977,45 | 789,36 | 1,24× | -188,09 | melhor |
| mushroom | 0.03 | 363,41 | 198,28 | 1,83× | -165,13 | melhor |
| mushroom | 0.05 | 242,61 | 151,43 | 1,60× | -91,18 | melhor |
| retail | 3e-05 | 5.751,34 | 3.095,36 | 1,86× | -2.655,98 | melhor |
| retail | 5e-05 | 407,68 | 418,38 | 0,97× | 10,71 | pior |
| retail | 0.0001 | 31,25 | 32,06 | 0,97× | 0,81 | pior |
| retail | 0.0002 | 3,88 | 3,93 | 0,99× | 0,05 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,19× (mín. 0,92×, máx. 1,86×); soma 46.976,9 → 30.960,3 ms; 10 melhores, 10 piores, 4 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 292,96 | 196,99 | 1,49× | -95,97 | melhor |
| T10I4D100K | 5e-05 | 55,89 | 57,30 | 0,98× | 1,41 | pior |
| T10I4D100K | 0.0001 | 18,11 | 18,31 | 0,99× | 0,20 | ruído |
| T10I4D100K | 0.0002 | 7,56 | 7,71 | 0,98× | 0,15 | ruído |
| accidents | 0.1 | 9.659,06 | 5.706,44 | 1,69× | -3.952,62 | melhor |
| accidents | 0.15 | 1.096,13 | 1.124,85 | 0,97× | 28,72 | pior |
| accidents | 0.2 | 547,20 | 564,51 | 0,97× | 17,30 | pior |
| accidents | 0.3 | 101,91 | 104,88 | 0,97× | 2,97 | pior |
| chess | 0.35 | 6.187,95 | 3.521,70 | 1,76× | -2.666,25 | melhor |
| chess | 0.4 | 2.882,55 | 1.816,98 | 1,59× | -1.065,57 | melhor |
| chess | 0.45 | 894,53 | 916,42 | 0,98× | 21,89 | pior |
| chess | 0.5 | 466,95 | 478,68 | 0,98× | 11,73 | pior |
| kosarak | 0.00085 | 9.487,46 | 5.477,97 | 1,73× | -4.009,49 | melhor |
| kosarak | 0.0009 | 949,29 | 965,78 | 0,98× | 16,49 | pior |
| kosarak | 0.001 | 531,39 | 544,61 | 0,98× | 13,22 | pior |
| kosarak | 0.002 | 42,75 | 46,30 | 0,92× | 3,55 | ruído |
| mushroom | 0.01 | 6.028,69 | 4.773,30 | 1,26× | -1.255,39 | melhor |
| mushroom | 0.02 | 978,84 | 790,75 | 1,24× | -188,09 | melhor |
| mushroom | 0.03 | 364,79 | 199,66 | 1,83× | -165,13 | melhor |
| mushroom | 0.05 | 243,99 | 152,82 | 1,60× | -91,17 | melhor |
| retail | 3e-05 | 5.752,98 | 3.097,00 | 1,86× | -2.655,98 | melhor |
| retail | 5e-05 | 409,31 | 420,01 | 0,97× | 10,70 | pior |
| retail | 0.0001 | 33,00 | 33,79 | 0,98× | 0,79 | pior |
| retail | 0.0002 | 5,60 | 5,65 | 0,99× | 0,05 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,19× (mín. 0,92×, máx. 1,86×); soma 47.038,9 → 31.022,4 ms; 10 melhores, 10 piores, 4 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 339,42 | 245,70 | 1,38× | -93,72 | melhor |
| T10I4D100K | 5e-05 | 76,70 | 78,34 | 0,98× | 1,64 | pior |
| T10I4D100K | 0.0001 | 32,53 | 32,90 | 0,99× | 0,37 | ruído |
| T10I4D100K | 0.0002 | 18,32 | 17,15 | 1,07× | -1,17 | ruído |
| accidents | 0.1 | 9.792,85 | 5.842,99 | 1,68× | -3.949,86 | melhor |
| accidents | 0.15 | 1.139,14 | 1.168,07 | 0,98× | 28,92 | pior |
| accidents | 0.2 | 572,34 | 589,66 | 0,97× | 17,32 | pior |
| accidents | 0.3 | 121,42 | 124,02 | 0,98× | 2,60 | pior |
| chess | 0.35 | 6.351,46 | 3.685,50 | 1,72× | -2.665,96 | melhor |
| chess | 0.4 | 2.949,79 | 1.886,52 | 1,56× | -1.063,27 | melhor |
| chess | 0.45 | 924,16 | 945,84 | 0,98× | 21,68 | pior |
| chess | 0.5 | 482,09 | 493,78 | 0,98× | 11,69 | pior |
| kosarak | 0.00085 | 9.603,98 | 5.594,31 | 1,72× | -4.009,67 | melhor |
| kosarak | 0.0009 | 991,34 | 1.008,42 | 0,98× | 17,08 | pior |
| kosarak | 0.001 | 561,65 | 575,11 | 0,98× | 13,46 | pior |
| kosarak | 0.002 | 62,74 | 66,85 | 0,94× | 4,11 | pior |
| mushroom | 0.01 | 7.005,49 | 5.754,34 | 1,22× | -1.251,15 | melhor |
| mushroom | 0.02 | 1.211,55 | 1.027,94 | 1,18× | -183,61 | melhor |
| mushroom | 0.03 | 465,54 | 301,90 | 1,54× | -163,64 | melhor |
| mushroom | 0.05 | 282,60 | 193,89 | 1,46× | -88,71 | melhor |
| retail | 3e-05 | 6.025,62 | 3.368,39 | 1,79× | -2.657,23 | melhor |
| retail | 5e-05 | 430,23 | 444,31 | 0,97× | 14,08 | pior |
| retail | 0.0001 | 45,66 | 45,63 | 1,00× | -0,03 | ruído |
| retail | 0.0002 | 15,30 | 12,79 | 1,20× | -2,51 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,19× (mín. 0,94×, máx. 1,79×); soma 49.501,9 → 33.504,3 ms; 11 melhores, 10 piores, 3 dentro do ruído.

