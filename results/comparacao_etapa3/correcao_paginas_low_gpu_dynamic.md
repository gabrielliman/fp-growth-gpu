Comparação `results/tmp/e3_low/raw.csv` (gpu_dynamic) → `results/tmp/e3b_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 13,41 | 13,59 | 0,99× | 0,18 | pior |
| T10I4D100K | 5e-05 | 3,79 | 3,89 | 0,97× | 0,10 | pior |
| T10I4D100K | 0.0001 | 1,50 | 1,54 | 0,97× | 0,04 | pior |
| T10I4D100K | 0.0002 | 1,21 | 1,25 | 0,97× | 0,04 | pior |
| accidents | 0.1 | 49,46 | 49,81 | 0,99× | 0,35 | pior |
| accidents | 0.15 | 8,33 | 8,46 | 0,98× | 0,13 | pior |
| accidents | 0.2 | 3,02 | 3,10 | 0,98× | 0,07 | pior |
| accidents | 0.3 | 1,29 | 1,33 | 0,97× | 0,04 | pior |
| chess | 0.35 | 60,35 | 60,53 | 1,00× | 0,17 | pior |
| chess | 0.4 | 22,91 | 22,95 | 1,00× | 0,05 | ruído |
| chess | 0.45 | 8,85 | 8,95 | 0,99× | 0,10 | ruído |
| chess | 0.5 | 4,02 | 3,93 | 1,03× | -0,10 | ruído |
| kosarak | 0.00085 | 35,88 | 36,14 | 0,99× | 0,26 | pior |
| kosarak | 0.0009 | 7,83 | 7,99 | 0,98× | 0,16 | ruído |
| kosarak | 0.001 | 3,81 | 3,92 | 0,97× | 0,10 | ruído |
| kosarak | 0.002 | 1,09 | 1,15 | 0,94× | 0,07 | pior |
| mushroom | 0.01 | 369,02 | 373,42 | 0,99× | 4,40 | ruído |
| mushroom | 0.02 | 79,22 | 79,90 | 0,99× | 0,68 | pior |
| mushroom | 0.03 | 34,10 | 34,31 | 0,99× | 0,20 | pior |
| mushroom | 0.05 | 11,43 | 11,58 | 0,99× | 0,14 | ruído |
| retail | 3e-05 | 104,71 | 105,47 | 0,99× | 0,76 | pior |
| retail | 5e-05 | 4,74 | 4,87 | 0,97× | 0,13 | ruído |
| retail | 0.0001 | 1,73 | 1,79 | 0,96× | 0,06 | ruído |
| retail | 0.0002 | 0,75 | 0,77 | 0,97× | 0,02 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 0,98× (mín. 0,94×, máx. 1,03×); soma 832,4 → 840,6 ms; 0 melhores, 15 piores, 9 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 35,30 | 25,79 | 1,37× | -9,51 | melhor |
| T10I4D100K | 5e-05 | 16,18 | 9,56 | 1,69× | -6,62 | melhor |
| T10I4D100K | 0.0001 | 6,02 | 5,99 | 1,00× | -0,03 | ruído |
| T10I4D100K | 0.0002 | 2,46 | 2,48 | 0,99× | 0,01 | ruído |
| accidents | 0.1 | 81,79 | 67,09 | 1,22× | -14,70 | melhor |
| accidents | 0.15 | 26,47 | 17,81 | 1,49× | -8,66 | melhor |
| accidents | 0.2 | 14,29 | 7,39 | 1,93× | -6,90 | melhor |
| accidents | 0.3 | 2,75 | 2,74 | 1,00× | -0,00 | ruído |
| chess | 0.35 | 98,97 | 91,27 | 1,08× | -7,70 | melhor |
| chess | 0.4 | 44,93 | 39,36 | 1,14× | -5,57 | melhor |
| chess | 0.45 | 24,67 | 18,02 | 1,37× | -6,65 | melhor |
| chess | 0.5 | 15,69 | 9,34 | 1,68× | -6,35 | melhor |
| kosarak | 0.00085 | 70,09 | 54,58 | 1,28× | -15,51 | melhor |
| kosarak | 0.0009 | 23,74 | 16,34 | 1,45× | -7,40 | melhor |
| kosarak | 0.001 | 14,05 | 7,66 | 1,84× | -6,40 | melhor |
| kosarak | 0.002 | 1,21 | 1,02 | 1,18× | -0,19 | melhor |
| mushroom | 0.01 | 574,70 | 561,28 | 1,02× | -13,42 | melhor |
| mushroom | 0.02 | 146,42 | 135,38 | 1,08× | -11,05 | melhor |
| mushroom | 0.03 | 67,36 | 59,33 | 1,14× | -8,04 | melhor |
| mushroom | 0.05 | 31,13 | 23,45 | 1,33× | -7,68 | melhor |
| retail | 3e-05 | 159,27 | 145,70 | 1,09× | -13,57 | melhor |
| retail | 5e-05 | 17,15 | 10,54 | 1,63× | -6,61 | melhor |
| retail | 0.0001 | 2,83 | 2,72 | 1,04× | -0,11 | ruído |
| retail | 0.0002 | 1,19 | 0,76 | 1,57× | -0,43 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,29× (mín. 0,99×, máx. 1,93×); soma 1.478,6 → 1.315,6 ms; 20 melhores, 0 piores, 4 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 189,91 | 180,59 | 1,05× | -9,31 | melhor |
| T10I4D100K | 5e-05 | 60,54 | 51,91 | 1,17× | -8,63 | melhor |
| T10I4D100K | 0.0001 | 28,08 | 26,54 | 1,06× | -1,54 | ruído |
| T10I4D100K | 0.0002 | 18,24 | 17,07 | 1,07× | -1,17 | ruído |
| accidents | 0.1 | 973,31 | 984,69 | 0,99× | 11,39 | ruído |
| accidents | 0.15 | 269,56 | 252,02 | 1,07× | -17,54 | ruído |
| accidents | 0.2 | 168,46 | 177,05 | 0,95× | 8,59 | ruído |
| accidents | 0.3 | 76,28 | 76,81 | 0,99× | 0,53 | ruído |
| chess | 0.35 | 436,46 | 426,68 | 1,02× | -9,78 | ruído |
| chess | 0.4 | 197,30 | 190,23 | 1,04× | -7,07 | melhor |
| chess | 0.45 | 70,87 | 63,12 | 1,12× | -7,75 | melhor |
| chess | 0.5 | 40,08 | 32,88 | 1,22× | -7,20 | melhor |
| kosarak | 0.00085 | 420,22 | 405,05 | 1,04× | -15,17 | melhor |
| kosarak | 0.0009 | 103,06 | 96,90 | 1,06× | -6,17 | melhor |
| kosarak | 0.001 | 69,65 | 63,60 | 1,10× | -6,05 | melhor |
| kosarak | 0.002 | 40,48 | 40,33 | 1,00× | -0,15 | ruído |
| mushroom | 0.01 | 1.174,59 | 1.177,16 | 1,00× | 2,57 | ruído |
| mushroom | 0.02 | 271,43 | 261,94 | 1,04× | -9,49 | melhor |
| mushroom | 0.03 | 134,84 | 125,94 | 1,07× | -8,91 | melhor |
| mushroom | 0.05 | 69,33 | 61,30 | 1,13× | -8,03 | melhor |
| retail | 3e-05 | 691,26 | 682,45 | 1,01× | -8,82 | ruído |
| retail | 5e-05 | 57,30 | 52,77 | 1,09× | -4,52 | melhor |
| retail | 0.0001 | 23,73 | 24,80 | 0,96× | 1,07 | ruído |
| retail | 0.0002 | 16,91 | 15,38 | 1,10× | -1,52 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,05× (mín. 0,95×, máx. 1,22×); soma 5.601,9 → 5.487,2 ms; 12 melhores, 0 piores, 12 dentro do ruído.

