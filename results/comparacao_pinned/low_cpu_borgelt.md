Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/pin_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 18,66 | 18,98 | 0,98× | 0,32 | ruído |
| T10I4D100K | 5e-05 | 18,74 | 18,92 | 0,99× | 0,18 | ruído |
| T10I4D100K | 0.0001 | 18,76 | 19,55 | 0,96× | 0,79 | ruído |
| T10I4D100K | 0.0002 | 18,73 | 19,10 | 0,98× | 0,38 | ruído |
| accidents | 0.1 | 161,28 | 165,42 | 0,97× | 4,14 | pior |
| accidents | 0.15 | 162,37 | 167,72 | 0,97× | 5,35 | ruído |
| accidents | 0.2 | 161,60 | 166,65 | 0,97× | 5,05 | ruído |
| accidents | 0.3 | 159,35 | 165,16 | 0,96× | 5,81 | ruído |
| chess | 0.35 | 1,78 | 1,61 | 1,10× | -0,16 | ruído |
| chess | 0.4 | 1,63 | 1,73 | 0,94× | 0,10 | ruído |
| chess | 0.45 | 1,71 | 1,63 | 1,05× | -0,08 | ruído |
| chess | 0.5 | 1,59 | 1,61 | 0,99× | 0,02 | ruído |
| kosarak | 0.00085 | 235,66 | 237,99 | 0,99× | 2,33 | ruído |
| kosarak | 0.0009 | 237,21 | 239,35 | 0,99× | 2,14 | ruído |
| kosarak | 0.001 | 234,24 | 238,71 | 0,98× | 4,47 | ruído |
| kosarak | 0.002 | 235,82 | 239,21 | 0,99× | 3,39 | ruído |
| mushroom | 0.01 | 2,62 | 2,58 | 1,01× | -0,04 | ruído |
| mushroom | 0.02 | 2,56 | 2,69 | 0,95× | 0,12 | ruído |
| mushroom | 0.03 | 2,58 | 2,59 | 1,00× | 0,01 | ruído |
| mushroom | 0.05 | 2,68 | 2,76 | 0,97× | 0,08 | ruído |
| retail | 3e-05 | 30,32 | 30,42 | 1,00× | 0,10 | ruído |
| retail | 5e-05 | 29,96 | 29,33 | 1,02× | -0,64 | ruído |
| retail | 0.0001 | 28,99 | 31,31 | 0,93× | 2,32 | ruído |
| retail | 0.0002 | 30,06 | 30,67 | 0,98× | 0,61 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,99× (mín. 0,93×, máx. 1,10×); soma 1.798,9 → 1.835,7 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 659,80 | 689,07 | 0,96× | 29,27 | ruído |
| T10I4D100K | 5e-05 | 414,33 | 433,78 | 0,96× | 19,45 | pior |
| T10I4D100K | 0.0001 | 280,80 | 294,47 | 0,95× | 13,67 | pior |
| T10I4D100K | 0.0002 | 209,34 | 219,64 | 0,95× | 10,30 | ruído |
| accidents | 0.1 | 2.479,19 | 2.684,01 | 0,92× | 204,83 | pior |
| accidents | 0.15 | 1.335,68 | 1.477,98 | 0,90× | 142,30 | pior |
| accidents | 0.2 | 870,46 | 914,47 | 0,95× | 44,01 | pior |
| accidents | 0.3 | 438,12 | 466,85 | 0,94× | 28,72 | pior |
| chess | 0.35 | 412,79 | 411,77 | 1,00× | -1,02 | ruído |
| chess | 0.4 | 185,56 | 188,18 | 0,99× | 2,62 | ruído |
| chess | 0.45 | 88,16 | 86,20 | 1,02× | -1,96 | ruído |
| chess | 0.5 | 43,70 | 44,04 | 0,99× | 0,35 | ruído |
| kosarak | 0.00085 | 2.118,19 | 2.139,29 | 0,99× | 21,10 | ruído |
| kosarak | 0.0009 | 1.794,40 | 1.818,36 | 0,99× | 23,96 | pior |
| kosarak | 0.001 | 1.610,20 | 1.638,09 | 0,98× | 27,89 | pior |
| kosarak | 0.002 | 968,11 | 974,44 | 0,99× | 6,33 | ruído |
| mushroom | 0.01 | 1.807,64 | 1.832,39 | 0,99× | 24,75 | ruído |
| mushroom | 0.02 | 455,53 | 447,02 | 1,02× | -8,52 | ruído |
| mushroom | 0.03 | 209,58 | 199,85 | 1,05× | -9,73 | melhor |
| mushroom | 0.05 | 83,46 | 80,39 | 1,04× | -3,06 | ruído |
| retail | 3e-05 | 860,97 | 890,58 | 0,97× | 29,62 | pior |
| retail | 5e-05 | 271,54 | 290,64 | 0,93× | 19,10 | pior |
| retail | 0.0001 | 168,47 | 185,36 | 0,91× | 16,88 | pior |
| retail | 0.0002 | 125,61 | 139,71 | 0,90× | 14,11 | pior |

**Resumo (total):** 24 configurações; média geométrica da razão 0,97× (mín. 0,90×, máx. 1,05×); soma 17.891,6 → 18.546,6 ms; 1 melhores, 12 piores, 11 dentro do ruído.

