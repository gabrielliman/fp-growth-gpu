Comparação `results/pre_read/low_support/raw.csv` (seq) → `results/low_support/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 9,31 | 3,84 | 2,42× | -5,46 | melhor |
| T10I4D100K | 5e-05 | 9,01 | 3,99 | 2,26× | -5,02 | melhor |
| T10I4D100K | 0.0001 | 9,17 | 3,90 | 2,35× | -5,27 | melhor |
| T10I4D100K | 0.0002 | 9,17 | 3,82 | 2,40× | -5,34 | melhor |
| accidents | 0.1 | 90,85 | 17,45 | 5,21× | -73,39 | melhor |
| accidents | 0.15 | 86,72 | 18,44 | 4,70× | -68,28 | melhor |
| accidents | 0.2 | 86,78 | 17,46 | 4,97× | -69,32 | melhor |
| accidents | 0.3 | 88,30 | 18,04 | 4,89× | -70,26 | melhor |
| chess | 0.35 | 1,02 | 0,90 | 1,14× | -0,12 | melhor |
| chess | 0.4 | 1,03 | 0,88 | 1,17× | -0,15 | melhor |
| chess | 0.45 | 1,01 | 0,90 | 1,12× | -0,11 | melhor |
| chess | 0.5 | 1,03 | 0,89 | 1,15× | -0,13 | melhor |
| kosarak | 0.00085 | 155,53 | 20,61 | 7,55× | -134,93 | melhor |
| kosarak | 0.0009 | 157,07 | 20,90 | 7,52× | -136,18 | melhor |
| kosarak | 0.001 | 156,53 | 20,37 | 7,68× | -136,16 | melhor |
| kosarak | 0.002 | 155,16 | 20,35 | 7,62× | -134,81 | melhor |
| mushroom | 0.01 | 1,31 | 1,06 | 1,25× | -0,26 | melhor |
| mushroom | 0.02 | 1,33 | 1,06 | 1,25× | -0,27 | melhor |
| mushroom | 0.03 | 1,33 | 1,06 | 1,26× | -0,28 | melhor |
| mushroom | 0.05 | 1,32 | 1,05 | 1,25× | -0,27 | melhor |
| retail | 3e-05 | 10,12 | 3,77 | 2,69× | -6,35 | melhor |
| retail | 5e-05 | 9,78 | 3,93 | 2,49× | -5,85 | melhor |
| retail | 0.0001 | 9,86 | 3,81 | 2,59× | -6,05 | melhor |
| retail | 0.0002 | 9,93 | 3,77 | 2,63× | -6,16 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,63× (mín. 1,12×, máx. 7,68×); soma 1.062,7 → 192,3 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.748,94 | 1.706,78 | 1,02× | -42,16 | ruído |
| T10I4D100K | 5e-05 | 852,81 | 835,32 | 1,02× | -17,49 | ruído |
| T10I4D100K | 0.0001 | 397,87 | 393,87 | 1,01× | -3,99 | ruído |
| T10I4D100K | 0.0002 | 251,10 | 248,85 | 1,01× | -2,25 | ruído |
| accidents | 0.1 | 5.524,96 | 5.497,39 | 1,01× | -27,57 | ruído |
| accidents | 0.15 | 2.083,60 | 2.069,83 | 1,01× | -13,77 | ruído |
| accidents | 0.2 | 1.012,81 | 999,97 | 1,01× | -12,84 | ruído |
| accidents | 0.3 | 331,34 | 318,86 | 1,04× | -12,47 | melhor |
| chess | 0.35 | 2.464,52 | 2.442,20 | 1,01× | -22,32 | ruído |
| chess | 0.4 | 1.146,08 | 1.164,03 | 0,98× | 17,95 | ruído |
| chess | 0.45 | 477,54 | 487,55 | 0,98× | 10,00 | ruído |
| chess | 0.5 | 238,23 | 234,35 | 1,02× | -3,88 | ruído |
| kosarak | 0.00085 | 6.077,10 | 6.059,07 | 1,00× | -18,03 | ruído |
| kosarak | 0.0009 | 2.294,38 | 2.304,53 | 1,00× | 10,15 | ruído |
| kosarak | 0.001 | 1.502,58 | 1.548,18 | 0,97× | 45,59 | ruído |
| kosarak | 0.002 | 617,56 | 622,14 | 0,99× | 4,57 | ruído |
| mushroom | 0.01 | 6.522,29 | 6.544,21 | 1,00× | 21,92 | ruído |
| mushroom | 0.02 | 1.742,12 | 1.753,76 | 0,99× | 11,63 | ruído |
| mushroom | 0.03 | 817,81 | 820,98 | 1,00× | 3,17 | ruído |
| mushroom | 0.05 | 265,94 | 260,44 | 1,02× | -5,50 | ruído |
| retail | 3e-05 | 3.232,39 | 3.222,30 | 1,00× | -10,09 | ruído |
| retail | 5e-05 | 573,04 | 568,24 | 1,01× | -4,80 | ruído |
| retail | 0.0001 | 246,43 | 245,14 | 1,01× | -1,29 | ruído |
| retail | 0.0002 | 155,63 | 154,20 | 1,01× | -1,43 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,04×); soma 40.577,1 → 40.502,2 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 3.116,47 | 3.082,08 | 1,01× | -34,39 | ruído |
| T10I4D100K | 5e-05 | 1.215,69 | 1.194,00 | 1,02× | -21,68 | ruído |
| T10I4D100K | 0.0001 | 458,62 | 449,87 | 1,02× | -8,75 | ruído |
| T10I4D100K | 0.0002 | 277,63 | 268,70 | 1,03× | -8,93 | melhor |
| accidents | 0.1 | 10.285,93 | 10.291,95 | 1,00× | 6,02 | ruído |
| accidents | 0.15 | 3.081,16 | 3.033,31 | 1,02× | -47,84 | melhor |
| accidents | 0.2 | 1.350,84 | 1.279,47 | 1,06× | -71,36 | melhor |
| accidents | 0.3 | 448,23 | 368,46 | 1,22× | -79,77 | melhor |
| chess | 0.35 | 7.335,81 | 7.500,15 | 0,98× | 164,34 | pior |
| chess | 0.4 | 3.060,25 | 3.193,78 | 0,96× | 133,53 | ruído |
| chess | 0.45 | 1.259,88 | 1.296,44 | 0,97× | 36,56 | pior |
| chess | 0.5 | 559,24 | 565,67 | 0,99× | 6,42 | ruído |
| kosarak | 0.00085 | 9.259,53 | 9.246,36 | 1,00× | -13,17 | ruído |
| kosarak | 0.0009 | 3.165,81 | 3.092,28 | 1,02× | -73,53 | melhor |
| kosarak | 0.001 | 1.936,47 | 1.830,18 | 1,06× | -106,30 | melhor |
| kosarak | 0.002 | 781,71 | 649,50 | 1,20× | -132,22 | melhor |
| mushroom | 0.01 | 47.994,88 | 38.359,86 | 1,25× | -9.635,03 | ruído |
| mushroom | 0.02 | 8.451,28 | 8.769,77 | 0,96× | 318,49 | pior |
| mushroom | 0.03 | 3.587,20 | 3.696,84 | 0,97× | 109,64 | pior |
| mushroom | 0.05 | 1.267,19 | 1.293,98 | 0,98× | 26,80 | pior |
| retail | 3e-05 | 13.579,72 | 13.784,05 | 0,99× | 204,33 | ruído |
| retail | 5e-05 | 1.025,06 | 1.017,89 | 1,01× | -7,17 | ruído |
| retail | 0.0001 | 290,96 | 283,01 | 1,03× | -7,95 | melhor |
| retail | 0.0002 | 174,43 | 165,83 | 1,05× | -8,60 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,03× (mín. 0,96×, máx. 1,25×); soma 123.964,0 → 114.713,4 ms; 9 melhores, 5 piores, 10 dentro do ruído.

