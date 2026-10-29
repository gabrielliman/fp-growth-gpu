Comparação `results/raw.csv` (cpu_borgelt) → `results/tmp/pin_common/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 18,81 | 19,03 | 0,99× | 0,22 | ruído |
| T10I4D100K | 0.002 | 18,67 | 18,50 | 1,01× | -0,17 | ruído |
| T10I4D100K | 0.005 | 19,24 | 18,90 | 1,02× | -0,34 | ruído |
| T10I4D100K | 0.01 | 17,61 | 18,56 | 0,95× | 0,95 | ruído |
| accidents | 0.3 | 162,75 | 162,52 | 1,00× | -0,23 | ruído |
| accidents | 0.4 | 161,54 | 159,52 | 1,01× | -2,02 | ruído |
| accidents | 0.6 | 161,41 | 160,41 | 1,01× | -0,99 | ruído |
| accidents | 0.8 | 161,12 | 160,85 | 1,00× | -0,26 | ruído |
| chess | 0.5 | 1,97 | 1,63 | 1,21× | -0,34 | ruído |
| chess | 0.6 | 1,59 | 1,58 | 1,01× | -0,01 | ruído |
| chess | 0.7 | 1,76 | 1,62 | 1,09× | -0,14 | ruído |
| chess | 0.8 | 1,64 | 1,67 | 0,98× | 0,03 | ruído |
| kosarak | 0.001 | 233,03 | 239,68 | 0,97× | 6,65 | ruído |
| kosarak | 0.002 | 236,58 | 241,03 | 0,98× | 4,45 | ruído |
| kosarak | 0.005 | 232,83 | 246,47 | 0,94× | 13,64 | pior |
| kosarak | 0.01 | 235,47 | 239,75 | 0,98× | 4,28 | ruído |
| mushroom | 0.05 | 2,74 | 2,59 | 1,06× | -0,15 | ruído |
| mushroom | 0.1 | 2,61 | 2,63 | 0,99× | 0,02 | ruído |
| mushroom | 0.2 | 3,11 | 2,58 | 1,20× | -0,53 | melhor |
| mushroom | 0.3 | 3,18 | 3,09 | 1,03× | -0,09 | ruído |
| retail | 0.001 | 29,22 | 29,18 | 1,00× | -0,04 | ruído |
| retail | 0.002 | 30,45 | 30,00 | 1,02× | -0,45 | ruído |
| retail | 0.005 | 28,05 | 30,71 | 0,91× | 2,66 | pior |
| retail | 0.01 | 31,72 | 29,20 | 1,09× | -2,52 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,02× (mín. 0,91×, máx. 1,21×); soma 1.797,1 → 1.821,7 ms; 1 melhores, 2 piores, 21 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 107,32 | 106,78 | 1,01× | -0,54 | ruído |
| T10I4D100K | 0.002 | 88,64 | 89,60 | 0,99× | 0,96 | pior |
| T10I4D100K | 0.005 | 74,34 | 73,66 | 1,01× | -0,69 | ruído |
| T10I4D100K | 0.01 | 56,90 | 57,95 | 0,98× | 1,05 | ruído |
| accidents | 0.3 | 446,85 | 443,52 | 1,01× | -3,33 | ruído |
| accidents | 0.4 | 394,19 | 392,06 | 1,01× | -2,13 | ruído |
| accidents | 0.6 | 301,16 | 300,02 | 1,00× | -1,15 | ruído |
| accidents | 0.8 | 248,20 | 248,66 | 1,00× | 0,46 | ruído |
| chess | 0.5 | 45,28 | 44,26 | 1,02× | -1,02 | ruído |
| chess | 0.6 | 12,92 | 13,64 | 0,95× | 0,72 | ruído |
| chess | 0.7 | 4,70 | 4,59 | 1,02× | -0,11 | ruído |
| chess | 0.8 | 2,65 | 2,69 | 0,98× | 0,05 | ruído |
| kosarak | 0.001 | 1.599,30 | 1.659,04 | 0,96× | 59,75 | ruído |
| kosarak | 0.002 | 965,78 | 1.046,08 | 0,92× | 80,31 | pior |
| kosarak | 0.005 | 520,83 | 598,07 | 0,87× | 77,24 | pior |
| kosarak | 0.01 | 418,28 | 423,77 | 0,99× | 5,48 | ruído |
| mushroom | 0.05 | 83,00 | 81,83 | 1,01× | -1,17 | ruído |
| mushroom | 0.1 | 17,14 | 18,02 | 0,95× | 0,88 | ruído |
| mushroom | 0.2 | 6,99 | 5,78 | 1,21× | -1,21 | melhor |
| mushroom | 0.3 | 5,01 | 4,83 | 1,04× | -0,18 | ruído |
| retail | 0.001 | 74,91 | 79,28 | 0,94× | 4,37 | pior |
| retail | 0.002 | 59,08 | 59,50 | 0,99× | 0,42 | ruído |
| retail | 0.005 | 41,14 | 44,67 | 0,92× | 3,54 | pior |
| retail | 0.01 | 40,58 | 39,44 | 1,03× | -1,14 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,99× (mín. 0,87×, máx. 1,21×); soma 5.615,2 → 5.837,8 ms; 1 melhores, 5 piores, 18 dentro do ruído.

