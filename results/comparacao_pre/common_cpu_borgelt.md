Comparação `results/pre_pre/raw.csv` (cpu_borgelt) → `results/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,52 | 15,44 | 1,01× | -0,08 | ruído |
| T10I4D100K | 0.002 | 15,04 | 15,34 | 0,98× | 0,30 | ruído |
| T10I4D100K | 0.005 | 14,69 | 14,10 | 1,04× | -0,59 | ruído |
| T10I4D100K | 0.01 | 13,21 | 12,71 | 1,04× | -0,50 | ruído |
| accidents | 0.3 | 172,33 | 172,68 | 1,00× | 0,35 | ruído |
| accidents | 0.4 | 168,97 | 170,08 | 0,99× | 1,11 | ruído |
| accidents | 0.6 | 133,96 | 133,76 | 1,00× | -0,20 | ruído |
| accidents | 0.8 | 84,72 | 85,27 | 0,99× | 0,56 | ruído |
| chess | 0.5 | 1,38 | 1,39 | 0,99× | 0,01 | ruído |
| chess | 0.6 | 1,18 | 1,20 | 0,98× | 0,03 | ruído |
| chess | 0.7 | 0,68 | 0,66 | 1,02× | -0,01 | ruído |
| chess | 0.8 | 0,51 | 0,50 | 1,01× | -0,01 | ruído |
| kosarak | 0.001 | 184,70 | 184,27 | 1,00× | -0,43 | ruído |
| kosarak | 0.002 | 174,03 | 174,49 | 1,00× | 0,46 | ruído |
| kosarak | 0.005 | 158,61 | 157,76 | 1,01× | -0,86 | ruído |
| kosarak | 0.01 | 150,51 | 149,88 | 1,00× | -0,64 | ruído |
| mushroom | 0.05 | 1,70 | 1,63 | 1,04× | -0,06 | ruído |
| mushroom | 0.1 | 1,72 | 1,67 | 1,03× | -0,06 | ruído |
| mushroom | 0.2 | 1,60 | 1,62 | 0,99× | 0,02 | ruído |
| mushroom | 0.3 | 1,22 | 1,15 | 1,06× | -0,06 | ruído |
| retail | 0.001 | 11,55 | 11,78 | 0,98× | 0,22 | ruído |
| retail | 0.002 | 9,72 | 9,80 | 0,99× | 0,08 | ruído |
| retail | 0.005 | 7,45 | 7,44 | 1,00× | -0,01 | ruído |
| retail | 0.01 | 6,96 | 7,16 | 0,97× | 0,20 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,06×); soma 1.331,9 → 1.331,8 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 103,73 | 104,18 | 1,00× | 0,45 | ruído |
| T10I4D100K | 0.002 | 88,76 | 91,03 | 0,98× | 2,26 | ruído |
| T10I4D100K | 0.005 | 72,94 | 72,18 | 1,01× | -0,75 | ruído |
| T10I4D100K | 0.01 | 58,25 | 58,61 | 0,99× | 0,36 | ruído |
| accidents | 0.3 | 441,74 | 440,37 | 1,00× | -1,37 | ruído |
| accidents | 0.4 | 393,52 | 394,36 | 1,00× | 0,83 | ruído |
| accidents | 0.6 | 298,83 | 300,21 | 1,00× | 1,38 | ruído |
| accidents | 0.8 | 246,32 | 249,56 | 0,99× | 3,24 | ruído |
| chess | 0.5 | 42,99 | 42,63 | 1,01× | -0,35 | ruído |
| chess | 0.6 | 12,34 | 12,43 | 0,99× | 0,09 | ruído |
| chess | 0.7 | 4,37 | 4,35 | 1,01× | -0,03 | ruído |
| chess | 0.8 | 2,58 | 2,54 | 1,02× | -0,04 | ruído |
| kosarak | 0.001 | 1.606,02 | 1.606,71 | 1,00× | 0,69 | ruído |
| kosarak | 0.002 | 969,07 | 966,77 | 1,00× | -2,29 | ruído |
| kosarak | 0.005 | 523,75 | 520,94 | 1,01× | -2,81 | ruído |
| kosarak | 0.01 | 419,90 | 413,85 | 1,01× | -6,05 | ruído |
| mushroom | 0.05 | 75,73 | 74,59 | 1,02× | -1,14 | ruído |
| mushroom | 0.1 | 16,60 | 16,76 | 0,99× | 0,16 | ruído |
| mushroom | 0.2 | 5,77 | 5,80 | 0,99× | 0,03 | ruído |
| mushroom | 0.3 | 4,05 | 3,96 | 1,02× | -0,09 | ruído |
| retail | 0.001 | 74,60 | 75,39 | 0,99× | 0,79 | ruído |
| retail | 0.002 | 56,85 | 58,56 | 0,97× | 1,70 | ruído |
| retail | 0.005 | 41,02 | 42,41 | 0,97× | 1,39 | ruído |
| retail | 0.01 | 36,61 | 38,26 | 0,96× | 1,65 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,02×); soma 5.596,3 → 5.596,4 ms; 0 melhores, 0 piores, 24 dentro do ruído.

