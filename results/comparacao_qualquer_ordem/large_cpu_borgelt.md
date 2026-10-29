Comparação `results/large/raw.csv` (cpu_borgelt) → `results/tmp/any_large/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 34.490,14 | 34.799,61 | 0,99× | 309,47 | ruído |
| T10I4D10M | 0.0002 | 29.304,19 | 29.267,90 | 1,00× | -36,29 | ruído |
| T10I4D10M | 0.001 | 19.079,81 | 19.205,19 | 0,99× | 125,37 | ruído |
| T40I10D1M | 0.0025 | 69.197,84 | 69.863,57 | 0,99× | 665,73 | pior |
| T40I10D1M | 0.005 | 44.789,72 | 45.093,09 | 0,99× | 303,37 | ruído |
| T40I10D1M | 0.01 | 28.626,63 | 28.511,61 | 1,00× | -115,02 | ruído |
| kosarak | 0.00085 | 2.115,02 | 2.111,36 | 1,00× | -3,66 | ruído |
| kosarak | 0.001 | 1.594,68 | 1.617,13 | 0,99× | 22,45 | pior |
| kosarak | 0.002 | 969,12 | 973,83 | 1,00× | 4,71 | ruído |
| kosarak_x2 | 0.00085 | 2.626,40 | 2.617,71 | 1,00× | -8,69 | ruído |
| kosarak_x2 | 0.001 | 2.097,14 | 2.115,12 | 0,99× | 17,98 | ruído |
| kosarak_x2 | 0.002 | 1.441,14 | 1.437,06 | 1,00× | -4,08 | ruído |
| kosarak_x4 | 0.00085 | 3.584,79 | 3.615,28 | 0,99× | 30,49 | ruído |
| kosarak_x4 | 0.001 | 3.078,58 | 3.080,44 | 1,00× | 1,86 | ruído |
| kosarak_x4 | 0.002 | 2.386,68 | 2.380,70 | 1,00× | -5,97 | ruído |
| kosarak_x8 | 0.00085 | 5.583,27 | 5.600,39 | 1,00× | 17,12 | ruído |
| kosarak_x8 | 0.001 | 5.053,38 | 5.056,98 | 1,00× | 3,60 | ruído |
| kosarak_x8 | 0.002 | 4.293,65 | 4.276,04 | 1,00× | -17,61 | ruído |
| webdocs | 0.08 | 107.515,34 | 108.221,76 | 0,99× | 706,42 | ruído |
| webdocs | 0.1 | 67.085,73 | 64.560,89 | 1,04× | -2.524,84 | ruído |
| webdocs | 0.2 | 18.257,58 | 18.241,43 | 1,00× | -16,15 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,04×); soma 453.170,8 → 452.647,1 ms; 0 melhores, 2 piores, 19 dentro do ruído.

