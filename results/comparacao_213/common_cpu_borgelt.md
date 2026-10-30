Comparação `results/pre_213/raw.csv` (cpu_borgelt) → `results/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,31 | 15,28 | 1,00× | -0,03 | ruído |
| T10I4D100K | 0.002 | 15,36 | 15,05 | 1,02× | -0,31 | ruído |
| T10I4D100K | 0.005 | 14,09 | 15,81 | 0,89× | 1,71 | ruído |
| T10I4D100K | 0.01 | 13,85 | 13,27 | 1,04× | -0,58 | ruído |
| accidents | 0.3 | 175,03 | 171,47 | 1,02× | -3,56 | melhor |
| accidents | 0.4 | 167,63 | 169,05 | 0,99× | 1,43 | ruído |
| accidents | 0.6 | 135,35 | 136,80 | 0,99× | 1,45 | ruído |
| accidents | 0.8 | 84,42 | 84,72 | 1,00× | 0,31 | ruído |
| chess | 0.5 | 1,39 | 1,40 | 0,99× | 0,01 | ruído |
| chess | 0.6 | 1,20 | 1,20 | 1,00× | 0,00 | ruído |
| chess | 0.7 | 0,68 | 0,67 | 1,01× | -0,00 | ruído |
| chess | 0.8 | 0,51 | 0,53 | 0,95× | 0,02 | ruído |
| kosarak | 0.001 | 183,80 | 183,57 | 1,00× | -0,23 | ruído |
| kosarak | 0.002 | 173,85 | 173,75 | 1,00× | -0,10 | ruído |
| kosarak | 0.005 | 157,42 | 157,25 | 1,00× | -0,17 | ruído |
| kosarak | 0.01 | 150,17 | 149,73 | 1,00× | -0,44 | ruído |
| mushroom | 0.05 | 1,68 | 1,65 | 1,02× | -0,03 | ruído |
| mushroom | 0.1 | 1,72 | 1,67 | 1,03× | -0,05 | ruído |
| mushroom | 0.2 | 1,62 | 1,61 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 1,19 | 1,18 | 1,02× | -0,02 | ruído |
| retail | 0.001 | 11,55 | 11,96 | 0,97× | 0,41 | ruído |
| retail | 0.002 | 10,68 | 9,96 | 1,07× | -0,73 | ruído |
| retail | 0.005 | 7,80 | 7,70 | 1,01× | -0,10 | ruído |
| retail | 0.01 | 7,15 | 7,12 | 1,00× | -0,02 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,89×, máx. 1,07×); soma 1.333,5 → 1.332,4 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 105,09 | 104,31 | 1,01× | -0,77 | ruído |
| T10I4D100K | 0.002 | 90,48 | 89,42 | 1,01× | -1,06 | ruído |
| T10I4D100K | 0.005 | 71,59 | 73,26 | 0,98× | 1,67 | ruído |
| T10I4D100K | 0.01 | 60,02 | 58,39 | 1,03× | -1,64 | ruído |
| accidents | 0.3 | 443,57 | 438,72 | 1,01× | -4,86 | ruído |
| accidents | 0.4 | 393,69 | 392,42 | 1,00× | -1,26 | ruído |
| accidents | 0.6 | 303,01 | 300,12 | 1,01× | -2,89 | ruído |
| accidents | 0.8 | 246,62 | 247,17 | 1,00× | 0,55 | ruído |
| chess | 0.5 | 42,21 | 42,59 | 0,99× | 0,37 | ruído |
| chess | 0.6 | 12,68 | 12,41 | 1,02× | -0,27 | ruído |
| chess | 0.7 | 4,38 | 4,46 | 0,98× | 0,07 | ruído |
| chess | 0.8 | 2,55 | 2,62 | 0,97× | 0,07 | ruído |
| kosarak | 0.001 | 1.595,05 | 1.595,68 | 1,00× | 0,63 | ruído |
| kosarak | 0.002 | 963,18 | 963,36 | 1,00× | 0,18 | ruído |
| kosarak | 0.005 | 519,26 | 517,20 | 1,00× | -2,05 | ruído |
| kosarak | 0.01 | 417,93 | 414,85 | 1,01× | -3,08 | ruído |
| mushroom | 0.05 | 77,40 | 75,53 | 1,02× | -1,87 | ruído |
| mushroom | 0.1 | 16,90 | 16,80 | 1,01× | -0,10 | ruído |
| mushroom | 0.2 | 5,81 | 5,79 | 1,00× | -0,02 | ruído |
| mushroom | 0.3 | 4,04 | 4,04 | 1,00× | 0,00 | ruído |
| retail | 0.001 | 73,05 | 76,20 | 0,96× | 3,15 | ruído |
| retail | 0.002 | 59,43 | 58,61 | 1,01× | -0,81 | ruído |
| retail | 0.005 | 43,62 | 42,04 | 1,04× | -1,58 | ruído |
| retail | 0.01 | 37,99 | 37,67 | 1,01× | -0,33 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,04×); soma 5.589,6 → 5.573,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

