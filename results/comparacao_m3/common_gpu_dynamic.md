Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/gm3_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,44 | 2,37 | 1,03× | -0,06 | ruído |
| T10I4D100K | 0.002 | 1,95 | 1,95 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.005 | 1,54 | 1,55 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 1,28 | 1,41 | 0,91× | 0,13 | ruído |
| accidents | 0.3 | 12,49 | 11,70 | 1,07× | -0,79 | ruído |
| accidents | 0.4 | 7,89 | 7,85 | 1,00× | -0,04 | ruído |
| accidents | 0.6 | 3,45 | 3,47 | 0,99× | 0,02 | ruído |
| accidents | 0.8 | 0,64 | 0,64 | 1,00× | -0,00 | ruído |
| chess | 0.5 | 17,06 | 16,91 | 1,01× | -0,15 | ruído |
| chess | 0.6 | 4,82 | 4,91 | 0,98× | 0,09 | pior |
| chess | 0.7 | 1,67 | 1,67 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 0,97 | 0,98 | 0,99× | 0,01 | ruído |
| kosarak | 0.001 | 28,04 | 28,30 | 0,99× | 0,26 | ruído |
| kosarak | 0.002 | 14,27 | 14,12 | 1,01× | -0,14 | ruído |
| kosarak | 0.005 | 6,17 | 6,23 | 0,99× | 0,06 | ruído |
| kosarak | 0.01 | 5,01 | 4,99 | 1,00× | -0,02 | ruído |
| mushroom | 0.05 | 8,98 | 9,24 | 0,97× | 0,27 | ruído |
| mushroom | 0.1 | 2,17 | 2,29 | 0,94× | 0,13 | ruído |
| mushroom | 0.2 | 1,16 | 1,16 | 1,00× | -0,00 | ruído |
| mushroom | 0.3 | 0,85 | 0,82 | 1,03× | -0,03 | ruído |
| retail | 0.001 | 1,66 | 1,65 | 1,01× | -0,01 | ruído |
| retail | 0.002 | 1,32 | 1,14 | 1,16× | -0,18 | ruído |
| retail | 0.005 | 0,81 | 0,91 | 0,89× | 0,10 | ruído |
| retail | 0.01 | 0,71 | 0,74 | 0,97× | 0,02 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,89×, máx. 1,16×); soma 127,3 → 127,0 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,00 | 3,88 | 1,03× | -0,12 | ruído |
| T10I4D100K | 0.002 | 3,48 | 3,47 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.005 | 3,05 | 3,06 | 0,99× | 0,02 | ruído |
| T10I4D100K | 0.01 | 2,72 | 2,85 | 0,95× | 0,13 | ruído |
| accidents | 0.3 | 16,01 | 15,14 | 1,06× | -0,87 | ruído |
| accidents | 0.4 | 11,36 | 11,30 | 1,01× | -0,06 | ruído |
| accidents | 0.6 | 6,30 | 6,32 | 1,00× | 0,02 | ruído |
| accidents | 0.8 | 2,76 | 2,75 | 1,01× | -0,02 | ruído |
| chess | 0.5 | 18,64 | 18,50 | 1,01× | -0,14 | ruído |
| chess | 0.6 | 6,41 | 6,49 | 0,99× | 0,09 | pior |
| chess | 0.7 | 2,96 | 2,95 | 1,00× | -0,01 | ruído |
| chess | 0.8 | 2,03 | 2,03 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 33,58 | 33,86 | 0,99× | 0,28 | ruído |
| kosarak | 0.002 | 18,90 | 18,77 | 1,01× | -0,13 | ruído |
| kosarak | 0.005 | 10,40 | 10,49 | 0,99× | 0,09 | ruído |
| kosarak | 0.01 | 8,96 | 8,94 | 1,00× | -0,02 | ruído |
| mushroom | 0.05 | 10,42 | 10,67 | 0,98× | 0,26 | ruído |
| mushroom | 0.1 | 3,59 | 3,72 | 0,97× | 0,12 | ruído |
| mushroom | 0.2 | 2,55 | 2,56 | 1,00× | 0,00 | ruído |
| mushroom | 0.3 | 1,94 | 1,92 | 1,01× | -0,02 | ruído |
| retail | 0.001 | 3,21 | 3,21 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 2,83 | 2,65 | 1,07× | -0,18 | ruído |
| retail | 0.005 | 2,22 | 2,32 | 0,95× | 0,11 | ruído |
| retail | 0.01 | 2,08 | 2,10 | 0,99× | 0,02 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,07×); soma 180,4 → 180,0 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,43 | 12,17 | 1,02× | -0,26 | ruído |
| T10I4D100K | 0.002 | 11,79 | 11,65 | 1,01× | -0,13 | ruído |
| T10I4D100K | 0.005 | 9,48 | 9,69 | 0,98× | 0,21 | ruído |
| T10I4D100K | 0.01 | 10,09 | 9,04 | 1,12× | -1,05 | ruído |
| accidents | 0.3 | 35,54 | 34,32 | 1,04× | -1,23 | ruído |
| accidents | 0.4 | 28,39 | 28,19 | 1,01× | -0,20 | ruído |
| accidents | 0.6 | 22,13 | 21,93 | 1,01× | -0,20 | ruído |
| accidents | 0.8 | 17,82 | 18,70 | 0,95× | 0,87 | ruído |
| chess | 0.5 | 33,92 | 34,59 | 0,98× | 0,67 | ruído |
| chess | 0.6 | 15,31 | 15,36 | 1,00× | 0,05 | ruído |
| chess | 0.7 | 6,96 | 6,92 | 1,01× | -0,04 | ruído |
| chess | 0.8 | 4,93 | 4,73 | 1,04× | -0,20 | ruído |
| kosarak | 0.001 | 63,65 | 65,05 | 0,98× | 1,41 | ruído |
| kosarak | 0.002 | 39,41 | 39,12 | 1,01× | -0,29 | ruído |
| kosarak | 0.005 | 29,49 | 29,49 | 1,00× | -0,00 | ruído |
| kosarak | 0.01 | 27,97 | 27,59 | 1,01× | -0,38 | melhor |
| mushroom | 0.05 | 50,27 | 53,54 | 0,94× | 3,27 | pior |
| mushroom | 0.1 | 13,25 | 13,70 | 0,97× | 0,45 | ruído |
| mushroom | 0.2 | 7,26 | 7,24 | 1,00× | -0,02 | ruído |
| mushroom | 0.3 | 4,83 | 4,70 | 1,03× | -0,13 | ruído |
| retail | 0.001 | 11,27 | 12,04 | 0,94× | 0,77 | ruído |
| retail | 0.002 | 10,73 | 10,34 | 1,04× | -0,39 | ruído |
| retail | 0.005 | 8,89 | 8,66 | 1,03× | -0,23 | ruído |
| retail | 0.01 | 8,50 | 8,78 | 0,97× | 0,28 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,94×, máx. 1,12×); soma 484,3 → 487,5 ms; 1 melhores, 1 piores, 22 dentro do ruído.

