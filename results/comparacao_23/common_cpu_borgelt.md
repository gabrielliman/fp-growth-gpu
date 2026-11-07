Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/g23_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 104,18 | 104,00 | 1,00× | -0,18 | ruído |
| T10I4D100K | 0.002 | 91,03 | 90,23 | 1,01× | -0,80 | ruído |
| T10I4D100K | 0.005 | 72,18 | 75,21 | 0,96× | 3,02 | ruído |
| T10I4D100K | 0.01 | 58,61 | 58,04 | 1,01× | -0,56 | ruído |
| accidents | 0.3 | 440,37 | 438,48 | 1,00× | -1,89 | ruído |
| accidents | 0.4 | 394,36 | 391,92 | 1,01× | -2,44 | ruído |
| accidents | 0.6 | 300,21 | 298,15 | 1,01× | -2,06 | ruído |
| accidents | 0.8 | 249,56 | 244,35 | 1,02× | -5,21 | ruído |
| chess | 0.5 | 42,63 | 43,11 | 0,99× | 0,48 | ruído |
| chess | 0.6 | 12,43 | 12,79 | 0,97× | 0,36 | ruído |
| chess | 0.7 | 4,35 | 4,43 | 0,98× | 0,08 | ruído |
| chess | 0.8 | 2,54 | 2,62 | 0,97× | 0,09 | ruído |
| kosarak | 0.001 | 1.606,71 | 1.593,05 | 1,01× | -13,67 | ruído |
| kosarak | 0.002 | 966,77 | 959,13 | 1,01× | -7,64 | melhor |
| kosarak | 0.005 | 520,94 | 516,95 | 1,01× | -3,99 | ruído |
| kosarak | 0.01 | 413,85 | 413,94 | 1,00× | 0,08 | ruído |
| mushroom | 0.05 | 74,59 | 77,69 | 0,96× | 3,10 | pior |
| mushroom | 0.1 | 16,76 | 17,08 | 0,98× | 0,32 | ruído |
| mushroom | 0.2 | 5,80 | 5,87 | 0,99× | 0,07 | ruído |
| mushroom | 0.3 | 3,96 | 4,05 | 0,98× | 0,09 | ruído |
| retail | 0.001 | 75,39 | 73,53 | 1,03× | -1,85 | ruído |
| retail | 0.002 | 58,56 | 57,90 | 1,01× | -0,66 | ruído |
| retail | 0.005 | 42,41 | 44,35 | 0,96× | 1,94 | ruído |
| retail | 0.01 | 38,26 | 37,20 | 1,03× | -1,06 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,96×, máx. 1,03×); soma 5.596,4 → 5.564,1 ms; 1 melhores, 1 piores, 22 dentro do ruído.

