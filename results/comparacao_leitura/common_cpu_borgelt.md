Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/read_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 18,71 | 18,42 | 1,02× | -0,28 | ruído |
| T10I4D100K | 0.002 | 18,70 | 18,59 | 1,01× | -0,11 | ruído |
| T10I4D100K | 0.005 | 18,42 | 18,48 | 1,00× | 0,06 | ruído |
| T10I4D100K | 0.01 | 18,94 | 18,47 | 1,03× | -0,46 | ruído |
| accidents | 0.3 | 161,81 | 159,78 | 1,01× | -2,03 | ruído |
| accidents | 0.4 | 160,94 | 159,93 | 1,01× | -1,01 | ruído |
| accidents | 0.6 | 162,44 | 159,48 | 1,02× | -2,95 | ruído |
| accidents | 0.8 | 164,96 | 159,63 | 1,03× | -5,33 | ruído |
| chess | 0.5 | 1,58 | 1,60 | 0,99× | 0,02 | ruído |
| chess | 0.6 | 1,68 | 1,71 | 0,98× | 0,03 | ruído |
| chess | 0.7 | 2,00 | 1,90 | 1,06× | -0,11 | ruído |
| chess | 0.8 | 1,89 | 1,90 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 239,53 | 235,08 | 1,02× | -4,46 | ruído |
| kosarak | 0.002 | 235,94 | 238,27 | 0,99× | 2,33 | ruído |
| kosarak | 0.005 | 233,98 | 236,83 | 0,99× | 2,84 | ruído |
| kosarak | 0.01 | 232,58 | 235,08 | 0,99× | 2,50 | ruído |
| mushroom | 0.05 | 2,64 | 2,78 | 0,95× | 0,14 | ruído |
| mushroom | 0.1 | 2,64 | 2,75 | 0,96× | 0,11 | pior |
| mushroom | 0.2 | 3,12 | 3,13 | 1,00× | 0,01 | ruído |
| mushroom | 0.3 | 3,12 | 3,11 | 1,00× | -0,01 | ruído |
| retail | 0.001 | 29,40 | 28,81 | 1,02× | -0,59 | ruído |
| retail | 0.002 | 29,82 | 29,17 | 1,02× | -0,65 | ruído |
| retail | 0.005 | 29,10 | 28,51 | 1,02× | -0,59 | ruído |
| retail | 0.01 | 29,32 | 30,17 | 0,97× | 0,85 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,06×); soma 1.803,3 → 1.793,6 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 15,33 | 15,04 | 1,02× | -0,29 | ruído |
| T10I4D100K | 0.002 | 15,75 | 15,53 | 1,01× | -0,21 | ruído |
| T10I4D100K | 0.005 | 14,13 | 14,17 | 1,00× | 0,04 | ruído |
| T10I4D100K | 0.01 | 12,91 | 13,28 | 0,97× | 0,36 | ruído |
| accidents | 0.3 | 174,33 | 172,04 | 1,01× | -2,28 | ruído |
| accidents | 0.4 | 168,46 | 169,11 | 1,00× | 0,65 | ruído |
| accidents | 0.6 | 134,78 | 134,19 | 1,00× | -0,59 | ruído |
| accidents | 0.8 | 84,01 | 84,53 | 0,99× | 0,51 | ruído |
| chess | 0.5 | 1,39 | 1,39 | 1,00× | 0,01 | ruído |
| chess | 0.6 | 1,20 | 1,18 | 1,02× | -0,02 | ruído |
| chess | 0.7 | 0,81 | 0,82 | 0,99× | 0,01 | ruído |
| chess | 0.8 | 0,61 | 0,61 | 0,99× | 0,01 | ruído |
| kosarak | 0.001 | 184,69 | 184,13 | 1,00× | -0,56 | ruído |
| kosarak | 0.002 | 173,97 | 173,43 | 1,00× | -0,54 | ruído |
| kosarak | 0.005 | 158,18 | 159,11 | 0,99× | 0,94 | ruído |
| kosarak | 0.01 | 152,08 | 149,45 | 1,02× | -2,63 | ruído |
| mushroom | 0.05 | 1,69 | 1,68 | 1,01× | -0,01 | ruído |
| mushroom | 0.1 | 1,75 | 1,83 | 0,95× | 0,08 | ruído |
| mushroom | 0.2 | 1,93 | 1,95 | 0,99× | 0,03 | ruído |
| mushroom | 0.3 | 1,43 | 1,46 | 0,98× | 0,03 | ruído |
| retail | 0.001 | 11,67 | 12,03 | 0,97× | 0,36 | ruído |
| retail | 0.002 | 9,96 | 10,23 | 0,97× | 0,28 | ruído |
| retail | 0.005 | 7,77 | 7,47 | 1,04× | -0,31 | ruído |
| retail | 0.01 | 6,96 | 7,18 | 0,97× | 0,21 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,00× (mín. 0,95×, máx. 1,04×); soma 1.335,8 → 1.331,8 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 107,02 | 103,17 | 1,04× | -3,85 | melhor |
| T10I4D100K | 0.002 | 89,71 | 88,07 | 1,02× | -1,65 | ruído |
| T10I4D100K | 0.005 | 73,16 | 71,14 | 1,03× | -2,01 | ruído |
| T10I4D100K | 0.01 | 57,47 | 56,95 | 1,01× | -0,52 | ruído |
| accidents | 0.3 | 444,72 | 440,79 | 1,01× | -3,93 | ruído |
| accidents | 0.4 | 392,85 | 392,48 | 1,00× | -0,37 | ruído |
| accidents | 0.6 | 302,62 | 298,86 | 1,01× | -3,76 | ruído |
| accidents | 0.8 | 248,66 | 244,40 | 1,02× | -4,26 | ruído |
| chess | 0.5 | 44,16 | 44,72 | 0,99× | 0,56 | ruído |
| chess | 0.6 | 13,12 | 12,90 | 1,02× | -0,22 | ruído |
| chess | 0.7 | 5,42 | 5,29 | 1,02× | -0,13 | ruído |
| chess | 0.8 | 3,06 | 3,07 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 1.602,25 | 1.596,84 | 1,00× | -5,41 | ruído |
| kosarak | 0.002 | 965,88 | 962,32 | 1,00× | -3,56 | ruído |
| kosarak | 0.005 | 526,58 | 524,68 | 1,00× | -1,90 | ruído |
| kosarak | 0.01 | 421,62 | 415,57 | 1,01× | -6,05 | ruído |
| mushroom | 0.05 | 82,47 | 82,95 | 0,99× | 0,48 | ruído |
| mushroom | 0.1 | 18,06 | 17,81 | 1,01× | -0,25 | ruído |
| mushroom | 0.2 | 7,09 | 7,23 | 0,98× | 0,14 | ruído |
| mushroom | 0.3 | 4,80 | 4,80 | 1,00× | 0,00 | ruído |
| retail | 0.001 | 77,81 | 76,20 | 1,02× | -1,61 | ruído |
| retail | 0.002 | 58,67 | 60,01 | 0,98× | 1,34 | ruído |
| retail | 0.005 | 42,72 | 41,38 | 1,03× | -1,34 | ruído |
| retail | 0.01 | 37,88 | 38,97 | 0,97× | 1,09 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,04×); soma 5.627,8 → 5.590,6 ms; 1 melhores, 0 piores, 23 dentro do ruído.

