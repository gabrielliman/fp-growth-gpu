Comparação `results/pre_213/low_support/raw.csv` (gpu_dynamic) → rodada das correções 1 e 2 (low, não versionada) (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 133,83 | 135,16 | 0,99× | 1,32 | ruído |
| T10I4D100K | 5e-05 | 31,82 | 31,65 | 1,01× | -0,17 | ruído |
| T10I4D100K | 0.0001 | 12,16 | 12,00 | 1,01× | -0,15 | ruído |
| T10I4D100K | 0.0002 | 5,11 | 5,20 | 0,98× | 0,09 | ruído |
| accidents | 0.1 | 424,04 | 431,23 | 0,98× | 7,19 | ruído |
| accidents | 0.15 | 89,06 | 89,73 | 0,99× | 0,68 | ruído |
| accidents | 0.2 | 56,24 | 54,45 | 1,03× | -1,79 | ruído |
| accidents | 0.3 | 16,52 | 15,91 | 1,04× | -0,61 | ruído |
| chess | 0.35 | 278,15 | 279,84 | 0,99× | 1,69 | pior |
| chess | 0.4 | 127,39 | 128,05 | 0,99× | 0,66 | pior |
| chess | 0.45 | 33,87 | 33,97 | 1,00× | 0,10 | ruído |
| chess | 0.5 | 17,07 | 16,22 | 1,05× | -0,85 | ruído |
| kosarak | 0.00085 | 311,06 | 309,98 | 1,00× | -1,08 | ruído |
| kosarak | 0.0009 | 49,61 | 49,02 | 1,01× | -0,59 | ruído |
| kosarak | 0.001 | 28,52 | 28,04 | 1,02× | -0,48 | melhor |
| kosarak | 0.002 | 14,25 | 14,41 | 0,99× | 0,16 | ruído |
| mushroom | 0.01 | 195,65 | 196,59 | 1,00× | 0,93 | ruído |
| mushroom | 0.02 | 39,57 | 39,71 | 1,00× | 0,14 | ruído |
| mushroom | 0.03 | 20,37 | 20,43 | 1,00× | 0,07 | ruído |
| mushroom | 0.05 | 10,69 | 10,19 | 1,05× | -0,50 | ruído |
| retail | 3e-05 | 195,84 | 192,83 | 1,02× | -3,01 | ruído |
| retail | 5e-05 | 21,98 | 22,03 | 1,00× | 0,05 | ruído |
| retail | 0.0001 | 8,89 | 8,89 | 1,00× | -0,00 | ruído |
| retail | 0.0002 | 4,70 | 4,75 | 0,99× | 0,04 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,05×); soma 2.126,4 → 2.130,3 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 135,29 | 136,59 | 0,99× | 1,30 | ruído |
| T10I4D100K | 5e-05 | 33,34 | 33,16 | 1,01× | -0,18 | ruído |
| T10I4D100K | 0.0001 | 13,69 | 13,53 | 1,01× | -0,15 | ruído |
| T10I4D100K | 0.0002 | 6,64 | 6,71 | 0,99× | 0,07 | ruído |
| accidents | 0.1 | 428,67 | 435,86 | 0,98× | 7,19 | ruído |
| accidents | 0.15 | 93,25 | 93,95 | 0,99× | 0,70 | ruído |
| accidents | 0.2 | 60,21 | 58,41 | 1,03× | -1,81 | ruído |
| accidents | 0.3 | 19,93 | 19,32 | 1,03× | -0,61 | ruído |
| chess | 0.35 | 279,68 | 281,37 | 0,99× | 1,69 | pior |
| chess | 0.4 | 128,93 | 129,59 | 0,99× | 0,66 | pior |
| chess | 0.45 | 35,46 | 35,54 | 1,00× | 0,08 | ruído |
| chess | 0.5 | 18,65 | 17,76 | 1,05× | -0,89 | ruído |
| kosarak | 0.00085 | 316,71 | 315,62 | 1,00× | -1,09 | ruído |
| kosarak | 0.0009 | 55,15 | 54,61 | 1,01× | -0,54 | ruído |
| kosarak | 0.001 | 34,05 | 33,57 | 1,01× | -0,48 | melhor |
| kosarak | 0.002 | 18,89 | 19,04 | 0,99× | 0,15 | ruído |
| mushroom | 0.01 | 197,04 | 197,98 | 1,00× | 0,94 | ruído |
| mushroom | 0.02 | 40,96 | 41,10 | 1,00× | 0,14 | ruído |
| mushroom | 0.03 | 21,80 | 21,88 | 1,00× | 0,07 | ruído |
| mushroom | 0.05 | 12,12 | 11,57 | 1,05× | -0,55 | ruído |
| retail | 3e-05 | 197,48 | 194,47 | 1,02× | -3,00 | ruído |
| retail | 5e-05 | 23,65 | 23,76 | 1,00× | 0,11 | ruído |
| retail | 0.0001 | 10,65 | 10,62 | 1,00× | -0,03 | ruído |
| retail | 0.0002 | 6,44 | 6,47 | 1,00× | 0,03 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,98×, máx. 1,05×); soma 2.188,7 → 2.192,5 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 184,90 | 184,24 | 1,00× | -0,65 | ruído |
| T10I4D100K | 5e-05 | 53,59 | 52,80 | 1,01× | -0,79 | ruído |
| T10I4D100K | 0.0001 | 28,38 | 28,45 | 1,00× | 0,07 | ruído |
| T10I4D100K | 0.0002 | 16,92 | 16,64 | 1,02× | -0,28 | ruído |
| accidents | 0.1 | 560,81 | 570,01 | 0,98× | 9,20 | ruído |
| accidents | 0.15 | 136,11 | 136,94 | 0,99× | 0,83 | ruído |
| accidents | 0.2 | 86,06 | 84,87 | 1,01× | -1,20 | ruído |
| accidents | 0.3 | 39,51 | 39,13 | 1,01× | -0,38 | ruído |
| chess | 0.35 | 438,04 | 446,46 | 0,98× | 8,43 | pior |
| chess | 0.4 | 197,51 | 197,52 | 1,00× | 0,01 | ruído |
| chess | 0.45 | 66,25 | 65,20 | 1,02× | -1,04 | ruído |
| chess | 0.5 | 34,42 | 33,15 | 1,04× | -1,27 | ruído |
| kosarak | 0.00085 | 432,37 | 432,29 | 1,00× | -0,08 | ruído |
| kosarak | 0.0009 | 99,19 | 97,38 | 1,02× | -1,81 | melhor |
| kosarak | 0.001 | 64,67 | 63,85 | 1,01× | -0,82 | ruído |
| kosarak | 0.002 | 39,51 | 40,62 | 0,97× | 1,12 | ruído |
| mushroom | 0.01 | 1.140,21 | 1.175,12 | 0,97× | 34,92 | pior |
| mushroom | 0.02 | 263,92 | 273,44 | 0,97× | 9,52 | pior |
| mushroom | 0.03 | 121,70 | 124,75 | 0,98× | 3,05 | pior |
| mushroom | 0.05 | 52,23 | 50,98 | 1,02× | -1,25 | ruído |
| retail | 3e-05 | 458,98 | 468,15 | 0,98× | 9,17 | pior |
| retail | 5e-05 | 47,39 | 48,24 | 0,98× | 0,85 | ruído |
| retail | 0.0001 | 22,37 | 21,27 | 1,05× | -1,10 | ruído |
| retail | 0.0002 | 15,24 | 14,92 | 1,02× | -0,32 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,05×); soma 4.600,3 → 4.666,5 ms; 1 melhores, 5 piores, 18 dentro do ruído.

