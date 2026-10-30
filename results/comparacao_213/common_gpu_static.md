Comparação `results/pre_213/raw.csv` (gpu_static) → `results/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,02 | 3,04 | 0,99× | 0,02 | ruído |
| T10I4D100K | 0.002 | 2,83 | 2,95 | 0,96× | 0,11 | ruído |
| T10I4D100K | 0.005 | 1,25 | 1,33 | 0,94× | 0,08 | ruído |
| T10I4D100K | 0.01 | 1,14 | 1,12 | 1,01× | -0,02 | ruído |
| accidents | 0.3 | 97,59 | 99,87 | 0,98× | 2,29 | pior |
| accidents | 0.4 | 21,46 | 21,52 | 1,00× | 0,06 | ruído |
| accidents | 0.6 | 3,41 | 3,43 | 0,99× | 0,02 | ruído |
| accidents | 0.8 | 0,67 | 0,67 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 460,79 | 470,36 | 0,98× | 9,57 | pior |
| chess | 0.6 | 122,34 | 125,70 | 0,97× | 3,36 | pior |
| chess | 0.7 | 27,11 | 27,88 | 0,97× | 0,76 | pior |
| chess | 0.8 | 6,76 | 6,96 | 0,97× | 0,19 | ruído |
| kosarak | 0.001 | 523,47 | 532,62 | 0,98× | 9,14 | pior |
| kosarak | 0.002 | 40,26 | 40,97 | 0,98× | 0,71 | pior |
| kosarak | 0.005 | 4,35 | 4,29 | 1,01× | -0,05 | ruído |
| kosarak | 0.01 | 2,83 | 2,81 | 1,01× | -0,02 | ruído |
| mushroom | 0.05 | 240,30 | 150,50 | 1,60× | -89,79 | melhor |
| mushroom | 0.1 | 22,18 | 22,74 | 0,98× | 0,56 | pior |
| mushroom | 0.2 | 6,30 | 6,44 | 0,98× | 0,14 | pior |
| mushroom | 0.3 | 1,26 | 1,28 | 0,98× | 0,02 | ruído |
| retail | 0.001 | 1,25 | 1,27 | 0,98× | 0,02 | ruído |
| retail | 0.002 | 1,12 | 1,00 | 1,12× | -0,12 | ruído |
| retail | 0.005 | 0,66 | 0,68 | 0,98× | 0,02 | ruído |
| retail | 0.01 | 0,53 | 0,53 | 1,00× | 0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,94×, máx. 1,60×); soma 1.592,9 → 1.529,9 ms; 1 melhores, 8 piores, 15 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,52 | 4,54 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.002 | 4,33 | 4,45 | 0,97× | 0,12 | ruído |
| T10I4D100K | 0.005 | 2,75 | 2,82 | 0,98× | 0,07 | ruído |
| T10I4D100K | 0.01 | 2,61 | 2,55 | 1,02× | -0,06 | ruído |
| accidents | 0.3 | 101,00 | 103,28 | 0,98× | 2,28 | pior |
| accidents | 0.4 | 24,85 | 24,86 | 1,00× | 0,01 | ruído |
| accidents | 0.6 | 6,25 | 6,29 | 0,99× | 0,04 | ruído |
| accidents | 0.8 | 2,79 | 2,78 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 462,33 | 471,90 | 0,98× | 9,57 | pior |
| chess | 0.6 | 123,87 | 127,24 | 0,97× | 3,37 | pior |
| chess | 0.7 | 28,39 | 29,15 | 0,97× | 0,76 | pior |
| chess | 0.8 | 7,82 | 8,00 | 0,98× | 0,18 | pior |
| kosarak | 0.001 | 529,01 | 538,17 | 0,98× | 9,16 | pior |
| kosarak | 0.002 | 45,06 | 45,82 | 0,98× | 0,76 | pior |
| kosarak | 0.005 | 8,60 | 8,54 | 1,01× | -0,06 | ruído |
| kosarak | 0.01 | 6,78 | 6,75 | 1,01× | -0,04 | ruído |
| mushroom | 0.05 | 241,69 | 151,88 | 1,59× | -89,80 | melhor |
| mushroom | 0.1 | 23,60 | 24,17 | 0,98× | 0,57 | pior |
| mushroom | 0.2 | 7,69 | 7,82 | 0,98× | 0,13 | pior |
| mushroom | 0.3 | 2,34 | 2,36 | 0,99× | 0,02 | ruído |
| retail | 0.001 | 2,81 | 2,85 | 0,99× | 0,03 | ruído |
| retail | 0.002 | 2,65 | 2,52 | 1,05× | -0,12 | ruído |
| retail | 0.005 | 2,06 | 2,08 | 0,99× | 0,02 | ruído |
| retail | 0.01 | 1,89 | 1,89 | 1,00× | 0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,59×); soma 1.645,7 → 1.582,7 ms; 1 melhores, 9 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,71 | 13,48 | 0,87× | 1,78 | pior |
| T10I4D100K | 0.002 | 12,29 | 11,62 | 1,06× | -0,67 | ruído |
| T10I4D100K | 0.005 | 10,46 | 9,39 | 1,11× | -1,07 | ruído |
| T10I4D100K | 0.01 | 8,96 | 8,13 | 1,10× | -0,83 | ruído |
| accidents | 0.3 | 120,42 | 122,77 | 0,98× | 2,36 | pior |
| accidents | 0.4 | 42,20 | 41,88 | 1,01× | -0,32 | ruído |
| accidents | 0.6 | 22,28 | 22,77 | 0,98× | 0,50 | ruído |
| accidents | 0.8 | 18,87 | 18,60 | 1,01× | -0,27 | ruído |
| chess | 0.5 | 477,33 | 487,06 | 0,98× | 9,73 | pior |
| chess | 0.6 | 132,37 | 135,71 | 0,98× | 3,33 | pior |
| chess | 0.7 | 32,41 | 33,14 | 0,98× | 0,74 | pior |
| chess | 0.8 | 10,54 | 10,67 | 0,99× | 0,13 | pior |
| kosarak | 0.001 | 559,64 | 571,18 | 0,98× | 11,54 | pior |
| kosarak | 0.002 | 65,71 | 66,09 | 0,99× | 0,38 | ruído |
| kosarak | 0.005 | 27,54 | 27,04 | 1,02× | -0,50 | ruído |
| kosarak | 0.01 | 25,37 | 25,28 | 1,00× | -0,08 | ruído |
| mushroom | 0.05 | 278,33 | 192,84 | 1,44× | -85,49 | melhor |
| mushroom | 0.1 | 33,45 | 33,65 | 0,99× | 0,21 | ruído |
| mushroom | 0.2 | 12,40 | 12,41 | 1,00× | 0,02 | ruído |
| mushroom | 0.3 | 5,04 | 5,01 | 1,01× | -0,03 | ruído |
| retail | 0.001 | 9,41 | 11,38 | 0,83× | 1,97 | ruído |
| retail | 0.002 | 10,53 | 11,02 | 0,96× | 0,49 | ruído |
| retail | 0.005 | 9,49 | 9,80 | 0,97× | 0,30 | ruído |
| retail | 0.01 | 9,52 | 10,36 | 0,92× | 0,84 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,83×, máx. 1,44×); soma 1.946,3 → 1.891,3 ms; 1 melhores, 7 piores, 16 dentro do ruído.

