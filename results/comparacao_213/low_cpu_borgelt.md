Comparação `results/pre_213/low_support/raw.csv` (cpu_borgelt) → `results/low_support/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 15,78 | 15,55 | 1,01× | -0,23 | ruído |
| T10I4D100K | 5e-05 | 14,91 | 15,21 | 0,98× | 0,30 | ruído |
| T10I4D100K | 0.0001 | 14,88 | 15,49 | 0,96× | 0,61 | ruído |
| T10I4D100K | 0.0002 | 15,44 | 15,59 | 0,99× | 0,15 | ruído |
| accidents | 0.1 | 207,42 | 206,94 | 1,00× | -0,48 | ruído |
| accidents | 0.15 | 198,32 | 198,25 | 1,00× | -0,07 | ruído |
| accidents | 0.2 | 184,55 | 186,23 | 0,99× | 1,68 | ruído |
| accidents | 0.3 | 171,67 | 171,32 | 1,00× | -0,35 | ruído |
| chess | 0.35 | 1,28 | 1,27 | 1,01× | -0,01 | ruído |
| chess | 0.4 | 1,32 | 1,32 | 1,00× | 0,00 | ruído |
| chess | 0.45 | 1,30 | 1,29 | 1,01× | -0,01 | ruído |
| chess | 0.5 | 1,42 | 1,35 | 1,05× | -0,07 | melhor |
| kosarak | 0.00085 | 186,89 | 186,08 | 1,00× | -0,81 | ruído |
| kosarak | 0.0009 | 185,88 | 186,07 | 1,00× | 0,19 | ruído |
| kosarak | 0.001 | 184,07 | 183,90 | 1,00× | -0,16 | ruído |
| kosarak | 0.002 | 173,35 | 173,39 | 1,00× | 0,05 | ruído |
| mushroom | 0.01 | 1,67 | 1,67 | 1,00× | 0,00 | ruído |
| mushroom | 0.02 | 1,69 | 1,70 | 1,00× | 0,00 | ruído |
| mushroom | 0.03 | 1,69 | 1,69 | 1,00× | 0,01 | ruído |
| mushroom | 0.05 | 1,70 | 1,64 | 1,04× | -0,07 | ruído |
| retail | 3e-05 | 16,66 | 16,53 | 1,01× | -0,14 | ruído |
| retail | 5e-05 | 15,88 | 15,72 | 1,01× | -0,16 | ruído |
| retail | 0.0001 | 15,72 | 15,12 | 1,04× | -0,60 | ruído |
| retail | 0.0002 | 14,95 | 14,45 | 1,03× | -0,50 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,05×); soma 1.628,4 → 1.627,8 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 647,70 | 650,00 | 1,00× | 2,30 | ruído |
| T10I4D100K | 5e-05 | 409,61 | 410,07 | 1,00× | 0,47 | ruído |
| T10I4D100K | 0.0001 | 276,06 | 276,03 | 1,00× | -0,03 | ruído |
| T10I4D100K | 0.0002 | 210,48 | 208,66 | 1,01× | -1,81 | ruído |
| accidents | 0.1 | 2.439,32 | 2.439,60 | 1,00× | 0,28 | ruído |
| accidents | 0.15 | 1.310,32 | 1.323,35 | 0,99× | 13,02 | ruído |
| accidents | 0.2 | 861,48 | 863,35 | 1,00× | 1,86 | ruído |
| accidents | 0.3 | 438,82 | 438,15 | 1,00× | -0,66 | ruído |
| chess | 0.35 | 383,05 | 387,50 | 0,99× | 4,44 | ruído |
| chess | 0.4 | 175,86 | 175,84 | 1,00× | -0,02 | ruído |
| chess | 0.45 | 83,29 | 82,94 | 1,00× | -0,35 | ruído |
| chess | 0.5 | 42,58 | 41,28 | 1,03× | -1,30 | ruído |
| kosarak | 0.00085 | 2.083,30 | 2.074,08 | 1,00× | -9,22 | ruído |
| kosarak | 0.0009 | 1.776,61 | 1.782,61 | 1,00× | 6,00 | ruído |
| kosarak | 0.001 | 1.596,46 | 1.596,07 | 1,00× | -0,40 | ruído |
| kosarak | 0.002 | 956,59 | 959,83 | 1,00× | 3,24 | ruído |
| mushroom | 0.01 | 1.642,16 | 1.660,24 | 0,99× | 18,09 | pior |
| mushroom | 0.02 | 412,82 | 416,00 | 0,99× | 3,18 | ruído |
| mushroom | 0.03 | 189,69 | 191,00 | 0,99× | 1,31 | ruído |
| mushroom | 0.05 | 76,86 | 75,49 | 1,02× | -1,37 | ruído |
| retail | 3e-05 | 806,70 | 813,86 | 0,99× | 7,16 | pior |
| retail | 5e-05 | 263,20 | 262,05 | 1,00× | -1,14 | ruído |
| retail | 0.0001 | 165,28 | 163,57 | 1,01× | -1,71 | ruído |
| retail | 0.0002 | 125,06 | 120,45 | 1,04× | -4,61 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,04×); soma 17.373,3 → 17.412,0 ms; 0 melhores, 2 piores, 22 dentro do ruído.

