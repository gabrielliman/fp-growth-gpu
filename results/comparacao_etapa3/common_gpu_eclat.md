Comparação `results/raw.csv` (gpu_eclat) → `results/tmp/e3_common/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 5,33 | 5,32 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.002 | 5,75 | 5,45 | 1,05× | -0,30 | ruído |
| T10I4D100K | 0.005 | 5,61 | 5,55 | 1,01× | -0,05 | ruído |
| T10I4D100K | 0.01 | 5,57 | 6,70 | 0,83× | 1,12 | ruído |
| accidents | 0.3 | 16,82 | 17,41 | 0,97× | 0,59 | ruído |
| accidents | 0.4 | 15,69 | 16,94 | 0,93× | 1,24 | pior |
| accidents | 0.6 | 16,45 | 17,09 | 0,96× | 0,64 | ruído |
| accidents | 0.8 | 16,13 | 17,34 | 0,93× | 1,20 | ruído |
| chess | 0.5 | 0,78 | 0,77 | 1,01× | -0,01 | ruído |
| chess | 0.6 | 0,79 | 0,74 | 1,06× | -0,04 | ruído |
| chess | 0.7 | 0,76 | 0,75 | 1,01× | -0,00 | ruído |
| chess | 0.8 | 0,77 | 0,74 | 1,04× | -0,03 | ruído |
| kosarak | 0.001 | 19,58 | 19,65 | 1,00× | 0,07 | ruído |
| kosarak | 0.002 | 19,85 | 20,02 | 0,99× | 0,16 | ruído |
| kosarak | 0.005 | 19,85 | 19,56 | 1,01× | -0,29 | ruído |
| kosarak | 0.01 | 20,20 | 19,13 | 1,06× | -1,07 | melhor |
| mushroom | 0.05 | 0,96 | 0,99 | 0,97× | 0,03 | ruído |
| mushroom | 0.1 | 0,96 | 0,95 | 1,01× | -0,01 | ruído |
| mushroom | 0.2 | 0,98 | 0,98 | 0,99× | 0,01 | ruído |
| mushroom | 0.3 | 0,98 | 0,96 | 1,02× | -0,02 | ruído |
| retail | 0.001 | 6,98 | 5,65 | 1,23× | -1,33 | ruído |
| retail | 0.002 | 5,08 | 5,67 | 0,90× | 0,58 | ruído |
| retail | 0.005 | 5,68 | 5,41 | 1,05× | -0,27 | ruído |
| retail | 0.01 | 5,53 | 5,37 | 1,03× | -0,16 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,00× (mín. 0,83×, máx. 1,23×); soma 197,1 → 199,1 ms; 1 melhores, 1 piores, 22 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,81 | 0,81 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.002 | 0,77 | 0,79 | 0,97× | 0,02 | ruído |
| T10I4D100K | 0.005 | 0,67 | 0,70 | 0,96× | 0,03 | ruído |
| T10I4D100K | 0.01 | 0,57 | 0,56 | 1,01× | -0,01 | ruído |
| accidents | 0.3 | 0,52 | 0,50 | 1,04× | -0,02 | ruído |
| accidents | 0.4 | 0,51 | 0,53 | 0,96× | 0,02 | ruído |
| accidents | 0.6 | 0,49 | 0,49 | 0,99× | 0,01 | ruído |
| accidents | 0.8 | 0,45 | 0,45 | 1,00× | -0,00 | ruído |
| chess | 0.5 | 0,32 | 0,31 | 1,04× | -0,01 | ruído |
| chess | 0.6 | 0,31 | 0,31 | 1,01× | -0,00 | ruído |
| chess | 0.7 | 0,31 | 0,32 | 1,00× | 0,00 | ruído |
| chess | 0.8 | 0,32 | 0,31 | 1,04× | -0,01 | ruído |
| kosarak | 0.001 | 8,35 | 8,16 | 1,02× | -0,19 | ruído |
| kosarak | 0.002 | 4,03 | 3,98 | 1,01× | -0,04 | ruído |
| kosarak | 0.005 | 1,22 | 1,23 | 0,99× | 0,01 | ruído |
| kosarak | 0.01 | 0,70 | 0,70 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 0,32 | 0,32 | 0,99× | 0,00 | ruído |
| mushroom | 0.1 | 0,33 | 0,33 | 1,01× | -0,00 | ruído |
| mushroom | 0.2 | 0,32 | 0,33 | 0,99× | 0,00 | ruído |
| mushroom | 0.3 | 0,31 | 0,31 | 1,02× | -0,01 | ruído |
| retail | 0.001 | 1,49 | 1,51 | 0,98× | 0,02 | ruído |
| retail | 0.002 | 0,81 | 0,85 | 0,96× | 0,04 | pior |
| retail | 0.005 | 0,47 | 0,60 | 0,78× | 0,13 | ruído |
| retail | 0.01 | 0,38 | 0,40 | 0,95× | 0,02 | ruído |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 0,99× (mín. 0,78×, máx. 1,04×); soma 24,8 → 24,8 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,40 | 0,41 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.002 | 0,41 | 0,43 | 0,96× | 0,02 | ruído |
| T10I4D100K | 0.005 | 0,41 | 0,41 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.01 | 0,41 | 0,41 | 1,00× | 0,00 | ruído |
| accidents | 0.3 | 4,56 | 4,69 | 0,97× | 0,13 | ruído |
| accidents | 0.4 | 4,51 | 4,51 | 1,00× | 0,00 | ruído |
| accidents | 0.6 | 4,48 | 4,60 | 0,97× | 0,12 | ruído |
| accidents | 0.8 | 4,53 | 4,68 | 0,97× | 0,15 | ruído |
| chess | 0.5 | 0,05 | 0,05 | 0,99× | 0,00 | ruído |
| chess | 0.6 | 0,05 | 0,05 | 0,98× | 0,00 | ruído |
| chess | 0.7 | 0,05 | 0,05 | 0,99× | 0,00 | ruído |
| chess | 0.8 | 0,05 | 0,05 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 3,99 | 4,23 | 0,94× | 0,25 | ruído |
| kosarak | 0.002 | 4,07 | 4,22 | 0,96× | 0,16 | ruído |
| kosarak | 0.005 | 3,96 | 4,08 | 0,97× | 0,13 | ruído |
| kosarak | 0.01 | 3,98 | 3,98 | 1,00× | -0,00 | ruído |
| mushroom | 0.05 | 0,07 | 0,07 | 0,98× | 0,00 | ruído |
| mushroom | 0.1 | 0,07 | 0,07 | 1,01× | -0,00 | ruído |
| mushroom | 0.2 | 0,07 | 0,08 | 0,98× | 0,00 | ruído |
| mushroom | 0.3 | 0,08 | 0,08 | 1,01× | -0,00 | ruído |
| retail | 0.001 | 0,47 | 0,39 | 1,19× | -0,07 | ruído |
| retail | 0.002 | 0,38 | 0,38 | 0,99× | 0,00 | ruído |
| retail | 0.005 | 0,38 | 0,51 | 0,74× | 0,13 | ruído |
| retail | 0.01 | 0,38 | 0,38 | 1,01× | -0,00 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,98× (mín. 0,74×, máx. 1,19×); soma 37,8 → 38,8 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,06 | 3,07 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.002 | 1,54 | 1,56 | 0,99× | 0,01 | ruído |
| T10I4D100K | 0.005 | 0,18 | 0,15 | 1,20× | -0,03 | ruído |
| T10I4D100K | 0.01 | 0,14 | 0,10 | 1,33× | -0,03 | ruído |
| accidents | 0.3 | 19,48 | 18,35 | 1,06× | -1,13 | ruído |
| accidents | 0.4 | 6,56 | 5,64 | 1,16× | -0,91 | melhor |
| accidents | 0.6 | 1,98 | 0,45 | 4,42× | -1,53 | melhor |
| accidents | 0.8 | 1,63 | 0,12 | 13,70× | -1,51 | melhor |
| chess | 0.5 | 179,87 | 203,91 | 0,88× | 24,04 | pior |
| chess | 0.6 | 23,88 | 25,42 | 0,94× | 1,54 | ruído |
| chess | 0.7 | 8,23 | 7,43 | 1,11× | -0,81 | ruído |
| chess | 0.8 | 1,49 | 1,21 | 1,23× | -0,28 | melhor |
| kosarak | 0.001 | 97,22 | 108,51 | 0,90× | 11,29 | pior |
| kosarak | 0.002 | 9,67 | 6,48 | 1,49× | -3,19 | ruído |
| kosarak | 0.005 | 0,62 | 0,25 | 2,47× | -0,37 | melhor |
| kosarak | 0.01 | 0,50 | 0,13 | 3,74× | -0,36 | melhor |
| mushroom | 0.05 | 642,06 | 632,88 | 1,01× | -9,18 | ruído |
| mushroom | 0.1 | 48,83 | 50,70 | 0,96× | 1,87 | ruído |
| mushroom | 0.2 | 10,42 | 10,31 | 1,01× | -0,11 | ruído |
| mushroom | 0.3 | 1,46 | 0,46 | 3,21× | -1,01 | melhor |
| retail | 0.001 | 0,68 | 0,66 | 1,04× | -0,02 | ruído |
| retail | 0.002 | 0,29 | 0,25 | 1,15× | -0,04 | melhor |
| retail | 0.005 | 0,40 | 0,13 | 2,99× | -0,27 | melhor |
| retail | 0.01 | 0,38 | 0,09 | 4,15× | -0,29 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 1,60× (mín. 0,88×, máx. 13,70×); soma 1.060,6 → 1.078,3 ms; 10 melhores, 2 piores, 12 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 40,19 | 40,36 | 1,00× | 0,17 | ruído |
| T10I4D100K | 0.002 | 35,06 | 36,41 | 0,96× | 1,35 | ruído |
| T10I4D100K | 0.005 | 28,02 | 27,48 | 1,02× | -0,54 | ruído |
| T10I4D100K | 0.01 | 23,99 | 24,82 | 0,97× | 0,83 | ruído |
| accidents | 0.3 | 153,22 | 154,65 | 0,99× | 1,43 | ruído |
| accidents | 0.4 | 108,87 | 109,55 | 0,99× | 0,68 | ruído |
| accidents | 0.6 | 79,63 | 80,58 | 0,99× | 0,95 | ruído |
| accidents | 0.8 | 55,60 | 56,88 | 0,98× | 1,28 | ruído |
| chess | 0.5 | 492,39 | 507,18 | 0,97× | 14,79 | ruído |
| chess | 0.6 | 159,19 | 155,07 | 1,03× | -4,13 | ruído |
| chess | 0.7 | 109,97 | 103,75 | 1,06× | -6,21 | melhor |
| chess | 0.8 | 98,50 | 91,07 | 1,08× | -7,43 | melhor |
| kosarak | 0.001 | 977,91 | 981,71 | 1,00× | 3,81 | ruído |
| kosarak | 0.002 | 195,82 | 193,92 | 1,01× | -1,90 | ruído |
| kosarak | 0.005 | 87,03 | 90,36 | 0,96× | 3,33 | ruído |
| kosarak | 0.01 | 71,23 | 71,01 | 1,00× | -0,22 | ruído |
| mushroom | 0.05 | 1.377,14 | 1.371,90 | 1,00× | -5,24 | ruído |
| mushroom | 0.1 | 183,17 | 184,73 | 0,99× | 1,55 | ruído |
| mushroom | 0.2 | 51,62 | 49,49 | 1,04× | -2,13 | melhor |
| mushroom | 0.3 | 34,88 | 32,12 | 1,09× | -2,76 | melhor |
| retail | 0.001 | 92,59 | 90,06 | 1,03× | -2,53 | ruído |
| retail | 0.002 | 34,58 | 36,28 | 0,95× | 1,71 | ruído |
| retail | 0.005 | 18,72 | 20,62 | 0,91× | 1,90 | ruído |
| retail | 0.01 | 16,56 | 15,71 | 1,05× | -0,85 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,91×, máx. 1,09×); soma 4.525,9 → 4.525,7 ms; 4 melhores, 0 piores, 20 dentro do ruído.

