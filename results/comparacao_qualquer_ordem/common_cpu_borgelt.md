Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/any_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

Sem configurações em comum.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 103,17 | 108,34 | 0,95× | 5,17 | ruído |
| T10I4D100K | 0.002 | 88,07 | 90,62 | 0,97× | 2,56 | ruído |
| T10I4D100K | 0.005 | 71,14 | 74,22 | 0,96× | 3,08 | ruído |
| T10I4D100K | 0.01 | 56,95 | 57,77 | 0,99× | 0,82 | ruído |
| accidents | 0.3 | 440,79 | 446,34 | 0,99× | 5,55 | ruído |
| accidents | 0.4 | 392,48 | 396,65 | 0,99× | 4,17 | ruído |
| accidents | 0.6 | 298,86 | 302,47 | 0,99× | 3,61 | ruído |
| accidents | 0.8 | 244,40 | 244,15 | 1,00× | -0,25 | ruído |
| chess | 0.5 | 44,72 | 45,03 | 0,99× | 0,31 | ruído |
| chess | 0.6 | 12,90 | 12,76 | 1,01× | -0,14 | ruído |
| chess | 0.7 | 5,29 | 4,75 | 1,11× | -0,53 | ruído |
| chess | 0.8 | 3,07 | 3,08 | 0,99× | 0,02 | ruído |
| kosarak | 0.001 | 1.596,84 | 1.608,39 | 0,99× | 11,56 | ruído |
| kosarak | 0.002 | 962,32 | 971,32 | 0,99× | 9,00 | ruído |
| kosarak | 0.005 | 524,68 | 524,68 | 1,00× | 0,00 | ruído |
| kosarak | 0.01 | 415,57 | 421,34 | 0,99× | 5,77 | ruído |
| mushroom | 0.05 | 82,95 | 84,31 | 0,98× | 1,36 | ruído |
| mushroom | 0.1 | 17,81 | 18,03 | 0,99× | 0,23 | ruído |
| mushroom | 0.2 | 7,23 | 7,11 | 1,02× | -0,12 | ruído |
| mushroom | 0.3 | 4,80 | 4,79 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 76,20 | 76,36 | 1,00× | 0,16 | ruído |
| retail | 0.002 | 60,01 | 60,60 | 0,99× | 0,60 | ruído |
| retail | 0.005 | 41,38 | 43,89 | 0,94× | 2,51 | ruído |
| retail | 0.01 | 38,97 | 39,46 | 0,99× | 0,49 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,11×); soma 5.590,6 → 5.646,5 ms; 0 melhores, 0 piores, 24 dentro do ruído.

