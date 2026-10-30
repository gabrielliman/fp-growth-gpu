Comparação rodada das correções 1 e 2 (low, não versionada) (gpu_dynamic) → rodada da correção 3 sem o ajuste (low, não versionada) (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 135,16 | 112,43 | 1,20× | -22,72 | melhor |
| T10I4D100K | 5e-05 | 31,65 | 31,85 | 0,99× | 0,20 | ruído |
| T10I4D100K | 0.0001 | 12,00 | 12,22 | 0,98× | 0,21 | ruído |
| T10I4D100K | 0.0002 | 5,20 | 5,18 | 1,00× | -0,02 | ruído |
| accidents | 0.1 | 431,23 | 318,34 | 1,35× | -112,89 | melhor |
| accidents | 0.15 | 89,73 | 84,59 | 1,06× | -5,15 | ruído |
| accidents | 0.2 | 54,45 | 52,94 | 1,03× | -1,51 | ruído |
| accidents | 0.3 | 15,91 | 15,90 | 1,00× | -0,02 | ruído |
| chess | 0.35 | 279,84 | 173,50 | 1,61× | -106,34 | melhor |
| chess | 0.4 | 128,05 | 94,44 | 1,36× | -33,62 | melhor |
| chess | 0.45 | 33,97 | 34,53 | 0,98× | 0,56 | ruído |
| chess | 0.5 | 16,22 | 16,47 | 0,98× | 0,25 | ruído |
| kosarak | 0.00085 | 309,98 | 228,49 | 1,36× | -81,49 | melhor |
| kosarak | 0.0009 | 49,02 | 49,32 | 0,99× | 0,30 | pior |
| kosarak | 0.001 | 28,04 | 27,67 | 1,01× | -0,37 | ruído |
| kosarak | 0.002 | 14,41 | 14,29 | 1,01× | -0,12 | ruído |
| mushroom | 0.01 | 196,59 | 159,15 | 1,24× | -37,44 | melhor |
| mushroom | 0.02 | 39,71 | 41,26 | 0,96× | 1,54 | pior |
| mushroom | 0.03 | 20,43 | 13,19 | 1,55× | -7,24 | melhor |
| mushroom | 0.05 | 10,19 | 8,84 | 1,15× | -1,35 | melhor |
| retail | 3e-05 | 192,83 | 111,69 | 1,73× | -81,14 | melhor |
| retail | 5e-05 | 22,03 | 22,39 | 0,98× | 0,36 | ruído |
| retail | 0.0001 | 8,89 | 8,97 | 0,99× | 0,08 | ruído |
| retail | 0.0002 | 4,75 | 4,79 | 0,99× | 0,05 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,13× (mín. 0,96×, máx. 1,73×); soma 2.130,3 → 1.642,4 ms; 9 melhores, 2 piores, 13 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 136,59 | 113,86 | 1,20× | -22,73 | melhor |
| T10I4D100K | 5e-05 | 33,16 | 33,36 | 0,99× | 0,20 | ruído |
| T10I4D100K | 0.0001 | 13,53 | 13,72 | 0,99× | 0,19 | ruído |
| T10I4D100K | 0.0002 | 6,71 | 6,70 | 1,00× | -0,01 | ruído |
| accidents | 0.1 | 435,86 | 322,97 | 1,35× | -112,89 | melhor |
| accidents | 0.15 | 93,95 | 88,78 | 1,06× | -5,17 | ruído |
| accidents | 0.2 | 58,41 | 56,94 | 1,03× | -1,47 | ruído |
| accidents | 0.3 | 19,32 | 19,30 | 1,00× | -0,01 | ruído |
| chess | 0.35 | 281,37 | 175,04 | 1,61× | -106,33 | melhor |
| chess | 0.4 | 129,59 | 95,97 | 1,35× | -33,61 | melhor |
| chess | 0.45 | 35,54 | 36,12 | 0,98× | 0,58 | ruído |
| chess | 0.5 | 17,76 | 18,01 | 0,99× | 0,25 | ruído |
| kosarak | 0.00085 | 315,62 | 234,11 | 1,35× | -81,51 | melhor |
| kosarak | 0.0009 | 54,61 | 54,86 | 1,00× | 0,25 | ruído |
| kosarak | 0.001 | 33,57 | 33,21 | 1,01× | -0,36 | ruído |
| kosarak | 0.002 | 19,04 | 18,91 | 1,01× | -0,13 | ruído |
| mushroom | 0.01 | 197,98 | 160,54 | 1,23× | -37,44 | melhor |
| mushroom | 0.02 | 41,10 | 42,64 | 0,96× | 1,54 | pior |
| mushroom | 0.03 | 21,88 | 14,62 | 1,50× | -7,26 | melhor |
| mushroom | 0.05 | 11,57 | 10,26 | 1,13× | -1,31 | melhor |
| retail | 3e-05 | 194,47 | 113,33 | 1,72× | -81,14 | melhor |
| retail | 5e-05 | 23,76 | 24,02 | 0,99× | 0,26 | ruído |
| retail | 0.0001 | 10,62 | 10,71 | 0,99× | 0,09 | ruído |
| retail | 0.0002 | 6,47 | 6,51 | 0,99× | 0,04 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,12× (mín. 0,96×, máx. 1,72×); soma 2.192,5 → 1.704,5 ms; 9 melhores, 1 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 184,24 | 164,68 | 1,12× | -19,56 | melhor |
| T10I4D100K | 5e-05 | 52,80 | 53,45 | 0,99× | 0,64 | ruído |
| T10I4D100K | 0.0001 | 28,45 | 28,81 | 0,99× | 0,36 | ruído |
| T10I4D100K | 0.0002 | 16,64 | 17,54 | 0,95× | 0,90 | ruído |
| accidents | 0.1 | 570,01 | 461,57 | 1,23× | -108,44 | melhor |
| accidents | 0.15 | 136,94 | 133,75 | 1,02× | -3,19 | ruído |
| accidents | 0.2 | 84,87 | 82,38 | 1,03× | -2,49 | melhor |
| accidents | 0.3 | 39,13 | 39,13 | 1,00× | -0,01 | ruído |
| chess | 0.35 | 446,46 | 340,45 | 1,31× | -106,02 | melhor |
| chess | 0.4 | 197,52 | 167,27 | 1,18× | -30,25 | melhor |
| chess | 0.45 | 65,20 | 66,00 | 0,99× | 0,80 | ruído |
| chess | 0.5 | 33,15 | 33,81 | 0,98× | 0,65 | ruído |
| kosarak | 0.00085 | 432,29 | 353,55 | 1,22× | -78,74 | melhor |
| kosarak | 0.0009 | 97,38 | 98,17 | 0,99× | 0,80 | ruído |
| kosarak | 0.001 | 63,85 | 63,67 | 1,00× | -0,18 | ruído |
| kosarak | 0.002 | 40,62 | 39,52 | 1,03× | -1,10 | ruído |
| mushroom | 0.01 | 1.175,12 | 1.139,43 | 1,03× | -35,69 | melhor |
| mushroom | 0.02 | 273,44 | 281,57 | 0,97× | 8,12 | pior |
| mushroom | 0.03 | 124,75 | 118,97 | 1,05× | -5,78 | melhor |
| mushroom | 0.05 | 50,98 | 51,86 | 0,98× | 0,88 | ruído |
| retail | 3e-05 | 468,15 | 388,06 | 1,21× | -80,09 | melhor |
| retail | 5e-05 | 48,24 | 47,80 | 1,01× | -0,44 | ruído |
| retail | 0.0001 | 21,27 | 22,69 | 0,94× | 1,42 | ruído |
| retail | 0.0002 | 14,92 | 14,45 | 1,03× | -0,46 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,05× (mín. 0,94×, máx. 1,31×); soma 4.666,5 → 4.208,6 ms; 9 melhores, 1 piores, 14 dentro do ruído.

