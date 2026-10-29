Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/pin_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 6,42 | 6,90 | 0,93× | 0,48 | ruído |
| T10I4D100K | 5e-05 | 6,08 | 5,63 | 1,08× | -0,44 | ruído |
| T10I4D100K | 0.0001 | 6,96 | 5,51 | 1,26× | -1,46 | ruído |
| T10I4D100K | 0.0002 | 4,66 | 5,67 | 0,82× | 1,02 | ruído |
| accidents | 0.1 | 17,91 | 17,97 | 1,00× | 0,06 | ruído |
| accidents | 0.15 | 18,31 | 16,93 | 1,08× | -1,38 | ruído |
| accidents | 0.2 | 18,77 | 16,82 | 1,12× | -1,95 | melhor |
| accidents | 0.3 | 18,67 | 17,38 | 1,07× | -1,29 | melhor |
| chess | 0.35 | 0,79 | 0,75 | 1,06× | -0,04 | melhor |
| chess | 0.4 | 0,79 | 0,73 | 1,08× | -0,06 | melhor |
| chess | 0.45 | 0,79 | 0,74 | 1,06× | -0,04 | ruído |
| chess | 0.5 | 0,79 | 0,73 | 1,08× | -0,06 | melhor |
| kosarak | 0.00085 | 21,88 | 20,80 | 1,05× | -1,08 | ruído |
| kosarak | 0.0009 | 21,99 | 20,82 | 1,06× | -1,18 | ruído |
| kosarak | 0.001 | 21,07 | 19,42 | 1,08× | -1,65 | ruído |
| kosarak | 0.002 | 21,60 | 20,30 | 1,06× | -1,30 | melhor |
| mushroom | 0.01 | 0,99 | 0,99 | 1,00× | 0,00 | ruído |
| mushroom | 0.02 | 0,98 | 0,96 | 1,02× | -0,02 | ruído |
| mushroom | 0.03 | 0,98 | 0,96 | 1,02× | -0,02 | ruído |
| mushroom | 0.05 | 0,98 | 0,96 | 1,02× | -0,02 | ruído |
| retail | 3e-05 | 5,99 | 6,71 | 0,89× | 0,72 | ruído |
| retail | 5e-05 | 8,05 | 5,66 | 1,42× | -2,39 | ruído |
| retail | 0.0001 | 6,58 | 5,73 | 1,15× | -0,86 | melhor |
| retail | 0.0002 | 7,95 | 5,54 | 1,44× | -2,41 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,07× (mín. 0,82×, máx. 1,44×); soma 220,0 → 204,6 ms; 7 melhores, 0 piores, 17 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 23,15 | 13,54 | 1,71× | -9,60 | melhor |
| T10I4D100K | 5e-05 | 7,06 | 3,89 | 1,81× | -3,17 | melhor |
| T10I4D100K | 0.0001 | 4,59 | 1,61 | 2,84× | -2,97 | melhor |
| T10I4D100K | 0.0002 | 2,17 | 1,20 | 1,80× | -0,97 | melhor |
| accidents | 0.1 | 70,19 | 43,98 | 1,60× | -26,21 | melhor |
| accidents | 0.15 | 14,75 | 8,56 | 1,72× | -6,19 | melhor |
| accidents | 0.2 | 13,99 | 3,06 | 4,57× | -10,93 | melhor |
| accidents | 0.3 | 3,16 | 1,32 | 2,39× | -1,84 | melhor |
| chess | 0.35 | 95,26 | 58,87 | 1,62× | -36,39 | melhor |
| chess | 0.4 | 37,41 | 22,55 | 1,66× | -14,86 | melhor |
| chess | 0.45 | 15,15 | 8,45 | 1,79× | -6,70 | melhor |
| chess | 0.5 | 6,85 | 3,88 | 1,77× | -2,97 | melhor |
| kosarak | 0.00085 | 56,62 | 35,21 | 1,61× | -21,41 | melhor |
| kosarak | 0.0009 | 13,20 | 7,96 | 1,66× | -5,24 | melhor |
| kosarak | 0.001 | 15,86 | 3,77 | 4,21× | -12,10 | melhor |
| kosarak | 0.002 | 1,30 | 1,09 | 1,19× | -0,21 | melhor |
| mushroom | 0.01 | 598,34 | 368,12 | 1,63× | -230,22 | melhor |
| mushroom | 0.02 | 133,02 | 79,96 | 1,66× | -53,06 | melhor |
| mushroom | 0.03 | 56,58 | 33,47 | 1,69× | -23,11 | melhor |
| mushroom | 0.05 | 20,10 | 11,20 | 1,79× | -8,90 | melhor |
| retail | 3e-05 | 161,26 | 105,04 | 1,54× | -56,22 | melhor |
| retail | 5e-05 | 8,90 | 4,86 | 1,83× | -4,05 | melhor |
| retail | 0.0001 | 3,55 | 1,67 | 2,13× | -1,88 | melhor |
| retail | 0.0002 | 0,82 | 0,74 | 1,12× | -0,09 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,86× (mín. 1,12×, máx. 4,57×); soma 1.363,3 → 824,0 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 21,01 | 34,19 | 0,61× | 13,18 | pior |
| T10I4D100K | 5e-05 | 7,35 | 13,66 | 0,54× | 6,32 | pior |
| T10I4D100K | 0.0001 | 2,89 | 5,68 | 0,51× | 2,79 | pior |
| T10I4D100K | 0.0002 | 2,06 | 2,44 | 0,84× | 0,38 | pior |
| accidents | 0.1 | 58,52 | 77,18 | 0,76× | 18,66 | pior |
| accidents | 0.15 | 14,61 | 23,97 | 0,61× | 9,37 | pior |
| accidents | 0.2 | 5,52 | 10,83 | 0,51× | 5,31 | pior |
| accidents | 0.3 | 2,29 | 2,71 | 0,85× | 0,42 | pior |
| chess | 0.35 | 79,69 | 92,50 | 0,86× | 12,80 | pior |
| chess | 0.4 | 34,08 | 44,66 | 0,76× | 10,58 | pior |
| chess | 0.45 | 14,96 | 22,38 | 0,67× | 7,43 | pior |
| chess | 0.5 | 7,32 | 12,95 | 0,57× | 5,63 | pior |
| kosarak | 0.00085 | 47,73 | 65,96 | 0,72× | 18,23 | pior |
| kosarak | 0.0009 | 12,50 | 21,80 | 0,57× | 9,29 | pior |
| kosarak | 0.001 | 5,87 | 11,97 | 0,49× | 6,10 | pior |
| kosarak | 0.002 | 1,78 | 0,86 | 2,07× | -0,92 | melhor |
| mushroom | 0.01 | 467,21 | 564,72 | 0,83× | 97,51 | pior |
| mushroom | 0.02 | 118,70 | 129,84 | 0,91× | 11,14 | pior |
| mushroom | 0.03 | 50,88 | 62,03 | 0,82× | 11,15 | pior |
| mushroom | 0.05 | 19,87 | 30,13 | 0,66× | 10,26 | pior |
| retail | 3e-05 | 126,55 | 157,31 | 0,80× | 30,76 | pior |
| retail | 5e-05 | 8,04 | 14,75 | 0,54× | 6,71 | pior |
| retail | 0.0001 | 2,37 | 2,78 | 0,85× | 0,41 | pior |
| retail | 0.0002 | 1,84 | 0,76 | 2,42× | -1,08 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,75× (mín. 0,49×, máx. 2,42×); soma 1.113,6 → 1.406,1 ms; 2 melhores, 22 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 337,13 | 343,13 | 0,98× | 6,00 | pior |
| T10I4D100K | 5e-05 | 76,39 | 79,26 | 0,96× | 2,87 | pior |
| T10I4D100K | 0.0001 | 32,94 | 31,45 | 1,05× | -1,49 | ruído |
| T10I4D100K | 0.0002 | 17,80 | 17,88 | 1,00× | 0,08 | ruído |
| accidents | 0.1 | 9.676,06 | 9.714,18 | 1,00× | 38,13 | pior |
| accidents | 0.15 | 1.132,59 | 1.140,32 | 0,99× | 7,73 | pior |
| accidents | 0.2 | 584,99 | 580,63 | 1,01× | -4,37 | melhor |
| accidents | 0.3 | 131,11 | 129,69 | 1,01× | -1,43 | melhor |
| chess | 0.35 | 6.240,73 | 6.217,58 | 1,00× | -23,15 | melhor |
| chess | 0.4 | 2.898,26 | 2.894,22 | 1,00× | -4,04 | ruído |
| chess | 0.45 | 913,81 | 914,45 | 1,00× | 0,64 | ruído |
| chess | 0.5 | 477,00 | 479,28 | 1,00× | 2,29 | pior |
| kosarak | 0.00085 | 9.556,37 | 9.581,50 | 1,00× | 25,14 | ruído |
| kosarak | 0.0009 | 989,28 | 990,07 | 1,00× | 0,79 | ruído |
| kosarak | 0.001 | 574,56 | 564,21 | 1,02× | -10,35 | melhor |
| kosarak | 0.002 | 74,03 | 69,36 | 1,07× | -4,67 | ruído |
| mushroom | 0.01 | 7.061,24 | 6.926,29 | 1,02× | -134,95 | melhor |
| mushroom | 0.02 | 1.222,16 | 1.180,47 | 1,04× | -41,69 | melhor |
| mushroom | 0.03 | 471,78 | 459,82 | 1,03× | -11,96 | melhor |
| mushroom | 0.05 | 283,43 | 284,97 | 0,99× | 1,54 | pior |
| retail | 3e-05 | 5.934,88 | 5.933,65 | 1,00× | -1,23 | ruído |
| retail | 5e-05 | 429,43 | 432,75 | 0,99× | 3,32 | ruído |
| retail | 0.0001 | 45,94 | 43,91 | 1,05× | -2,02 | melhor |
| retail | 0.0002 | 17,24 | 13,69 | 1,26× | -3,55 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,96×, máx. 1,26×); soma 49.179,2 → 49.022,8 ms; 8 melhores, 6 piores, 10 dentro do ruído.

