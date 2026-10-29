Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/e3_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 5,92 | 4,83 | 1,23× | -1,09 | ruído |
| T10I4D100K | 5e-05 | 6,91 | 6,60 | 1,05× | -0,31 | ruído |
| T10I4D100K | 0.0001 | 6,15 | 6,57 | 0,93× | 0,43 | ruído |
| T10I4D100K | 0.0002 | 6,12 | 6,01 | 1,02× | -0,11 | ruído |
| accidents | 0.1 | 18,51 | 13,97 | 1,33× | -4,54 | melhor |
| accidents | 0.15 | 18,11 | 14,23 | 1,27× | -3,88 | melhor |
| accidents | 0.2 | 18,03 | 13,77 | 1,31× | -4,26 | melhor |
| accidents | 0.3 | 18,72 | 14,77 | 1,27× | -3,94 | melhor |
| chess | 0.35 | 0,80 | 0,84 | 0,94× | 0,05 | pior |
| chess | 0.4 | 0,79 | 0,84 | 0,94× | 0,05 | pior |
| chess | 0.45 | 0,79 | 0,85 | 0,92× | 0,06 | ruído |
| chess | 0.5 | 0,79 | 0,83 | 0,95× | 0,05 | ruído |
| kosarak | 0.00085 | 21,00 | 16,89 | 1,24× | -4,11 | melhor |
| kosarak | 0.0009 | 21,39 | 16,32 | 1,31× | -5,08 | melhor |
| kosarak | 0.001 | 21,10 | 16,60 | 1,27× | -4,50 | melhor |
| kosarak | 0.002 | 21,44 | 16,58 | 1,29× | -4,87 | melhor |
| mushroom | 0.01 | 0,99 | 1,05 | 0,94× | 0,06 | ruído |
| mushroom | 0.02 | 1,00 | 1,04 | 0,96× | 0,04 | pior |
| mushroom | 0.03 | 0,98 | 1,04 | 0,94× | 0,06 | pior |
| mushroom | 0.05 | 0,98 | 1,05 | 0,93× | 0,07 | pior |
| retail | 3e-05 | 4,66 | 6,05 | 0,77× | 1,39 | ruído |
| retail | 5e-05 | 6,76 | 4,46 | 1,51× | -2,30 | melhor |
| retail | 0.0001 | 5,02 | 6,16 | 0,81× | 1,14 | ruído |
| retail | 0.0002 | 7,11 | 6,71 | 1,06× | -0,40 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,07× (mín. 0,77×, máx. 1,51×); soma 214,1 → 178,1 ms; 9 melhores, 5 piores, 10 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,28 | 0,10 | 2,89× | -0,18 | melhor |
| T10I4D100K | 5e-05 | 0,28 | 0,10 | 2,91× | -0,19 | melhor |
| T10I4D100K | 0.0001 | 0,28 | 0,10 | 2,70× | -0,18 | melhor |
| T10I4D100K | 0.0002 | 0,28 | 0,12 | 2,40× | -0,16 | melhor |
| accidents | 0.1 | 2,46 | 0,36 | 6,82× | -2,10 | melhor |
| accidents | 0.15 | 2,46 | 0,38 | 6,54× | -2,09 | melhor |
| accidents | 0.2 | 2,45 | 0,36 | 6,76× | -2,09 | melhor |
| accidents | 0.3 | 2,47 | 0,37 | 6,66× | -2,10 | melhor |
| chess | 0.35 | 0,09 | 0,06 | 1,40× | -0,03 | melhor |
| chess | 0.4 | 0,09 | 0,06 | 1,41× | -0,03 | melhor |
| chess | 0.45 | 0,09 | 0,06 | 1,41× | -0,03 | melhor |
| chess | 0.5 | 0,09 | 0,07 | 1,37× | -0,02 | melhor |
| kosarak | 0.00085 | 1,92 | 0,32 | 6,08× | -1,61 | melhor |
| kosarak | 0.0009 | 1,90 | 0,29 | 6,62× | -1,61 | melhor |
| kosarak | 0.001 | 1,90 | 0,30 | 6,34× | -1,60 | melhor |
| kosarak | 0.002 | 1,91 | 0,31 | 6,16× | -1,60 | melhor |
| mushroom | 0.01 | 0,12 | 0,07 | 1,72× | -0,05 | melhor |
| mushroom | 0.02 | 0,12 | 0,07 | 1,78× | -0,05 | melhor |
| mushroom | 0.03 | 0,12 | 0,06 | 1,81× | -0,05 | melhor |
| mushroom | 0.05 | 0,11 | 0,07 | 1,65× | -0,04 | melhor |
| retail | 3e-05 | 0,26 | 0,09 | 2,81× | -0,17 | melhor |
| retail | 5e-05 | 0,26 | 0,10 | 2,72× | -0,17 | melhor |
| retail | 0.0001 | 0,27 | 0,10 | 2,75× | -0,17 | melhor |
| retail | 0.0002 | 0,27 | 0,11 | 2,54× | -0,16 | melhor |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 3,02× (mín. 1,37×, máx. 6,82×); soma 20,5 → 4,0 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,02 | 0,05 | 0,41× | 0,03 | pior |
| T10I4D100K | 5e-05 | 0,02 | 0,05 | 0,41× | 0,03 | pior |
| T10I4D100K | 0.0001 | 0,02 | 0,05 | 0,40× | 0,03 | pior |
| T10I4D100K | 0.0002 | 0,02 | 0,05 | 0,37× | 0,03 | pior |
| accidents | 0.1 | 0,04 | 0,10 | 0,37× | 0,06 | pior |
| accidents | 0.15 | 0,04 | 0,10 | 0,41× | 0,06 | pior |
| accidents | 0.2 | 0,04 | 0,10 | 0,39× | 0,06 | pior |
| accidents | 0.3 | 0,04 | 0,10 | 0,35× | 0,07 | pior |
| chess | 0.35 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| chess | 0.4 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| chess | 0.45 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| chess | 0.5 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| kosarak | 0.00085 | 0,10 | 0,15 | 0,68× | 0,05 | pior |
| kosarak | 0.0009 | 0,12 | 0,15 | 0,78× | 0,03 | pior |
| kosarak | 0.001 | 0,11 | 0,15 | 0,77× | 0,03 | pior |
| kosarak | 0.002 | 0,12 | 0,15 | 0,78× | 0,03 | pior |
| mushroom | 0.01 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| mushroom | 0.02 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| mushroom | 0.03 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| mushroom | 0.05 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| retail | 3e-05 | 0,03 | 0,05 | 0,55× | 0,02 | pior |
| retail | 5e-05 | 0,03 | 0,05 | 0,53× | 0,02 | pior |
| retail | 0.0001 | 0,03 | 0,05 | 0,54× | 0,02 | pior |
| retail | 0.0002 | 0,03 | 0,06 | 0,51× | 0,03 | pior |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,42× (mín. 0,28×, máx. 0,78×); soma 0,9 → 1,7 ms; 0 melhores, 24 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 23,18 | 13,41 | 1,73× | -9,77 | melhor |
| T10I4D100K | 5e-05 | 7,03 | 3,79 | 1,85× | -3,24 | melhor |
| T10I4D100K | 0.0001 | 4,60 | 1,50 | 3,07× | -3,10 | melhor |
| T10I4D100K | 0.0002 | 2,21 | 1,21 | 1,83× | -1,00 | melhor |
| accidents | 0.1 | 75,61 | 49,46 | 1,53× | -26,16 | melhor |
| accidents | 0.15 | 14,66 | 8,33 | 1,76× | -6,34 | melhor |
| accidents | 0.2 | 14,59 | 3,02 | 4,83× | -11,56 | melhor |
| accidents | 0.3 | 3,15 | 1,29 | 2,45× | -1,86 | melhor |
| chess | 0.35 | 96,90 | 60,35 | 1,61× | -36,54 | melhor |
| chess | 0.4 | 37,78 | 22,91 | 1,65× | -14,87 | melhor |
| chess | 0.45 | 15,60 | 8,85 | 1,76× | -6,76 | melhor |
| chess | 0.5 | 6,94 | 4,02 | 1,73× | -2,92 | melhor |
| kosarak | 0.00085 | 57,40 | 35,88 | 1,60× | -21,52 | melhor |
| kosarak | 0.0009 | 13,09 | 7,83 | 1,67× | -5,27 | melhor |
| kosarak | 0.001 | 15,19 | 3,81 | 3,98× | -11,38 | melhor |
| kosarak | 0.002 | 1,42 | 1,09 | 1,31× | -0,34 | melhor |
| mushroom | 0.01 | 597,44 | 369,02 | 1,62× | -228,42 | melhor |
| mushroom | 0.02 | 133,24 | 79,22 | 1,68× | -54,02 | melhor |
| mushroom | 0.03 | 57,23 | 34,10 | 1,68× | -23,12 | melhor |
| mushroom | 0.05 | 20,25 | 11,43 | 1,77× | -8,82 | melhor |
| retail | 3e-05 | 161,93 | 104,71 | 1,55× | -57,22 | melhor |
| retail | 5e-05 | 8,34 | 4,74 | 1,76× | -3,60 | melhor |
| retail | 0.0001 | 3,51 | 1,73 | 2,03× | -1,78 | melhor |
| retail | 0.0002 | 0,83 | 0,75 | 1,10× | -0,08 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,87× (mín. 1,10×, máx. 4,83×); soma 1.372,1 → 832,4 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 21,11 | 35,30 | 0,60× | 14,19 | pior |
| T10I4D100K | 5e-05 | 7,42 | 16,18 | 0,46× | 8,75 | pior |
| T10I4D100K | 0.0001 | 2,90 | 6,02 | 0,48× | 3,12 | pior |
| T10I4D100K | 0.0002 | 2,14 | 2,46 | 0,87× | 0,32 | ruído |
| accidents | 0.1 | 58,09 | 81,79 | 0,71× | 23,70 | pior |
| accidents | 0.15 | 15,01 | 26,47 | 0,57× | 11,46 | pior |
| accidents | 0.2 | 5,63 | 14,29 | 0,39× | 8,66 | pior |
| accidents | 0.3 | 2,38 | 2,75 | 0,87× | 0,36 | ruído |
| chess | 0.35 | 79,81 | 98,97 | 0,81× | 19,17 | pior |
| chess | 0.4 | 34,32 | 44,93 | 0,76× | 10,61 | pior |
| chess | 0.45 | 15,14 | 24,67 | 0,61× | 9,53 | pior |
| chess | 0.5 | 7,37 | 15,69 | 0,47× | 8,32 | pior |
| kosarak | 0.00085 | 47,91 | 70,09 | 0,68× | 22,18 | pior |
| kosarak | 0.0009 | 12,62 | 23,74 | 0,53× | 11,11 | pior |
| kosarak | 0.001 | 6,08 | 14,05 | 0,43× | 7,98 | pior |
| kosarak | 0.002 | 1,86 | 1,21 | 1,54× | -0,65 | melhor |
| mushroom | 0.01 | 467,89 | 574,70 | 0,81× | 106,81 | pior |
| mushroom | 0.02 | 118,12 | 146,42 | 0,81× | 28,30 | pior |
| mushroom | 0.03 | 51,94 | 67,36 | 0,77× | 15,42 | pior |
| mushroom | 0.05 | 19,93 | 31,13 | 0,64× | 11,20 | pior |
| retail | 3e-05 | 127,48 | 159,27 | 0,80× | 31,78 | pior |
| retail | 5e-05 | 8,05 | 17,15 | 0,47× | 9,10 | pior |
| retail | 0.0001 | 2,37 | 2,83 | 0,84× | 0,46 | pior |
| retail | 0.0002 | 1,88 | 1,19 | 1,58× | -0,69 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,68× (mín. 0,39×, máx. 1,58×); soma 1.117,4 → 1.478,6 ms; 2 melhores, 20 piores, 2 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 187,04 | 189,91 | 0,98× | 2,87 | ruído |
| T10I4D100K | 5e-05 | 54,58 | 60,54 | 0,90× | 5,96 | pior |
| T10I4D100K | 0.0001 | 27,70 | 28,08 | 0,99× | 0,38 | ruído |
| T10I4D100K | 0.0002 | 19,08 | 18,24 | 1,05× | -0,84 | ruído |
| accidents | 0.1 | 1.015,75 | 973,31 | 1,04× | -42,44 | ruído |
| accidents | 0.15 | 262,60 | 269,56 | 0,97× | 6,96 | ruído |
| accidents | 0.2 | 183,20 | 168,46 | 1,09× | -14,74 | melhor |
| accidents | 0.3 | 81,79 | 76,28 | 1,07× | -5,51 | melhor |
| chess | 0.35 | 452,70 | 436,46 | 1,04× | -16,24 | melhor |
| chess | 0.4 | 200,81 | 197,30 | 1,02× | -3,51 | melhor |
| chess | 0.45 | 67,32 | 70,87 | 0,95× | 3,54 | ruído |
| chess | 0.5 | 34,09 | 40,08 | 0,85× | 5,99 | pior |
| kosarak | 0.00085 | 424,37 | 420,22 | 1,01× | -4,15 | melhor |
| kosarak | 0.0009 | 103,87 | 103,06 | 1,01× | -0,80 | ruído |
| kosarak | 0.001 | 79,24 | 69,65 | 1,14× | -9,59 | melhor |
| kosarak | 0.002 | 47,79 | 40,48 | 1,18× | -7,31 | melhor |
| mushroom | 0.01 | 1.296,39 | 1.174,59 | 1,10× | -121,79 | melhor |
| mushroom | 0.02 | 297,43 | 271,43 | 1,10× | -26,00 | melhor |
| mushroom | 0.03 | 143,79 | 134,84 | 1,07× | -8,95 | melhor |
| mushroom | 0.05 | 67,47 | 69,33 | 0,97× | 1,86 | ruído |
| retail | 3e-05 | 718,42 | 691,26 | 1,04× | -27,15 | melhor |
| retail | 5e-05 | 54,00 | 57,30 | 0,94× | 3,29 | pior |
| retail | 0.0001 | 24,30 | 23,73 | 1,02× | -0,57 | ruído |
| retail | 0.0002 | 17,69 | 16,91 | 1,05× | -0,79 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,85×, máx. 1,18×); soma 5.861,4 → 5.601,9 ms; 11 melhores, 3 piores, 10 dentro do ruído.

