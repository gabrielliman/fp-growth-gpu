Comparação `results/low_support/raw.csv` (cpu_borgelt) → `results/tmp/write_low/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 661,79 | 659,80 | 1,00× | -1,99 | ruído |
| T10I4D100K | 5e-05 | 414,84 | 414,33 | 1,00× | -0,50 | ruído |
| T10I4D100K | 0.0001 | 280,18 | 280,80 | 1,00× | 0,62 | ruído |
| T10I4D100K | 0.0002 | 208,77 | 209,34 | 1,00× | 0,57 | ruído |
| accidents | 0.1 | 2.505,40 | 2.479,19 | 1,01× | -26,21 | ruído |
| accidents | 0.15 | 1.326,84 | 1.335,68 | 0,99× | 8,84 | ruído |
| accidents | 0.2 | 874,89 | 870,46 | 1,01× | -4,43 | ruído |
| accidents | 0.3 | 454,04 | 438,12 | 1,04× | -15,91 | ruído |
| chess | 0.35 | 406,64 | 412,79 | 0,99× | 6,16 | pior |
| chess | 0.4 | 185,94 | 185,56 | 1,00× | -0,38 | ruído |
| chess | 0.45 | 88,47 | 88,16 | 1,00× | -0,31 | ruído |
| chess | 0.5 | 44,97 | 43,70 | 1,03× | -1,28 | melhor |
| kosarak | 0.00085 | 2.119,40 | 2.118,19 | 1,00× | -1,21 | ruído |
| kosarak | 0.0009 | 1.791,93 | 1.794,40 | 1,00× | 2,47 | ruído |
| kosarak | 0.001 | 1.610,86 | 1.610,20 | 1,00× | -0,66 | ruído |
| kosarak | 0.002 | 965,23 | 968,11 | 1,00× | 2,87 | ruído |
| mushroom | 0.01 | 1.783,95 | 1.807,64 | 0,99× | 23,69 | ruído |
| mushroom | 0.02 | 453,61 | 455,53 | 1,00× | 1,92 | ruído |
| mushroom | 0.03 | 207,81 | 209,58 | 0,99× | 1,77 | ruído |
| mushroom | 0.05 | 85,44 | 83,46 | 1,02× | -1,98 | ruído |
| retail | 3e-05 | 859,33 | 860,97 | 1,00× | 1,64 | ruído |
| retail | 5e-05 | 267,79 | 271,54 | 0,99× | 3,75 | ruído |
| retail | 0.0001 | 166,80 | 168,47 | 0,99× | 1,67 | ruído |
| retail | 0.0002 | 125,02 | 125,61 | 1,00× | 0,59 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,04×); soma 17.889,9 → 17.891,6 ms; 1 melhores, 1 piores, 22 dentro do ruído.

