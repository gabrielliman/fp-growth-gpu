Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/e3_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 18,81 | 18,41 | 1,02× | -0,40 | ruído |
| T10I4D100K | 0.002 | 18,67 | 18,69 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.005 | 19,24 | 18,76 | 1,03× | -0,48 | ruído |
| T10I4D100K | 0.01 | 17,61 | 19,98 | 0,88× | 2,37 | pior |
| accidents | 0.3 | 162,75 | 161,84 | 1,01× | -0,91 | ruído |
| accidents | 0.4 | 161,54 | 163,87 | 0,99× | 2,33 | ruído |
| accidents | 0.6 | 161,41 | 164,84 | 0,98× | 3,43 | ruído |
| accidents | 0.8 | 161,12 | 161,92 | 1,00× | 0,80 | ruído |
| chess | 0.5 | 1,97 | 1,71 | 1,15× | -0,26 | ruído |
| chess | 0.6 | 1,59 | 1,69 | 0,94× | 0,10 | ruído |
| chess | 0.7 | 1,76 | 1,53 | 1,15× | -0,23 | ruído |
| chess | 0.8 | 1,64 | 1,67 | 0,98× | 0,03 | ruído |
| kosarak | 0.001 | 233,03 | 241,95 | 0,96× | 8,92 | ruído |
| kosarak | 0.002 | 236,58 | 239,37 | 0,99× | 2,79 | ruído |
| kosarak | 0.005 | 232,83 | 244,46 | 0,95× | 11,63 | ruído |
| kosarak | 0.01 | 235,47 | 235,69 | 1,00× | 0,22 | ruído |
| mushroom | 0.05 | 2,74 | 2,56 | 1,07× | -0,18 | ruído |
| mushroom | 0.1 | 2,61 | 2,70 | 0,97× | 0,09 | ruído |
| mushroom | 0.2 | 3,11 | 2,65 | 1,18× | -0,46 | melhor |
| mushroom | 0.3 | 3,18 | 2,65 | 1,20× | -0,54 | melhor |
| retail | 0.001 | 29,22 | 30,51 | 0,96× | 1,30 | ruído |
| retail | 0.002 | 30,45 | 30,60 | 1,00× | 0,15 | ruído |
| retail | 0.005 | 28,05 | 29,67 | 0,95× | 1,62 | ruído |
| retail | 0.01 | 31,72 | 29,78 | 1,07× | -1,94 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,01× (mín. 0,88×, máx. 1,20×); soma 1.797,1 → 1.827,5 ms; 2 melhores, 1 piores, 21 dentro do ruído.

### transferencia_h2d

Sem configurações em comum.

### contagem

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### escrita

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 107,32 | 106,72 | 1,01× | -0,60 | ruído |
| T10I4D100K | 0.002 | 88,64 | 89,53 | 0,99× | 0,89 | ruído |
| T10I4D100K | 0.005 | 74,34 | 71,66 | 1,04× | -2,68 | ruído |
| T10I4D100K | 0.01 | 56,90 | 62,03 | 0,92× | 5,13 | ruído |
| accidents | 0.3 | 446,85 | 443,86 | 1,01× | -2,99 | ruído |
| accidents | 0.4 | 394,19 | 407,56 | 0,97× | 13,37 | pior |
| accidents | 0.6 | 301,16 | 313,08 | 0,96× | 11,92 | ruído |
| accidents | 0.8 | 248,20 | 250,00 | 0,99× | 1,80 | ruído |
| chess | 0.5 | 45,28 | 44,97 | 1,01× | -0,31 | ruído |
| chess | 0.6 | 12,92 | 13,11 | 0,99× | 0,19 | ruído |
| chess | 0.7 | 4,70 | 4,30 | 1,09× | -0,40 | ruído |
| chess | 0.8 | 2,65 | 2,76 | 0,96× | 0,11 | ruído |
| kosarak | 0.001 | 1.599,30 | 1.720,17 | 0,93× | 120,87 | pior |
| kosarak | 0.002 | 965,78 | 1.045,00 | 0,92× | 79,22 | pior |
| kosarak | 0.005 | 520,83 | 590,35 | 0,88× | 69,52 | ruído |
| kosarak | 0.01 | 418,28 | 427,71 | 0,98× | 9,43 | ruído |
| mushroom | 0.05 | 83,00 | 79,16 | 1,05× | -3,84 | melhor |
| mushroom | 0.1 | 17,14 | 17,78 | 0,96× | 0,64 | ruído |
| mushroom | 0.2 | 6,99 | 6,40 | 1,09× | -0,59 | ruído |
| mushroom | 0.3 | 5,01 | 4,11 | 1,22× | -0,90 | melhor |
| retail | 0.001 | 74,91 | 78,27 | 0,96× | 3,35 | pior |
| retail | 0.002 | 59,08 | 60,71 | 0,97× | 1,62 | ruído |
| retail | 0.005 | 41,14 | 43,37 | 0,95× | 2,23 | ruído |
| retail | 0.01 | 40,58 | 38,50 | 1,05× | -2,08 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,88×, máx. 1,22×); soma 5.615,2 → 5.921,1 ms; 2 melhores, 4 piores, 18 dentro do ruído.

