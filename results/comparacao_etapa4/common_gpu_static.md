Comparação `results/raw.csv` (gpu_static) → `results/tmp/e4_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,14 | 1,14 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.002 | 1,15 | 1,13 | 1,02× | -0,03 | melhor |
| T10I4D100K | 0.005 | 1,09 | 1,12 | 0,97× | 0,03 | ruído |
| T10I4D100K | 0.01 | 1,08 | 1,11 | 0,98× | 0,03 | ruído |
| accidents | 0.3 | 5,06 | 1,76 | 2,88× | -3,30 | melhor |
| accidents | 0.4 | 4,96 | 1,72 | 2,89× | -3,25 | melhor |
| accidents | 0.6 | 4,46 | 1,29 | 3,46× | -3,17 | melhor |
| accidents | 0.8 | 2,64 | 0,75 | 3,52× | -1,89 | melhor |
| chess | 0.5 | 1,23 | 1,29 | 0,96× | 0,06 | pior |
| chess | 0.6 | 1,21 | 1,28 | 0,95× | 0,07 | pior |
| chess | 0.7 | 0,99 | 1,03 | 0,96× | 0,04 | pior |
| chess | 0.8 | 0,83 | 0,80 | 1,03× | -0,02 | melhor |
| kosarak | 0.001 | 4,20 | 3,38 | 1,24× | -0,82 | melhor |
| kosarak | 0.002 | 3,64 | 2,74 | 1,33× | -0,90 | melhor |
| kosarak | 0.005 | 3,33 | 2,32 | 1,43× | -1,01 | melhor |
| kosarak | 0.01 | 3,06 | 2,08 | 1,47× | -0,98 | melhor |
| mushroom | 0.05 | 1,89 | 1,15 | 1,65× | -0,75 | melhor |
| mushroom | 0.1 | 1,98 | 1,18 | 1,68× | -0,80 | melhor |
| mushroom | 0.2 | 1,92 | 1,15 | 1,67× | -0,77 | melhor |
| mushroom | 0.3 | 1,65 | 0,85 | 1,96× | -0,81 | melhor |
| retail | 0.001 | 1,16 | 1,16 | 1,00× | 0,00 | ruído |
| retail | 0.002 | 1,13 | 1,13 | 1,00× | 0,00 | ruído |
| retail | 0.005 | 1,07 | 1,05 | 1,02× | -0,02 | ruído |
| retail | 0.01 | 0,98 | 1,02 | 0,96× | 0,04 | ruído |

**Resumo (construcao):** 24 configurações; média geométrica da razão 1,39× (mín. 0,95×, máx. 3,52×); soma 51,8 → 33,6 ms; 14 melhores, 3 piores, 7 dentro do ruído.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,97 | 3,02 | 0,98× | 0,05 | ruído |
| T10I4D100K | 0.002 | 2,83 | 2,83 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.005 | 1,16 | 1,25 | 0,92× | 0,10 | ruído |
| T10I4D100K | 0.01 | 1,01 | 1,14 | 0,89× | 0,13 | pior |
| accidents | 0.3 | 97,03 | 97,59 | 0,99× | 0,56 | pior |
| accidents | 0.4 | 21,33 | 21,46 | 0,99× | 0,13 | ruído |
| accidents | 0.6 | 3,42 | 3,41 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 0,66 | 0,67 | 0,99× | 0,01 | ruído |
| chess | 0.5 | 460,00 | 460,79 | 1,00× | 0,79 | ruído |
| chess | 0.6 | 122,89 | 122,34 | 1,00× | -0,55 | melhor |
| chess | 0.7 | 27,19 | 27,11 | 1,00× | -0,08 | ruído |
| chess | 0.8 | 6,67 | 6,76 | 0,99× | 0,09 | ruído |
| kosarak | 0.001 | 518,76 | 523,47 | 0,99× | 4,71 | pior |
| kosarak | 0.002 | 38,20 | 40,26 | 0,95× | 2,06 | ruído |
| kosarak | 0.005 | 4,31 | 4,35 | 0,99× | 0,04 | ruído |
| kosarak | 0.01 | 2,83 | 2,83 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 239,71 | 240,30 | 1,00× | 0,59 | pior |
| mushroom | 0.1 | 22,02 | 22,18 | 0,99× | 0,16 | pior |
| mushroom | 0.2 | 6,26 | 6,30 | 0,99× | 0,04 | ruído |
| mushroom | 0.3 | 1,23 | 1,26 | 0,98× | 0,03 | ruído |
| retail | 0.001 | 1,45 | 1,25 | 1,16× | -0,20 | melhor |
| retail | 0.002 | 0,94 | 1,12 | 0,84× | 0,18 | pior |
| retail | 0.005 | 0,78 | 0,66 | 1,17× | -0,11 | melhor |
| retail | 0.01 | 0,52 | 0,53 | 0,99× | 0,01 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,84×, máx. 1,17×); soma 1.584,2 → 1.592,9 ms; 3 melhores, 6 piores, 15 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 13,11 | 11,71 | 1,12× | -1,41 | ruído |
| T10I4D100K | 0.002 | 12,61 | 12,29 | 1,03× | -0,32 | ruído |
| T10I4D100K | 0.005 | 10,55 | 10,46 | 1,01× | -0,10 | ruído |
| T10I4D100K | 0.01 | 9,41 | 8,96 | 1,05× | -0,45 | ruído |
| accidents | 0.3 | 123,25 | 120,42 | 1,02× | -2,83 | melhor |
| accidents | 0.4 | 44,74 | 42,20 | 1,06× | -2,54 | melhor |
| accidents | 0.6 | 24,78 | 22,28 | 1,11× | -2,50 | melhor |
| accidents | 0.8 | 20,11 | 18,87 | 1,07× | -1,24 | melhor |
| chess | 0.5 | 476,17 | 477,33 | 1,00× | 1,16 | ruído |
| chess | 0.6 | 132,95 | 132,37 | 1,00× | -0,58 | ruído |
| chess | 0.7 | 32,34 | 32,41 | 1,00× | 0,07 | ruído |
| chess | 0.8 | 10,41 | 10,54 | 0,99× | 0,12 | ruído |
| kosarak | 0.001 | 554,85 | 559,64 | 0,99× | 4,79 | pior |
| kosarak | 0.002 | 66,01 | 65,71 | 1,00× | -0,29 | ruído |
| kosarak | 0.005 | 28,06 | 27,54 | 1,02× | -0,52 | melhor |
| kosarak | 0.01 | 26,74 | 25,37 | 1,05× | -1,37 | ruído |
| mushroom | 0.05 | 278,93 | 278,33 | 1,00× | -0,60 | ruído |
| mushroom | 0.1 | 33,69 | 33,45 | 1,01× | -0,24 | ruído |
| mushroom | 0.2 | 13,07 | 12,40 | 1,05× | -0,68 | melhor |
| mushroom | 0.3 | 5,86 | 5,04 | 1,16× | -0,82 | melhor |
| retail | 0.001 | 10,58 | 9,41 | 1,12× | -1,17 | ruído |
| retail | 0.002 | 8,62 | 10,53 | 0,82× | 1,90 | ruído |
| retail | 0.005 | 7,77 | 9,49 | 0,82× | 1,72 | ruído |
| retail | 0.01 | 9,51 | 9,52 | 1,00× | 0,01 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,02× (mín. 0,82×, máx. 1,16×); soma 1.954,1 → 1.946,3 ms; 7 melhores, 1 piores, 16 dentro do ruído.

