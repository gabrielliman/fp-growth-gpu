Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/gm3_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 102,61 | 104,01 | 0,99× | 1,40 | pior |
| T10I4D100K | 0.002 | 91,20 | 88,63 | 1,03× | -2,57 | ruído |
| T10I4D100K | 0.005 | 72,15 | 72,97 | 0,99× | 0,83 | ruído |
| T10I4D100K | 0.01 | 57,85 | 57,78 | 1,00× | -0,07 | ruído |
| accidents | 0.3 | 441,03 | 440,30 | 1,00× | -0,73 | ruído |
| accidents | 0.4 | 388,65 | 391,32 | 0,99× | 2,66 | ruído |
| accidents | 0.6 | 299,37 | 298,38 | 1,00× | -1,00 | ruído |
| accidents | 0.8 | 245,82 | 247,70 | 0,99× | 1,88 | ruído |
| chess | 0.5 | 43,63 | 43,88 | 0,99× | 0,25 | ruído |
| chess | 0.6 | 13,02 | 12,59 | 1,03× | -0,43 | ruído |
| chess | 0.7 | 4,46 | 4,41 | 1,01× | -0,05 | ruído |
| chess | 0.8 | 2,61 | 2,57 | 1,02× | -0,04 | ruído |
| kosarak | 0.001 | 1.590,32 | 1.586,26 | 1,00× | -4,06 | ruído |
| kosarak | 0.002 | 957,73 | 952,67 | 1,01× | -5,06 | ruído |
| kosarak | 0.005 | 518,86 | 519,64 | 1,00× | 0,77 | ruído |
| kosarak | 0.01 | 412,46 | 415,49 | 0,99× | 3,03 | ruído |
| mushroom | 0.05 | 78,01 | 82,56 | 0,94× | 4,55 | ruído |
| mushroom | 0.1 | 17,52 | 17,09 | 1,03× | -0,43 | ruído |
| mushroom | 0.2 | 6,02 | 5,95 | 1,01× | -0,07 | ruído |
| mushroom | 0.3 | 4,16 | 4,04 | 1,03× | -0,12 | ruído |
| retail | 0.001 | 75,61 | 75,16 | 1,01× | -0,45 | ruído |
| retail | 0.002 | 56,58 | 56,38 | 1,00× | -0,20 | ruído |
| retail | 0.005 | 43,40 | 40,55 | 1,07× | -2,85 | ruído |
| retail | 0.01 | 38,65 | 37,00 | 1,04× | -1,64 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,94×, máx. 1,07×); soma 5.561,7 → 5.557,3 ms; 0 melhores, 1 piores, 23 dentro do ruído.

