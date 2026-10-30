Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/e4_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

Sem configurações em comum.

### mineracao

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 663,87 | 681,05 | 0,97× | 17,18 | ruído |
| T10I4D100K | 5e-05 | 416,82 | 418,04 | 1,00× | 1,22 | ruído |
| T10I4D100K | 0.0001 | 279,90 | 280,35 | 1,00× | 0,45 | ruído |
| T10I4D100K | 0.0002 | 210,01 | 217,16 | 0,97× | 7,15 | ruído |
| accidents | 0.1 | 2.511,25 | 2.496,11 | 1,01× | -15,14 | ruído |
| accidents | 0.15 | 1.352,79 | 1.344,48 | 1,01× | -8,31 | ruído |
| accidents | 0.2 | 892,27 | 885,70 | 1,01× | -6,57 | ruído |
| accidents | 0.3 | 444,49 | 458,20 | 0,97× | 13,72 | ruído |
| chess | 0.35 | 413,56 | 411,03 | 1,01× | -2,53 | ruído |
| chess | 0.4 | 185,34 | 182,58 | 1,02× | -2,76 | ruído |
| chess | 0.45 | 89,23 | 87,83 | 1,02× | -1,39 | ruído |
| chess | 0.5 | 43,53 | 44,22 | 0,98× | 0,68 | ruído |
| kosarak | 0.00085 | 2.122,77 | 2.112,94 | 1,00× | -9,83 | ruído |
| kosarak | 0.0009 | 1.802,04 | 1.797,01 | 1,00× | -5,03 | ruído |
| kosarak | 0.001 | 1.594,95 | 1.608,53 | 0,99× | 13,58 | ruído |
| kosarak | 0.002 | 974,14 | 972,46 | 1,00× | -1,68 | ruído |
| mushroom | 0.01 | 1.791,77 | 1.814,76 | 0,99× | 22,99 | ruído |
| mushroom | 0.02 | 446,36 | 451,67 | 0,99× | 5,30 | ruído |
| mushroom | 0.03 | 201,68 | 204,48 | 0,99× | 2,81 | ruído |
| mushroom | 0.05 | 82,59 | 80,92 | 1,02× | -1,67 | ruído |
| retail | 3e-05 | 851,81 | 831,35 | 1,02× | -20,46 | ruído |
| retail | 5e-05 | 266,63 | 266,01 | 1,00× | -0,62 | ruído |
| retail | 0.0001 | 168,24 | 167,17 | 1,01× | -1,07 | ruído |
| retail | 0.0002 | 129,63 | 127,70 | 1,02× | -1,93 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,02×); soma 17.935,7 → 17.941,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

