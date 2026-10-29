Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/pin_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 5,92 | 5,49 | 1,08× | -0,43 | ruído |
| T10I4D100K | 5e-05 | 6,91 | 5,73 | 1,20× | -1,18 | ruído |
| T10I4D100K | 0.0001 | 6,15 | 5,56 | 1,11× | -0,59 | ruído |
| T10I4D100K | 0.0002 | 6,12 | 5,58 | 1,10× | -0,54 | ruído |
| accidents | 0.1 | 18,51 | 17,21 | 1,08× | -1,31 | ruído |
| accidents | 0.15 | 18,11 | 17,66 | 1,03× | -0,45 | ruído |
| accidents | 0.2 | 18,03 | 17,11 | 1,05× | -0,92 | ruído |
| accidents | 0.3 | 18,72 | 18,03 | 1,04× | -0,68 | ruído |
| chess | 0.35 | 0,80 | 0,75 | 1,06× | -0,04 | ruído |
| chess | 0.4 | 0,79 | 0,74 | 1,07× | -0,05 | melhor |
| chess | 0.45 | 0,79 | 0,73 | 1,08× | -0,06 | melhor |
| chess | 0.5 | 0,79 | 0,74 | 1,07× | -0,05 | melhor |
| kosarak | 0.00085 | 21,00 | 21,36 | 0,98× | 0,36 | ruído |
| kosarak | 0.0009 | 21,39 | 19,82 | 1,08× | -1,58 | melhor |
| kosarak | 0.001 | 21,10 | 20,48 | 1,03× | -0,62 | ruído |
| kosarak | 0.002 | 21,44 | 20,16 | 1,06× | -1,29 | ruído |
| mushroom | 0.01 | 0,99 | 0,97 | 1,02× | -0,02 | ruído |
| mushroom | 0.02 | 1,00 | 0,97 | 1,03× | -0,03 | ruído |
| mushroom | 0.03 | 0,98 | 0,97 | 1,01× | -0,01 | ruído |
| mushroom | 0.05 | 0,98 | 0,95 | 1,03× | -0,03 | ruído |
| retail | 3e-05 | 4,66 | 4,27 | 1,09× | -0,40 | ruído |
| retail | 5e-05 | 6,76 | 5,79 | 1,17× | -0,97 | ruído |
| retail | 0.0001 | 5,02 | 5,66 | 0,89× | 0,64 | pior |
| retail | 0.0002 | 7,11 | 3,78 | 1,88× | -3,32 | melhor |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,08× (mín. 0,89×, máx. 1,88×); soma 214,1 → 200,5 ms; 5 melhores, 1 piores, 18 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 23,18 | 13,47 | 1,72× | -9,71 | melhor |
| T10I4D100K | 5e-05 | 7,03 | 3,83 | 1,83× | -3,20 | melhor |
| T10I4D100K | 0.0001 | 4,60 | 1,50 | 3,06× | -3,10 | melhor |
| T10I4D100K | 0.0002 | 2,21 | 1,21 | 1,83× | -1,00 | melhor |
| accidents | 0.1 | 75,61 | 49,82 | 1,52× | -25,79 | melhor |
| accidents | 0.15 | 14,66 | 8,42 | 1,74× | -6,24 | melhor |
| accidents | 0.2 | 14,59 | 3,04 | 4,80× | -11,55 | melhor |
| accidents | 0.3 | 3,15 | 1,30 | 2,42× | -1,84 | melhor |
| chess | 0.35 | 96,90 | 60,20 | 1,61× | -36,70 | melhor |
| chess | 0.4 | 37,78 | 22,83 | 1,65× | -14,95 | melhor |
| chess | 0.45 | 15,60 | 8,84 | 1,76× | -6,76 | melhor |
| chess | 0.5 | 6,94 | 3,83 | 1,81× | -3,11 | melhor |
| kosarak | 0.00085 | 57,40 | 35,88 | 1,60× | -21,52 | melhor |
| kosarak | 0.0009 | 13,09 | 7,82 | 1,68× | -5,28 | melhor |
| kosarak | 0.001 | 15,19 | 3,73 | 4,07× | -11,46 | melhor |
| kosarak | 0.002 | 1,42 | 1,08 | 1,32× | -0,35 | melhor |
| mushroom | 0.01 | 597,44 | 370,11 | 1,61× | -227,33 | melhor |
| mushroom | 0.02 | 133,24 | 79,25 | 1,68× | -53,99 | melhor |
| mushroom | 0.03 | 57,23 | 34,11 | 1,68× | -23,12 | melhor |
| mushroom | 0.05 | 20,25 | 11,47 | 1,77× | -8,78 | melhor |
| retail | 3e-05 | 161,93 | 104,72 | 1,55× | -57,21 | melhor |
| retail | 5e-05 | 8,34 | 4,86 | 1,72× | -3,49 | melhor |
| retail | 0.0001 | 3,51 | 1,72 | 2,03× | -1,78 | melhor |
| retail | 0.0002 | 0,83 | 0,76 | 1,09× | -0,07 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,86× (mín. 1,09×, máx. 4,80×); soma 1.372,1 → 833,8 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 21,11 | 34,77 | 0,61× | 13,67 | pior |
| T10I4D100K | 5e-05 | 7,42 | 13,57 | 0,55× | 6,14 | pior |
| T10I4D100K | 0.0001 | 2,90 | 5,76 | 0,50× | 2,87 | pior |
| T10I4D100K | 0.0002 | 2,14 | 2,58 | 0,83× | 0,45 | ruído |
| accidents | 0.1 | 58,09 | 77,03 | 0,75× | 18,94 | pior |
| accidents | 0.15 | 15,01 | 24,28 | 0,62× | 9,27 | pior |
| accidents | 0.2 | 5,63 | 10,88 | 0,52× | 5,26 | pior |
| accidents | 0.3 | 2,38 | 2,62 | 0,91× | 0,24 | ruído |
| chess | 0.35 | 79,81 | 90,81 | 0,88× | 11,01 | pior |
| chess | 0.4 | 34,32 | 43,78 | 0,78× | 9,46 | pior |
| chess | 0.45 | 15,14 | 22,76 | 0,67× | 7,62 | pior |
| chess | 0.5 | 7,37 | 12,71 | 0,58× | 5,34 | pior |
| kosarak | 0.00085 | 47,91 | 65,47 | 0,73× | 17,56 | pior |
| kosarak | 0.0009 | 12,62 | 21,56 | 0,59× | 8,94 | pior |
| kosarak | 0.001 | 6,08 | 11,47 | 0,53× | 5,40 | pior |
| kosarak | 0.002 | 1,86 | 1,02 | 1,83× | -0,84 | melhor |
| mushroom | 0.01 | 467,89 | 565,18 | 0,83× | 97,29 | pior |
| mushroom | 0.02 | 118,12 | 128,49 | 0,92× | 10,37 | pior |
| mushroom | 0.03 | 51,94 | 61,86 | 0,84× | 9,92 | pior |
| mushroom | 0.05 | 19,93 | 30,02 | 0,66× | 10,09 | pior |
| retail | 3e-05 | 127,48 | 156,32 | 0,82× | 28,84 | pior |
| retail | 5e-05 | 8,05 | 14,77 | 0,55× | 6,72 | pior |
| retail | 0.0001 | 2,37 | 2,74 | 0,86× | 0,37 | pior |
| retail | 0.0002 | 1,88 | 0,77 | 2,46× | -1,12 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,76× (mín. 0,50×, máx. 2,46×); soma 1.117,4 → 1.401,3 ms; 2 melhores, 20 piores, 2 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 187,04 | 190,81 | 0,98× | 3,78 | ruído |
| T10I4D100K | 5e-05 | 54,58 | 57,23 | 0,95× | 2,65 | pior |
| T10I4D100K | 0.0001 | 27,70 | 27,24 | 1,02× | -0,47 | ruído |
| T10I4D100K | 0.0002 | 19,08 | 17,84 | 1,07× | -1,24 | ruído |
| accidents | 0.1 | 1.015,75 | 986,98 | 1,03× | -28,77 | ruído |
| accidents | 0.15 | 262,60 | 267,53 | 0,98× | 4,93 | ruído |
| accidents | 0.2 | 183,20 | 178,90 | 1,02× | -4,30 | ruído |
| accidents | 0.3 | 81,79 | 81,00 | 1,01× | -0,79 | ruído |
| chess | 0.35 | 452,70 | 427,18 | 1,06× | -25,51 | melhor |
| chess | 0.4 | 200,81 | 195,30 | 1,03× | -5,51 | melhor |
| chess | 0.45 | 67,32 | 67,94 | 0,99× | 0,62 | ruído |
| chess | 0.5 | 34,09 | 36,13 | 0,94× | 2,04 | ruído |
| kosarak | 0.00085 | 424,37 | 420,88 | 1,01× | -3,49 | melhor |
| kosarak | 0.0009 | 103,87 | 106,52 | 0,98× | 2,65 | pior |
| kosarak | 0.001 | 79,24 | 72,16 | 1,10× | -7,08 | melhor |
| kosarak | 0.002 | 47,79 | 45,82 | 1,04× | -1,97 | ruído |
| mushroom | 0.01 | 1.296,39 | 1.176,36 | 1,10× | -120,03 | melhor |
| mushroom | 0.02 | 297,43 | 254,69 | 1,17× | -42,74 | melhor |
| mushroom | 0.03 | 143,79 | 130,75 | 1,10× | -13,04 | melhor |
| mushroom | 0.05 | 67,47 | 68,68 | 0,98× | 1,21 | ruído |
| retail | 3e-05 | 718,42 | 692,32 | 1,04× | -26,10 | melhor |
| retail | 5e-05 | 54,00 | 56,67 | 0,95× | 2,67 | ruído |
| retail | 0.0001 | 24,30 | 23,52 | 1,03× | -0,78 | ruído |
| retail | 0.0002 | 17,69 | 13,28 | 1,33× | -4,41 | melhor |

**Resumo (total):** 24 configurações; média geométrica da razão 1,04× (mín. 0,94×, máx. 1,33×); soma 5.861,4 → 5.595,7 ms; 9 melhores, 2 piores, 13 dentro do ruído.

