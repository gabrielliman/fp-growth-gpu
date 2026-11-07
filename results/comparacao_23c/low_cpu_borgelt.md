Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/g23c_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 652,12 | 660,50 | 0,99× | 8,38 | ruído |
| T10I4D100K | 5e-05 | 415,95 | 411,95 | 1,01× | -4,00 | ruído |
| T10I4D100K | 0.0001 | 276,16 | 277,29 | 1,00× | 1,13 | ruído |
| T10I4D100K | 0.0002 | 205,89 | 209,61 | 0,98× | 3,73 | ruído |
| accidents | 0.1 | 2.446,89 | 2.453,68 | 1,00× | 6,78 | ruído |
| accidents | 0.15 | 1.323,73 | 1.305,89 | 1,01× | -17,84 | ruído |
| accidents | 0.2 | 863,87 | 861,05 | 1,00× | -2,82 | ruído |
| accidents | 0.3 | 437,51 | 441,74 | 0,99× | 4,23 | ruído |
| chess | 0.35 | 393,36 | 393,09 | 1,00× | -0,26 | ruído |
| chess | 0.4 | 177,55 | 178,25 | 1,00× | 0,70 | ruído |
| chess | 0.45 | 84,75 | 84,96 | 1,00× | 0,21 | ruído |
| chess | 0.5 | 42,89 | 44,70 | 0,96× | 1,82 | ruído |
| kosarak | 0.00085 | 2.094,16 | 2.087,60 | 1,00× | -6,57 | ruído |
| kosarak | 0.0009 | 1.779,03 | 1.775,11 | 1,00× | -3,91 | ruído |
| kosarak | 0.001 | 1.598,66 | 1.587,74 | 1,01× | -10,92 | ruído |
| kosarak | 0.002 | 955,15 | 950,62 | 1,00× | -4,52 | ruído |
| mushroom | 0.01 | 1.754,90 | 1.730,20 | 1,01× | -24,69 | ruído |
| mushroom | 0.02 | 430,38 | 431,97 | 1,00× | 1,59 | ruído |
| mushroom | 0.03 | 195,37 | 196,50 | 0,99× | 1,14 | ruído |
| mushroom | 0.05 | 78,97 | 78,05 | 1,01× | -0,92 | ruído |
| retail | 3e-05 | 830,79 | 848,12 | 0,98× | 17,33 | pior |
| retail | 5e-05 | 263,84 | 262,92 | 1,00× | -0,92 | ruído |
| retail | 0.0001 | 166,78 | 165,51 | 1,01× | -1,27 | ruído |
| retail | 0.0002 | 122,58 | 124,83 | 0,98× | 2,24 | pior |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,01×); soma 17.591,3 → 17.561,9 ms; 0 melhores, 2 piores, 22 dentro do ruído.

