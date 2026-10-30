Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/e4_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1,08 | 1,08 | 1,00× | -0,00 | ruído |
| T10I4D100K | 5e-05 | 1,16 | 1,15 | 1,01× | -0,01 | ruído |
| T10I4D100K | 0.0001 | 1,15 | 1,16 | 0,99× | 0,01 | ruído |
| T10I4D100K | 0.0002 | 1,14 | 1,16 | 0,99× | 0,02 | ruído |
| accidents | 0.1 | 5,91 | 2,90 | 2,03× | -3,00 | melhor |
| accidents | 0.15 | 5,69 | 2,47 | 2,30× | -3,21 | melhor |
| accidents | 0.2 | 5,47 | 2,29 | 2,39× | -3,18 | melhor |
| accidents | 0.3 | 5,05 | 1,76 | 2,86× | -3,29 | melhor |
| chess | 0.35 | 1,27 | 1,30 | 0,98× | 0,03 | pior |
| chess | 0.4 | 1,26 | 1,29 | 0,97× | 0,03 | pior |
| chess | 0.45 | 1,33 | 1,32 | 1,01× | -0,01 | ruído |
| chess | 0.5 | 1,23 | 1,31 | 0,94× | 0,08 | ruído |
| kosarak | 0.00085 | 4,19 | 3,47 | 1,21× | -0,72 | melhor |
| kosarak | 0.0009 | 4,13 | 3,36 | 1,23× | -0,77 | melhor |
| kosarak | 0.001 | 4,19 | 3,38 | 1,24× | -0,82 | melhor |
| kosarak | 0.002 | 3,63 | 2,64 | 1,37× | -0,99 | melhor |
| mushroom | 0.01 | 1,90 | 1,14 | 1,66× | -0,76 | melhor |
| mushroom | 0.02 | 1,88 | 1,14 | 1,64× | -0,73 | melhor |
| mushroom | 0.03 | 2,03 | 1,15 | 1,77× | -0,89 | melhor |
| mushroom | 0.05 | 2,00 | 1,17 | 1,71× | -0,84 | melhor |
| retail | 3e-05 | 1,21 | 1,22 | 1,00× | 0,01 | ruído |
| retail | 5e-05 | 1,21 | 1,21 | 1,00× | 0,00 | ruído |
| retail | 0.0001 | 1,29 | 1,29 | 0,99× | 0,01 | ruído |
| retail | 0.0002 | 1,28 | 1,28 | 1,00× | 0,00 | ruído |

**Resumo (construcao):** 24 configurações; média geométrica da razão 1,30× (mín. 0,94×, máx. 2,86×); soma 60,7 → 41,7 ms; 12 melhores, 2 piores, 10 dentro do ruído.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 132,92 | 135,51 | 0,98× | 2,59 | pior |
| T10I4D100K | 5e-05 | 30,71 | 31,25 | 0,98× | 0,54 | pior |
| T10I4D100K | 0.0001 | 11,50 | 11,67 | 0,99× | 0,17 | ruído |
| T10I4D100K | 0.0002 | 6,00 | 6,05 | 0,99× | 0,06 | ruído |
| accidents | 0.1 | 839,09 | 402,87 | 2,08× | -436,22 | melhor |
| accidents | 0.15 | 203,35 | 91,23 | 2,23× | -112,12 | melhor |
| accidents | 0.2 | 144,00 | 53,89 | 2,67× | -90,11 | melhor |
| accidents | 0.3 | 51,48 | 15,89 | 3,24× | -35,60 | melhor |
| chess | 0.35 | 269,48 | 272,77 | 0,99× | 3,28 | pior |
| chess | 0.4 | 123,84 | 125,28 | 0,99× | 1,44 | pior |
| chess | 0.45 | 33,01 | 33,52 | 0,98× | 0,50 | ruído |
| chess | 0.5 | 16,50 | 16,49 | 1,00× | -0,02 | ruído |
| kosarak | 0.00085 | 288,32 | 290,53 | 0,99× | 2,21 | pior |
| kosarak | 0.0009 | 47,15 | 47,43 | 0,99× | 0,28 | pior |
| kosarak | 0.001 | 27,04 | 26,83 | 1,01× | -0,21 | ruído |
| kosarak | 0.002 | 14,74 | 14,74 | 1,00× | 0,00 | ruído |
| mushroom | 0.01 | 222,46 | 221,79 | 1,00× | -0,66 | ruído |
| mushroom | 0.02 | 39,35 | 39,31 | 1,00× | -0,04 | ruído |
| mushroom | 0.03 | 28,25 | 26,50 | 1,07× | -1,75 | melhor |
| mushroom | 0.05 | 21,80 | 21,78 | 1,00× | -0,02 | ruído |
| retail | 3e-05 | 418,67 | 419,57 | 1,00× | 0,91 | ruído |
| retail | 5e-05 | 28,09 | 28,08 | 1,00× | -0,02 | ruído |
| retail | 0.0001 | 9,86 | 9,87 | 1,00× | 0,01 | ruído |
| retail | 0.0002 | 5,10 | 5,01 | 1,02× | -0,10 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,17× (mín. 0,98×, máx. 3,24×); soma 3.012,7 → 2.347,9 ms; 5 melhores, 6 piores, 13 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 180,59 | 183,88 | 0,98× | 3,29 | pior |
| T10I4D100K | 5e-05 | 51,91 | 51,97 | 1,00× | 0,06 | ruído |
| T10I4D100K | 0.0001 | 26,54 | 27,90 | 0,95× | 1,35 | ruído |
| T10I4D100K | 0.0002 | 17,07 | 16,92 | 1,01× | -0,15 | ruído |
| accidents | 0.1 | 984,69 | 538,14 | 1,83× | -446,55 | melhor |
| accidents | 0.15 | 252,02 | 139,90 | 1,80× | -112,13 | melhor |
| accidents | 0.2 | 177,05 | 84,64 | 2,09× | -92,41 | melhor |
| accidents | 0.3 | 76,81 | 39,63 | 1,94× | -37,19 | melhor |
| chess | 0.35 | 426,68 | 430,91 | 0,99× | 4,23 | ruído |
| chess | 0.4 | 190,23 | 191,58 | 0,99× | 1,35 | pior |
| chess | 0.45 | 63,12 | 64,34 | 0,98× | 1,22 | ruído |
| chess | 0.5 | 32,88 | 33,44 | 0,98× | 0,56 | ruído |
| kosarak | 0.00085 | 405,05 | 407,70 | 0,99× | 2,66 | ruído |
| kosarak | 0.0009 | 96,90 | 96,75 | 1,00× | -0,14 | ruído |
| kosarak | 0.001 | 63,60 | 63,09 | 1,01× | -0,51 | ruído |
| kosarak | 0.002 | 40,33 | 40,34 | 1,00× | 0,00 | ruído |
| mushroom | 0.01 | 1.177,16 | 1.171,05 | 1,01× | -6,11 | ruído |
| mushroom | 0.02 | 261,94 | 259,90 | 1,01× | -2,04 | melhor |
| mushroom | 0.03 | 125,94 | 124,44 | 1,01× | -1,50 | ruído |
| mushroom | 0.05 | 61,30 | 61,29 | 1,00× | -0,01 | ruído |
| retail | 3e-05 | 682,45 | 684,81 | 1,00× | 2,36 | ruído |
| retail | 5e-05 | 52,77 | 54,22 | 0,97× | 1,45 | ruído |
| retail | 0.0001 | 24,80 | 23,98 | 1,03× | -0,81 | ruído |
| retail | 0.0002 | 15,38 | 15,52 | 0,99× | 0,14 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,11× (mín. 0,95×, máx. 2,09×); soma 5.487,2 → 4.806,3 ms; 5 melhores, 2 piores, 17 dentro do ruído.

