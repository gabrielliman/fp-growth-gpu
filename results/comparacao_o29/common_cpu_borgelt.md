Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/go29_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 104,45 | 103,11 | 1,01× | -1,34 | ruído |
| T10I4D100K | 0.002 | 88,24 | 88,35 | 1,00× | 0,11 | ruído |
| T10I4D100K | 0.005 | 75,13 | 72,99 | 1,03× | -2,14 | ruído |
| T10I4D100K | 0.01 | 58,44 | 57,46 | 1,02× | -0,98 | ruído |
| accidents | 0.3 | 440,30 | 437,65 | 1,01× | -2,65 | ruído |
| accidents | 0.4 | 395,12 | 394,02 | 1,00× | -1,09 | ruído |
| accidents | 0.6 | 297,97 | 295,25 | 1,01× | -2,73 | ruído |
| accidents | 0.8 | 243,39 | 245,30 | 0,99× | 1,91 | ruído |
| chess | 0.5 | 43,24 | 43,27 | 1,00× | 0,03 | ruído |
| chess | 0.6 | 12,89 | 12,61 | 1,02× | -0,28 | ruído |
| chess | 0.7 | 4,38 | 4,55 | 0,96× | 0,17 | ruído |
| chess | 0.8 | 2,58 | 2,66 | 0,97× | 0,08 | ruído |
| kosarak | 0.001 | 1.590,18 | 1.586,49 | 1,00× | -3,69 | ruído |
| kosarak | 0.002 | 958,87 | 949,84 | 1,01× | -9,03 | ruído |
| kosarak | 0.005 | 516,81 | 520,99 | 0,99× | 4,18 | ruído |
| kosarak | 0.01 | 414,25 | 411,42 | 1,01× | -2,83 | ruído |
| mushroom | 0.05 | 80,03 | 79,53 | 1,01× | -0,50 | ruído |
| mushroom | 0.1 | 17,28 | 17,41 | 0,99× | 0,13 | ruído |
| mushroom | 0.2 | 5,96 | 5,91 | 1,01× | -0,06 | ruído |
| mushroom | 0.3 | 4,08 | 4,10 | 0,99× | 0,03 | ruído |
| retail | 0.001 | 74,82 | 74,24 | 1,01× | -0,58 | ruído |
| retail | 0.002 | 58,61 | 56,39 | 1,04× | -2,22 | melhor |
| retail | 0.005 | 42,20 | 41,42 | 1,02× | -0,78 | ruído |
| retail | 0.01 | 37,45 | 38,61 | 0,97× | 1,17 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,04×); soma 5.566,7 → 5.543,6 ms; 1 melhores, 0 piores, 23 dentro do ruído.

