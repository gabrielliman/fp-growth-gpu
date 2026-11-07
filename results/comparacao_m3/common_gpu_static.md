Comparação `results/raw.csv` (gpu_static) → `results/tmp/gm3_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,06 | 3,13 | 0,98× | 0,07 | ruído |
| T10I4D100K | 0.002 | 3,08 | 2,87 | 1,07× | -0,20 | melhor |
| T10I4D100K | 0.005 | 1,18 | 1,26 | 0,94× | 0,08 | ruído |
| T10I4D100K | 0.01 | 1,02 | 1,02 | 1,01× | -0,01 | ruído |
| accidents | 0.3 | 100,16 | 98,51 | 1,02× | -1,65 | melhor |
| accidents | 0.4 | 21,67 | 21,67 | 1,00× | -0,00 | ruído |
| accidents | 0.6 | 3,26 | 3,24 | 1,00× | -0,02 | ruído |
| accidents | 0.8 | 0,68 | 0,68 | 1,01× | -0,00 | ruído |
| chess | 0.5 | 476,02 | 471,66 | 1,01× | -4,36 | melhor |
| chess | 0.6 | 127,45 | 125,93 | 1,01× | -1,51 | melhor |
| chess | 0.7 | 28,35 | 27,86 | 1,02× | -0,49 | melhor |
| chess | 0.8 | 7,06 | 6,93 | 1,02× | -0,13 | ruído |
| kosarak | 0.001 | 542,29 | 531,21 | 1,02× | -11,08 | melhor |
| kosarak | 0.002 | 38,76 | 38,23 | 1,01× | -0,53 | melhor |
| kosarak | 0.005 | 4,34 | 4,32 | 1,00× | -0,02 | ruído |
| kosarak | 0.01 | 2,82 | 2,83 | 1,00× | 0,01 | ruído |
| mushroom | 0.05 | 152,32 | 150,55 | 1,01× | -1,78 | melhor |
| mushroom | 0.1 | 23,07 | 22,74 | 1,01× | -0,33 | melhor |
| mushroom | 0.2 | 6,52 | 6,45 | 1,01× | -0,08 | melhor |
| mushroom | 0.3 | 1,31 | 1,28 | 1,02× | -0,03 | ruído |
| retail | 0.001 | 1,27 | 1,30 | 0,98× | 0,03 | ruído |
| retail | 0.002 | 0,94 | 0,94 | 1,00× | -0,00 | ruído |
| retail | 0.005 | 0,67 | 0,83 | 0,81× | 0,16 | pior |
| retail | 0.01 | 0,53 | 0,53 | 1,00× | 0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,81×, máx. 1,07×); soma 1.547,8 → 1.526,0 ms; 10 melhores, 1 piores, 13 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,58 | 4,64 | 0,99× | 0,06 | ruído |
| T10I4D100K | 0.002 | 4,61 | 4,38 | 1,05× | -0,23 | ruído |
| T10I4D100K | 0.005 | 2,67 | 2,74 | 0,97× | 0,07 | ruído |
| T10I4D100K | 0.01 | 2,48 | 2,46 | 1,01× | -0,02 | ruído |
| accidents | 0.3 | 103,55 | 101,91 | 1,02× | -1,63 | melhor |
| accidents | 0.4 | 25,12 | 25,14 | 1,00× | 0,02 | ruído |
| accidents | 0.6 | 6,11 | 6,10 | 1,00× | -0,01 | ruído |
| accidents | 0.8 | 2,81 | 2,81 | 1,00× | 0,00 | ruído |
| chess | 0.5 | 477,55 | 473,21 | 1,01× | -4,34 | melhor |
| chess | 0.6 | 128,98 | 127,47 | 1,01× | -1,51 | melhor |
| chess | 0.7 | 29,64 | 29,16 | 1,02× | -0,48 | melhor |
| chess | 0.8 | 8,12 | 7,98 | 1,02× | -0,14 | melhor |
| kosarak | 0.001 | 547,84 | 536,76 | 1,02× | -11,08 | melhor |
| kosarak | 0.002 | 43,41 | 42,92 | 1,01× | -0,49 | melhor |
| kosarak | 0.005 | 8,59 | 8,58 | 1,00× | -0,02 | ruído |
| kosarak | 0.01 | 6,76 | 6,78 | 1,00× | 0,02 | ruído |
| mushroom | 0.05 | 153,71 | 151,94 | 1,01× | -1,78 | melhor |
| mushroom | 0.1 | 24,50 | 24,18 | 1,01× | -0,32 | melhor |
| mushroom | 0.2 | 7,91 | 7,84 | 1,01× | -0,07 | melhor |
| mushroom | 0.3 | 2,40 | 2,39 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 2,83 | 2,85 | 0,99× | 0,02 | ruído |
| retail | 0.002 | 2,45 | 2,48 | 0,99× | 0,03 | ruído |
| retail | 0.005 | 2,07 | 2,23 | 0,93× | 0,16 | ruído |
| retail | 0.01 | 1,90 | 1,90 | 1,00× | 0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,93×, máx. 1,05×); soma 1.600,6 → 1.578,8 ms; 10 melhores, 0 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,95 | 13,91 | 0,86× | 1,96 | ruído |
| T10I4D100K | 0.002 | 13,19 | 12,50 | 1,05× | -0,69 | ruído |
| T10I4D100K | 0.005 | 11,00 | 10,02 | 1,10× | -0,98 | ruído |
| T10I4D100K | 0.01 | 10,47 | 8,91 | 1,18× | -1,56 | ruído |
| accidents | 0.3 | 122,74 | 121,81 | 1,01× | -0,92 | melhor |
| accidents | 0.4 | 42,35 | 42,11 | 1,01× | -0,25 | ruído |
| accidents | 0.6 | 22,09 | 21,96 | 1,01× | -0,12 | ruído |
| accidents | 0.8 | 18,96 | 18,12 | 1,05× | -0,83 | ruído |
| chess | 0.5 | 492,47 | 488,81 | 1,01× | -3,66 | melhor |
| chess | 0.6 | 137,32 | 136,14 | 1,01× | -1,18 | melhor |
| chess | 0.7 | 33,70 | 33,10 | 1,02× | -0,60 | melhor |
| chess | 0.8 | 10,85 | 10,69 | 1,02× | -0,16 | melhor |
| kosarak | 0.001 | 578,44 | 566,95 | 1,02× | -11,49 | melhor |
| kosarak | 0.002 | 63,67 | 63,33 | 1,01× | -0,34 | ruído |
| kosarak | 0.005 | 27,35 | 27,20 | 1,01× | -0,15 | ruído |
| kosarak | 0.01 | 25,35 | 25,53 | 0,99× | 0,18 | ruído |
| mushroom | 0.05 | 192,87 | 193,93 | 0,99× | 1,06 | ruído |
| mushroom | 0.1 | 34,12 | 34,33 | 0,99× | 0,21 | ruído |
| mushroom | 0.2 | 12,50 | 12,41 | 1,01× | -0,09 | ruído |
| mushroom | 0.3 | 5,08 | 5,12 | 0,99× | 0,04 | ruído |
| retail | 0.001 | 10,50 | 10,31 | 1,02× | -0,19 | ruído |
| retail | 0.002 | 9,06 | 11,00 | 0,82× | 1,94 | ruído |
| retail | 0.005 | 9,65 | 8,53 | 1,13× | -1,12 | ruído |
| retail | 0.01 | 10,62 | 9,42 | 1,13× | -1,20 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,82×, máx. 1,18×); soma 1.906,3 → 1.886,1 ms; 6 melhores, 0 piores, 18 dentro do ruído.

