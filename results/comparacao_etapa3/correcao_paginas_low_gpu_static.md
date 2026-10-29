Comparação `results/tmp/e3_low/raw.csv` (gpu_static) → `results/tmp/e3b_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 13,47 | 13,67 | 0,99× | 0,20 | pior |
| T10I4D100K | 5e-05 | 3,89 | 3,98 | 0,98× | 0,09 | pior |
| T10I4D100K | 0.0001 | 1,50 | 1,57 | 0,96× | 0,06 | ruído |
| T10I4D100K | 0.0002 | 1,22 | 1,19 | 1,02× | -0,02 | ruído |
| accidents | 0.1 | 43,97 | 44,20 | 0,99× | 0,23 | pior |
| accidents | 0.15 | 8,53 | 8,64 | 0,99× | 0,11 | pior |
| accidents | 0.2 | 3,05 | 3,10 | 0,98× | 0,05 | ruído |
| accidents | 0.3 | 1,33 | 1,40 | 0,96× | 0,06 | pior |
| chess | 0.35 | 58,86 | 59,23 | 0,99× | 0,37 | pior |
| chess | 0.4 | 22,58 | 22,76 | 0,99× | 0,18 | ruído |
| chess | 0.45 | 8,48 | 8,52 | 1,00× | 0,04 | ruído |
| chess | 0.5 | 3,93 | 3,94 | 1,00× | 0,02 | ruído |
| kosarak | 0.00085 | 35,13 | 35,39 | 0,99× | 0,26 | pior |
| kosarak | 0.0009 | 7,94 | 8,10 | 0,98× | 0,16 | ruído |
| kosarak | 0.001 | 3,85 | 3,92 | 0,98× | 0,07 | pior |
| kosarak | 0.002 | 1,15 | 1,15 | 1,00× | 0,00 | ruído |
| mushroom | 0.01 | 367,50 | 370,24 | 0,99× | 2,74 | pior |
| mushroom | 0.02 | 79,91 | 80,55 | 0,99× | 0,64 | pior |
| mushroom | 0.03 | 33,46 | 33,65 | 0,99× | 0,19 | pior |
| mushroom | 0.05 | 11,18 | 11,29 | 0,99× | 0,11 | pior |
| retail | 3e-05 | 105,07 | 105,79 | 0,99× | 0,72 | ruído |
| retail | 5e-05 | 4,76 | 4,86 | 0,98× | 0,11 | ruído |
| retail | 0.0001 | 1,65 | 1,71 | 0,97× | 0,05 | pior |
| retail | 0.0002 | 0,73 | 0,77 | 0,96× | 0,03 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 0,99× (mín. 0,96×, máx. 1,02×); soma 823,2 → 829,6 ms; 0 melhores, 14 piores, 10 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 34,15 | 25,57 | 1,34× | -8,58 | melhor |
| T10I4D100K | 5e-05 | 15,84 | 9,53 | 1,66× | -6,31 | melhor |
| T10I4D100K | 0.0001 | 5,86 | 5,93 | 0,99× | 0,07 | ruído |
| T10I4D100K | 0.0002 | 2,46 | 2,45 | 1,00× | -0,01 | ruído |
| accidents | 0.1 | 81,21 | 66,75 | 1,22× | -14,47 | melhor |
| accidents | 0.15 | 25,82 | 17,78 | 1,45× | -8,03 | melhor |
| accidents | 0.2 | 13,86 | 7,31 | 1,90× | -6,55 | melhor |
| accidents | 0.3 | 2,68 | 2,77 | 0,97× | 0,09 | ruído |
| chess | 0.35 | 99,41 | 92,21 | 1,08× | -7,20 | melhor |
| chess | 0.4 | 45,49 | 39,18 | 1,16× | -6,30 | melhor |
| chess | 0.45 | 25,10 | 18,05 | 1,39× | -7,05 | melhor |
| chess | 0.5 | 15,83 | 9,20 | 1,72× | -6,63 | melhor |
| kosarak | 0.00085 | 70,16 | 55,03 | 1,28× | -15,13 | melhor |
| kosarak | 0.0009 | 23,55 | 16,39 | 1,44× | -7,16 | melhor |
| kosarak | 0.001 | 14,40 | 7,84 | 1,84× | -6,56 | melhor |
| kosarak | 0.002 | 1,22 | 0,86 | 1,42× | -0,36 | melhor |
| mushroom | 0.01 | 572,53 | 558,34 | 1,03× | -14,19 | melhor |
| mushroom | 0.02 | 144,70 | 134,56 | 1,08× | -10,14 | melhor |
| mushroom | 0.03 | 66,39 | 59,53 | 1,12× | -6,86 | melhor |
| mushroom | 0.05 | 31,20 | 23,75 | 1,31× | -7,44 | melhor |
| retail | 3e-05 | 159,26 | 148,62 | 1,07× | -10,64 | melhor |
| retail | 5e-05 | 16,80 | 10,21 | 1,65× | -6,59 | melhor |
| retail | 0.0001 | 2,80 | 2,77 | 1,01× | -0,04 | ruído |
| retail | 0.0002 | 1,16 | 0,75 | 1,55× | -0,41 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,29× (mín. 0,97×, máx. 1,90×); soma 1.471,9 → 1.315,4 ms; 20 melhores, 0 piores, 4 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 340,34 | 331,19 | 1,03× | -9,15 | melhor |
| T10I4D100K | 5e-05 | 79,93 | 74,75 | 1,07× | -5,17 | melhor |
| T10I4D100K | 0.0001 | 30,97 | 32,15 | 0,96× | 1,18 | ruído |
| T10I4D100K | 0.0002 | 17,18 | 18,24 | 0,94× | 1,06 | ruído |
| accidents | 0.1 | 9.716,46 | 9.649,30 | 1,01× | -67,16 | melhor |
| accidents | 0.15 | 1.135,68 | 1.121,58 | 1,01× | -14,10 | melhor |
| accidents | 0.2 | 575,52 | 568,80 | 1,01× | -6,72 | melhor |
| accidents | 0.3 | 123,52 | 123,32 | 1,00× | -0,20 | ruído |
| chess | 0.35 | 6.265,97 | 6.222,19 | 1,01× | -43,79 | melhor |
| chess | 0.4 | 2.922,77 | 2.893,50 | 1,01× | -29,27 | melhor |
| chess | 0.45 | 927,30 | 912,12 | 1,02× | -15,18 | ruído |
| chess | 0.5 | 482,68 | 473,97 | 1,02× | -8,72 | melhor |
| kosarak | 0.00085 | 9.588,54 | 9.481,44 | 1,01× | -107,10 | melhor |
| kosarak | 0.0009 | 989,82 | 981,94 | 1,01× | -7,88 | ruído |
| kosarak | 0.001 | 562,70 | 558,35 | 1,01× | -4,35 | ruído |
| kosarak | 0.002 | 66,89 | 64,62 | 1,04× | -2,27 | ruído |
| mushroom | 0.01 | 6.887,07 | 6.891,49 | 1,00× | 4,41 | ruído |
| mushroom | 0.02 | 1.200,45 | 1.185,29 | 1,01× | -15,16 | ruído |
| mushroom | 0.03 | 463,56 | 457,58 | 1,01× | -5,97 | melhor |
| mushroom | 0.05 | 286,44 | 279,00 | 1,03× | -7,44 | melhor |
| retail | 3e-05 | 5.902,31 | 5.875,05 | 1,00× | -27,26 | ruído |
| retail | 5e-05 | 433,05 | 423,04 | 1,02× | -10,02 | melhor |
| retail | 0.0001 | 42,81 | 43,57 | 0,98× | 0,77 | ruído |
| retail | 0.0002 | 14,42 | 15,53 | 0,93× | 1,11 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,93×, máx. 1,07×); soma 49.056,4 → 48.678,0 ms; 12 melhores, 0 piores, 12 dentro do ruído.

