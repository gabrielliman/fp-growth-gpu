Comparação `results/tmp/read_low/raw.csv` (cpu_omp) → `results/tmp/any_low/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.374,28 | 146,83 | 9,36× | -1.227,45 | melhor |
| T10I4D100K | 5e-05 | 359,04 | 44,73 | 8,03× | -314,31 | melhor |
| T10I4D100K | 0.0001 | 54,69 | 10,37 | 5,27× | -44,31 | melhor |
| T10I4D100K | 0.0002 | 17,02 | 4,02 | 4,23× | -13,00 | melhor |
| accidents | 0.1 | 4.728,06 | 374,75 | 12,62× | -4.353,31 | melhor |
| accidents | 0.15 | 935,42 | 88,60 | 10,56× | -846,83 | melhor |
| accidents | 0.2 | 254,71 | 30,44 | 8,37× | -224,27 | melhor |
| accidents | 0.3 | 32,68 | 6,77 | 4,83× | -25,91 | melhor |
| chess | 0.35 | 5.033,01 | 530,64 | 9,48× | -4.502,37 | melhor |
| chess | 0.4 | 1.982,94 | 219,05 | 9,05× | -1.763,89 | melhor |
| chess | 0.45 | 808,20 | 95,16 | 8,49× | -713,04 | melhor |
| chess | 0.5 | 333,62 | 42,49 | 7,85× | -291,13 | melhor |
| kosarak | 0.00085 | 3.113,85 | 318,13 | 9,79× | -2.795,73 | melhor |
| kosarak | 0.0009 | 761,60 | 76,93 | 9,90× | -684,67 | melhor |
| kosarak | 0.001 | 269,97 | 30,40 | 8,88× | -239,57 | melhor |
| kosarak | 0.002 | 7,36 | 1,57 | 4,69× | -5,79 | melhor |
| mushroom | 0.01 | 31.446,25 | 3.257,05 | 9,65× | -28.189,20 | melhor |
| mushroom | 0.02 | 6.888,66 | 777,89 | 8,86× | -6.110,77 | melhor |
| mushroom | 0.03 | 2.843,05 | 340,82 | 8,34× | -2.502,23 | melhor |
| mushroom | 0.05 | 1.027,84 | 128,84 | 7,98× | -899,00 | melhor |
| retail | 3e-05 | 10.524,17 | 915,89 | 11,49× | -9.608,27 | melhor |
| retail | 5e-05 | 445,61 | 49,28 | 9,04× | -396,33 | melhor |
| retail | 0.0001 | 35,54 | 7,30 | 4,87× | -28,23 | melhor |
| retail | 0.0002 | 8,46 | 1,77 | 4,79× | -6,69 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 7,84× (mín. 4,23×, máx. 12,62×); soma 73.286,0 → 7.499,7 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.629,46 | 403,80 | 4,04× | -1.225,66 | melhor |
| T10I4D100K | 5e-05 | 503,18 | 189,40 | 2,66× | -313,78 | melhor |
| T10I4D100K | 0.0001 | 149,66 | 100,03 | 1,50× | -49,63 | melhor |
| T10I4D100K | 0.0002 | 105,44 | 85,12 | 1,24× | -20,32 | melhor |
| accidents | 0.1 | 5.935,30 | 1.591,89 | 3,73× | -4.343,41 | melhor |
| accidents | 0.15 | 1.533,30 | 665,17 | 2,31× | -868,13 | melhor |
| accidents | 0.2 | 607,07 | 368,75 | 1,65× | -238,31 | melhor |
| accidents | 0.3 | 183,25 | 152,10 | 1,20× | -31,15 | melhor |
| chess | 0.35 | 5.651,92 | 1.129,32 | 5,00× | -4.522,61 | melhor |
| chess | 0.4 | 2.254,95 | 477,92 | 4,72× | -1.777,03 | melhor |
| chess | 0.45 | 946,99 | 251,74 | 3,76× | -695,25 | melhor |
| chess | 0.5 | 422,01 | 114,60 | 3,68× | -307,41 | melhor |
| kosarak | 0.00085 | 4.625,59 | 1.834,45 | 2,52× | -2.791,15 | melhor |
| kosarak | 0.0009 | 1.331,82 | 649,23 | 2,05× | -682,59 | melhor |
| kosarak | 0.001 | 722,61 | 475,21 | 1,52× | -247,40 | melhor |
| kosarak | 0.002 | 250,23 | 243,89 | 1,03× | -6,34 | ruído |
| mushroom | 0.01 | 33.789,54 | 5.627,41 | 6,00× | -28.162,13 | melhor |
| mushroom | 0.02 | 7.534,63 | 1.417,24 | 5,32× | -6.117,39 | melhor |
| mushroom | 0.03 | 3.155,76 | 638,88 | 4,94× | -2.516,88 | melhor |
| mushroom | 0.05 | 1.172,71 | 264,18 | 4,44× | -908,52 | melhor |
| retail | 3e-05 | 11.413,15 | 1.823,36 | 6,26× | -9.589,79 | melhor |
| retail | 5e-05 | 607,74 | 207,54 | 2,93× | -400,19 | melhor |
| retail | 0.0001 | 115,35 | 91,30 | 1,26× | -24,05 | melhor |
| retail | 0.0002 | 81,35 | 77,40 | 1,05× | -3,95 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 2,66× (mín. 1,03×, máx. 6,26×); soma 84.723,0 → 18.879,9 ms; 22 melhores, 0 piores, 2 dentro do ruído.

