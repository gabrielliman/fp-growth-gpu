Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/g23_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 656,81 | 652,12 | 1,01× | -4,70 | ruído |
| T10I4D100K | 5e-05 | 412,82 | 415,95 | 0,99× | 3,13 | ruído |
| T10I4D100K | 0.0001 | 278,60 | 276,16 | 1,01× | -2,45 | ruído |
| T10I4D100K | 0.0002 | 205,20 | 205,89 | 1,00× | 0,68 | ruído |
| accidents | 0.1 | 2.460,74 | 2.446,89 | 1,01× | -13,85 | ruído |
| accidents | 0.15 | 1.322,40 | 1.323,73 | 1,00× | 1,33 | ruído |
| accidents | 0.2 | 875,13 | 863,87 | 1,01× | -11,26 | ruído |
| accidents | 0.3 | 442,82 | 437,51 | 1,01× | -5,31 | melhor |
| chess | 0.35 | 387,00 | 393,36 | 0,98× | 6,35 | ruído |
| chess | 0.4 | 174,11 | 177,55 | 0,98× | 3,44 | ruído |
| chess | 0.45 | 83,70 | 84,75 | 0,99× | 1,05 | ruído |
| chess | 0.5 | 42,22 | 42,89 | 0,98× | 0,67 | ruído |
| kosarak | 0.00085 | 2.095,62 | 2.094,16 | 1,00× | -1,45 | ruído |
| kosarak | 0.0009 | 1.792,92 | 1.779,03 | 1,01× | -13,89 | ruído |
| kosarak | 0.001 | 1.598,07 | 1.598,66 | 1,00× | 0,59 | ruído |
| kosarak | 0.002 | 966,24 | 955,15 | 1,01× | -11,09 | melhor |
| mushroom | 0.01 | 1.650,74 | 1.754,90 | 0,94× | 104,15 | pior |
| mushroom | 0.02 | 417,87 | 430,38 | 0,97× | 12,50 | pior |
| mushroom | 0.03 | 188,95 | 195,37 | 0,97× | 6,41 | pior |
| mushroom | 0.05 | 75,45 | 78,97 | 0,96× | 3,52 | pior |
| retail | 3e-05 | 819,18 | 830,79 | 0,99× | 11,61 | ruído |
| retail | 5e-05 | 265,62 | 263,84 | 1,01× | -1,78 | ruído |
| retail | 0.0001 | 165,25 | 166,78 | 0,99× | 1,53 | ruído |
| retail | 0.0002 | 123,68 | 122,58 | 1,01× | -1,09 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,01×); soma 17.501,2 → 17.591,3 ms; 2 melhores, 4 piores, 18 dentro do ruído.

