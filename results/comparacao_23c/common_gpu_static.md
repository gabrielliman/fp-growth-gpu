Comparação `results/raw.csv` (gpu_static) → `results/tmp/g23c_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,08 | 3,06 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.002 | 2,90 | 3,08 | 0,94× | 0,18 | ruído |
| T10I4D100K | 0.005 | 1,21 | 1,18 | 1,02× | -0,03 | ruído |
| T10I4D100K | 0.01 | 1,14 | 1,02 | 1,12× | -0,12 | ruído |
| accidents | 0.3 | 101,26 | 100,16 | 1,01× | -1,10 | melhor |
| accidents | 0.4 | 22,63 | 21,67 | 1,04× | -0,96 | melhor |
| accidents | 0.6 | 3,41 | 3,26 | 1,05× | -0,16 | melhor |
| accidents | 0.8 | 0,67 | 0,68 | 0,98× | 0,02 | ruído |
| chess | 0.5 | 476,07 | 476,02 | 1,00× | -0,06 | ruído |
| chess | 0.6 | 127,53 | 127,45 | 1,00× | -0,08 | ruído |
| chess | 0.7 | 28,28 | 28,35 | 1,00× | 0,07 | ruído |
| chess | 0.8 | 7,05 | 7,06 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 537,92 | 542,29 | 0,99× | 4,37 | ruído |
| kosarak | 0.002 | 38,90 | 38,76 | 1,00× | -0,14 | ruído |
| kosarak | 0.005 | 4,28 | 4,34 | 0,99× | 0,06 | ruído |
| kosarak | 0.01 | 2,82 | 2,82 | 1,00× | -0,00 | ruído |
| mushroom | 0.05 | 152,12 | 152,32 | 1,00× | 0,20 | pior |
| mushroom | 0.1 | 23,04 | 23,07 | 1,00× | 0,03 | ruído |
| mushroom | 0.2 | 6,50 | 6,52 | 1,00× | 0,03 | ruído |
| mushroom | 0.3 | 1,28 | 1,31 | 0,98× | 0,03 | ruído |
| retail | 0.001 | 1,31 | 1,27 | 1,03× | -0,04 | ruído |
| retail | 0.002 | 1,04 | 0,94 | 1,11× | -0,10 | ruído |
| retail | 0.005 | 0,68 | 0,67 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 0,63 | 0,53 | 1,20× | -0,10 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,02× (mín. 0,94×, máx. 1,20×); soma 1.545,8 → 1.547,8 ms; 3 melhores, 1 piores, 20 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,59 | 4,58 | 1,00× | -0,02 | ruído |
| T10I4D100K | 0.002 | 4,41 | 4,61 | 0,96× | 0,20 | ruído |
| T10I4D100K | 0.005 | 2,72 | 2,67 | 1,02× | -0,05 | ruído |
| T10I4D100K | 0.01 | 2,60 | 2,48 | 1,05× | -0,12 | ruído |
| accidents | 0.3 | 104,65 | 103,55 | 1,01× | -1,11 | melhor |
| accidents | 0.4 | 26,09 | 25,12 | 1,04× | -0,96 | melhor |
| accidents | 0.6 | 6,27 | 6,11 | 1,03× | -0,16 | melhor |
| accidents | 0.8 | 2,80 | 2,81 | 1,00× | 0,01 | ruído |
| chess | 0.5 | 477,61 | 477,55 | 1,00× | -0,05 | ruído |
| chess | 0.6 | 129,05 | 128,98 | 1,00× | -0,07 | ruído |
| chess | 0.7 | 29,56 | 29,64 | 1,00× | 0,08 | pior |
| chess | 0.8 | 8,11 | 8,12 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 543,48 | 547,84 | 0,99× | 4,37 | ruído |
| kosarak | 0.002 | 43,55 | 43,41 | 1,00× | -0,15 | ruído |
| kosarak | 0.005 | 8,52 | 8,59 | 0,99× | 0,07 | ruído |
| kosarak | 0.01 | 6,78 | 6,76 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 153,52 | 153,71 | 1,00× | 0,20 | pior |
| mushroom | 0.1 | 24,47 | 24,50 | 1,00× | 0,03 | ruído |
| mushroom | 0.2 | 7,89 | 7,91 | 1,00× | 0,02 | ruído |
| mushroom | 0.3 | 2,39 | 2,40 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 2,89 | 2,83 | 1,02× | -0,06 | ruído |
| retail | 0.002 | 2,56 | 2,45 | 1,04× | -0,11 | ruído |
| retail | 0.005 | 2,08 | 2,07 | 1,00× | -0,01 | ruído |
| retail | 0.01 | 1,99 | 1,90 | 1,05× | -0,10 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,05×); soma 1.598,6 → 1.600,6 ms; 3 melhores, 2 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,86 | 11,95 | 0,99× | 0,09 | ruído |
| T10I4D100K | 0.002 | 13,36 | 13,19 | 1,01× | -0,17 | ruído |
| T10I4D100K | 0.005 | 11,05 | 11,00 | 1,00× | -0,05 | ruído |
| T10I4D100K | 0.01 | 9,62 | 10,47 | 0,92× | 0,85 | ruído |
| accidents | 0.3 | 123,78 | 122,74 | 1,01× | -1,04 | melhor |
| accidents | 0.4 | 43,67 | 42,35 | 1,03× | -1,32 | melhor |
| accidents | 0.6 | 22,20 | 22,09 | 1,01× | -0,11 | ruído |
| accidents | 0.8 | 19,16 | 18,96 | 1,01× | -0,20 | ruído |
| chess | 0.5 | 492,72 | 492,47 | 1,00× | -0,25 | ruído |
| chess | 0.6 | 137,68 | 137,32 | 1,00× | -0,35 | ruído |
| chess | 0.7 | 33,50 | 33,70 | 0,99× | 0,19 | pior |
| chess | 0.8 | 10,80 | 10,85 | 1,00× | 0,05 | ruído |
| kosarak | 0.001 | 573,61 | 578,44 | 0,99× | 4,82 | ruído |
| kosarak | 0.002 | 64,77 | 63,67 | 1,02× | -1,10 | ruído |
| kosarak | 0.005 | 26,94 | 27,35 | 0,98× | 0,41 | pior |
| kosarak | 0.01 | 25,59 | 25,35 | 1,01× | -0,24 | ruído |
| mushroom | 0.05 | 194,50 | 192,87 | 1,01× | -1,64 | ruído |
| mushroom | 0.1 | 33,83 | 34,12 | 0,99× | 0,29 | pior |
| mushroom | 0.2 | 12,46 | 12,50 | 1,00× | 0,04 | ruído |
| mushroom | 0.3 | 5,06 | 5,08 | 1,00× | 0,02 | ruído |
| retail | 0.001 | 11,54 | 10,50 | 1,10× | -1,05 | ruído |
| retail | 0.002 | 10,99 | 9,06 | 1,21× | -1,93 | melhor |
| retail | 0.005 | 10,69 | 9,65 | 1,11× | -1,04 | ruído |
| retail | 0.01 | 9,64 | 10,62 | 0,91× | 0,98 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,91×, máx. 1,21×); soma 1.909,0 → 1.906,3 ms; 3 melhores, 3 piores, 18 dentro do ruído.

