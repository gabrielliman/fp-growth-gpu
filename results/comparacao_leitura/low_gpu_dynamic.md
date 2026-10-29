Comparação `results/pre_read/low_support/raw.csv` (gpu_dynamic) → `results/low_support/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 8,10 | 5,68 | 1,43× | -2,42 | ruído |
| T10I4D100K | 5e-05 | 8,32 | 5,30 | 1,57× | -3,02 | ruído |
| T10I4D100K | 0.0001 | 8,37 | 5,71 | 1,47× | -2,67 | melhor |
| T10I4D100K | 0.0002 | 8,35 | 6,21 | 1,34× | -2,13 | ruído |
| accidents | 0.1 | 85,57 | 18,85 | 4,54× | -66,73 | melhor |
| accidents | 0.15 | 86,05 | 18,61 | 4,62× | -67,44 | melhor |
| accidents | 0.2 | 84,94 | 18,55 | 4,58× | -66,38 | melhor |
| accidents | 0.3 | 85,82 | 18,47 | 4,65× | -67,35 | melhor |
| chess | 0.35 | 0,91 | 0,78 | 1,16× | -0,13 | melhor |
| chess | 0.4 | 0,91 | 0,78 | 1,17× | -0,13 | melhor |
| chess | 0.45 | 0,91 | 0,78 | 1,16× | -0,13 | melhor |
| chess | 0.5 | 0,91 | 0,79 | 1,15× | -0,12 | melhor |
| kosarak | 0.00085 | 151,40 | 21,47 | 7,05× | -129,93 | melhor |
| kosarak | 0.0009 | 150,78 | 21,23 | 7,10× | -129,56 | melhor |
| kosarak | 0.001 | 152,09 | 21,66 | 7,02× | -130,42 | melhor |
| kosarak | 0.002 | 151,78 | 21,22 | 7,15× | -130,56 | melhor |
| mushroom | 0.01 | 1,17 | 0,99 | 1,19× | -0,18 | melhor |
| mushroom | 0.02 | 1,17 | 1,00 | 1,17× | -0,17 | melhor |
| mushroom | 0.03 | 1,17 | 0,99 | 1,19× | -0,18 | melhor |
| mushroom | 0.05 | 1,16 | 0,99 | 1,17× | -0,17 | melhor |
| retail | 3e-05 | 9,15 | 5,83 | 1,57× | -3,33 | melhor |
| retail | 5e-05 | 9,01 | 4,55 | 1,98× | -4,47 | ruído |
| retail | 0.0001 | 9,18 | 6,04 | 1,52× | -3,15 | ruído |
| retail | 0.0002 | 9,14 | 5,58 | 1,64× | -3,56 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 2,18× (mín. 1,15×, máx. 7,15×); soma 1.026,4 → 212,0 ms; 18 melhores, 0 piores, 6 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 134,64 | 134,59 | 1,00× | -0,05 | ruído |
| T10I4D100K | 5e-05 | 32,28 | 32,30 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.0001 | 12,99 | 12,96 | 1,00× | -0,03 | ruído |
| T10I4D100K | 0.0002 | 7,43 | 7,48 | 0,99× | 0,05 | ruído |
| accidents | 0.1 | 832,48 | 860,82 | 0,97× | 28,34 | ruído |
| accidents | 0.15 | 212,39 | 226,79 | 0,94× | 14,41 | ruído |
| accidents | 0.2 | 141,14 | 146,95 | 0,96× | 5,81 | ruído |
| accidents | 0.3 | 54,32 | 57,27 | 0,95× | 2,95 | ruído |
| chess | 0.35 | 286,03 | 282,48 | 1,01× | -3,56 | ruído |
| chess | 0.4 | 134,41 | 134,67 | 1,00× | 0,26 | ruído |
| chess | 0.45 | 34,90 | 35,26 | 0,99× | 0,35 | ruído |
| chess | 0.5 | 18,79 | 18,79 | 1,00× | 0,01 | ruído |
| kosarak | 0.00085 | 293,98 | 294,11 | 1,00× | 0,13 | ruído |
| kosarak | 0.0009 | 53,58 | 54,27 | 0,99× | 0,69 | ruído |
| kosarak | 0.001 | 33,29 | 33,07 | 1,01× | -0,22 | melhor |
| kosarak | 0.002 | 20,23 | 20,05 | 1,01× | -0,18 | ruído |
| mushroom | 0.01 | 232,26 | 231,48 | 1,00× | -0,78 | ruído |
| mushroom | 0.02 | 44,06 | 44,09 | 1,00× | 0,03 | ruído |
| mushroom | 0.03 | 30,76 | 30,36 | 1,01× | -0,40 | ruído |
| mushroom | 0.05 | 24,31 | 24,59 | 0,99× | 0,28 | ruído |
| retail | 3e-05 | 422,62 | 421,96 | 1,00× | -0,66 | ruído |
| retail | 5e-05 | 31,34 | 31,53 | 0,99× | 0,19 | ruído |
| retail | 0.0001 | 11,49 | 11,49 | 1,00× | 0,00 | ruído |
| retail | 0.0002 | 6,63 | 6,65 | 1,00× | 0,01 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,94×, máx. 1,01×); soma 3.106,4 → 3.154,0 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 954,55 | 970,68 | 0,98× | 16,12 | pior |
| T10I4D100K | 5e-05 | 263,49 | 260,94 | 1,01× | -2,55 | ruído |
| T10I4D100K | 0.0001 | 64,24 | 61,36 | 1,05× | -2,88 | melhor |
| T10I4D100K | 0.0002 | 30,05 | 27,74 | 1,08× | -2,32 | ruído |
| accidents | 0.1 | 4.465,35 | 4.511,47 | 0,99× | 46,11 | ruído |
| accidents | 0.15 | 954,29 | 928,53 | 1,03× | -25,76 | ruído |
| accidents | 0.2 | 423,42 | 370,40 | 1,14× | -53,02 | melhor |
| accidents | 0.3 | 170,29 | 106,63 | 1,60× | -63,66 | melhor |
| chess | 0.35 | 4.291,24 | 4.531,40 | 0,95× | 240,16 | pior |
| chess | 0.4 | 1.712,96 | 1.810,78 | 0,95× | 97,82 | pior |
| chess | 0.45 | 677,42 | 709,45 | 0,95× | 32,03 | pior |
| chess | 0.5 | 284,73 | 298,77 | 0,95× | 14,04 | pior |
| kosarak | 0.00085 | 2.922,39 | 2.925,08 | 1,00× | 2,69 | ruído |
| kosarak | 0.0009 | 743,53 | 645,12 | 1,15× | -98,41 | melhor |
| kosarak | 0.001 | 384,68 | 265,37 | 1,45× | -119,31 | melhor |
| kosarak | 0.002 | 183,34 | 52,32 | 3,50× | -131,03 | melhor |
| mushroom | 0.01 | 37.406,35 | 30.202,64 | 1,24× | -7.203,71 | ruído |
| mushroom | 0.02 | 5.669,76 | 6.016,01 | 0,94× | 346,25 | pior |
| mushroom | 0.03 | 2.370,67 | 2.500,08 | 0,95× | 129,41 | pior |
| mushroom | 0.05 | 868,20 | 919,36 | 0,94× | 51,15 | pior |
| retail | 3e-05 | 6.578,90 | 6.885,03 | 0,96× | 306,13 | pior |
| retail | 5e-05 | 321,22 | 329,06 | 0,98× | 7,84 | pior |
| retail | 0.0001 | 47,41 | 44,94 | 1,06× | -2,48 | ruído |
| retail | 0.0002 | 23,62 | 21,07 | 1,12× | -2,55 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,11× (mín. 0,94×, máx. 3,50×); soma 71.812,1 → 65.394,2 ms; 6 melhores, 10 piores, 8 dentro do ruído.

