Comparação `results/pre_read/low_support/raw.csv` (gpu_apriori) → `results/low_support/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 8,44 | 7,54 | 1,12× | -0,91 | ruído |
| T10I4D100K | 5e-05 | 8,05 | 4,29 | 1,88× | -3,77 | melhor |
| T10I4D100K | 0.0001 | 8,17 | 5,91 | 1,38× | -2,26 | ruído |
| T10I4D100K | 0.0002 | 8,37 | 5,78 | 1,45× | -2,59 | melhor |
| accidents | 0.1 | 81,36 | 17,09 | 4,76× | -64,27 | melhor |
| accidents | 0.15 | 79,86 | 17,34 | 4,60× | -62,52 | melhor |
| accidents | 0.2 | 81,41 | 16,96 | 4,80× | -64,45 | melhor |
| accidents | 0.3 | 80,20 | 17,15 | 4,68× | -63,05 | melhor |
| chess | 0.35 | 0,93 | 0,77 | 1,20× | -0,15 | ruído |
| chess | 0.4 | 0,89 | 0,80 | 1,11× | -0,09 | melhor |
| chess | 0.45 | 0,89 | 0,79 | 1,13× | -0,10 | melhor |
| chess | 0.5 | 0,88 | 0,80 | 1,10× | -0,08 | melhor |
| kosarak | 0.00085 | 148,55 | 20,07 | 7,40× | -128,48 | melhor |
| kosarak | 0.0009 | 148,44 | 20,03 | 7,41× | -128,41 | melhor |
| kosarak | 0.001 | 148,39 | 20,05 | 7,40× | -128,33 | melhor |
| kosarak | 0.002 | 150,23 | 20,00 | 7,51× | -130,23 | melhor |
| mushroom | 0.01 | 1,17 | 0,98 | 1,19× | -0,18 | melhor |
| mushroom | 0.02 | 1,14 | 0,97 | 1,18× | -0,17 | melhor |
| mushroom | 0.03 | 1,18 | 1,00 | 1,17× | -0,17 | melhor |
| mushroom | 0.05 | 1,17 | 1,00 | 1,17× | -0,17 | melhor |
| retail | 3e-05 | 8,91 | 4,75 | 1,88× | -4,16 | melhor |
| retail | 5e-05 | 9,02 | 6,15 | 1,47× | -2,87 | ruído |
| retail | 0.0001 | 9,11 | 4,15 | 2,19× | -4,96 | melhor |
| retail | 0.0002 | 8,87 | 4,07 | 2,18× | -4,80 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,24× (mín. 1,10×, máx. 7,51×); soma 995,6 → 198,5 ms; 19 melhores, 0 piores, 5 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 10.346,68 | 10.297,74 | 1,00× | -48,94 | ruído |
| T10I4D100K | 5e-05 | 2.558,52 | 2.542,10 | 1,01× | -16,41 | ruído |
| T10I4D100K | 0.0001 | 734,40 | 732,01 | 1,00× | -2,40 | ruído |
| T10I4D100K | 0.0002 | 269,16 | 266,81 | 1,01× | -2,35 | ruído |
| accidents | 0.1 | 8.470,86 | 8.464,11 | 1,00× | -6,75 | ruído |
| accidents | 0.15 | 1.158,79 | 1.146,57 | 1,01× | -12,22 | ruído |
| accidents | 0.2 | 379,46 | 367,06 | 1,03× | -12,40 | melhor |
| accidents | 0.3 | 121,77 | 111,35 | 1,09× | -10,42 | melhor |
| chess | 0.35 | 12.586,86 | 12.631,91 | 1,00× | 45,05 | ruído |
| chess | 0.4 | 3.565,68 | 3.578,24 | 1,00× | 12,57 | ruído |
| chess | 0.45 | 968,10 | 976,61 | 0,99× | 8,51 | ruído |
| chess | 0.5 | 366,35 | 368,32 | 0,99× | 1,97 | ruído |
| kosarak | 0.00085 | 3.687,25 | 3.692,57 | 1,00× | 5,33 | ruído |
| kosarak | 0.0009 | 939,21 | 948,12 | 0,99× | 8,91 | ruído |
| kosarak | 0.001 | 529,16 | 532,66 | 0,99× | 3,50 | ruído |
| kosarak | 0.002 | 121,17 | 121,53 | 1,00× | 0,36 | ruído |
| mushroom | 0.01 | 93.064,76 | 93.116,45 | 1,00× | 51,69 | ruído |
| mushroom | 0.02 | 18.428,54 | 18.402,29 | 1,00× | -26,24 | ruído |
| mushroom | 0.03 | 6.196,87 | 6.167,95 | 1,00× | -28,92 | ruído |
| mushroom | 0.05 | 1.273,28 | 1.276,16 | 1,00× | 2,88 | ruído |
| retail | 3e-05 | 41.763,03 | 41.797,53 | 1,00× | 34,50 | ruído |
| retail | 5e-05 | 7.124,94 | 7.123,57 | 1,00× | -1,38 | ruído |
| retail | 0.0001 | 3.020,65 | 3.001,92 | 1,01× | -18,73 | ruído |
| retail | 0.0002 | 1.086,63 | 1.090,01 | 1,00× | 3,38 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,09×); soma 218.762,1 → 218.753,6 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 11.934,77 | 11.866,97 | 1,01× | -67,80 | ruído |
| T10I4D100K | 5e-05 | 2.970,17 | 2.948,79 | 1,01× | -21,38 | ruído |
| T10I4D100K | 0.0001 | 808,87 | 800,60 | 1,01× | -8,27 | ruído |
| T10I4D100K | 0.0002 | 296,42 | 290,74 | 1,02× | -5,68 | melhor |
| accidents | 0.1 | 12.603,28 | 12.484,07 | 1,01× | -119,21 | melhor |
| accidents | 0.15 | 2.134,40 | 2.057,76 | 1,04× | -76,64 | melhor |
| accidents | 0.2 | 711,59 | 635,24 | 1,12× | -76,35 | melhor |
| accidents | 0.3 | 234,87 | 160,31 | 1,47× | -74,56 | melhor |
| chess | 0.35 | 18.972,12 | 18.924,33 | 1,00× | -47,79 | ruído |
| chess | 0.4 | 5.950,30 | 5.954,32 | 1,00× | 4,02 | ruído |
| chess | 0.45 | 1.928,20 | 1.926,27 | 1,00× | -1,93 | ruído |
| chess | 0.5 | 760,39 | 754,68 | 1,01× | -5,71 | ruído |
| kosarak | 0.00085 | 6.724,73 | 6.508,86 | 1,03× | -215,87 | melhor |
| kosarak | 0.0009 | 1.697,21 | 1.572,68 | 1,08× | -124,52 | melhor |
| kosarak | 0.001 | 908,71 | 781,71 | 1,16× | -127,00 | melhor |
| kosarak | 0.002 | 285,47 | 156,29 | 1,83× | -129,18 | melhor |
| mushroom | 0.01 | 145.764,89 | 134.898,20 | 1,08× | -10.866,69 | melhor |
| mushroom | 0.02 | 27.676,79 | 27.570,81 | 1,00× | -105,97 | ruído |
| mushroom | 0.03 | 10.085,52 | 9.984,48 | 1,01× | -101,04 | ruído |
| mushroom | 0.05 | 2.635,46 | 2.602,58 | 1,01× | -32,88 | ruído |
| retail | 3e-05 | 49.104,23 | 48.941,17 | 1,00× | -163,06 | ruído |
| retail | 5e-05 | 7.519,00 | 7.524,60 | 1,00× | 5,59 | ruído |
| retail | 0.0001 | 3.099,56 | 3.076,51 | 1,01× | -23,05 | ruído |
| retail | 0.0002 | 1.125,03 | 1.127,64 | 1,00× | 2,61 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,07× (mín. 1,00×, máx. 1,83×); soma 315.932,0 → 303.549,6 ms; 10 melhores, 0 piores, 14 dentro do ruído.

