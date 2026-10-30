Comparação `results/pre_lote/low_support/raw.csv` (cpu_borgelt) → `results/low_support/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 15,55 | 14,97 | 1,04× | -0,58 | ruído |
| T10I4D100K | 5e-05 | 15,21 | 16,17 | 0,94× | 0,97 | ruído |
| T10I4D100K | 0.0001 | 15,49 | 14,94 | 1,04× | -0,55 | ruído |
| T10I4D100K | 0.0002 | 15,59 | 16,06 | 0,97× | 0,47 | ruído |
| accidents | 0.1 | 206,94 | 207,50 | 1,00× | 0,56 | ruído |
| accidents | 0.15 | 198,25 | 201,07 | 0,99× | 2,82 | ruído |
| accidents | 0.2 | 186,23 | 187,44 | 0,99× | 1,21 | ruído |
| accidents | 0.3 | 171,32 | 172,74 | 0,99× | 1,42 | ruído |
| chess | 0.35 | 1,27 | 1,27 | 1,00× | 0,00 | ruído |
| chess | 0.4 | 1,32 | 1,28 | 1,03× | -0,04 | ruído |
| chess | 0.45 | 1,29 | 1,31 | 0,98× | 0,02 | ruído |
| chess | 0.5 | 1,35 | 1,41 | 0,96× | 0,06 | pior |
| kosarak | 0.00085 | 186,08 | 187,60 | 0,99× | 1,52 | ruído |
| kosarak | 0.0009 | 186,07 | 187,10 | 0,99× | 1,03 | ruído |
| kosarak | 0.001 | 183,90 | 184,48 | 1,00× | 0,58 | ruído |
| kosarak | 0.002 | 173,39 | 173,90 | 1,00× | 0,50 | ruído |
| mushroom | 0.01 | 1,67 | 1,68 | 0,99× | 0,01 | ruído |
| mushroom | 0.02 | 1,70 | 1,69 | 1,00× | -0,01 | ruído |
| mushroom | 0.03 | 1,69 | 1,72 | 0,99× | 0,02 | ruído |
| mushroom | 0.05 | 1,64 | 1,64 | 1,00× | 0,01 | ruído |
| retail | 3e-05 | 16,53 | 16,82 | 0,98× | 0,29 | ruído |
| retail | 5e-05 | 15,72 | 15,77 | 1,00× | 0,05 | ruído |
| retail | 0.0001 | 15,12 | 15,18 | 1,00× | 0,05 | ruído |
| retail | 0.0002 | 14,45 | 14,68 | 0,98× | 0,23 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,04×); soma 1.627,8 → 1.638,4 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 650,00 | 648,90 | 1,00× | -1,10 | ruído |
| T10I4D100K | 5e-05 | 410,07 | 412,46 | 0,99× | 2,39 | ruído |
| T10I4D100K | 0.0001 | 276,03 | 278,04 | 0,99× | 2,01 | ruído |
| T10I4D100K | 0.0002 | 208,66 | 208,28 | 1,00× | -0,39 | ruído |
| accidents | 0.1 | 2.439,60 | 2.471,17 | 0,99× | 31,56 | pior |
| accidents | 0.15 | 1.323,35 | 1.340,77 | 0,99× | 17,43 | ruído |
| accidents | 0.2 | 863,35 | 868,35 | 0,99× | 5,00 | ruído |
| accidents | 0.3 | 438,15 | 441,41 | 0,99× | 3,26 | ruído |
| chess | 0.35 | 387,50 | 385,01 | 1,01× | -2,49 | ruído |
| chess | 0.4 | 175,84 | 174,19 | 1,01× | -1,65 | ruído |
| chess | 0.45 | 82,94 | 84,30 | 0,98× | 1,37 | ruído |
| chess | 0.5 | 41,28 | 43,27 | 0,95× | 1,99 | pior |
| kosarak | 0.00085 | 2.074,08 | 2.101,78 | 0,99× | 27,70 | ruído |
| kosarak | 0.0009 | 1.782,61 | 1.800,48 | 0,99× | 17,88 | ruído |
| kosarak | 0.001 | 1.596,07 | 1.609,87 | 0,99× | 13,80 | ruído |
| kosarak | 0.002 | 959,83 | 968,05 | 0,99× | 8,22 | ruído |
| mushroom | 0.01 | 1.660,24 | 1.649,74 | 1,01× | -10,50 | ruído |
| mushroom | 0.02 | 416,00 | 415,60 | 1,00× | -0,40 | ruído |
| mushroom | 0.03 | 191,00 | 188,44 | 1,01× | -2,56 | melhor |
| mushroom | 0.05 | 75,49 | 75,36 | 1,00× | -0,12 | ruído |
| retail | 3e-05 | 813,86 | 816,07 | 1,00× | 2,21 | ruído |
| retail | 5e-05 | 262,05 | 263,41 | 0,99× | 1,36 | ruído |
| retail | 0.0001 | 163,57 | 164,79 | 0,99× | 1,23 | ruído |
| retail | 0.0002 | 120,45 | 123,52 | 0,98× | 3,07 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,01×); soma 17.412,0 → 17.533,3 ms; 1 melhores, 2 piores, 21 dentro do ruído.

