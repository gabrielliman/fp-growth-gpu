Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/g23c_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 104,00 | 102,61 | 1,01× | -1,39 | ruído |
| T10I4D100K | 0.002 | 90,23 | 91,20 | 0,99× | 0,97 | ruído |
| T10I4D100K | 0.005 | 75,21 | 72,15 | 1,04× | -3,06 | ruído |
| T10I4D100K | 0.01 | 58,04 | 57,85 | 1,00× | -0,19 | ruído |
| accidents | 0.3 | 438,48 | 441,03 | 0,99× | 2,55 | ruído |
| accidents | 0.4 | 391,92 | 388,65 | 1,01× | -3,26 | ruído |
| accidents | 0.6 | 298,15 | 299,37 | 1,00× | 1,22 | ruído |
| accidents | 0.8 | 244,35 | 245,82 | 0,99× | 1,47 | ruído |
| chess | 0.5 | 43,11 | 43,63 | 0,99× | 0,52 | ruído |
| chess | 0.6 | 12,79 | 13,02 | 0,98× | 0,23 | ruído |
| chess | 0.7 | 4,43 | 4,46 | 0,99× | 0,03 | ruído |
| chess | 0.8 | 2,62 | 2,61 | 1,00× | -0,01 | ruído |
| kosarak | 0.001 | 1.593,05 | 1.590,32 | 1,00× | -2,73 | ruído |
| kosarak | 0.002 | 959,13 | 957,73 | 1,00× | -1,40 | ruído |
| kosarak | 0.005 | 516,95 | 518,86 | 1,00× | 1,91 | ruído |
| kosarak | 0.01 | 413,94 | 412,46 | 1,00× | -1,48 | ruído |
| mushroom | 0.05 | 77,69 | 78,01 | 1,00× | 0,31 | ruído |
| mushroom | 0.1 | 17,08 | 17,52 | 0,97× | 0,45 | ruído |
| mushroom | 0.2 | 5,87 | 6,02 | 0,97× | 0,16 | ruído |
| mushroom | 0.3 | 4,05 | 4,16 | 0,98× | 0,10 | ruído |
| retail | 0.001 | 73,53 | 75,61 | 0,97× | 2,08 | ruído |
| retail | 0.002 | 57,90 | 56,58 | 1,02× | -1,33 | ruído |
| retail | 0.005 | 44,35 | 43,40 | 1,02× | -0,95 | ruído |
| retail | 0.01 | 37,20 | 38,65 | 0,96× | 1,45 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,04×); soma 5.564,1 → 5.561,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

