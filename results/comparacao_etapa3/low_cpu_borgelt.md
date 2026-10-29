Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/e3_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 18,66 | 19,00 | 0,98× | 0,35 | ruído |
| T10I4D100K | 5e-05 | 18,74 | 18,43 | 1,02× | -0,31 | ruído |
| T10I4D100K | 0.0001 | 18,76 | 18,93 | 0,99× | 0,17 | ruído |
| T10I4D100K | 0.0002 | 18,73 | 18,55 | 1,01× | -0,18 | ruído |
| accidents | 0.1 | 161,28 | 160,54 | 1,00× | -0,74 | ruído |
| accidents | 0.15 | 162,37 | 160,79 | 1,01× | -1,58 | ruído |
| accidents | 0.2 | 161,60 | 163,60 | 0,99× | 2,00 | ruído |
| accidents | 0.3 | 159,35 | 160,78 | 0,99× | 1,42 | ruído |
| chess | 0.35 | 1,78 | 1,58 | 1,12× | -0,19 | ruído |
| chess | 0.4 | 1,63 | 1,70 | 0,96× | 0,07 | ruído |
| chess | 0.45 | 1,71 | 1,61 | 1,06× | -0,10 | ruído |
| chess | 0.5 | 1,59 | 1,58 | 1,00× | -0,00 | ruído |
| kosarak | 0.00085 | 235,66 | 233,27 | 1,01× | -2,38 | ruído |
| kosarak | 0.0009 | 237,21 | 234,11 | 1,01× | -3,10 | ruído |
| kosarak | 0.001 | 234,24 | 235,72 | 0,99× | 1,47 | ruído |
| kosarak | 0.002 | 235,82 | 231,66 | 1,02× | -4,16 | ruído |
| mushroom | 0.01 | 2,62 | 2,63 | 1,00× | 0,00 | ruído |
| mushroom | 0.02 | 2,56 | 2,65 | 0,97× | 0,09 | ruído |
| mushroom | 0.03 | 2,58 | 2,77 | 0,93× | 0,19 | pior |
| mushroom | 0.05 | 2,68 | 2,70 | 0,99× | 0,02 | ruído |
| retail | 3e-05 | 30,32 | 29,28 | 1,04× | -1,04 | ruído |
| retail | 5e-05 | 29,96 | 28,40 | 1,06× | -1,57 | ruído |
| retail | 0.0001 | 28,99 | 29,10 | 1,00× | 0,11 | ruído |
| retail | 0.0002 | 30,06 | 29,06 | 1,03× | -1,00 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,01× (mín. 0,93×, máx. 1,12×); soma 1.798,9 → 1.788,4 ms; 0 melhores, 1 piores, 23 dentro do ruído.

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
| T10I4D100K | 3e-05 | 659,80 | 663,87 | 0,99× | 4,07 | ruído |
| T10I4D100K | 5e-05 | 414,33 | 416,82 | 0,99× | 2,49 | ruído |
| T10I4D100K | 0.0001 | 280,80 | 279,90 | 1,00× | -0,89 | ruído |
| T10I4D100K | 0.0002 | 209,34 | 210,01 | 1,00× | 0,67 | ruído |
| accidents | 0.1 | 2.479,19 | 2.511,25 | 0,99× | 32,06 | ruído |
| accidents | 0.15 | 1.335,68 | 1.352,79 | 0,99× | 17,11 | ruído |
| accidents | 0.2 | 870,46 | 892,27 | 0,98× | 21,82 | ruído |
| accidents | 0.3 | 438,12 | 444,49 | 0,99× | 6,36 | pior |
| chess | 0.35 | 412,79 | 413,56 | 1,00× | 0,76 | ruído |
| chess | 0.4 | 185,56 | 185,34 | 1,00× | -0,22 | ruído |
| chess | 0.45 | 88,16 | 89,23 | 0,99× | 1,07 | ruído |
| chess | 0.5 | 43,70 | 43,53 | 1,00× | -0,16 | ruído |
| kosarak | 0.00085 | 2.118,19 | 2.122,77 | 1,00× | 4,58 | ruído |
| kosarak | 0.0009 | 1.794,40 | 1.802,04 | 1,00× | 7,63 | ruído |
| kosarak | 0.001 | 1.610,20 | 1.594,95 | 1,01× | -15,26 | ruído |
| kosarak | 0.002 | 968,11 | 974,14 | 0,99× | 6,04 | ruído |
| mushroom | 0.01 | 1.807,64 | 1.791,77 | 1,01× | -15,87 | ruído |
| mushroom | 0.02 | 455,53 | 446,36 | 1,02× | -9,17 | melhor |
| mushroom | 0.03 | 209,58 | 201,68 | 1,04× | -7,91 | ruído |
| mushroom | 0.05 | 83,46 | 82,59 | 1,01× | -0,86 | ruído |
| retail | 3e-05 | 860,97 | 851,81 | 1,01× | -9,15 | ruído |
| retail | 5e-05 | 271,54 | 266,63 | 1,02× | -4,90 | ruído |
| retail | 0.0001 | 168,47 | 168,24 | 1,00× | -0,23 | ruído |
| retail | 0.0002 | 125,61 | 129,63 | 0,97× | 4,03 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,04×); soma 17.891,6 → 17.935,7 ms; 1 melhores, 1 piores, 22 dentro do ruído.

