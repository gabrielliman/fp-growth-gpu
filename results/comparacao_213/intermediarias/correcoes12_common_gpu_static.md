Comparação `results/pre_213/raw.csv` (gpu_static) → rodada das correções 1 e 2 (common, não versionada) (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,02 | 3,05 | 0,99× | 0,04 | ruído |
| T10I4D100K | 0.002 | 2,83 | 2,88 | 0,98× | 0,04 | ruído |
| T10I4D100K | 0.005 | 1,25 | 1,17 | 1,07× | -0,08 | melhor |
| T10I4D100K | 0.01 | 1,14 | 1,13 | 1,01× | -0,01 | ruído |
| accidents | 0.3 | 97,59 | 98,41 | 0,99× | 0,83 | pior |
| accidents | 0.4 | 21,46 | 21,34 | 1,01× | -0,11 | ruído |
| accidents | 0.6 | 3,41 | 3,46 | 0,98× | 0,05 | ruído |
| accidents | 0.8 | 0,67 | 0,67 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 460,79 | 465,44 | 0,99× | 4,65 | pior |
| chess | 0.6 | 122,34 | 124,19 | 0,99× | 1,84 | pior |
| chess | 0.7 | 27,11 | 27,54 | 0,98× | 0,43 | pior |
| chess | 0.8 | 6,76 | 6,86 | 0,99× | 0,10 | ruído |
| kosarak | 0.001 | 523,47 | 527,09 | 0,99× | 3,62 | pior |
| kosarak | 0.002 | 40,26 | 39,42 | 1,02× | -0,84 | ruído |
| kosarak | 0.005 | 4,35 | 4,32 | 1,01× | -0,02 | ruído |
| kosarak | 0.01 | 2,83 | 2,84 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 240,30 | 242,63 | 0,99× | 2,34 | pior |
| mushroom | 0.1 | 22,18 | 22,51 | 0,99× | 0,33 | pior |
| mushroom | 0.2 | 6,30 | 6,37 | 0,99× | 0,07 | pior |
| mushroom | 0.3 | 1,26 | 1,27 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 1,25 | 1,37 | 0,92× | 0,11 | pior |
| retail | 0.002 | 1,12 | 1,03 | 1,08× | -0,08 | ruído |
| retail | 0.005 | 0,66 | 0,78 | 0,85× | 0,11 | ruído |
| retail | 0.01 | 0,53 | 0,52 | 1,00× | -0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,85×, máx. 1,08×); soma 1.592,9 → 1.606,3 ms; 1 melhores, 9 piores, 14 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,52 | 4,57 | 0,99× | 0,05 | ruído |
| T10I4D100K | 0.002 | 4,33 | 4,39 | 0,99× | 0,06 | ruído |
| T10I4D100K | 0.005 | 2,75 | 2,66 | 1,03× | -0,09 | melhor |
| T10I4D100K | 0.01 | 2,61 | 2,58 | 1,01× | -0,03 | ruído |
| accidents | 0.3 | 101,00 | 101,82 | 0,99× | 0,82 | pior |
| accidents | 0.4 | 24,85 | 24,70 | 1,01× | -0,15 | ruído |
| accidents | 0.6 | 6,25 | 6,32 | 0,99× | 0,07 | pior |
| accidents | 0.8 | 2,79 | 2,79 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 462,33 | 466,98 | 0,99× | 4,65 | ruído |
| chess | 0.6 | 123,87 | 125,71 | 0,99× | 1,85 | pior |
| chess | 0.7 | 28,39 | 28,82 | 0,99× | 0,43 | pior |
| chess | 0.8 | 7,82 | 7,92 | 0,99× | 0,10 | ruído |
| kosarak | 0.001 | 529,01 | 532,63 | 0,99× | 3,62 | pior |
| kosarak | 0.002 | 45,06 | 44,14 | 1,02× | -0,92 | ruído |
| kosarak | 0.005 | 8,60 | 8,57 | 1,00× | -0,03 | ruído |
| kosarak | 0.01 | 6,78 | 6,80 | 1,00× | 0,02 | ruído |
| mushroom | 0.05 | 241,69 | 244,02 | 0,99× | 2,33 | pior |
| mushroom | 0.1 | 23,60 | 23,94 | 0,99× | 0,34 | pior |
| mushroom | 0.2 | 7,69 | 7,76 | 0,99× | 0,07 | ruído |
| mushroom | 0.3 | 2,34 | 2,36 | 0,99× | 0,02 | ruído |
| retail | 0.001 | 2,81 | 2,93 | 0,96× | 0,11 | pior |
| retail | 0.002 | 2,65 | 2,55 | 1,04× | -0,09 | ruído |
| retail | 0.005 | 2,06 | 2,20 | 0,94× | 0,14 | ruído |
| retail | 0.01 | 1,89 | 1,88 | 1,00× | -0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,04×); soma 1.645,7 → 1.659,1 ms; 1 melhores, 8 piores, 15 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,71 | 12,73 | 0,92× | 1,02 | ruído |
| T10I4D100K | 0.002 | 12,29 | 11,06 | 1,11× | -1,23 | ruído |
| T10I4D100K | 0.005 | 10,46 | 8,76 | 1,19× | -1,70 | ruído |
| T10I4D100K | 0.01 | 8,96 | 9,78 | 0,92× | 0,82 | ruído |
| accidents | 0.3 | 120,42 | 121,26 | 0,99× | 0,84 | ruído |
| accidents | 0.4 | 42,20 | 41,78 | 1,01× | -0,43 | ruído |
| accidents | 0.6 | 22,28 | 22,36 | 1,00× | 0,08 | ruído |
| accidents | 0.8 | 18,87 | 18,22 | 1,04× | -0,65 | ruído |
| chess | 0.5 | 477,33 | 481,96 | 0,99× | 4,63 | pior |
| chess | 0.6 | 132,37 | 134,25 | 0,99× | 1,88 | pior |
| chess | 0.7 | 32,41 | 32,75 | 0,99× | 0,34 | pior |
| chess | 0.8 | 10,54 | 10,58 | 1,00× | 0,04 | ruído |
| kosarak | 0.001 | 559,64 | 562,25 | 1,00× | 2,60 | ruído |
| kosarak | 0.002 | 65,71 | 64,11 | 1,03× | -1,61 | ruído |
| kosarak | 0.005 | 27,54 | 27,05 | 1,02× | -0,49 | ruído |
| kosarak | 0.01 | 25,37 | 25,02 | 1,01× | -0,35 | ruído |
| mushroom | 0.05 | 278,33 | 282,60 | 0,98× | 4,26 | pior |
| mushroom | 0.1 | 33,45 | 33,33 | 1,00× | -0,12 | ruído |
| mushroom | 0.2 | 12,40 | 12,32 | 1,01× | -0,08 | ruído |
| mushroom | 0.3 | 5,04 | 5,01 | 1,01× | -0,03 | ruído |
| retail | 0.001 | 9,41 | 11,89 | 0,79× | 2,48 | ruído |
| retail | 0.002 | 10,53 | 11,26 | 0,93× | 0,74 | ruído |
| retail | 0.005 | 9,49 | 8,04 | 1,18× | -1,45 | ruído |
| retail | 0.01 | 9,52 | 8,70 | 1,09× | -0,82 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,79×, máx. 1,19×); soma 1.946,3 → 1.957,1 ms; 0 melhores, 4 piores, 20 dentro do ruído.

