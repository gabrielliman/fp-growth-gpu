Comparação `results/low_support/raw.csv` (cpu_omp) → `results/tmp/write_low/raw.csv` (cpu_omp). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.374,28 | 624,44 | 2,20× | -749,83 | melhor |
| T10I4D100K | 5e-05 | 359,04 | 167,24 | 2,15× | -191,80 | melhor |
| T10I4D100K | 0.0001 | 54,69 | 27,18 | 2,01× | -27,51 | melhor |
| T10I4D100K | 0.0002 | 17,02 | 12,24 | 1,39× | -4,77 | melhor |
| accidents | 0.1 | 4.728,06 | 2.401,60 | 1,97× | -2.326,46 | melhor |
| accidents | 0.15 | 935,42 | 458,86 | 2,04× | -476,56 | melhor |
| accidents | 0.2 | 254,71 | 109,18 | 2,33× | -145,53 | melhor |
| accidents | 0.3 | 32,68 | 16,34 | 2,00× | -16,34 | melhor |
| chess | 0.35 | 5.033,01 | 2.002,91 | 2,51× | -3.030,10 | melhor |
| chess | 0.4 | 1.982,94 | 786,64 | 2,52× | -1.196,30 | melhor |
| chess | 0.45 | 808,20 | 333,69 | 2,42× | -474,51 | melhor |
| chess | 0.5 | 333,62 | 134,27 | 2,48× | -199,34 | melhor |
| kosarak | 0.00085 | 3.113,85 | 1.409,18 | 2,21× | -1.704,67 | melhor |
| kosarak | 0.0009 | 761,60 | 312,02 | 2,44× | -449,59 | melhor |
| kosarak | 0.001 | 269,97 | 106,41 | 2,54× | -163,56 | melhor |
| kosarak | 0.002 | 7,36 | 7,14 | 1,03× | -0,22 | ruído |
| mushroom | 0.01 | 31.446,25 | 11.154,94 | 2,82× | -20.291,31 | melhor |
| mushroom | 0.02 | 6.888,66 | 2.489,60 | 2,77× | -4.399,06 | melhor |
| mushroom | 0.03 | 2.843,05 | 1.023,80 | 2,78× | -1.819,25 | melhor |
| mushroom | 0.05 | 1.027,84 | 388,39 | 2,65× | -639,45 | melhor |
| retail | 3e-05 | 10.524,17 | 5.699,66 | 1,85× | -4.824,51 | melhor |
| retail | 5e-05 | 445,61 | 229,24 | 1,94× | -216,37 | melhor |
| retail | 0.0001 | 35,54 | 18,29 | 1,94× | -17,25 | melhor |
| retail | 0.0002 | 8,46 | 8,19 | 1,03× | -0,27 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 2,10× (mín. 1,03×, máx. 2,82×); soma 73.286,0 → 29.921,5 ms; 22 melhores, 0 piores, 2 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1.629,46 | 881,73 | 1,85× | -747,73 | melhor |
| T10I4D100K | 5e-05 | 503,18 | 319,50 | 1,57× | -183,68 | melhor |
| T10I4D100K | 0.0001 | 149,66 | 117,20 | 1,28× | -32,46 | melhor |
| T10I4D100K | 0.0002 | 105,44 | 87,90 | 1,20× | -17,54 | melhor |
| accidents | 0.1 | 5.935,30 | 3.623,97 | 1,64× | -2.311,33 | melhor |
| accidents | 0.15 | 1.533,30 | 1.054,78 | 1,45× | -478,52 | melhor |
| accidents | 0.2 | 607,07 | 458,70 | 1,32× | -148,36 | melhor |
| accidents | 0.3 | 183,25 | 155,84 | 1,18× | -27,41 | ruído |
| chess | 0.35 | 5.651,92 | 2.571,74 | 2,20× | -3.080,18 | melhor |
| chess | 0.4 | 2.254,95 | 1.061,00 | 2,13× | -1.193,96 | melhor |
| chess | 0.45 | 946,99 | 487,97 | 1,94× | -459,02 | melhor |
| chess | 0.5 | 422,01 | 202,11 | 2,09× | -219,91 | melhor |
| kosarak | 0.00085 | 4.625,59 | 2.908,52 | 1,59× | -1.717,07 | melhor |
| kosarak | 0.0009 | 1.331,82 | 883,36 | 1,51× | -448,46 | melhor |
| kosarak | 0.001 | 722,61 | 550,36 | 1,31× | -172,25 | melhor |
| kosarak | 0.002 | 250,23 | 250,09 | 1,00× | -0,14 | ruído |
| mushroom | 0.01 | 33.789,54 | 13.521,51 | 2,50× | -20.268,03 | melhor |
| mushroom | 0.02 | 7.534,63 | 3.144,56 | 2,40× | -4.390,07 | melhor |
| mushroom | 0.03 | 3.155,76 | 1.331,64 | 2,37× | -1.824,12 | melhor |
| mushroom | 0.05 | 1.172,71 | 519,61 | 2,26× | -653,09 | melhor |
| retail | 3e-05 | 11.413,15 | 6.595,87 | 1,73× | -4.817,29 | melhor |
| retail | 5e-05 | 607,74 | 384,39 | 1,58× | -223,34 | melhor |
| retail | 0.0001 | 115,35 | 98,61 | 1,17× | -16,74 | melhor |
| retail | 0.0002 | 81,35 | 76,41 | 1,06× | -4,94 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,62× (mín. 1,00×, máx. 2,50×); soma 84.723,0 → 41.287,4 ms; 21 melhores, 0 piores, 3 dentro do ruído.

