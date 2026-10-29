Comparação `results/large/raw.csv` (cpu_borgelt) → `results/tmp/write_large/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 34.490,14 | 34.615,26 | 1,00× | 125,12 | ruído |
| T10I4D10M | 0.0002 | 29.304,19 | 28.985,98 | 1,01× | -318,21 | melhor |
| T10I4D10M | 0.001 | 19.079,81 | 18.999,88 | 1,00× | -79,94 | ruído |
| T40I10D1M | 0.0025 | 69.197,84 | 69.753,55 | 0,99× | 555,71 | ruído |
| T40I10D1M | 0.005 | 44.789,72 | 44.926,17 | 1,00× | 136,44 | ruído |
| T40I10D1M | 0.01 | 28.626,63 | 28.579,08 | 1,00× | -47,55 | ruído |
| kosarak | 0.00085 | 2.115,02 | 2.092,79 | 1,01× | -22,23 | melhor |
| kosarak | 0.001 | 1.594,68 | 1.595,27 | 1,00× | 0,59 | ruído |
| kosarak | 0.002 | 969,12 | 957,36 | 1,01× | -11,76 | ruído |
| kosarak_x2 | 0.00085 | 2.626,40 | 2.590,19 | 1,01× | -36,21 | melhor |
| kosarak_x2 | 0.001 | 2.097,14 | 2.095,13 | 1,00× | -2,01 | ruído |
| kosarak_x2 | 0.002 | 1.441,14 | 1.435,45 | 1,00× | -5,69 | ruído |
| kosarak_x4 | 0.00085 | 3.584,79 | 3.575,89 | 1,00× | -8,91 | ruído |
| kosarak_x4 | 0.001 | 3.078,58 | 3.060,09 | 1,01× | -18,49 | ruído |
| kosarak_x4 | 0.002 | 2.386,68 | 2.385,38 | 1,00× | -1,30 | ruído |
| kosarak_x8 | 0.00085 | 5.583,27 | 5.597,84 | 1,00× | 14,57 | ruído |
| kosarak_x8 | 0.001 | 5.053,38 | 5.087,71 | 0,99× | 34,33 | ruído |
| kosarak_x8 | 0.002 | 4.293,65 | 4.318,26 | 0,99× | 24,61 | ruído |
| webdocs | 0.08 | 107.515,34 | 104.445,61 | 1,03× | -3.069,73 | ruído |
| webdocs | 0.1 | 67.085,73 | 67.049,58 | 1,00× | -36,15 | ruído |
| webdocs | 0.2 | 18.257,58 | 17.924,02 | 1,02× | -333,55 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,03×); soma 453.170,8 → 450.070,5 ms; 3 melhores, 0 piores, 18 dentro do ruído.

