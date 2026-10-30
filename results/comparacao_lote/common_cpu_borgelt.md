Comparação `results/pre_lote/raw.csv` (cpu_borgelt) → `results/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,28 | 15,52 | 0,98× | 0,24 | ruído |
| T10I4D100K | 0.002 | 15,05 | 15,04 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.005 | 15,81 | 14,69 | 1,08× | -1,12 | ruído |
| T10I4D100K | 0.01 | 13,27 | 13,21 | 1,00× | -0,06 | ruído |
| accidents | 0.3 | 171,47 | 172,33 | 0,99× | 0,86 | ruído |
| accidents | 0.4 | 169,05 | 168,97 | 1,00× | -0,08 | ruído |
| accidents | 0.6 | 136,80 | 133,96 | 1,02× | -2,85 | ruído |
| accidents | 0.8 | 84,72 | 84,72 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 1,40 | 1,38 | 1,01× | -0,02 | ruído |
| chess | 0.6 | 1,20 | 1,18 | 1,02× | -0,02 | ruído |
| chess | 0.7 | 0,67 | 0,68 | 1,00× | 0,00 | ruído |
| chess | 0.8 | 0,53 | 0,51 | 1,04× | -0,02 | ruído |
| kosarak | 0.001 | 183,57 | 184,70 | 0,99× | 1,13 | ruído |
| kosarak | 0.002 | 173,75 | 174,03 | 1,00× | 0,28 | ruído |
| kosarak | 0.005 | 157,25 | 158,61 | 0,99× | 1,36 | ruído |
| kosarak | 0.01 | 149,73 | 150,51 | 0,99× | 0,78 | pior |
| mushroom | 0.05 | 1,65 | 1,70 | 0,97× | 0,05 | ruído |
| mushroom | 0.1 | 1,67 | 1,72 | 0,97× | 0,05 | ruído |
| mushroom | 0.2 | 1,61 | 1,60 | 1,01× | -0,01 | ruído |
| mushroom | 0.3 | 1,18 | 1,22 | 0,97× | 0,04 | ruído |
| retail | 0.001 | 11,96 | 11,55 | 1,04× | -0,41 | ruído |
| retail | 0.002 | 9,96 | 9,72 | 1,02× | -0,24 | ruído |
| retail | 0.005 | 7,70 | 7,45 | 1,03× | -0,25 | ruído |
| retail | 0.01 | 7,12 | 6,96 | 1,02× | -0,16 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,08×); soma 1.332,4 → 1.331,9 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 104,31 | 103,73 | 1,01× | -0,58 | ruído |
| T10I4D100K | 0.002 | 89,42 | 88,76 | 1,01× | -0,66 | ruído |
| T10I4D100K | 0.005 | 73,26 | 72,94 | 1,00× | -0,32 | ruído |
| T10I4D100K | 0.01 | 58,39 | 58,25 | 1,00× | -0,14 | ruído |
| accidents | 0.3 | 438,72 | 441,74 | 0,99× | 3,02 | pior |
| accidents | 0.4 | 392,42 | 393,52 | 1,00× | 1,10 | ruído |
| accidents | 0.6 | 300,12 | 298,83 | 1,00× | -1,29 | ruído |
| accidents | 0.8 | 247,17 | 246,32 | 1,00× | -0,85 | ruído |
| chess | 0.5 | 42,59 | 42,99 | 0,99× | 0,40 | ruído |
| chess | 0.6 | 12,41 | 12,34 | 1,01× | -0,07 | ruído |
| chess | 0.7 | 4,46 | 4,37 | 1,02× | -0,09 | ruído |
| chess | 0.8 | 2,62 | 2,58 | 1,02× | -0,05 | ruído |
| kosarak | 0.001 | 1.595,68 | 1.606,02 | 0,99× | 10,34 | pior |
| kosarak | 0.002 | 963,36 | 969,07 | 0,99× | 5,71 | ruído |
| kosarak | 0.005 | 517,20 | 523,75 | 0,99× | 6,55 | ruído |
| kosarak | 0.01 | 414,85 | 419,90 | 0,99× | 5,05 | ruído |
| mushroom | 0.05 | 75,53 | 75,73 | 1,00× | 0,20 | ruído |
| mushroom | 0.1 | 16,80 | 16,60 | 1,01× | -0,21 | ruído |
| mushroom | 0.2 | 5,79 | 5,77 | 1,00× | -0,02 | ruído |
| mushroom | 0.3 | 4,04 | 4,05 | 1,00× | 0,02 | ruído |
| retail | 0.001 | 76,20 | 74,60 | 1,02× | -1,60 | ruído |
| retail | 0.002 | 58,61 | 56,85 | 1,03× | -1,76 | ruído |
| retail | 0.005 | 42,04 | 41,02 | 1,02× | -1,02 | ruído |
| retail | 0.01 | 37,67 | 36,61 | 1,03× | -1,05 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,99×, máx. 1,03×); soma 5.573,7 → 5.596,3 ms; 0 melhores, 2 piores, 22 dentro do ruído.

