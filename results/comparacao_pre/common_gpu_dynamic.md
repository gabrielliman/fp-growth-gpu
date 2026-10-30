Comparação `results/pre_pre/raw.csv` (gpu_dynamic) → `results/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,40 | 2,32 | 1,04× | -0,09 | ruído |
| T10I4D100K | 0.002 | 1,96 | 2,04 | 0,96× | 0,09 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,54 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 1,38 | 1,28 | 1,08× | -0,10 | ruído |
| accidents | 0.3 | 14,08 | 14,77 | 0,95× | 0,70 | ruído |
| accidents | 0.4 | 8,69 | 8,65 | 1,00× | -0,04 | ruído |
| accidents | 0.6 | 4,00 | 4,00 | 1,00× | -0,00 | ruído |
| accidents | 0.8 | 0,64 | 0,64 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 16,50 | 17,35 | 0,95× | 0,85 | ruído |
| chess | 0.6 | 5,15 | 5,25 | 0,98× | 0,10 | ruído |
| chess | 0.7 | 1,79 | 1,74 | 1,03× | -0,05 | ruído |
| chess | 0.8 | 0,98 | 0,97 | 1,00× | -0,00 | ruído |
| kosarak | 0.001 | 27,93 | 27,76 | 1,01× | -0,16 | ruído |
| kosarak | 0.002 | 14,35 | 14,49 | 0,99× | 0,14 | ruído |
| kosarak | 0.005 | 8,12 | 7,28 | 1,12× | -0,84 | melhor |
| kosarak | 0.01 | 5,08 | 4,92 | 1,03× | -0,16 | ruído |
| mushroom | 0.05 | 9,12 | 9,12 | 1,00× | 0,01 | ruído |
| mushroom | 0.1 | 2,32 | 2,30 | 1,01× | -0,03 | ruído |
| mushroom | 0.2 | 1,27 | 1,27 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 0,86 | 0,86 | 1,00× | 0,00 | ruído |
| retail | 0.001 | 1,64 | 1,75 | 0,94× | 0,11 | ruído |
| retail | 0.002 | 1,15 | 1,14 | 1,00× | -0,00 | ruído |
| retail | 0.005 | 0,81 | 0,90 | 0,90× | 0,09 | ruído |
| retail | 0.01 | 0,72 | 0,76 | 0,95× | 0,04 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,90×, máx. 1,12×); soma 132,5 → 133,1 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,92 | 3,84 | 1,02× | -0,07 | ruído |
| T10I4D100K | 0.002 | 3,46 | 3,55 | 0,98× | 0,09 | ruído |
| T10I4D100K | 0.005 | 3,03 | 3,04 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.01 | 2,83 | 2,72 | 1,04× | -0,11 | ruído |
| accidents | 0.3 | 17,50 | 18,19 | 0,96× | 0,69 | ruído |
| accidents | 0.4 | 12,10 | 12,14 | 1,00× | 0,04 | ruído |
| accidents | 0.6 | 6,88 | 6,87 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 2,76 | 2,77 | 1,00× | 0,01 | ruído |
| chess | 0.5 | 18,04 | 18,93 | 0,95× | 0,89 | ruído |
| chess | 0.6 | 6,69 | 6,83 | 0,98× | 0,14 | ruído |
| chess | 0.7 | 3,07 | 3,02 | 1,01× | -0,04 | ruído |
| chess | 0.8 | 2,03 | 2,03 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 33,50 | 33,31 | 1,01× | -0,19 | ruído |
| kosarak | 0.002 | 19,01 | 19,10 | 1,00× | 0,09 | ruído |
| kosarak | 0.005 | 12,36 | 11,53 | 1,07× | -0,83 | melhor |
| kosarak | 0.01 | 9,04 | 8,88 | 1,02× | -0,16 | ruído |
| mushroom | 0.05 | 10,55 | 10,56 | 1,00× | 0,01 | ruído |
| mushroom | 0.1 | 3,75 | 3,73 | 1,01× | -0,02 | ruído |
| mushroom | 0.2 | 2,67 | 2,66 | 1,00× | -0,01 | ruído |
| mushroom | 0.3 | 1,95 | 1,95 | 1,00× | 0,00 | ruído |
| retail | 0.001 | 3,20 | 3,31 | 0,97× | 0,11 | ruído |
| retail | 0.002 | 2,67 | 2,66 | 1,00× | -0,01 | ruído |
| retail | 0.005 | 2,22 | 2,34 | 0,95× | 0,13 | ruído |
| retail | 0.01 | 2,10 | 2,13 | 0,99× | 0,03 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,07×); soma 185,3 → 186,1 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,37 | 11,31 | 1,09× | -1,06 | ruído |
| T10I4D100K | 0.002 | 11,97 | 11,70 | 1,02× | -0,27 | ruído |
| T10I4D100K | 0.005 | 11,60 | 9,04 | 1,28× | -2,56 | ruído |
| T10I4D100K | 0.01 | 9,09 | 9,33 | 0,97× | 0,24 | ruído |
| accidents | 0.3 | 36,90 | 37,37 | 0,99× | 0,47 | ruído |
| accidents | 0.4 | 29,61 | 29,21 | 1,01× | -0,39 | ruído |
| accidents | 0.6 | 23,77 | 23,11 | 1,03× | -0,65 | ruído |
| accidents | 0.8 | 19,28 | 18,82 | 1,02× | -0,46 | ruído |
| chess | 0.5 | 33,48 | 34,66 | 0,97× | 1,18 | ruído |
| chess | 0.6 | 15,41 | 15,65 | 0,98× | 0,24 | ruído |
| chess | 0.7 | 7,04 | 7,04 | 1,00× | 0,00 | ruído |
| chess | 0.8 | 4,81 | 4,80 | 1,00× | -0,01 | ruído |
| kosarak | 0.001 | 64,04 | 63,87 | 1,00× | -0,18 | ruído |
| kosarak | 0.002 | 39,51 | 39,87 | 0,99× | 0,36 | ruído |
| kosarak | 0.005 | 31,25 | 30,41 | 1,03× | -0,84 | ruído |
| kosarak | 0.01 | 27,67 | 27,80 | 1,00× | 0,14 | ruído |
| mushroom | 0.05 | 52,53 | 51,87 | 1,01× | -0,65 | ruído |
| mushroom | 0.1 | 13,26 | 13,29 | 1,00× | 0,03 | ruído |
| mushroom | 0.2 | 7,42 | 7,38 | 1,00× | -0,03 | ruído |
| mushroom | 0.3 | 4,71 | 4,68 | 1,01× | -0,03 | ruído |
| retail | 0.001 | 12,42 | 12,71 | 0,98× | 0,29 | ruído |
| retail | 0.002 | 11,55 | 11,73 | 0,98× | 0,18 | ruído |
| retail | 0.005 | 10,79 | 9,19 | 1,17× | -1,60 | ruído |
| retail | 0.01 | 10,95 | 9,10 | 1,20× | -1,85 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,03× (mín. 0,97×, máx. 1,28×); soma 501,4 → 494,0 ms; 0 melhores, 0 piores, 24 dentro do ruído.

