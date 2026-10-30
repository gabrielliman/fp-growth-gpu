Comparação `results/pre_e43/raw.csv` (cpu_borgelt) → `results/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,05 | 15,58 | 0,97× | 0,53 | ruído |
| T10I4D100K | 0.002 | 15,57 | 14,97 | 1,04× | -0,60 | ruído |
| T10I4D100K | 0.005 | 14,27 | 14,86 | 0,96× | 0,59 | ruído |
| T10I4D100K | 0.01 | 13,66 | 13,34 | 1,02× | -0,33 | ruído |
| accidents | 0.3 | 176,91 | 173,57 | 1,02× | -3,34 | ruído |
| accidents | 0.4 | 176,09 | 168,38 | 1,05× | -7,71 | melhor |
| accidents | 0.6 | 145,87 | 136,00 | 1,07× | -9,86 | ruído |
| accidents | 0.8 | 87,10 | 87,06 | 1,00× | -0,04 | ruído |
| chess | 0.5 | 1,41 | 1,36 | 1,03× | -0,05 | ruído |
| chess | 0.6 | 1,36 | 1,21 | 1,12× | -0,15 | melhor |
| chess | 0.7 | 0,66 | 0,65 | 1,00× | -0,00 | ruído |
| chess | 0.8 | 0,51 | 0,61 | 0,83× | 0,10 | pior |
| kosarak | 0.001 | 194,14 | 183,83 | 1,06× | -10,31 | melhor |
| kosarak | 0.002 | 184,04 | 173,21 | 1,06× | -10,83 | melhor |
| kosarak | 0.005 | 170,66 | 157,23 | 1,09× | -13,43 | ruído |
| kosarak | 0.01 | 154,06 | 150,07 | 1,03× | -3,99 | ruído |
| mushroom | 0.05 | 1,65 | 1,71 | 0,96× | 0,06 | ruído |
| mushroom | 0.1 | 1,74 | 1,74 | 1,00× | 0,00 | ruído |
| mushroom | 0.2 | 1,73 | 1,62 | 1,06× | -0,10 | ruído |
| mushroom | 0.3 | 1,22 | 1,21 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 12,08 | 12,08 | 1,00× | -0,00 | ruído |
| retail | 0.002 | 11,50 | 9,88 | 1,16× | -1,62 | ruído |
| retail | 0.005 | 7,85 | 7,50 | 1,05× | -0,34 | ruído |
| retail | 0.01 | 7,10 | 6,86 | 1,03× | -0,24 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,02× (mín. 0,83×, máx. 1,16×); soma 1.396,2 → 1.334,5 ms; 4 melhores, 1 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 106,72 | 107,18 | 1,00× | 0,46 | ruído |
| T10I4D100K | 0.002 | 89,53 | 87,64 | 1,02× | -1,89 | ruído |
| T10I4D100K | 0.005 | 71,66 | 73,16 | 0,98× | 1,49 | ruído |
| T10I4D100K | 0.01 | 62,03 | 57,38 | 1,08× | -4,64 | ruído |
| accidents | 0.3 | 443,86 | 445,09 | 1,00× | 1,23 | ruído |
| accidents | 0.4 | 407,56 | 396,91 | 1,03× | -10,65 | ruído |
| accidents | 0.6 | 313,08 | 301,93 | 1,04× | -11,15 | ruído |
| accidents | 0.8 | 250,00 | 249,25 | 1,00× | -0,76 | ruído |
| chess | 0.5 | 44,97 | 42,96 | 1,05× | -2,01 | ruído |
| chess | 0.6 | 13,11 | 12,82 | 1,02× | -0,29 | ruído |
| chess | 0.7 | 4,30 | 4,32 | 1,00× | 0,02 | ruído |
| chess | 0.8 | 2,76 | 3,08 | 0,89× | 0,32 | ruído |
| kosarak | 0.001 | 1.720,17 | 1.595,29 | 1,08× | -124,88 | melhor |
| kosarak | 0.002 | 1.045,00 | 962,76 | 1,09× | -82,24 | melhor |
| kosarak | 0.005 | 590,35 | 522,81 | 1,13× | -67,54 | ruído |
| kosarak | 0.01 | 427,71 | 415,61 | 1,03× | -12,10 | ruído |
| mushroom | 0.05 | 79,16 | 78,36 | 1,01× | -0,80 | ruído |
| mushroom | 0.1 | 17,78 | 17,45 | 1,02× | -0,33 | ruído |
| mushroom | 0.2 | 6,40 | 5,81 | 1,10× | -0,59 | ruído |
| mushroom | 0.3 | 4,11 | 4,03 | 1,02× | -0,09 | ruído |
| retail | 0.001 | 78,27 | 76,29 | 1,03× | -1,97 | ruído |
| retail | 0.002 | 60,71 | 58,34 | 1,04× | -2,36 | ruído |
| retail | 0.005 | 43,37 | 41,33 | 1,05× | -2,04 | ruído |
| retail | 0.01 | 38,50 | 36,77 | 1,05× | -1,73 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,03× (mín. 0,89×, máx. 1,13×); soma 5.921,1 → 5.596,6 ms; 2 melhores, 0 piores, 22 dentro do ruído.

