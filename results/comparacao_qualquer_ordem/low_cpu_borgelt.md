Comparação `results/tmp/read_low/raw.csv` (cpu_borgelt) → `results/tmp/any_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 661,79 | 660,23 | 1,00× | -1,56 | ruído |
| T10I4D100K | 5e-05 | 414,84 | 417,83 | 0,99× | 2,99 | ruído |
| T10I4D100K | 0.0001 | 280,18 | 283,36 | 0,99× | 3,18 | ruído |
| T10I4D100K | 0.0002 | 208,77 | 211,11 | 0,99× | 2,34 | ruído |
| accidents | 0.1 | 2.505,40 | 2.494,51 | 1,00× | -10,88 | ruído |
| accidents | 0.15 | 1.326,84 | 1.326,37 | 1,00× | -0,47 | ruído |
| accidents | 0.2 | 874,89 | 863,92 | 1,01× | -10,97 | ruído |
| accidents | 0.3 | 454,04 | 440,65 | 1,03× | -13,39 | ruído |
| chess | 0.35 | 406,64 | 409,74 | 0,99× | 3,10 | ruído |
| chess | 0.4 | 185,94 | 186,51 | 1,00× | 0,57 | ruído |
| chess | 0.45 | 88,47 | 88,62 | 1,00× | 0,15 | ruído |
| chess | 0.5 | 44,97 | 43,78 | 1,03× | -1,19 | melhor |
| kosarak | 0.00085 | 2.119,40 | 2.111,20 | 1,00× | -8,20 | ruído |
| kosarak | 0.0009 | 1.791,93 | 1.788,21 | 1,00× | -3,72 | ruído |
| kosarak | 0.001 | 1.610,86 | 1.606,90 | 1,00× | -3,95 | ruído |
| kosarak | 0.002 | 965,23 | 962,92 | 1,00× | -2,31 | ruído |
| mushroom | 0.01 | 1.783,95 | 1.782,43 | 1,00× | -1,51 | ruído |
| mushroom | 0.02 | 453,61 | 449,82 | 1,01× | -3,79 | ruído |
| mushroom | 0.03 | 207,81 | 208,93 | 0,99× | 1,12 | ruído |
| mushroom | 0.05 | 85,44 | 82,95 | 1,03× | -2,49 | ruído |
| retail | 3e-05 | 859,33 | 862,95 | 1,00× | 3,62 | ruído |
| retail | 5e-05 | 267,79 | 264,46 | 1,01× | -3,33 | melhor |
| retail | 0.0001 | 166,80 | 167,04 | 1,00× | 0,23 | ruído |
| retail | 0.0002 | 125,02 | 123,45 | 1,01× | -1,56 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,03×); soma 17.889,9 → 17.837,9 ms; 2 melhores, 0 piores, 22 dentro do ruído.

