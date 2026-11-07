Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/g23c_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,35 | 2,44 | 0,96× | 0,09 | ruído |
| T10I4D100K | 0.002 | 2,05 | 1,95 | 1,05× | -0,10 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,54 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 1,40 | 1,28 | 1,10× | -0,12 | ruído |
| accidents | 0.3 | 13,98 | 12,49 | 1,12× | -1,49 | melhor |
| accidents | 0.4 | 8,87 | 7,89 | 1,12× | -0,98 | melhor |
| accidents | 0.6 | 3,99 | 3,45 | 1,16× | -0,55 | melhor |
| accidents | 0.8 | 0,65 | 0,64 | 1,01× | -0,01 | ruído |
| chess | 0.5 | 17,41 | 17,06 | 1,02× | -0,35 | melhor |
| chess | 0.6 | 5,21 | 4,82 | 1,08× | -0,40 | melhor |
| chess | 0.7 | 1,73 | 1,67 | 1,04× | -0,06 | melhor |
| chess | 0.8 | 0,97 | 0,97 | 0,99× | 0,01 | ruído |
| kosarak | 0.001 | 28,10 | 28,04 | 1,00× | -0,06 | ruído |
| kosarak | 0.002 | 14,38 | 14,27 | 1,01× | -0,11 | ruído |
| kosarak | 0.005 | 6,37 | 6,17 | 1,03× | -0,20 | ruído |
| kosarak | 0.01 | 4,87 | 5,01 | 0,97× | 0,13 | pior |
| mushroom | 0.05 | 9,04 | 8,98 | 1,01× | -0,06 | ruído |
| mushroom | 0.1 | 2,38 | 2,17 | 1,10× | -0,22 | melhor |
| mushroom | 0.2 | 1,28 | 1,16 | 1,11× | -0,12 | ruído |
| mushroom | 0.3 | 0,86 | 0,85 | 1,01× | -0,01 | ruído |
| retail | 0.001 | 1,65 | 1,66 | 0,99× | 0,01 | ruído |
| retail | 0.002 | 1,19 | 1,32 | 0,90× | 0,13 | ruído |
| retail | 0.005 | 0,87 | 0,81 | 1,08× | -0,07 | ruído |
| retail | 0.01 | 0,71 | 0,71 | 1,00× | 0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,03× (mín. 0,90×, máx. 1,16×); soma 131,9 → 127,3 ms; 7 melhores, 1 piores, 16 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,85 | 4,00 | 0,96× | 0,15 | ruído |
| T10I4D100K | 0.002 | 3,57 | 3,48 | 1,03× | -0,09 | ruído |
| T10I4D100K | 0.005 | 3,04 | 3,05 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.01 | 2,84 | 2,72 | 1,05× | -0,13 | ruído |
| accidents | 0.3 | 17,38 | 16,01 | 1,09× | -1,37 | melhor |
| accidents | 0.4 | 12,36 | 11,36 | 1,09× | -1,00 | melhor |
| accidents | 0.6 | 6,87 | 6,30 | 1,09× | -0,56 | melhor |
| accidents | 0.8 | 2,78 | 2,76 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 19,00 | 18,64 | 1,02× | -0,35 | melhor |
| chess | 0.6 | 6,80 | 6,41 | 1,06× | -0,39 | melhor |
| chess | 0.7 | 3,01 | 2,96 | 1,02× | -0,05 | ruído |
| chess | 0.8 | 2,02 | 2,03 | 0,99× | 0,01 | ruído |
| kosarak | 0.001 | 33,64 | 33,58 | 1,00× | -0,06 | ruído |
| kosarak | 0.002 | 19,01 | 18,90 | 1,01× | -0,11 | ruído |
| kosarak | 0.005 | 10,61 | 10,40 | 1,02× | -0,21 | ruído |
| kosarak | 0.01 | 8,83 | 8,96 | 0,99× | 0,13 | pior |
| mushroom | 0.05 | 10,48 | 10,42 | 1,01× | -0,06 | ruído |
| mushroom | 0.1 | 3,81 | 3,59 | 1,06× | -0,22 | melhor |
| mushroom | 0.2 | 2,68 | 2,55 | 1,05× | -0,13 | ruído |
| mushroom | 0.3 | 1,94 | 1,94 | 1,00× | -0,00 | ruído |
| retail | 0.001 | 3,22 | 3,21 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 2,73 | 2,83 | 0,96× | 0,10 | ruído |
| retail | 0.005 | 2,28 | 2,22 | 1,03× | -0,07 | ruído |
| retail | 0.01 | 2,08 | 2,08 | 1,00× | -0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,02× (mín. 0,96×, máx. 1,09×); soma 184,8 → 180,4 ms; 6 melhores, 1 piores, 17 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,39 | 12,43 | 1,00× | 0,04 | ruído |
| T10I4D100K | 0.002 | 11,67 | 11,79 | 0,99× | 0,11 | ruído |
| T10I4D100K | 0.005 | 10,98 | 9,48 | 1,16× | -1,49 | ruído |
| T10I4D100K | 0.01 | 10,18 | 10,09 | 1,01× | -0,09 | ruído |
| accidents | 0.3 | 36,28 | 35,54 | 1,02× | -0,74 | ruído |
| accidents | 0.4 | 29,36 | 28,39 | 1,03× | -0,96 | melhor |
| accidents | 0.6 | 23,15 | 22,13 | 1,05× | -1,01 | ruído |
| accidents | 0.8 | 18,42 | 17,82 | 1,03× | -0,60 | ruído |
| chess | 0.5 | 34,48 | 33,92 | 1,02× | -0,56 | melhor |
| chess | 0.6 | 15,82 | 15,31 | 1,03× | -0,51 | melhor |
| chess | 0.7 | 7,05 | 6,96 | 1,01× | -0,09 | melhor |
| chess | 0.8 | 4,83 | 4,93 | 0,98× | 0,10 | ruído |
| kosarak | 0.001 | 64,26 | 63,65 | 1,01× | -0,61 | ruído |
| kosarak | 0.002 | 39,93 | 39,41 | 1,01× | -0,52 | ruído |
| kosarak | 0.005 | 29,69 | 29,49 | 1,01× | -0,19 | ruído |
| kosarak | 0.01 | 27,81 | 27,97 | 0,99× | 0,16 | ruído |
| mushroom | 0.05 | 50,60 | 50,27 | 1,01× | -0,33 | ruído |
| mushroom | 0.1 | 13,40 | 13,25 | 1,01× | -0,15 | ruído |
| mushroom | 0.2 | 7,51 | 7,26 | 1,04× | -0,26 | melhor |
| mushroom | 0.3 | 4,73 | 4,83 | 0,98× | 0,10 | ruído |
| retail | 0.001 | 11,04 | 11,27 | 0,98× | 0,23 | ruído |
| retail | 0.002 | 10,31 | 10,73 | 0,96× | 0,42 | ruído |
| retail | 0.005 | 9,86 | 8,89 | 1,11× | -0,97 | ruído |
| retail | 0.01 | 9,78 | 8,50 | 1,15× | -1,28 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,96×, máx. 1,16×); soma 493,5 → 484,3 ms; 5 melhores, 0 piores, 19 dentro do ruído.

