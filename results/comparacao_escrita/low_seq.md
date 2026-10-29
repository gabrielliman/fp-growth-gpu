Comparação `results/low_support/raw.csv` (seq) → `results/tmp/write_low/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.370,40 | 625,27 | 2,19× | -745,14 | melhor |
| T10I4D100K | 5e-05 | 355,84 | 161,38 | 2,20× | -194,46 | melhor |
| T10I4D100K | 0.0001 | 52,02 | 25,12 | 2,07× | -26,90 | melhor |
| T10I4D100K | 0.0002 | 15,83 | 12,33 | 1,28× | -3,50 | melhor |
| accidents | 0.1 | 4.763,19 | 2.454,19 | 1,94× | -2.308,99 | melhor |
| accidents | 0.15 | 940,14 | 463,71 | 2,03× | -476,43 | melhor |
| accidents | 0.2 | 254,04 | 105,88 | 2,40× | -148,16 | melhor |
| accidents | 0.3 | 31,71 | 17,54 | 1,81× | -14,17 | melhor |
| chess | 0.35 | 5.061,04 | 2.074,02 | 2,44× | -2.987,02 | melhor |
| chess | 0.4 | 1.997,25 | 799,18 | 2,50× | -1.198,07 | melhor |
| chess | 0.45 | 808,40 | 333,74 | 2,42× | -474,66 | melhor |
| chess | 0.5 | 330,22 | 132,83 | 2,49× | -197,38 | melhor |
| kosarak | 0.00085 | 3.172,58 | 1.425,93 | 2,22× | -1.746,65 | melhor |
| kosarak | 0.0009 | 744,50 | 307,44 | 2,42× | -437,06 | melhor |
| kosarak | 0.001 | 267,20 | 101,87 | 2,62× | -165,33 | melhor |
| kosarak | 0.002 | 6,66 | 7,05 | 0,94× | 0,39 | ruído |
| mushroom | 0.01 | 31.799,64 | 11.359,30 | 2,80× | -20.440,34 | melhor |
| mushroom | 0.02 | 7.014,97 | 2.547,49 | 2,75× | -4.467,47 | melhor |
| mushroom | 0.03 | 2.876,57 | 1.067,59 | 2,69× | -1.808,98 | melhor |
| mushroom | 0.05 | 1.033,25 | 384,50 | 2,69× | -648,75 | melhor |
| retail | 3e-05 | 10.565,37 | 5.833,94 | 1,81× | -4.731,43 | melhor |
| retail | 5e-05 | 445,37 | 232,53 | 1,92× | -212,84 | melhor |
| retail | 0.0001 | 33,43 | 18,02 | 1,85× | -15,41 | melhor |
| retail | 0.0002 | 7,76 | 8,78 | 0,88× | 1,02 | pior |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,06× (mín. 0,88×, máx. 2,80×); soma 73.947,4 → 30.499,7 ms; 22 melhores, 1 piores, 1 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 3.082,08 | 2.357,71 | 1,31× | -724,37 | melhor |
| T10I4D100K | 5e-05 | 1.194,00 | 1.006,44 | 1,19× | -187,56 | melhor |
| T10I4D100K | 0.0001 | 449,87 | 423,24 | 1,06× | -26,63 | melhor |
| T10I4D100K | 0.0002 | 268,70 | 269,74 | 1,00× | 1,04 | ruído |
| accidents | 0.1 | 10.291,95 | 8.016,72 | 1,28× | -2.275,23 | melhor |
| accidents | 0.15 | 3.033,31 | 2.581,24 | 1,18× | -452,07 | melhor |
| accidents | 0.2 | 1.279,47 | 1.129,71 | 1,13× | -149,76 | melhor |
| accidents | 0.3 | 368,46 | 353,97 | 1,04× | -14,49 | melhor |
| chess | 0.35 | 7.500,15 | 4.561,25 | 1,64× | -2.938,90 | melhor |
| chess | 0.4 | 3.193,78 | 1.968,83 | 1,62× | -1.224,95 | melhor |
| chess | 0.45 | 1.296,44 | 817,67 | 1,59× | -478,77 | melhor |
| chess | 0.5 | 565,67 | 373,92 | 1,51× | -191,75 | melhor |
| kosarak | 0.00085 | 9.246,36 | 7.581,74 | 1,22× | -1.664,62 | melhor |
| kosarak | 0.0009 | 3.092,28 | 2.644,82 | 1,17× | -447,46 | melhor |
| kosarak | 0.001 | 1.830,18 | 1.660,18 | 1,10× | -170,00 | melhor |
| kosarak | 0.002 | 649,50 | 646,92 | 1,00× | -2,58 | ruído |
| mushroom | 0.01 | 38.359,86 | 17.862,60 | 2,15× | -20.497,26 | melhor |
| mushroom | 0.02 | 8.769,77 | 4.306,37 | 2,04× | -4.463,40 | melhor |
| mushroom | 0.03 | 3.696,84 | 1.886,82 | 1,96× | -1.810,02 | melhor |
| mushroom | 0.05 | 1.293,98 | 646,50 | 2,00× | -647,49 | melhor |
| retail | 3e-05 | 13.784,05 | 9.108,32 | 1,51× | -4.675,73 | melhor |
| retail | 5e-05 | 1.017,89 | 808,74 | 1,26× | -209,16 | melhor |
| retail | 0.0001 | 283,01 | 269,89 | 1,05× | -13,12 | melhor |
| retail | 0.0002 | 165,83 | 169,14 | 0,98× | 3,31 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,33× (mín. 0,98×, máx. 2,15×); soma 114.713,4 → 71.452,5 ms; 21 melhores, 0 piores, 3 dentro do ruído.

