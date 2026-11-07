Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/g23_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,32 | 2,35 | 0,99× | 0,03 | ruído |
| T10I4D100K | 0.002 | 2,04 | 2,05 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,54 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 1,28 | 1,40 | 0,91× | 0,12 | ruído |
| accidents | 0.3 | 14,77 | 13,98 | 1,06× | -0,79 | ruído |
| accidents | 0.4 | 8,65 | 8,87 | 0,97× | 0,22 | ruído |
| accidents | 0.6 | 4,00 | 3,99 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 0,64 | 0,65 | 0,99× | 0,01 | ruído |
| chess | 0.5 | 17,35 | 17,41 | 1,00× | 0,06 | ruído |
| chess | 0.6 | 5,25 | 5,21 | 1,01× | -0,04 | ruído |
| chess | 0.7 | 1,74 | 1,73 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 0,97 | 0,97 | 1,01× | -0,01 | ruído |
| kosarak | 0.001 | 27,76 | 28,10 | 0,99× | 0,34 | ruído |
| kosarak | 0.002 | 14,49 | 14,38 | 1,01× | -0,11 | ruído |
| kosarak | 0.005 | 7,28 | 6,37 | 1,14× | -0,91 | melhor |
| kosarak | 0.01 | 4,92 | 4,87 | 1,01× | -0,05 | ruído |
| mushroom | 0.05 | 9,12 | 9,04 | 1,01× | -0,08 | ruído |
| mushroom | 0.1 | 2,30 | 2,38 | 0,96× | 0,09 | ruído |
| mushroom | 0.2 | 1,27 | 1,28 | 0,99× | 0,01 | ruído |
| mushroom | 0.3 | 0,86 | 0,86 | 1,00× | -0,00 | ruído |
| retail | 0.001 | 1,75 | 1,65 | 1,06× | -0,10 | ruído |
| retail | 0.002 | 1,14 | 1,19 | 0,96× | 0,05 | ruído |
| retail | 0.005 | 0,90 | 0,87 | 1,03× | -0,03 | ruído |
| retail | 0.01 | 0,76 | 0,71 | 1,07× | -0,05 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,91×, máx. 1,14×); soma 133,1 → 131,9 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,84 | 3,85 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.002 | 3,55 | 3,57 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.005 | 3,04 | 3,04 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 2,72 | 2,84 | 0,96× | 0,13 | ruído |
| accidents | 0.3 | 18,19 | 17,38 | 1,05× | -0,81 | ruído |
| accidents | 0.4 | 12,14 | 12,36 | 0,98× | 0,22 | ruído |
| accidents | 0.6 | 6,87 | 6,87 | 1,00× | -0,00 | ruído |
| accidents | 0.8 | 2,77 | 2,78 | 1,00× | 0,01 | ruído |
| chess | 0.5 | 18,93 | 19,00 | 1,00× | 0,07 | ruído |
| chess | 0.6 | 6,83 | 6,80 | 1,00× | -0,03 | ruído |
| chess | 0.7 | 3,02 | 3,01 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 2,03 | 2,02 | 1,01× | -0,01 | ruído |
| kosarak | 0.001 | 33,31 | 33,64 | 0,99× | 0,33 | ruído |
| kosarak | 0.002 | 19,10 | 19,01 | 1,01× | -0,10 | ruído |
| kosarak | 0.005 | 11,53 | 10,61 | 1,09× | -0,92 | melhor |
| kosarak | 0.01 | 8,88 | 8,83 | 1,01× | -0,05 | ruído |
| mushroom | 0.05 | 10,56 | 10,48 | 1,01× | -0,08 | ruído |
| mushroom | 0.1 | 3,73 | 3,81 | 0,98× | 0,09 | ruído |
| mushroom | 0.2 | 2,66 | 2,68 | 0,99× | 0,02 | ruído |
| mushroom | 0.3 | 1,95 | 1,94 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 3,31 | 3,22 | 1,03× | -0,09 | ruído |
| retail | 0.002 | 2,66 | 2,73 | 0,97× | 0,07 | ruído |
| retail | 0.005 | 2,34 | 2,28 | 1,03× | -0,06 | ruído |
| retail | 0.01 | 2,13 | 2,08 | 1,02× | -0,05 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,09×); soma 186,1 → 184,8 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,31 | 12,39 | 0,91× | 1,07 | ruído |
| T10I4D100K | 0.002 | 11,70 | 11,67 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.005 | 9,04 | 10,98 | 0,82× | 1,94 | ruído |
| T10I4D100K | 0.01 | 9,33 | 10,18 | 0,92× | 0,84 | ruído |
| accidents | 0.3 | 37,37 | 36,28 | 1,03× | -1,08 | ruído |
| accidents | 0.4 | 29,21 | 29,36 | 1,00× | 0,14 | ruído |
| accidents | 0.6 | 23,11 | 23,15 | 1,00× | 0,03 | ruído |
| accidents | 0.8 | 18,82 | 18,42 | 1,02× | -0,40 | ruído |
| chess | 0.5 | 34,66 | 34,48 | 1,01× | -0,18 | ruído |
| chess | 0.6 | 15,65 | 15,82 | 0,99× | 0,17 | ruído |
| chess | 0.7 | 7,04 | 7,05 | 1,00× | 0,01 | ruído |
| chess | 0.8 | 4,80 | 4,83 | 0,99× | 0,03 | ruído |
| kosarak | 0.001 | 63,87 | 64,26 | 0,99× | 0,39 | ruído |
| kosarak | 0.002 | 39,87 | 39,93 | 1,00× | 0,06 | ruído |
| kosarak | 0.005 | 30,41 | 29,69 | 1,02× | -0,72 | ruído |
| kosarak | 0.01 | 27,80 | 27,81 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 51,87 | 50,60 | 1,03× | -1,27 | melhor |
| mushroom | 0.1 | 13,29 | 13,40 | 0,99× | 0,11 | ruído |
| mushroom | 0.2 | 7,38 | 7,51 | 0,98× | 0,13 | ruído |
| mushroom | 0.3 | 4,68 | 4,73 | 0,99× | 0,05 | ruído |
| retail | 0.001 | 12,71 | 11,04 | 1,15× | -1,67 | ruído |
| retail | 0.002 | 11,73 | 10,31 | 1,14× | -1,42 | ruído |
| retail | 0.005 | 9,19 | 9,86 | 0,93× | 0,66 | ruído |
| retail | 0.01 | 9,10 | 9,78 | 0,93× | 0,68 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,82×, máx. 1,15×); soma 494,0 → 493,5 ms; 1 melhores, 0 piores, 23 dentro do ruído.

