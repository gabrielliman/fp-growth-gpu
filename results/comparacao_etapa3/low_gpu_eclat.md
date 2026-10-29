Comparação `results/low_support/raw.csv` (gpu_eclat) → `results/tmp/e3_low/raw.csv` (gpu_eclat). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 5,85 | 5,34 | 1,09× | -0,50 | ruído |
| T10I4D100K | 5e-05 | 4,41 | 6,75 | 0,65× | 2,34 | ruído |
| T10I4D100K | 0.0001 | 5,47 | 6,46 | 0,85× | 0,98 | ruído |
| T10I4D100K | 0.0002 | 5,74 | 5,80 | 0,99× | 0,07 | ruído |
| accidents | 0.1 | 16,83 | 16,95 | 0,99× | 0,12 | ruído |
| accidents | 0.15 | 16,46 | 16,96 | 0,97× | 0,50 | ruído |
| accidents | 0.2 | 16,25 | 16,82 | 0,97× | 0,57 | ruído |
| accidents | 0.3 | 16,36 | 17,14 | 0,95× | 0,78 | pior |
| chess | 0.35 | 0,76 | 0,78 | 0,97× | 0,02 | ruído |
| chess | 0.4 | 0,75 | 0,75 | 1,00× | -0,00 | ruído |
| chess | 0.45 | 0,83 | 0,77 | 1,08× | -0,06 | ruído |
| chess | 0.5 | 0,78 | 1,43 | 0,54× | 0,65 | ruído |
| kosarak | 0.00085 | 19,48 | 19,88 | 0,98× | 0,40 | ruído |
| kosarak | 0.0009 | 19,92 | 19,32 | 1,03× | -0,60 | ruído |
| kosarak | 0.001 | 19,75 | 19,42 | 1,02× | -0,33 | ruído |
| kosarak | 0.002 | 19,80 | 19,22 | 1,03× | -0,58 | melhor |
| mushroom | 0.01 | 0,97 | 0,97 | 0,99× | 0,01 | ruído |
| mushroom | 0.02 | 0,93 | 0,95 | 0,97× | 0,03 | ruído |
| mushroom | 0.03 | 0,98 | 0,96 | 1,01× | -0,01 | ruído |
| mushroom | 0.05 | 0,97 | 0,98 | 0,99× | 0,01 | ruído |
| retail | 3e-05 | 5,07 | 6,88 | 0,74× | 1,81 | ruído |
| retail | 5e-05 | 5,92 | 6,97 | 0,85× | 1,05 | ruído |
| retail | 0.0001 | 6,76 | 6,64 | 1,02× | -0,12 | ruído |
| retail | 0.0002 | 5,97 | 5,33 | 1,12× | -0,64 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 0,94× (mín. 0,54×, máx. 1,12×); soma 197,0 → 203,5 ms; 1 melhores, 1 piores, 22 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,83 | 0,85 | 0,98× | 0,02 | ruído |
| T10I4D100K | 5e-05 | 0,85 | 0,85 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0001 | 0,84 | 0,84 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.0002 | 0,84 | 0,88 | 0,96× | 0,04 | ruído |
| accidents | 0.1 | 0,59 | 0,59 | 1,00× | 0,00 | ruído |
| accidents | 0.15 | 0,56 | 0,56 | 1,01× | -0,00 | ruído |
| accidents | 0.2 | 0,55 | 0,55 | 1,01× | -0,01 | ruído |
| accidents | 0.3 | 0,52 | 0,52 | 1,01× | -0,00 | ruído |
| chess | 0.35 | 0,31 | 0,31 | 1,00× | 0,00 | ruído |
| chess | 0.4 | 0,31 | 0,31 | 1,00× | 0,00 | ruído |
| chess | 0.45 | 0,31 | 0,30 | 1,03× | -0,01 | ruído |
| chess | 0.5 | 0,31 | 0,49 | 0,64× | 0,18 | ruído |
| kosarak | 0.00085 | 9,29 | 9,72 | 0,96× | 0,44 | pior |
| kosarak | 0.0009 | 8,89 | 8,85 | 1,01× | -0,04 | ruído |
| kosarak | 0.001 | 8,26 | 8,25 | 1,00× | -0,01 | ruído |
| kosarak | 0.002 | 4,09 | 4,04 | 1,01× | -0,06 | ruído |
| mushroom | 0.01 | 0,32 | 0,32 | 0,99× | 0,00 | ruído |
| mushroom | 0.02 | 0,32 | 0,32 | 1,01× | -0,00 | ruído |
| mushroom | 0.03 | 0,32 | 0,32 | 1,00× | 0,00 | ruído |
| mushroom | 0.05 | 0,32 | 0,32 | 1,00× | 0,00 | ruído |
| retail | 3e-05 | 8,02 | 7,90 | 1,02× | -0,12 | ruído |
| retail | 5e-05 | 6,94 | 6,90 | 1,01× | -0,04 | ruído |
| retail | 0.0001 | 5,76 | 5,75 | 1,00× | -0,01 | ruído |
| retail | 0.0002 | 4,40 | 4,47 | 0,99× | 0,06 | ruído |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 0,98× (mín. 0,64×, máx. 1,03×); soma 63,8 → 64,2 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 0,47 | 0,40 | 1,16× | -0,06 | ruído |
| T10I4D100K | 5e-05 | 0,40 | 0,50 | 0,81× | 0,09 | ruído |
| T10I4D100K | 0.0001 | 0,40 | 0,41 | 0,99× | 0,00 | ruído |
| T10I4D100K | 0.0002 | 0,41 | 0,40 | 1,01× | -0,00 | ruído |
| accidents | 0.1 | 4,49 | 4,50 | 1,00× | 0,01 | ruído |
| accidents | 0.15 | 4,50 | 4,51 | 1,00× | 0,01 | ruído |
| accidents | 0.2 | 4,51 | 4,48 | 1,01× | -0,03 | ruído |
| accidents | 0.3 | 4,51 | 4,56 | 0,99× | 0,05 | ruído |
| chess | 0.35 | 0,05 | 0,04 | 1,04× | -0,00 | ruído |
| chess | 0.4 | 0,04 | 0,04 | 1,00× | -0,00 | ruído |
| chess | 0.45 | 0,05 | 0,04 | 1,03× | -0,00 | ruído |
| chess | 0.5 | 0,05 | 0,09 | 0,51× | 0,04 | ruído |
| kosarak | 0.00085 | 3,96 | 3,99 | 0,99× | 0,03 | ruído |
| kosarak | 0.0009 | 3,95 | 4,06 | 0,97× | 0,10 | ruído |
| kosarak | 0.001 | 4,04 | 4,01 | 1,01× | -0,04 | ruído |
| kosarak | 0.002 | 3,96 | 4,02 | 0,98× | 0,06 | ruído |
| mushroom | 0.01 | 0,07 | 0,07 | 1,03× | -0,00 | ruído |
| mushroom | 0.02 | 0,08 | 0,07 | 1,00× | -0,00 | ruído |
| mushroom | 0.03 | 0,07 | 0,07 | 1,03× | -0,00 | ruído |
| mushroom | 0.05 | 0,07 | 0,07 | 1,00× | 0,00 | ruído |
| retail | 3e-05 | 0,38 | 0,47 | 0,80× | 0,09 | ruído |
| retail | 5e-05 | 0,38 | 0,47 | 0,81× | 0,09 | ruído |
| retail | 0.0001 | 0,39 | 0,47 | 0,83× | 0,08 | ruído |
| retail | 0.0002 | 0,41 | 0,38 | 1,07× | -0,03 | ruído |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,95× (mín. 0,51×, máx. 1,16×); soma 37,6 → 38,1 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 671,04 | 675,19 | 0,99× | 4,15 | ruído |
| T10I4D100K | 5e-05 | 168,52 | 167,71 | 1,00× | -0,81 | ruído |
| T10I4D100K | 0.0001 | 25,00 | 24,80 | 1,01× | -0,20 | ruído |
| T10I4D100K | 0.0002 | 12,17 | 11,67 | 1,04× | -0,50 | ruído |
| accidents | 0.1 | 2.374,15 | 2.402,18 | 0,99× | 28,03 | ruído |
| accidents | 0.15 | 529,05 | 534,81 | 0,99× | 5,75 | ruído |
| accidents | 0.2 | 112,84 | 117,61 | 0,96× | 4,77 | pior |
| accidents | 0.3 | 18,19 | 18,26 | 1,00× | 0,07 | ruído |
| chess | 0.35 | 2.811,80 | 2.796,56 | 1,01× | -15,24 | ruído |
| chess | 0.4 | 1.182,02 | 1.225,91 | 0,96× | 43,90 | pior |
| chess | 0.45 | 482,52 | 520,60 | 0,93× | 38,08 | pior |
| chess | 0.5 | 179,25 | 328,71 | 0,55× | 149,46 | pior |
| kosarak | 0.00085 | 1.502,72 | 1.520,26 | 0,99× | 17,54 | ruído |
| kosarak | 0.0009 | 278,91 | 280,35 | 0,99× | 1,44 | ruído |
| kosarak | 0.001 | 97,99 | 98,60 | 0,99× | 0,61 | ruído |
| kosarak | 0.002 | 7,26 | 6,57 | 1,10× | -0,68 | ruído |
| mushroom | 0.01 | 19.211,97 | 19.452,31 | 0,99× | 240,35 | pior |
| mushroom | 0.02 | 4.522,18 | 4.506,58 | 1,00× | -15,60 | ruído |
| mushroom | 0.03 | 1.800,69 | 1.797,96 | 1,00× | -2,73 | ruído |
| mushroom | 0.05 | 630,56 | 651,03 | 0,97× | 20,47 | ruído |
| retail | 3e-05 | 4.190,64 | 4.254,08 | 0,99× | 63,44 | ruído |
| retail | 5e-05 | 203,54 | 212,18 | 0,96× | 8,64 | ruído |
| retail | 0.0001 | 19,94 | 19,71 | 1,01× | -0,23 | ruído |
| retail | 0.0002 | 8,73 | 7,81 | 1,12× | -0,92 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 0,97× (mín. 0,55×, máx. 1,12×); soma 41.041,7 → 41.631,5 ms; 1 melhores, 5 piores, 18 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 9.450,13 | 9.501,44 | 0,99× | 51,31 | pior |
| T10I4D100K | 5e-05 | 2.780,37 | 2.805,37 | 0,99× | 25,00 | ruído |
| T10I4D100K | 0.0001 | 543,66 | 547,38 | 0,99× | 3,72 | pior |
| T10I4D100K | 0.0002 | 157,88 | 158,61 | 1,00× | 0,73 | ruído |
| accidents | 0.1 | 5.519,19 | 5.537,61 | 1,00× | 18,43 | ruído |
| accidents | 0.15 | 1.366,99 | 1.376,25 | 0,99× | 9,26 | ruído |
| accidents | 0.2 | 449,29 | 452,83 | 0,99× | 3,54 | ruído |
| accidents | 0.3 | 151,93 | 153,13 | 0,99× | 1,19 | ruído |
| chess | 0.35 | 6.041,27 | 6.080,64 | 0,99× | 39,37 | ruído |
| chess | 0.4 | 2.473,96 | 2.516,55 | 0,98× | 42,59 | pior |
| chess | 0.45 | 1.081,41 | 1.119,01 | 0,97× | 37,60 | pior |
| chess | 0.5 | 490,33 | 797,49 | 0,61× | 307,16 | pior |
| kosarak | 0.00085 | 6.145,48 | 6.180,46 | 0,99× | 34,99 | ruído |
| kosarak | 0.0009 | 1.816,55 | 1.818,69 | 1,00× | 2,14 | ruído |
| kosarak | 0.001 | 976,02 | 976,19 | 1,00× | 0,16 | ruído |
| kosarak | 0.002 | 194,95 | 193,01 | 1,01× | -1,94 | ruído |
| mushroom | 0.01 | 39.413,16 | 39.249,41 | 1,00× | -163,75 | ruído |
| mushroom | 0.02 | 9.611,79 | 9.586,01 | 1,00× | -25,79 | ruído |
| mushroom | 0.03 | 4.080,87 | 4.087,02 | 1,00× | 6,15 | ruído |
| mushroom | 0.05 | 1.362,18 | 1.396,49 | 0,98× | 34,31 | ruído |
| retail | 3e-05 | 12.489,55 | 12.593,39 | 0,99× | 103,84 | ruído |
| retail | 5e-05 | 2.700,70 | 2.713,09 | 1,00× | 12,39 | ruído |
| retail | 0.0001 | 1.352,49 | 1.360,68 | 0,99× | 8,20 | ruído |
| retail | 0.0002 | 669,32 | 666,38 | 1,00× | -2,93 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,97× (mín. 0,61×, máx. 1,01×); soma 111.319,5 → 111.867,1 ms; 0 melhores, 5 piores, 19 dentro do ruído.

