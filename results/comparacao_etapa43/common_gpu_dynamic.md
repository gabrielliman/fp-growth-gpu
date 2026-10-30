Comparação `results/pre_e43/raw.csv` (gpu_dynamic) → `results/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,60 | 2,51 | 1,04× | -0,09 | ruído |
| T10I4D100K | 0.002 | 2,20 | 2,12 | 1,04× | -0,08 | ruído |
| T10I4D100K | 0.005 | 1,55 | 1,54 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 1,30 | 1,28 | 1,02× | -0,02 | ruído |
| accidents | 0.3 | 15,79 | 16,00 | 0,99× | 0,21 | ruído |
| accidents | 0.4 | 10,22 | 10,17 | 1,01× | -0,06 | ruído |
| accidents | 0.6 | 4,15 | 4,13 | 1,01× | -0,02 | ruído |
| accidents | 0.8 | 0,68 | 0,64 | 1,06× | -0,04 | melhor |
| chess | 0.5 | 16,38 | 16,98 | 0,96× | 0,60 | ruído |
| chess | 0.6 | 5,51 | 5,12 | 1,08× | -0,39 | melhor |
| chess | 0.7 | 2,51 | 1,73 | 1,45× | -0,78 | melhor |
| chess | 0.8 | 1,70 | 0,97 | 1,74× | -0,73 | melhor |
| kosarak | 0.001 | 27,03 | 28,15 | 0,96× | 1,12 | pior |
| kosarak | 0.002 | 14,62 | 14,82 | 0,99× | 0,20 | ruído |
| kosarak | 0.005 | 8,39 | 8,34 | 1,01× | -0,05 | ruído |
| kosarak | 0.01 | 5,38 | 5,30 | 1,01× | -0,07 | ruído |
| mushroom | 0.05 | 21,96 | 10,52 | 2,09× | -11,44 | melhor |
| mushroom | 0.1 | 8,05 | 2,34 | 3,44× | -5,71 | melhor |
| mushroom | 0.2 | 4,25 | 1,31 | 3,26× | -2,95 | melhor |
| mushroom | 0.3 | 1,14 | 0,95 | 1,20× | -0,19 | ruído |
| retail | 0.001 | 1,81 | 1,64 | 1,10× | -0,17 | ruído |
| retail | 0.002 | 1,13 | 1,24 | 0,91× | 0,11 | pior |
| retail | 0.005 | 0,81 | 0,82 | 0,99× | 0,01 | ruído |
| retail | 0.01 | 0,72 | 0,71 | 1,01× | -0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,20× (mín. 0,91×, máx. 3,44×); soma 159,9 → 139,3 ms; 7 melhores, 2 piores, 15 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,10 | 4,04 | 1,02× | -0,06 | ruído |
| T10I4D100K | 0.002 | 3,75 | 3,64 | 1,03× | -0,12 | ruído |
| T10I4D100K | 0.005 | 3,04 | 3,04 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 2,75 | 2,72 | 1,01× | -0,03 | ruído |
| accidents | 0.3 | 19,20 | 19,44 | 0,99× | 0,24 | ruído |
| accidents | 0.4 | 13,68 | 13,63 | 1,00× | -0,05 | ruído |
| accidents | 0.6 | 7,01 | 7,00 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 2,79 | 2,76 | 1,01× | -0,03 | ruído |
| chess | 0.5 | 17,92 | 18,57 | 0,97× | 0,65 | ruído |
| chess | 0.6 | 7,05 | 6,71 | 1,05× | -0,34 | ruído |
| chess | 0.7 | 3,79 | 3,01 | 1,26× | -0,78 | melhor |
| chess | 0.8 | 2,76 | 2,03 | 1,36× | -0,72 | melhor |
| kosarak | 0.001 | 32,60 | 33,70 | 0,97× | 1,10 | pior |
| kosarak | 0.002 | 19,24 | 19,43 | 0,99× | 0,19 | ruído |
| kosarak | 0.005 | 12,63 | 12,59 | 1,00× | -0,04 | ruído |
| kosarak | 0.01 | 9,33 | 9,24 | 1,01× | -0,09 | ruído |
| mushroom | 0.05 | 23,39 | 11,96 | 1,96× | -11,43 | melhor |
| mushroom | 0.1 | 9,47 | 3,78 | 2,51× | -5,69 | melhor |
| mushroom | 0.2 | 5,65 | 2,70 | 2,10× | -2,96 | melhor |
| mushroom | 0.3 | 2,24 | 2,04 | 1,10× | -0,20 | melhor |
| retail | 0.001 | 3,40 | 3,20 | 1,06× | -0,20 | ruído |
| retail | 0.002 | 2,64 | 2,78 | 0,95× | 0,14 | pior |
| retail | 0.005 | 2,21 | 2,23 | 0,99× | 0,02 | ruído |
| retail | 0.01 | 2,09 | 2,08 | 1,01× | -0,02 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,13× (mín. 0,95×, máx. 2,51×); soma 212,7 → 192,3 ms; 6 melhores, 2 piores, 16 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,54 | 11,69 | 0,99× | 0,15 | ruído |
| T10I4D100K | 0.002 | 10,54 | 12,35 | 0,85× | 1,81 | ruído |
| T10I4D100K | 0.005 | 10,76 | 11,26 | 0,96× | 0,50 | ruído |
| T10I4D100K | 0.01 | 9,57 | 9,10 | 1,05× | -0,47 | ruído |
| accidents | 0.3 | 39,19 | 38,77 | 1,01× | -0,42 | ruído |
| accidents | 0.4 | 30,84 | 29,98 | 1,03× | -0,86 | ruído |
| accidents | 0.6 | 23,33 | 22,98 | 1,02× | -0,35 | ruído |
| accidents | 0.8 | 18,83 | 18,14 | 1,04× | -0,70 | ruído |
| chess | 0.5 | 33,52 | 34,42 | 0,97× | 0,90 | ruído |
| chess | 0.6 | 15,84 | 15,61 | 1,01× | -0,23 | ruído |
| chess | 0.7 | 7,92 | 7,01 | 1,13× | -0,91 | melhor |
| chess | 0.8 | 5,57 | 4,88 | 1,14× | -0,69 | melhor |
| kosarak | 0.001 | 63,58 | 64,85 | 0,98× | 1,27 | ruído |
| kosarak | 0.002 | 39,50 | 39,70 | 0,99× | 0,20 | ruído |
| kosarak | 0.005 | 31,81 | 31,59 | 1,01× | -0,23 | ruído |
| kosarak | 0.01 | 27,90 | 27,95 | 1,00× | 0,05 | ruído |
| mushroom | 0.05 | 60,92 | 52,47 | 1,16× | -8,45 | melhor |
| mushroom | 0.1 | 19,59 | 13,45 | 1,46× | -6,14 | melhor |
| mushroom | 0.2 | 10,44 | 7,40 | 1,41× | -3,04 | melhor |
| mushroom | 0.3 | 5,03 | 4,74 | 1,06× | -0,29 | melhor |
| retail | 0.001 | 12,36 | 12,26 | 1,01× | -0,10 | ruído |
| retail | 0.002 | 11,14 | 10,47 | 1,06× | -0,67 | ruído |
| retail | 0.005 | 11,21 | 9,79 | 1,14× | -1,41 | ruído |
| retail | 0.01 | 10,09 | 8,87 | 1,14× | -1,22 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,06× (mín. 0,85×, máx. 1,46×); soma 521,0 → 499,7 ms; 6 melhores, 0 piores, 18 dentro do ruído.

