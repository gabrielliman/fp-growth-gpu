Comparação `results/pre_lote/raw.csv` (gpu_dynamic) → `results/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,29 | 2,40 | 0,95× | 0,12 | ruído |
| T10I4D100K | 0.002 | 1,96 | 1,96 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,54 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 1,32 | 1,38 | 0,96× | 0,05 | ruído |
| accidents | 0.3 | 15,93 | 14,08 | 1,13× | -1,85 | ruído |
| accidents | 0.4 | 10,19 | 8,69 | 1,17× | -1,50 | melhor |
| accidents | 0.6 | 4,11 | 4,00 | 1,03× | -0,11 | melhor |
| accidents | 0.8 | 0,63 | 0,64 | 0,98× | 0,01 | ruído |
| chess | 0.5 | 16,39 | 16,50 | 0,99× | 0,10 | ruído |
| chess | 0.6 | 5,05 | 5,15 | 0,98× | 0,10 | ruído |
| chess | 0.7 | 1,73 | 1,79 | 0,97× | 0,06 | ruído |
| chess | 0.8 | 0,98 | 0,98 | 1,01× | -0,01 | ruído |
| kosarak | 0.001 | 28,01 | 27,93 | 1,00× | -0,09 | ruído |
| kosarak | 0.002 | 14,29 | 14,35 | 1,00× | 0,05 | ruído |
| kosarak | 0.005 | 8,60 | 8,12 | 1,06× | -0,48 | ruído |
| kosarak | 0.01 | 5,19 | 5,08 | 1,02× | -0,11 | melhor |
| mushroom | 0.05 | 8,94 | 9,12 | 0,98× | 0,18 | ruído |
| mushroom | 0.1 | 2,34 | 2,32 | 1,01× | -0,02 | ruído |
| mushroom | 0.2 | 1,28 | 1,27 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 0,85 | 0,86 | 0,99× | 0,01 | pior |
| retail | 0.001 | 1,63 | 1,64 | 1,00× | 0,01 | ruído |
| retail | 0.002 | 1,14 | 1,15 | 1,00× | 0,00 | ruído |
| retail | 0.005 | 0,81 | 0,81 | 1,00× | 0,00 | ruído |
| retail | 0.01 | 0,82 | 0,72 | 1,14× | -0,10 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,95×, máx. 1,17×); soma 136,0 → 132,5 ms; 3 melhores, 1 piores, 20 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,79 | 3,92 | 0,97× | 0,13 | ruído |
| T10I4D100K | 0.002 | 3,48 | 3,46 | 1,01× | -0,02 | ruído |
| T10I4D100K | 0.005 | 3,03 | 3,03 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 2,73 | 2,83 | 0,97× | 0,10 | ruído |
| accidents | 0.3 | 19,33 | 17,50 | 1,10× | -1,83 | ruído |
| accidents | 0.4 | 13,65 | 12,10 | 1,13× | -1,55 | melhor |
| accidents | 0.6 | 6,97 | 6,88 | 1,01× | -0,09 | ruído |
| accidents | 0.8 | 2,75 | 2,76 | 0,99× | 0,02 | ruído |
| chess | 0.5 | 17,93 | 18,04 | 0,99× | 0,11 | ruído |
| chess | 0.6 | 6,59 | 6,69 | 0,98× | 0,11 | ruído |
| chess | 0.7 | 3,01 | 3,07 | 0,98× | 0,06 | ruído |
| chess | 0.8 | 2,03 | 2,03 | 1,00× | -0,01 | ruído |
| kosarak | 0.001 | 33,58 | 33,50 | 1,00× | -0,08 | ruído |
| kosarak | 0.002 | 18,93 | 19,01 | 1,00× | 0,09 | ruído |
| kosarak | 0.005 | 12,85 | 12,36 | 1,04× | -0,48 | ruído |
| kosarak | 0.01 | 9,14 | 9,04 | 1,01× | -0,10 | melhor |
| mushroom | 0.05 | 10,36 | 10,55 | 0,98× | 0,19 | ruído |
| mushroom | 0.1 | 3,77 | 3,75 | 1,01× | -0,02 | ruído |
| mushroom | 0.2 | 2,67 | 2,67 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 1,94 | 1,95 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 3,20 | 3,20 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 2,66 | 2,67 | 1,00× | 0,01 | ruído |
| retail | 0.005 | 2,21 | 2,22 | 1,00× | 0,01 | ruído |
| retail | 0.01 | 2,20 | 2,10 | 1,05× | -0,10 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,13×); soma 188,8 → 185,3 ms; 2 melhores, 0 piores, 22 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,56 | 12,37 | 1,02× | -0,19 | ruído |
| T10I4D100K | 0.002 | 11,43 | 11,97 | 0,95× | 0,54 | ruído |
| T10I4D100K | 0.005 | 10,55 | 11,60 | 0,91× | 1,05 | ruído |
| T10I4D100K | 0.01 | 9,62 | 9,09 | 1,06× | -0,53 | ruído |
| accidents | 0.3 | 39,09 | 36,90 | 1,06× | -2,20 | melhor |
| accidents | 0.4 | 30,40 | 29,61 | 1,03× | -0,80 | ruído |
| accidents | 0.6 | 23,44 | 23,77 | 0,99× | 0,33 | ruído |
| accidents | 0.8 | 18,65 | 19,28 | 0,97× | 0,64 | ruído |
| chess | 0.5 | 33,35 | 33,48 | 1,00× | 0,13 | ruído |
| chess | 0.6 | 15,42 | 15,41 | 1,00× | -0,01 | ruído |
| chess | 0.7 | 7,08 | 7,04 | 1,01× | -0,04 | ruído |
| chess | 0.8 | 4,85 | 4,81 | 1,01× | -0,04 | ruído |
| kosarak | 0.001 | 63,91 | 64,04 | 1,00× | 0,13 | ruído |
| kosarak | 0.002 | 39,30 | 39,51 | 0,99× | 0,22 | ruído |
| kosarak | 0.005 | 31,72 | 31,25 | 1,02× | -0,47 | ruído |
| kosarak | 0.01 | 27,88 | 27,67 | 1,01× | -0,21 | ruído |
| mushroom | 0.05 | 51,91 | 52,53 | 0,99× | 0,61 | ruído |
| mushroom | 0.1 | 13,32 | 13,26 | 1,00× | -0,06 | ruído |
| mushroom | 0.2 | 7,40 | 7,42 | 1,00× | 0,02 | ruído |
| mushroom | 0.3 | 4,69 | 4,71 | 0,99× | 0,03 | ruído |
| retail | 0.001 | 11,20 | 12,42 | 0,90× | 1,23 | ruído |
| retail | 0.002 | 9,05 | 11,55 | 0,78× | 2,50 | ruído |
| retail | 0.005 | 8,67 | 10,79 | 0,80× | 2,12 | ruído |
| retail | 0.01 | 8,65 | 10,95 | 0,79× | 2,30 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,97× (mín. 0,78×, máx. 1,06×); soma 494,1 → 501,4 ms; 1 melhores, 0 piores, 23 dentro do ruído.

