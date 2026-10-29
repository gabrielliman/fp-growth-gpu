Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/write_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 756,13 | 21,11 | 35,82× | -735,02 | melhor |
| T10I4D100K | 5e-05 | 201,46 | 7,42 | 27,14× | -194,04 | melhor |
| T10I4D100K | 0.0001 | 37,24 | 2,90 | 12,85× | -34,35 | melhor |
| T10I4D100K | 0.0002 | 11,89 | 2,14 | 5,57× | -9,76 | melhor |
| accidents | 0.1 | 3.210,70 | 58,09 | 55,27× | -3.152,61 | melhor |
| accidents | 0.15 | 634,89 | 15,01 | 42,30× | -619,89 | melhor |
| accidents | 0.2 | 181,21 | 5,63 | 32,21× | -175,58 | melhor |
| accidents | 0.3 | 24,37 | 2,38 | 10,22× | -21,98 | melhor |
| chess | 0.35 | 3.935,12 | 79,81 | 49,31× | -3.855,32 | melhor |
| chess | 0.4 | 1.550,99 | 34,32 | 45,19× | -1.516,67 | melhor |
| chess | 0.45 | 618,98 | 15,14 | 40,89× | -603,84 | melhor |
| chess | 0.5 | 255,41 | 7,37 | 34,64× | -248,03 | melhor |
| kosarak | 0.00085 | 2.484,45 | 47,91 | 51,86× | -2.436,54 | melhor |
| kosarak | 0.0009 | 535,26 | 12,62 | 42,40× | -522,63 | melhor |
| kosarak | 0.001 | 193,80 | 6,08 | 31,88× | -187,72 | melhor |
| kosarak | 0.002 | 6,99 | 1,86 | 3,76× | -5,13 | melhor |
| mushroom | 0.01 | 26.625,68 | 467,89 | 56,91× | -26.157,79 | melhor |
| mushroom | 0.02 | 5.530,19 | 118,12 | 46,82× | -5.412,07 | melhor |
| mushroom | 0.03 | 2.275,71 | 51,94 | 43,81× | -2.223,77 | melhor |
| mushroom | 0.05 | 821,03 | 19,93 | 41,21× | -801,10 | melhor |
| retail | 3e-05 | 6.100,60 | 127,48 | 47,85× | -5.973,11 | melhor |
| retail | 5e-05 | 271,13 | 8,05 | 33,67× | -263,08 | melhor |
| retail | 0.0001 | 23,23 | 2,37 | 9,79× | -20,85 | melhor |
| retail | 0.0002 | 6,05 | 1,88 | 3,21× | -4,17 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 26,19× (mín. 3,21×, máx. 56,91×); soma 56.292,5 → 1.117,4 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 71,97 | 23,18 | 3,10× | -48,79 | melhor |
| T10I4D100K | 5e-05 | 20,71 | 7,03 | 2,94× | -13,68 | melhor |
| T10I4D100K | 0.0001 | 4,08 | 4,60 | 0,89× | 0,52 | pior |
| T10I4D100K | 0.0002 | 1,22 | 2,21 | 0,55× | 0,99 | pior |
| accidents | 0.1 | 427,64 | 75,61 | 5,66× | -352,03 | melhor |
| accidents | 0.15 | 46,16 | 14,66 | 3,15× | -31,49 | melhor |
| accidents | 0.2 | 15,67 | 14,59 | 1,07× | -1,08 | melhor |
| accidents | 0.3 | 2,57 | 3,15 | 0,82× | 0,57 | pior |
| chess | 0.35 | 309,83 | 96,90 | 3,20× | -212,93 | melhor |
| chess | 0.4 | 127,37 | 37,78 | 3,37× | -89,59 | melhor |
| chess | 0.45 | 52,08 | 15,60 | 3,34× | -36,48 | melhor |
| chess | 0.5 | 22,12 | 6,94 | 3,19× | -15,18 | melhor |
| kosarak | 0.00085 | 123,62 | 57,40 | 2,15× | -66,23 | melhor |
| kosarak | 0.0009 | 30,83 | 13,09 | 2,35× | -17,73 | melhor |
| kosarak | 0.001 | 13,16 | 15,19 | 0,87× | 2,03 | pior |
| kosarak | 0.002 | 0,65 | 1,42 | 0,46× | 0,77 | pior |
| mushroom | 0.01 | 3.336,97 | 597,44 | 5,59× | -2.739,54 | melhor |
| mushroom | 0.02 | 436,48 | 133,24 | 3,28× | -303,24 | melhor |
| mushroom | 0.03 | 188,79 | 57,23 | 3,30× | -131,56 | melhor |
| mushroom | 0.05 | 69,62 | 20,25 | 3,44× | -49,37 | melhor |
| retail | 3e-05 | 359,31 | 161,93 | 2,22× | -197,37 | melhor |
| retail | 5e-05 | 19,58 | 8,34 | 2,35× | -11,24 | melhor |
| retail | 0.0001 | 2,59 | 3,51 | 0,74× | 0,92 | pior |
| retail | 0.0002 | 0,52 | 0,83 | 0,63× | 0,31 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,94× (mín. 0,46×, máx. 5,66×); soma 5.683,5 → 1.372,1 ms; 17 melhores, 7 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 970,68 | 187,04 | 5,19× | -783,64 | melhor |
| T10I4D100K | 5e-05 | 260,94 | 54,58 | 4,78× | -206,36 | melhor |
| T10I4D100K | 0.0001 | 61,36 | 27,70 | 2,21× | -33,65 | melhor |
| T10I4D100K | 0.0002 | 27,74 | 19,08 | 1,45× | -8,66 | melhor |
| accidents | 0.1 | 4.511,47 | 1.015,75 | 4,44× | -3.495,72 | melhor |
| accidents | 0.15 | 928,53 | 262,60 | 3,54× | -665,94 | melhor |
| accidents | 0.2 | 370,40 | 183,20 | 2,02× | -187,20 | melhor |
| accidents | 0.3 | 106,63 | 81,79 | 1,30× | -24,85 | melhor |
| chess | 0.35 | 4.531,40 | 452,70 | 10,01× | -4.078,70 | melhor |
| chess | 0.4 | 1.810,78 | 200,81 | 9,02× | -1.609,98 | melhor |
| chess | 0.45 | 709,45 | 67,32 | 10,54× | -642,13 | melhor |
| chess | 0.5 | 298,77 | 34,09 | 8,76× | -264,68 | melhor |
| kosarak | 0.00085 | 2.925,08 | 424,37 | 6,89× | -2.500,71 | melhor |
| kosarak | 0.0009 | 645,12 | 103,87 | 6,21× | -541,25 | melhor |
| kosarak | 0.001 | 265,37 | 79,24 | 3,35× | -186,13 | melhor |
| kosarak | 0.002 | 52,32 | 47,79 | 1,09× | -4,53 | melhor |
| mushroom | 0.01 | 30.202,64 | 1.296,39 | 23,30× | -28.906,25 | melhor |
| mushroom | 0.02 | 6.016,01 | 297,43 | 20,23× | -5.718,58 | melhor |
| mushroom | 0.03 | 2.500,08 | 143,79 | 17,39× | -2.356,29 | melhor |
| mushroom | 0.05 | 919,36 | 67,47 | 13,63× | -851,89 | melhor |
| retail | 3e-05 | 6.885,03 | 718,42 | 9,58× | -6.166,62 | melhor |
| retail | 5e-05 | 329,06 | 54,00 | 6,09× | -275,06 | melhor |
| retail | 0.0001 | 44,94 | 24,30 | 1,85× | -20,64 | melhor |
| retail | 0.0002 | 21,07 | 17,69 | 1,19× | -3,38 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 5,01× (mín. 1,09×, máx. 23,30×); soma 65.394,2 → 5.861,4 ms; 23 melhores, 0 piores, 1 dentro do ruído.

