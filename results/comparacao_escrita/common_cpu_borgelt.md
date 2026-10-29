Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/write_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 103,17 | 107,32 | 0,96× | 4,15 | ruído |
| T10I4D100K | 0.002 | 88,07 | 88,64 | 0,99× | 0,57 | ruído |
| T10I4D100K | 0.005 | 71,14 | 74,34 | 0,96× | 3,20 | ruído |
| T10I4D100K | 0.01 | 56,95 | 56,90 | 1,00× | -0,06 | ruído |
| accidents | 0.3 | 440,79 | 446,85 | 0,99× | 6,06 | ruído |
| accidents | 0.4 | 392,48 | 394,19 | 1,00× | 1,71 | ruído |
| accidents | 0.6 | 298,86 | 301,16 | 0,99× | 2,30 | ruído |
| accidents | 0.8 | 244,40 | 248,20 | 0,98× | 3,80 | ruído |
| chess | 0.5 | 44,72 | 45,28 | 0,99× | 0,56 | ruído |
| chess | 0.6 | 12,90 | 12,92 | 1,00× | 0,02 | ruído |
| chess | 0.7 | 5,29 | 4,70 | 1,13× | -0,59 | ruído |
| chess | 0.8 | 3,07 | 2,65 | 1,16× | -0,42 | ruído |
| kosarak | 0.001 | 1.596,84 | 1.599,30 | 1,00× | 2,46 | ruído |
| kosarak | 0.002 | 962,32 | 965,78 | 1,00× | 3,46 | ruído |
| kosarak | 0.005 | 524,68 | 520,83 | 1,01× | -3,85 | ruído |
| kosarak | 0.01 | 415,57 | 418,28 | 0,99× | 2,71 | ruído |
| mushroom | 0.05 | 82,95 | 83,00 | 1,00× | 0,05 | ruído |
| mushroom | 0.1 | 17,81 | 17,14 | 1,04× | -0,67 | ruído |
| mushroom | 0.2 | 7,23 | 6,99 | 1,03× | -0,24 | ruído |
| mushroom | 0.3 | 4,80 | 5,01 | 0,96× | 0,21 | ruído |
| retail | 0.001 | 76,20 | 74,91 | 1,02× | -1,28 | ruído |
| retail | 0.002 | 60,01 | 59,08 | 1,02× | -0,93 | ruído |
| retail | 0.005 | 41,38 | 41,14 | 1,01× | -0,24 | ruído |
| retail | 0.01 | 38,97 | 40,58 | 0,96× | 1,61 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,16×); soma 5.590,6 → 5.615,2 ms; 0 melhores, 0 piores, 24 dentro do ruído.

