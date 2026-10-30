Comparação `results/pre_213/raw.csv` (gpu_dynamic) → `results/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,32 | 2,29 | 1,01× | -0,03 | ruído |
| T10I4D100K | 0.002 | 1,98 | 1,96 | 1,01× | -0,02 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,54 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 1,30 | 1,32 | 0,98× | 0,02 | ruído |
| accidents | 0.3 | 15,99 | 15,93 | 1,00× | -0,06 | ruído |
| accidents | 0.4 | 10,12 | 10,19 | 0,99× | 0,07 | ruído |
| accidents | 0.6 | 4,12 | 4,11 | 1,00× | -0,00 | ruído |
| accidents | 0.8 | 0,63 | 0,63 | 1,01× | -0,00 | ruído |
| chess | 0.5 | 17,04 | 16,39 | 1,04× | -0,65 | ruído |
| chess | 0.6 | 5,17 | 5,05 | 1,02× | -0,12 | ruído |
| chess | 0.7 | 1,72 | 1,73 | 1,00× | 0,01 | ruído |
| chess | 0.8 | 1,00 | 0,98 | 1,02× | -0,01 | ruído |
| kosarak | 0.001 | 28,13 | 28,01 | 1,00× | -0,12 | ruído |
| kosarak | 0.002 | 14,55 | 14,29 | 1,02× | -0,25 | ruído |
| kosarak | 0.005 | 8,44 | 8,60 | 0,98× | 0,16 | ruído |
| kosarak | 0.01 | 5,40 | 5,19 | 1,04× | -0,21 | ruído |
| mushroom | 0.05 | 10,56 | 8,94 | 1,18× | -1,62 | melhor |
| mushroom | 0.1 | 2,29 | 2,34 | 0,98× | 0,05 | ruído |
| mushroom | 0.2 | 1,28 | 1,28 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 0,97 | 0,85 | 1,14× | -0,12 | ruído |
| retail | 0.001 | 1,64 | 1,63 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 1,16 | 1,14 | 1,01× | -0,02 | ruído |
| retail | 0.005 | 0,81 | 0,81 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 0,72 | 0,82 | 0,88× | 0,10 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,88×, máx. 1,18×); soma 138,9 → 136,0 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,84 | 3,79 | 1,01× | -0,05 | ruído |
| T10I4D100K | 0.002 | 3,48 | 3,48 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.005 | 3,03 | 3,03 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 2,74 | 2,73 | 1,00× | -0,01 | ruído |
| accidents | 0.3 | 19,39 | 19,33 | 1,00× | -0,05 | ruído |
| accidents | 0.4 | 13,58 | 13,65 | 0,99× | 0,08 | ruído |
| accidents | 0.6 | 6,98 | 6,97 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 2,77 | 2,75 | 1,01× | -0,02 | ruído |
| chess | 0.5 | 18,62 | 17,93 | 1,04× | -0,69 | ruído |
| chess | 0.6 | 6,75 | 6,59 | 1,03× | -0,17 | ruído |
| chess | 0.7 | 3,00 | 3,01 | 1,00× | 0,01 | ruído |
| chess | 0.8 | 2,04 | 2,03 | 1,00× | -0,01 | ruído |
| kosarak | 0.001 | 33,68 | 33,58 | 1,00× | -0,10 | ruído |
| kosarak | 0.002 | 19,21 | 18,93 | 1,01× | -0,28 | ruído |
| kosarak | 0.005 | 12,68 | 12,85 | 0,99× | 0,16 | ruído |
| kosarak | 0.01 | 9,38 | 9,14 | 1,03× | -0,24 | ruído |
| mushroom | 0.05 | 11,99 | 10,36 | 1,16× | -1,63 | melhor |
| mushroom | 0.1 | 3,72 | 3,77 | 0,99× | 0,05 | ruído |
| mushroom | 0.2 | 2,67 | 2,67 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 2,05 | 1,94 | 1,06× | -0,12 | ruído |
| retail | 0.001 | 3,19 | 3,20 | 1,00× | 0,00 | ruído |
| retail | 0.002 | 2,69 | 2,66 | 1,01× | -0,03 | ruído |
| retail | 0.005 | 2,21 | 2,21 | 1,00× | -0,01 | ruído |
| retail | 0.01 | 2,09 | 2,20 | 0,95× | 0,11 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,95×, máx. 1,16×); soma 191,8 → 188,8 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,03 | 12,56 | 0,88× | 1,53 | ruído |
| T10I4D100K | 0.002 | 10,24 | 11,43 | 0,90× | 1,19 | ruído |
| T10I4D100K | 0.005 | 11,10 | 10,55 | 1,05× | -0,55 | ruído |
| T10I4D100K | 0.01 | 10,04 | 9,62 | 1,04× | -0,42 | ruído |
| accidents | 0.3 | 39,02 | 39,09 | 1,00× | 0,07 | ruído |
| accidents | 0.4 | 30,29 | 30,40 | 1,00× | 0,11 | ruído |
| accidents | 0.6 | 23,36 | 23,44 | 1,00× | 0,09 | ruído |
| accidents | 0.8 | 19,04 | 18,65 | 1,02× | -0,39 | ruído |
| chess | 0.5 | 34,44 | 33,35 | 1,03× | -1,08 | ruído |
| chess | 0.6 | 15,71 | 15,42 | 1,02× | -0,29 | ruído |
| chess | 0.7 | 7,02 | 7,08 | 0,99× | 0,06 | ruído |
| chess | 0.8 | 4,82 | 4,85 | 1,00× | 0,02 | ruído |
| kosarak | 0.001 | 65,09 | 63,91 | 1,02× | -1,18 | ruído |
| kosarak | 0.002 | 40,19 | 39,30 | 1,02× | -0,89 | ruído |
| kosarak | 0.005 | 31,22 | 31,72 | 0,98× | 0,50 | ruído |
| kosarak | 0.01 | 28,59 | 27,88 | 1,03× | -0,72 | ruído |
| mushroom | 0.05 | 52,31 | 51,91 | 1,01× | -0,39 | ruído |
| mushroom | 0.1 | 13,31 | 13,32 | 1,00× | 0,01 | ruído |
| mushroom | 0.2 | 7,35 | 7,40 | 0,99× | 0,05 | ruído |
| mushroom | 0.3 | 4,81 | 4,69 | 1,03× | -0,13 | ruído |
| retail | 0.001 | 9,88 | 11,20 | 0,88× | 1,31 | ruído |
| retail | 0.002 | 9,86 | 9,05 | 1,09× | -0,81 | ruído |
| retail | 0.005 | 10,77 | 8,67 | 1,24× | -2,10 | ruído |
| retail | 0.01 | 10,08 | 8,65 | 1,16× | -1,43 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,88×, máx. 1,24×); soma 499,6 → 494,1 ms; 0 melhores, 0 piores, 24 dentro do ruído.

