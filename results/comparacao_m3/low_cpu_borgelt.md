Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/gm3_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 660,50 | 657,91 | 1,00× | -2,58 | ruído |
| T10I4D100K | 5e-05 | 411,95 | 415,74 | 0,99× | 3,78 | ruído |
| T10I4D100K | 0.0001 | 277,29 | 278,57 | 1,00× | 1,28 | ruído |
| T10I4D100K | 0.0002 | 209,61 | 205,38 | 1,02× | -4,23 | ruído |
| accidents | 0.1 | 2.453,68 | 2.451,31 | 1,00× | -2,37 | ruído |
| accidents | 0.15 | 1.305,89 | 1.315,70 | 0,99× | 9,81 | ruído |
| accidents | 0.2 | 861,05 | 865,84 | 0,99× | 4,79 | ruído |
| accidents | 0.3 | 441,74 | 440,98 | 1,00× | -0,77 | ruído |
| chess | 0.35 | 393,09 | 412,99 | 0,95× | 19,90 | pior |
| chess | 0.4 | 178,25 | 186,82 | 0,95× | 8,57 | pior |
| chess | 0.45 | 84,96 | 87,30 | 0,97× | 2,34 | ruído |
| chess | 0.5 | 44,70 | 43,59 | 1,03× | -1,11 | ruído |
| kosarak | 0.00085 | 2.087,60 | 2.087,48 | 1,00× | -0,12 | ruído |
| kosarak | 0.0009 | 1.775,11 | 1.775,56 | 1,00× | 0,45 | ruído |
| kosarak | 0.001 | 1.587,74 | 1.587,31 | 1,00× | -0,43 | ruído |
| kosarak | 0.002 | 950,62 | 958,84 | 0,99× | 8,22 | ruído |
| mushroom | 0.01 | 1.730,20 | 1.746,91 | 0,99× | 16,71 | ruído |
| mushroom | 0.02 | 431,97 | 452,72 | 0,95× | 20,75 | pior |
| mushroom | 0.03 | 196,50 | 207,76 | 0,95× | 11,25 | pior |
| mushroom | 0.05 | 78,05 | 81,61 | 0,96× | 3,56 | ruído |
| retail | 3e-05 | 848,12 | 838,98 | 1,01× | -9,14 | ruído |
| retail | 5e-05 | 262,92 | 265,69 | 0,99× | 2,77 | ruído |
| retail | 0.0001 | 165,51 | 165,46 | 1,00× | -0,05 | ruído |
| retail | 0.0002 | 124,83 | 121,38 | 1,03× | -3,45 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,03×); soma 17.561,9 → 17.651,8 ms; 0 melhores, 4 piores, 20 dentro do ruído.

