Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/gi4_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 104,01 | 104,45 | 1,00× | 0,44 | ruído |
| T10I4D100K | 0.002 | 88,63 | 88,24 | 1,00× | -0,39 | ruído |
| T10I4D100K | 0.005 | 72,97 | 75,13 | 0,97× | 2,16 | ruído |
| T10I4D100K | 0.01 | 57,78 | 58,44 | 0,99× | 0,66 | ruído |
| accidents | 0.3 | 440,30 | 440,30 | 1,00× | 0,00 | ruído |
| accidents | 0.4 | 391,32 | 395,12 | 0,99× | 3,80 | ruído |
| accidents | 0.6 | 298,38 | 297,97 | 1,00× | -0,40 | ruído |
| accidents | 0.8 | 247,70 | 243,39 | 1,02× | -4,31 | ruído |
| chess | 0.5 | 43,88 | 43,24 | 1,01× | -0,64 | ruído |
| chess | 0.6 | 12,59 | 12,89 | 0,98× | 0,31 | ruído |
| chess | 0.7 | 4,41 | 4,38 | 1,01× | -0,02 | ruído |
| chess | 0.8 | 2,57 | 2,58 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 1.586,26 | 1.590,18 | 1,00× | 3,92 | ruído |
| kosarak | 0.002 | 952,67 | 958,87 | 0,99× | 6,19 | ruído |
| kosarak | 0.005 | 519,64 | 516,81 | 1,01× | -2,82 | ruído |
| kosarak | 0.01 | 415,49 | 414,25 | 1,00× | -1,24 | ruído |
| mushroom | 0.05 | 82,56 | 80,03 | 1,03× | -2,53 | ruído |
| mushroom | 0.1 | 17,09 | 17,28 | 0,99× | 0,18 | ruído |
| mushroom | 0.2 | 5,95 | 5,96 | 1,00× | 0,01 | ruído |
| mushroom | 0.3 | 4,04 | 4,08 | 0,99× | 0,04 | ruído |
| retail | 0.001 | 75,16 | 74,82 | 1,00× | -0,34 | ruído |
| retail | 0.002 | 56,38 | 58,61 | 0,96× | 2,23 | ruído |
| retail | 0.005 | 40,55 | 42,20 | 0,96× | 1,66 | ruído |
| retail | 0.01 | 37,00 | 37,45 | 0,99× | 0,44 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,03×); soma 5.557,3 → 5.566,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

