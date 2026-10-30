Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/e4_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,14 | 1,13 | 1,01× | -0,01 | ruído |
| T10I4D100K | 0.002 | 1,14 | 1,15 | 0,99× | 0,01 | ruído |
| T10I4D100K | 0.005 | 1,12 | 1,11 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 1,08 | 1,08 | 1,01× | -0,01 | ruído |
| accidents | 0.3 | 5,06 | 1,77 | 2,86× | -3,29 | melhor |
| accidents | 0.4 | 4,96 | 1,78 | 2,79× | -3,19 | melhor |
| accidents | 0.6 | 4,16 | 1,30 | 3,20× | -2,86 | melhor |
| accidents | 0.8 | 2,64 | 0,75 | 3,52× | -1,89 | melhor |
| chess | 0.5 | 1,23 | 1,30 | 0,95× | 0,07 | ruído |
| chess | 0.6 | 1,21 | 1,29 | 0,94× | 0,08 | ruído |
| chess | 0.7 | 1,00 | 1,03 | 0,96× | 0,04 | pior |
| chess | 0.8 | 0,82 | 0,80 | 1,02× | -0,02 | melhor |
| kosarak | 0.001 | 4,20 | 3,39 | 1,24× | -0,82 | melhor |
| kosarak | 0.002 | 3,62 | 2,63 | 1,38× | -0,99 | melhor |
| kosarak | 0.005 | 3,33 | 2,31 | 1,45× | -1,03 | melhor |
| kosarak | 0.01 | 3,06 | 2,07 | 1,48× | -0,99 | melhor |
| mushroom | 0.05 | 2,02 | 1,18 | 1,71× | -0,84 | melhor |
| mushroom | 0.1 | 1,98 | 1,17 | 1,69× | -0,80 | melhor |
| mushroom | 0.2 | 1,93 | 1,15 | 1,67× | -0,77 | melhor |
| mushroom | 0.3 | 1,66 | 0,85 | 1,95× | -0,81 | melhor |
| retail | 0.001 | 1,16 | 1,18 | 0,99× | 0,02 | ruído |
| retail | 0.002 | 1,14 | 1,12 | 1,02× | -0,02 | ruído |
| retail | 0.005 | 1,05 | 1,05 | 1,00× | -0,00 | ruído |
| retail | 0.01 | 1,02 | 1,02 | 1,00× | -0,00 | ruído |

**Resumo (construcao):** 24 configurações; média geométrica da razão 1,39× (mín. 0,94×, máx. 3,52×); soma 51,7 → 33,6 ms; 13 melhores, 1 piores, 10 dentro do ruído.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 2,59 | 2,60 | 0,99× | 0,01 | ruído |
| T10I4D100K | 0.002 | 2,24 | 2,20 | 1,02× | -0,04 | ruído |
| T10I4D100K | 0.005 | 1,55 | 1,55 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.01 | 1,44 | 1,30 | 1,11× | -0,14 | ruído |
| accidents | 0.3 | 47,50 | 15,79 | 3,01× | -31,71 | melhor |
| accidents | 0.4 | 25,54 | 10,22 | 2,50× | -15,32 | melhor |
| accidents | 0.6 | 6,88 | 4,15 | 1,66× | -2,73 | melhor |
| accidents | 0.8 | 0,68 | 0,68 | 1,00× | -0,00 | ruído |
| chess | 0.5 | 16,38 | 16,38 | 1,00× | -0,00 | ruído |
| chess | 0.6 | 5,47 | 5,51 | 0,99× | 0,04 | ruído |
| chess | 0.7 | 2,50 | 2,51 | 1,00× | 0,01 | ruído |
| chess | 0.8 | 1,74 | 1,70 | 1,03× | -0,04 | ruído |
| kosarak | 0.001 | 26,69 | 27,03 | 0,99× | 0,34 | pior |
| kosarak | 0.002 | 14,79 | 14,62 | 1,01× | -0,17 | ruído |
| kosarak | 0.005 | 6,17 | 8,39 | 0,74× | 2,22 | pior |
| kosarak | 0.01 | 4,91 | 5,38 | 0,91× | 0,47 | ruído |
| mushroom | 0.05 | 21,66 | 21,96 | 0,99× | 0,30 | ruído |
| mushroom | 0.1 | 8,12 | 8,05 | 1,01× | -0,06 | ruído |
| mushroom | 0.2 | 4,29 | 4,25 | 1,01× | -0,04 | ruído |
| mushroom | 0.3 | 1,23 | 1,14 | 1,07× | -0,08 | ruído |
| retail | 0.001 | 1,78 | 1,81 | 0,98× | 0,03 | ruído |
| retail | 0.002 | 1,31 | 1,13 | 1,16× | -0,18 | ruído |
| retail | 0.005 | 0,81 | 0,81 | 1,00× | 0,00 | ruído |
| retail | 0.01 | 0,70 | 0,72 | 0,98× | 0,01 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,11× (mín. 0,74×, máx. 3,01×); soma 207,0 → 159,9 ms; 3 melhores, 2 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 13,26 | 11,54 | 1,15× | -1,72 | ruído |
| T10I4D100K | 0.002 | 12,23 | 10,54 | 1,16× | -1,69 | ruído |
| T10I4D100K | 0.005 | 10,80 | 10,76 | 1,00× | -0,04 | ruído |
| T10I4D100K | 0.01 | 9,04 | 9,57 | 0,94× | 0,53 | ruído |
| accidents | 0.3 | 74,04 | 39,19 | 1,89× | -34,85 | melhor |
| accidents | 0.4 | 49,20 | 30,84 | 1,60× | -18,36 | melhor |
| accidents | 0.6 | 28,35 | 23,33 | 1,22× | -5,02 | melhor |
| accidents | 0.8 | 20,39 | 18,83 | 1,08× | -1,55 | melhor |
| chess | 0.5 | 32,86 | 33,52 | 0,98× | 0,66 | ruído |
| chess | 0.6 | 15,73 | 15,84 | 0,99× | 0,11 | ruído |
| chess | 0.7 | 7,76 | 7,92 | 0,98× | 0,16 | ruído |
| chess | 0.8 | 5,58 | 5,57 | 1,00× | -0,02 | ruído |
| kosarak | 0.001 | 62,92 | 63,58 | 0,99× | 0,66 | ruído |
| kosarak | 0.002 | 40,60 | 39,50 | 1,03× | -1,10 | ruído |
| kosarak | 0.005 | 30,22 | 31,81 | 0,95× | 1,59 | pior |
| kosarak | 0.01 | 28,33 | 27,90 | 1,02× | -0,43 | ruído |
| mushroom | 0.05 | 61,94 | 60,92 | 1,02× | -1,02 | ruído |
| mushroom | 0.1 | 19,91 | 19,59 | 1,02× | -0,32 | ruído |
| mushroom | 0.2 | 11,21 | 10,44 | 1,07× | -0,77 | melhor |
| mushroom | 0.3 | 5,84 | 5,03 | 1,16× | -0,81 | ruído |
| retail | 0.001 | 11,19 | 12,36 | 0,91× | 1,17 | ruído |
| retail | 0.002 | 9,10 | 11,14 | 0,82× | 2,05 | ruído |
| retail | 0.005 | 9,45 | 11,21 | 0,84× | 1,75 | ruído |
| retail | 0.01 | 10,76 | 10,09 | 1,07× | -0,67 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,06× (mín. 0,82×, máx. 1,89×); soma 580,7 → 521,0 ms; 5 melhores, 1 piores, 18 dentro do ruído.

