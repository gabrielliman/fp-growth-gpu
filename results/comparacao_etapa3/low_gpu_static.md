Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/e3_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 6,42 | 4,97 | 1,29× | -1,45 | ruído |
| T10I4D100K | 5e-05 | 6,08 | 4,70 | 1,29× | -1,38 | ruído |
| T10I4D100K | 0.0001 | 6,96 | 5,15 | 1,35× | -1,81 | ruído |
| T10I4D100K | 0.0002 | 4,66 | 4,90 | 0,95× | 0,24 | ruído |
| accidents | 0.1 | 17,91 | 13,93 | 1,29× | -3,97 | melhor |
| accidents | 0.15 | 18,31 | 14,93 | 1,23× | -3,39 | melhor |
| accidents | 0.2 | 18,77 | 13,71 | 1,37× | -5,06 | melhor |
| accidents | 0.3 | 18,67 | 14,56 | 1,28× | -4,11 | melhor |
| chess | 0.35 | 0,79 | 0,86 | 0,91× | 0,07 | pior |
| chess | 0.4 | 0,79 | 0,84 | 0,94× | 0,05 | pior |
| chess | 0.45 | 0,79 | 0,83 | 0,94× | 0,05 | ruído |
| chess | 0.5 | 0,79 | 0,84 | 0,94× | 0,05 | pior |
| kosarak | 0.00085 | 21,88 | 16,59 | 1,32× | -5,30 | melhor |
| kosarak | 0.0009 | 21,99 | 16,57 | 1,33× | -5,42 | melhor |
| kosarak | 0.001 | 21,07 | 16,56 | 1,27× | -4,51 | melhor |
| kosarak | 0.002 | 21,60 | 16,89 | 1,28× | -4,70 | melhor |
| mushroom | 0.01 | 0,99 | 1,04 | 0,95× | 0,05 | pior |
| mushroom | 0.02 | 0,98 | 1,05 | 0,93× | 0,08 | pior |
| mushroom | 0.03 | 0,98 | 1,04 | 0,94× | 0,06 | pior |
| mushroom | 0.05 | 0,98 | 1,07 | 0,92× | 0,09 | pior |
| retail | 3e-05 | 5,99 | 6,91 | 0,87× | 0,92 | ruído |
| retail | 5e-05 | 8,05 | 6,97 | 1,15× | -1,08 | ruído |
| retail | 0.0001 | 6,58 | 4,86 | 1,35× | -1,72 | ruído |
| retail | 0.0002 | 7,95 | 6,05 | 1,31× | -1,90 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,13× (mín. 0,87×, máx. 1,37×); soma 220,0 → 175,8 ms; 8 melhores, 7 piores, 9 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,29 | 0,10 | 3,00× | -0,19 | melhor |
| T10I4D100K | 5e-05 | 0,28 | 0,12 | 2,45× | -0,17 | melhor |
| T10I4D100K | 0.0001 | 0,28 | 0,10 | 2,82× | -0,18 | melhor |
| T10I4D100K | 0.0002 | 0,29 | 0,10 | 2,98× | -0,19 | melhor |
| accidents | 0.1 | 2,47 | 0,36 | 6,84× | -2,11 | melhor |
| accidents | 0.15 | 2,46 | 0,38 | 6,52× | -2,08 | melhor |
| accidents | 0.2 | 2,46 | 0,38 | 6,49× | -2,08 | melhor |
| accidents | 0.3 | 2,49 | 0,38 | 6,47× | -2,10 | melhor |
| chess | 0.35 | 0,09 | 0,06 | 1,45× | -0,03 | melhor |
| chess | 0.4 | 0,09 | 0,06 | 1,44× | -0,03 | melhor |
| chess | 0.45 | 0,09 | 0,06 | 1,44× | -0,03 | melhor |
| chess | 0.5 | 0,09 | 0,06 | 1,41× | -0,03 | melhor |
| kosarak | 0.00085 | 1,91 | 0,31 | 6,17× | -1,60 | melhor |
| kosarak | 0.0009 | 1,90 | 0,29 | 6,61× | -1,61 | melhor |
| kosarak | 0.001 | 1,90 | 0,29 | 6,45× | -1,60 | melhor |
| kosarak | 0.002 | 1,96 | 0,32 | 6,04× | -1,63 | melhor |
| mushroom | 0.01 | 0,12 | 0,07 | 1,71× | -0,05 | melhor |
| mushroom | 0.02 | 0,12 | 0,07 | 1,74× | -0,05 | melhor |
| mushroom | 0.03 | 0,12 | 0,07 | 1,74× | -0,05 | melhor |
| mushroom | 0.05 | 0,12 | 0,07 | 1,73× | -0,05 | melhor |
| retail | 3e-05 | 0,26 | 0,10 | 2,73× | -0,16 | melhor |
| retail | 5e-05 | 0,27 | 0,09 | 2,85× | -0,17 | melhor |
| retail | 0.0001 | 0,26 | 0,10 | 2,64× | -0,16 | melhor |
| retail | 0.0002 | 0,26 | 0,10 | 2,60× | -0,16 | melhor |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 3,04× (mín. 1,41×, máx. 6,84×); soma 20,5 → 4,0 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,02 | 0,04 | 0,43× | 0,03 | pior |
| T10I4D100K | 5e-05 | 0,02 | 0,05 | 0,36× | 0,04 | pior |
| T10I4D100K | 0.0001 | 0,02 | 0,05 | 0,43× | 0,03 | pior |
| T10I4D100K | 0.0002 | 0,02 | 0,04 | 0,45× | 0,02 | pior |
| accidents | 0.1 | 0,05 | 0,10 | 0,47× | 0,05 | pior |
| accidents | 0.15 | 0,04 | 0,10 | 0,44× | 0,06 | pior |
| accidents | 0.2 | 0,05 | 0,10 | 0,48× | 0,05 | pior |
| accidents | 0.3 | 0,05 | 0,10 | 0,49× | 0,05 | pior |
| chess | 0.35 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| chess | 0.4 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| chess | 0.45 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| chess | 0.5 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| kosarak | 0.00085 | 0,12 | 0,15 | 0,76× | 0,04 | pior |
| kosarak | 0.0009 | 0,11 | 0,15 | 0,73× | 0,04 | pior |
| kosarak | 0.001 | 0,12 | 0,15 | 0,79× | 0,03 | pior |
| kosarak | 0.002 | 0,12 | 0,16 | 0,79× | 0,03 | pior |
| mushroom | 0.01 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| mushroom | 0.02 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| mushroom | 0.03 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| mushroom | 0.05 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| retail | 3e-05 | 0,03 | 0,05 | 0,53× | 0,02 | pior |
| retail | 5e-05 | 0,03 | 0,05 | 0,53× | 0,02 | pior |
| retail | 0.0001 | 0,03 | 0,06 | 0,52× | 0,03 | pior |
| retail | 0.0002 | 0,03 | 0,06 | 0,53× | 0,03 | pior |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,44× (mín. 0,28×, máx. 0,79×); soma 0,9 → 1,7 ms; 0 melhores, 24 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 23,15 | 13,47 | 1,72× | -9,68 | melhor |
| T10I4D100K | 5e-05 | 7,06 | 3,89 | 1,81× | -3,17 | melhor |
| T10I4D100K | 0.0001 | 4,59 | 1,50 | 3,05× | -3,08 | melhor |
| T10I4D100K | 0.0002 | 2,17 | 1,22 | 1,78× | -0,95 | melhor |
| accidents | 0.1 | 70,19 | 43,97 | 1,60× | -26,22 | melhor |
| accidents | 0.15 | 14,75 | 8,53 | 1,73× | -6,23 | melhor |
| accidents | 0.2 | 13,99 | 3,05 | 4,58× | -10,94 | melhor |
| accidents | 0.3 | 3,16 | 1,33 | 2,37× | -1,83 | melhor |
| chess | 0.35 | 95,26 | 58,86 | 1,62× | -36,40 | melhor |
| chess | 0.4 | 37,41 | 22,58 | 1,66× | -14,83 | melhor |
| chess | 0.45 | 15,15 | 8,48 | 1,79× | -6,67 | melhor |
| chess | 0.5 | 6,85 | 3,93 | 1,74× | -2,92 | ruído |
| kosarak | 0.00085 | 56,62 | 35,13 | 1,61× | -21,49 | melhor |
| kosarak | 0.0009 | 13,20 | 7,94 | 1,66× | -5,26 | melhor |
| kosarak | 0.001 | 15,86 | 3,85 | 4,12× | -12,01 | melhor |
| kosarak | 0.002 | 1,30 | 1,15 | 1,13× | -0,15 | melhor |
| mushroom | 0.01 | 598,34 | 367,50 | 1,63× | -230,83 | melhor |
| mushroom | 0.02 | 133,02 | 79,91 | 1,66× | -53,11 | melhor |
| mushroom | 0.03 | 56,58 | 33,46 | 1,69× | -23,12 | melhor |
| mushroom | 0.05 | 20,10 | 11,18 | 1,80× | -8,92 | melhor |
| retail | 3e-05 | 161,26 | 105,07 | 1,53× | -56,19 | melhor |
| retail | 5e-05 | 8,90 | 4,76 | 1,87× | -4,15 | melhor |
| retail | 0.0001 | 3,55 | 1,65 | 2,15× | -1,90 | melhor |
| retail | 0.0002 | 0,82 | 0,73 | 1,12× | -0,09 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,86× (mín. 1,12×, máx. 4,58×); soma 1.363,3 → 823,2 ms; 23 melhores, 0 piores, 1 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 21,01 | 34,15 | 0,62× | 13,14 | pior |
| T10I4D100K | 5e-05 | 7,35 | 15,84 | 0,46× | 8,49 | pior |
| T10I4D100K | 0.0001 | 2,89 | 5,86 | 0,49× | 2,97 | pior |
| T10I4D100K | 0.0002 | 2,06 | 2,46 | 0,84× | 0,40 | pior |
| accidents | 0.1 | 58,52 | 81,21 | 0,72× | 22,69 | pior |
| accidents | 0.15 | 14,61 | 25,82 | 0,57× | 11,21 | pior |
| accidents | 0.2 | 5,52 | 13,86 | 0,40× | 8,34 | pior |
| accidents | 0.3 | 2,29 | 2,68 | 0,85× | 0,39 | pior |
| chess | 0.35 | 79,69 | 99,41 | 0,80× | 19,72 | pior |
| chess | 0.4 | 34,08 | 45,49 | 0,75× | 11,41 | pior |
| chess | 0.45 | 14,96 | 25,10 | 0,60× | 10,14 | pior |
| chess | 0.5 | 7,32 | 15,83 | 0,46× | 8,51 | pior |
| kosarak | 0.00085 | 47,73 | 70,16 | 0,68× | 22,44 | pior |
| kosarak | 0.0009 | 12,50 | 23,55 | 0,53× | 11,04 | pior |
| kosarak | 0.001 | 5,87 | 14,40 | 0,41× | 8,53 | pior |
| kosarak | 0.002 | 1,78 | 1,22 | 1,46× | -0,57 | melhor |
| mushroom | 0.01 | 467,21 | 572,53 | 0,82× | 105,33 | pior |
| mushroom | 0.02 | 118,70 | 144,70 | 0,82× | 26,00 | pior |
| mushroom | 0.03 | 50,88 | 66,39 | 0,77× | 15,51 | pior |
| mushroom | 0.05 | 19,87 | 31,20 | 0,64× | 11,33 | pior |
| retail | 3e-05 | 126,55 | 159,26 | 0,79× | 32,72 | pior |
| retail | 5e-05 | 8,04 | 16,80 | 0,48× | 8,77 | pior |
| retail | 0.0001 | 2,37 | 2,80 | 0,85× | 0,43 | pior |
| retail | 0.0002 | 1,84 | 1,16 | 1,59× | -0,68 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,68× (mín. 0,40×, máx. 1,59×); soma 1.113,6 → 1.471,9 ms; 2 melhores, 22 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 337,13 | 340,34 | 0,99× | 3,21 | ruído |
| T10I4D100K | 5e-05 | 76,39 | 79,93 | 0,96× | 3,53 | ruído |
| T10I4D100K | 0.0001 | 32,94 | 30,97 | 1,06× | -1,97 | ruído |
| T10I4D100K | 0.0002 | 17,80 | 17,18 | 1,04× | -0,62 | ruído |
| accidents | 0.1 | 9.676,06 | 9.716,46 | 1,00× | 40,40 | pior |
| accidents | 0.15 | 1.132,59 | 1.135,68 | 1,00× | 3,10 | pior |
| accidents | 0.2 | 584,99 | 575,52 | 1,02× | -9,48 | melhor |
| accidents | 0.3 | 131,11 | 123,52 | 1,06× | -7,59 | melhor |
| chess | 0.35 | 6.240,73 | 6.265,97 | 1,00× | 25,24 | pior |
| chess | 0.4 | 2.898,26 | 2.922,77 | 0,99× | 24,51 | pior |
| chess | 0.45 | 913,81 | 927,30 | 0,99× | 13,48 | ruído |
| chess | 0.5 | 477,00 | 482,68 | 0,99× | 5,68 | pior |
| kosarak | 0.00085 | 9.556,37 | 9.588,54 | 1,00× | 32,17 | ruído |
| kosarak | 0.0009 | 989,28 | 989,82 | 1,00× | 0,54 | ruído |
| kosarak | 0.001 | 574,56 | 562,70 | 1,02× | -11,86 | melhor |
| kosarak | 0.002 | 74,03 | 66,89 | 1,11× | -7,14 | melhor |
| mushroom | 0.01 | 7.061,24 | 6.887,07 | 1,03× | -174,16 | melhor |
| mushroom | 0.02 | 1.222,16 | 1.200,45 | 1,02× | -21,70 | melhor |
| mushroom | 0.03 | 471,78 | 463,56 | 1,02× | -8,23 | melhor |
| mushroom | 0.05 | 283,43 | 286,44 | 0,99× | 3,01 | pior |
| retail | 3e-05 | 5.934,88 | 5.902,31 | 1,01× | -32,58 | ruído |
| retail | 5e-05 | 429,43 | 433,05 | 0,99× | 3,62 | ruído |
| retail | 0.0001 | 45,94 | 42,81 | 1,07× | -3,13 | ruído |
| retail | 0.0002 | 17,24 | 14,42 | 1,20× | -2,82 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,96×, máx. 1,20×); soma 49.179,2 → 49.056,4 ms; 7 melhores, 6 piores, 11 dentro do ruído.

