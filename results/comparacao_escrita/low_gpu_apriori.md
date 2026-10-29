Comparação `results/low_support/raw.csv` (gpu_apriori) → `results/tmp/write_low/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.533,64 | 818,66 | 1,87× | -714,98 | melhor |
| T10I4D100K | 5e-05 | 376,94 | 190,55 | 1,98× | -186,38 | melhor |
| T10I4D100K | 0.0001 | 52,81 | 26,82 | 1,97× | -26,00 | melhor |
| T10I4D100K | 0.0002 | 13,81 | 12,09 | 1,14× | -1,73 | ruído |
| accidents | 0.1 | 3.996,69 | 1.822,35 | 2,19× | -2.174,34 | melhor |
| accidents | 0.15 | 891,50 | 423,80 | 2,10× | -467,70 | melhor |
| accidents | 0.2 | 249,83 | 98,97 | 2,52× | -150,87 | melhor |
| accidents | 0.3 | 31,61 | 18,56 | 1,70× | -13,05 | melhor |
| chess | 0.35 | 6.289,11 | 3.129,05 | 2,01× | -3.160,07 | melhor |
| chess | 0.4 | 2.367,28 | 1.137,18 | 2,08× | -1.230,10 | melhor |
| chess | 0.45 | 946,42 | 458,16 | 2,07× | -488,27 | melhor |
| chess | 0.5 | 387,38 | 173,98 | 2,23× | -213,40 | melhor |
| kosarak | 0.00085 | 2.772,54 | 1.336,16 | 2,08× | -1.436,39 | melhor |
| kosarak | 0.0009 | 582,17 | 276,28 | 2,11× | -305,89 | melhor |
| kosarak | 0.001 | 208,91 | 89,04 | 2,35× | -119,88 | melhor |
| kosarak | 0.002 | 7,29 | 7,72 | 0,95× | 0,42 | ruído |
| mushroom | 0.01 | 41.700,45 | 20.423,85 | 2,04× | -21.276,60 | melhor |
| mushroom | 0.02 | 9.145,43 | 4.519,32 | 2,02× | -4.626,11 | melhor |
| mushroom | 0.03 | 3.805,96 | 1.884,28 | 2,02× | -1.921,69 | melhor |
| mushroom | 0.05 | 1.322,34 | 649,27 | 2,04× | -673,07 | melhor |
| retail | 3e-05 | 7.050,85 | 3.573,53 | 1,97× | -3.477,32 | melhor |
| retail | 5e-05 | 332,88 | 179,06 | 1,86× | -153,82 | melhor |
| retail | 0.0001 | 30,98 | 18,28 | 1,69× | -12,70 | melhor |
| retail | 0.0002 | 7,37 | 8,17 | 0,90× | 0,81 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,86× (mín. 0,90×, máx. 2,52×); soma 84.104,2 → 41.275,1 ms; 21 melhores, 0 piores, 3 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 11.866,97 | 10.926,61 | 1,09× | -940,36 | melhor |
| T10I4D100K | 5e-05 | 2.948,79 | 2.732,23 | 1,08× | -216,56 | melhor |
| T10I4D100K | 0.0001 | 800,60 | 772,52 | 1,04× | -28,08 | melhor |
| T10I4D100K | 0.0002 | 290,74 | 288,44 | 1,01× | -2,30 | ruído |
| accidents | 0.1 | 12.484,07 | 10.351,30 | 1,21× | -2.132,77 | melhor |
| accidents | 0.15 | 2.057,76 | 1.601,22 | 1,29× | -456,54 | melhor |
| accidents | 0.2 | 635,24 | 489,31 | 1,30× | -145,93 | melhor |
| accidents | 0.3 | 160,31 | 149,25 | 1,07× | -11,06 | melhor |
| chess | 0.35 | 18.924,33 | 15.874,59 | 1,19× | -3.049,74 | melhor |
| chess | 0.4 | 5.954,32 | 4.780,77 | 1,25× | -1.173,55 | melhor |
| chess | 0.45 | 1.926,27 | 1.449,64 | 1,33× | -476,63 | melhor |
| chess | 0.5 | 754,68 | 545,71 | 1,38× | -208,97 | melhor |
| kosarak | 0.00085 | 6.508,86 | 5.091,45 | 1,28× | -1.417,41 | melhor |
| kosarak | 0.0009 | 1.572,68 | 1.265,62 | 1,24× | -307,07 | melhor |
| kosarak | 0.001 | 781,71 | 659,52 | 1,19× | -122,19 | melhor |
| kosarak | 0.002 | 156,29 | 156,00 | 1,00× | -0,29 | ruído |
| mushroom | 0.01 | 134.898,20 | 113.854,85 | 1,18× | -21.043,35 | melhor |
| mushroom | 0.02 | 27.570,81 | 23.010,46 | 1,20× | -4.560,35 | melhor |
| mushroom | 0.03 | 9.984,48 | 8.141,18 | 1,23× | -1.843,30 | melhor |
| mushroom | 0.05 | 2.602,58 | 1.919,42 | 1,36× | -683,15 | melhor |
| retail | 3e-05 | 48.941,17 | 44.321,28 | 1,10× | -4.619,88 | melhor |
| retail | 5e-05 | 7.524,60 | 7.353,02 | 1,02× | -171,57 | melhor |
| retail | 0.0001 | 3.076,51 | 3.089,62 | 1,00× | 13,10 | ruído |
| retail | 0.0002 | 1.127,64 | 1.127,47 | 1,00× | -0,16 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,16× (mín. 1,00×, máx. 1,38×); soma 303.549,6 → 259.951,5 ms; 20 melhores, 0 piores, 4 dentro do ruído.

