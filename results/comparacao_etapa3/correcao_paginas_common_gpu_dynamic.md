Comparação `results/tmp/e3_common/raw.csv` (gpu_dynamic) → `results/tmp/e3b_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,06 | 1,11 | 0,96× | 0,04 | pior |
| T10I4D100K | 0.002 | 0,77 | 0,80 | 0,96× | 0,03 | ruído |
| T10I4D100K | 0.005 | 0,58 | 0,60 | 0,96× | 0,02 | ruído |
| T10I4D100K | 0.01 | 0,38 | 0,35 | 1,07× | -0,02 | ruído |
| accidents | 0.3 | 1,31 | 1,33 | 0,98× | 0,02 | pior |
| accidents | 0.4 | 0,84 | 0,86 | 0,98× | 0,02 | pior |
| accidents | 0.6 | 0,59 | 0,59 | 0,99× | 0,01 | ruído |
| accidents | 0.8 | 0,33 | 0,36 | 0,93× | 0,03 | pior |
| chess | 0.5 | 3,84 | 3,93 | 0,98× | 0,09 | ruído |
| chess | 0.6 | 1,52 | 1,53 | 0,99× | 0,02 | ruído |
| chess | 0.7 | 1,12 | 1,17 | 0,96× | 0,05 | pior |
| chess | 0.8 | 0,92 | 0,80 | 1,15× | -0,12 | ruído |
| kosarak | 0.001 | 3,83 | 3,91 | 0,98× | 0,09 | pior |
| kosarak | 0.002 | 1,12 | 1,14 | 0,98× | 0,02 | pior |
| kosarak | 0.005 | 0,35 | 0,37 | 0,93× | 0,03 | pior |
| kosarak | 0.01 | 0,36 | 0,37 | 0,97× | 0,01 | ruído |
| mushroom | 0.05 | 11,42 | 11,57 | 0,99× | 0,15 | ruído |
| mushroom | 0.1 | 2,24 | 2,29 | 0,98× | 0,05 | ruído |
| mushroom | 0.2 | 1,16 | 1,19 | 0,97× | 0,03 | pior |
| mushroom | 0.3 | 0,69 | 0,70 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 0,44 | 0,46 | 0,95× | 0,02 | pior |
| retail | 0.002 | 0,43 | 0,45 | 0,96× | 0,02 | ruído |
| retail | 0.005 | 0,33 | 0,35 | 0,94× | 0,02 | ruído |
| retail | 0.01 | 0,34 | 0,35 | 0,96× | 0,02 | pior |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 0,98× (mín. 0,93×, máx. 1,15×); soma 36,0 → 36,6 ms; 0 melhores, 11 piores, 13 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,62 | 0,44 | 1,39× | -0,17 | melhor |
| T10I4D100K | 0.002 | 0,36 | 0,29 | 1,26× | -0,07 | melhor |
| T10I4D100K | 0.005 | 0,14 | 0,12 | 1,16× | -0,02 | melhor |
| T10I4D100K | 0.01 | 0,16 | 0,11 | 1,43× | -0,05 | melhor |
| accidents | 0.3 | 2,59 | 2,75 | 0,94× | 0,16 | ruído |
| accidents | 0.4 | 1,04 | 0,93 | 1,12× | -0,11 | melhor |
| accidents | 0.6 | 0,21 | 0,16 | 1,28× | -0,05 | melhor |
| accidents | 0.8 | 0,12 | 0,12 | 0,99× | 0,00 | ruído |
| chess | 0.5 | 15,56 | 9,34 | 1,67× | -6,22 | melhor |
| chess | 0.6 | 5,30 | 5,51 | 0,96× | 0,21 | ruído |
| chess | 0.7 | 1,32 | 1,13 | 1,17× | -0,19 | melhor |
| chess | 0.8 | 0,44 | 0,24 | 1,80× | -0,19 | ruído |
| kosarak | 0.001 | 14,01 | 7,42 | 1,89× | -6,59 | melhor |
| kosarak | 0.002 | 1,22 | 1,00 | 1,21× | -0,21 | melhor |
| kosarak | 0.005 | 0,16 | 0,14 | 1,15× | -0,02 | melhor |
| kosarak | 0.01 | 0,13 | 0,12 | 1,06× | -0,01 | ruído |
| mushroom | 0.05 | 29,53 | 23,74 | 1,24× | -5,79 | melhor |
| mushroom | 0.1 | 11,98 | 5,33 | 2,25× | -6,65 | melhor |
| mushroom | 0.2 | 1,68 | 1,63 | 1,03× | -0,04 | ruído |
| mushroom | 0.3 | 0,20 | 0,16 | 1,26× | -0,04 | melhor |
| retail | 0.001 | 0,23 | 0,18 | 1,30× | -0,05 | ruído |
| retail | 0.002 | 0,15 | 0,13 | 1,17× | -0,02 | ruído |
| retail | 0.005 | 0,13 | 0,11 | 1,22× | -0,02 | ruído |
| retail | 0.01 | 0,11 | 0,10 | 1,12× | -0,01 | ruído |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,26× (mín. 0,94×, máx. 2,25×); soma 87,4 → 61,2 ms; 14 melhores, 0 piores, 10 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 11,82 | 13,26 | 0,89× | 1,45 | ruído |
| T10I4D100K | 0.002 | 11,77 | 12,23 | 0,96× | 0,47 | ruído |
| T10I4D100K | 0.005 | 9,61 | 10,80 | 0,89× | 1,19 | ruído |
| T10I4D100K | 0.01 | 13,07 | 9,04 | 1,45× | -4,03 | melhor |
| accidents | 0.3 | 86,71 | 74,04 | 1,17× | -12,66 | melhor |
| accidents | 0.4 | 49,19 | 49,20 | 1,00× | 0,01 | ruído |
| accidents | 0.6 | 29,40 | 28,35 | 1,04× | -1,05 | ruído |
| accidents | 0.8 | 20,82 | 20,39 | 1,02× | -0,43 | ruído |
| chess | 0.5 | 40,38 | 32,86 | 1,23× | -7,51 | melhor |
| chess | 0.6 | 15,42 | 15,73 | 0,98× | 0,32 | ruído |
| chess | 0.7 | 7,95 | 7,76 | 1,02× | -0,19 | ruído |
| chess | 0.8 | 7,25 | 5,58 | 1,30× | -1,66 | ruído |
| kosarak | 0.001 | 70,10 | 62,92 | 1,11× | -7,18 | melhor |
| kosarak | 0.002 | 41,53 | 40,60 | 1,02× | -0,93 | ruído |
| kosarak | 0.005 | 30,20 | 30,22 | 1,00× | 0,02 | ruído |
| kosarak | 0.01 | 29,23 | 28,33 | 1,03× | -0,90 | ruído |
| mushroom | 0.05 | 68,03 | 61,94 | 1,10× | -6,09 | melhor |
| mushroom | 0.1 | 26,37 | 19,91 | 1,32× | -6,46 | melhor |
| mushroom | 0.2 | 11,35 | 11,21 | 1,01× | -0,14 | ruído |
| mushroom | 0.3 | 5,99 | 5,84 | 1,03× | -0,15 | ruído |
| retail | 0.001 | 10,90 | 11,19 | 0,97× | 0,29 | ruído |
| retail | 0.002 | 11,32 | 9,10 | 1,25× | -2,23 | melhor |
| retail | 0.005 | 9,72 | 9,45 | 1,03× | -0,27 | ruído |
| retail | 0.01 | 8,46 | 10,76 | 0,79× | 2,30 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,06× (mín. 0,79×, máx. 1,45×); soma 626,6 → 580,7 ms; 7 melhores, 0 piores, 17 dentro do ruído.

