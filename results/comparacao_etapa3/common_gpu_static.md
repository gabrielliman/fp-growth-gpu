Comparação `results/raw.csv` (gpu_static) → `results/tmp/e3_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 6,08 | 5,05 | 1,20× | -1,03 | ruído |
| T10I4D100K | 0.002 | 7,98 | 5,42 | 1,47× | -2,56 | melhor |
| T10I4D100K | 0.005 | 7,21 | 3,83 | 1,88× | -3,38 | melhor |
| T10I4D100K | 0.01 | 6,89 | 8,72 | 0,79× | 1,83 | ruído |
| accidents | 0.3 | 17,84 | 13,98 | 1,28× | -3,87 | melhor |
| accidents | 0.4 | 18,71 | 13,89 | 1,35× | -4,82 | melhor |
| accidents | 0.6 | 18,46 | 14,01 | 1,32× | -4,45 | melhor |
| accidents | 0.8 | 18,40 | 14,07 | 1,31× | -4,32 | melhor |
| chess | 0.5 | 0,79 | 0,84 | 0,94× | 0,05 | ruído |
| chess | 0.6 | 0,79 | 0,83 | 0,95× | 0,04 | pior |
| chess | 0.7 | 0,79 | 0,83 | 0,96× | 0,04 | ruído |
| chess | 0.8 | 0,79 | 0,84 | 0,94× | 0,05 | pior |
| kosarak | 0.001 | 21,60 | 17,69 | 1,22× | -3,91 | melhor |
| kosarak | 0.002 | 21,45 | 17,42 | 1,23× | -4,04 | melhor |
| kosarak | 0.005 | 22,05 | 16,54 | 1,33× | -5,52 | melhor |
| kosarak | 0.01 | 22,14 | 17,48 | 1,27× | -4,65 | melhor |
| mushroom | 0.05 | 0,98 | 1,03 | 0,95× | 0,06 | pior |
| mushroom | 0.1 | 0,99 | 1,04 | 0,96× | 0,05 | pior |
| mushroom | 0.2 | 0,99 | 1,04 | 0,95× | 0,05 | ruído |
| mushroom | 0.3 | 0,99 | 1,03 | 0,96× | 0,04 | pior |
| retail | 0.001 | 4,65 | 4,90 | 0,95× | 0,25 | ruído |
| retail | 0.002 | 6,80 | 6,11 | 1,11× | -0,69 | ruído |
| retail | 0.005 | 7,25 | 5,88 | 1,23× | -1,36 | ruído |
| retail | 0.01 | 6,14 | 5,41 | 1,13× | -0,72 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,13× (mín. 0,79×, máx. 1,88×); soma 220,8 → 177,9 ms; 10 melhores, 5 piores, 9 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,28 | 0,10 | 2,81× | -0,18 | melhor |
| T10I4D100K | 0.002 | 0,29 | 0,10 | 2,78× | -0,18 | melhor |
| T10I4D100K | 0.005 | 0,28 | 0,10 | 2,84× | -0,18 | melhor |
| T10I4D100K | 0.01 | 0,29 | 0,12 | 2,44× | -0,17 | melhor |
| accidents | 0.3 | 2,45 | 0,39 | 6,28× | -2,06 | melhor |
| accidents | 0.4 | 2,47 | 0,37 | 6,72× | -2,10 | melhor |
| accidents | 0.6 | 2,45 | 0,38 | 6,42× | -2,07 | melhor |
| accidents | 0.8 | 2,44 | 0,40 | 6,17× | -2,04 | melhor |
| chess | 0.5 | 0,09 | 0,06 | 1,42× | -0,03 | melhor |
| chess | 0.6 | 0,09 | 0,06 | 1,49× | -0,03 | melhor |
| chess | 0.7 | 0,09 | 0,06 | 1,40× | -0,03 | melhor |
| chess | 0.8 | 0,09 | 0,06 | 1,39× | -0,02 | melhor |
| kosarak | 0.001 | 1,91 | 0,30 | 6,32× | -1,60 | melhor |
| kosarak | 0.002 | 1,90 | 0,29 | 6,52× | -1,61 | melhor |
| kosarak | 0.005 | 1,90 | 0,30 | 6,33× | -1,60 | melhor |
| kosarak | 0.01 | 1,92 | 0,30 | 6,32× | -1,61 | melhor |
| mushroom | 0.05 | 0,12 | 0,07 | 1,74× | -0,05 | melhor |
| mushroom | 0.1 | 0,12 | 0,07 | 1,73× | -0,05 | melhor |
| mushroom | 0.2 | 0,12 | 0,07 | 1,73× | -0,05 | melhor |
| mushroom | 0.3 | 0,12 | 0,07 | 1,79× | -0,05 | melhor |
| retail | 0.001 | 0,26 | 0,09 | 2,80× | -0,17 | melhor |
| retail | 0.002 | 0,26 | 0,10 | 2,72× | -0,17 | melhor |
| retail | 0.005 | 0,27 | 0,11 | 2,53× | -0,16 | melhor |
| retail | 0.01 | 0,27 | 0,09 | 2,82× | -0,17 | melhor |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 3,01× (mín. 1,39×, máx. 6,72×); soma 20,5 → 4,1 ms; 24 melhores, 0 piores, 0 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,02 | 0,04 | 0,42× | 0,03 | ruído |
| T10I4D100K | 0.002 | 0,02 | 0,05 | 0,41× | 0,03 | pior |
| T10I4D100K | 0.005 | 0,02 | 0,05 | 0,41× | 0,03 | pior |
| T10I4D100K | 0.01 | 0,02 | 0,06 | 0,31× | 0,04 | pior |
| accidents | 0.3 | 0,04 | 0,10 | 0,37× | 0,06 | pior |
| accidents | 0.4 | 0,05 | 0,10 | 0,50× | 0,05 | pior |
| accidents | 0.6 | 0,05 | 0,10 | 0,48× | 0,05 | pior |
| accidents | 0.8 | 0,05 | 0,10 | 0,50× | 0,05 | pior |
| chess | 0.5 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| chess | 0.6 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| chess | 0.7 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| chess | 0.8 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| kosarak | 0.001 | 0,12 | 0,15 | 0,76× | 0,04 | pior |
| kosarak | 0.002 | 0,12 | 0,15 | 0,77× | 0,04 | pior |
| kosarak | 0.005 | 0,12 | 0,16 | 0,80× | 0,03 | pior |
| kosarak | 0.01 | 0,12 | 0,16 | 0,78× | 0,03 | pior |
| mushroom | 0.05 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| mushroom | 0.1 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| mushroom | 0.2 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| mushroom | 0.3 | 0,01 | 0,04 | 0,32× | 0,03 | pior |
| retail | 0.001 | 0,03 | 0,06 | 0,52× | 0,03 | pior |
| retail | 0.002 | 0,03 | 0,05 | 0,53× | 0,03 | pior |
| retail | 0.005 | 0,03 | 0,06 | 0,50× | 0,03 | pior |
| retail | 0.01 | 0,03 | 0,05 | 0,55× | 0,02 | pior |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,43× (mín. 0,29×, máx. 0,80×); soma 1,0 → 1,8 ms; 0 melhores, 23 piores, 1 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,11 | 1,06 | 1,05× | -0,05 | melhor |
| T10I4D100K | 0.002 | 0,81 | 0,78 | 1,04× | -0,03 | ruído |
| T10I4D100K | 0.005 | 0,58 | 0,58 | 1,01× | -0,01 | ruído |
| T10I4D100K | 0.01 | 0,35 | 0,40 | 0,88× | 0,05 | ruído |
| accidents | 0.3 | 3,04 | 1,36 | 2,23× | -1,68 | melhor |
| accidents | 0.4 | 0,92 | 0,85 | 1,08× | -0,07 | melhor |
| accidents | 0.6 | 0,62 | 0,59 | 1,04× | -0,02 | melhor |
| accidents | 0.8 | 0,36 | 0,35 | 1,02× | -0,01 | melhor |
| chess | 0.5 | 6,84 | 3,88 | 1,76× | -2,96 | melhor |
| chess | 0.6 | 4,34 | 1,45 | 3,00× | -2,90 | melhor |
| chess | 0.7 | 1,65 | 1,13 | 1,47× | -0,53 | melhor |
| chess | 0.8 | 0,80 | 0,78 | 1,02× | -0,02 | ruído |
| kosarak | 0.001 | 15,21 | 3,90 | 3,90× | -11,32 | melhor |
| kosarak | 0.002 | 1,27 | 1,11 | 1,15× | -0,16 | melhor |
| kosarak | 0.005 | 0,37 | 0,36 | 1,03× | -0,01 | melhor |
| kosarak | 0.01 | 0,35 | 0,35 | 1,01× | -0,00 | ruído |
| mushroom | 0.05 | 20,13 | 11,18 | 1,80× | -8,95 | melhor |
| mushroom | 0.1 | 9,54 | 2,23 | 4,27× | -7,31 | melhor |
| mushroom | 0.2 | 1,80 | 1,16 | 1,55× | -0,64 | melhor |
| mushroom | 0.3 | 0,71 | 0,67 | 1,05× | -0,03 | ruído |
| retail | 0.001 | 0,46 | 0,44 | 1,04× | -0,02 | ruído |
| retail | 0.002 | 0,45 | 0,44 | 1,01× | -0,00 | ruído |
| retail | 0.005 | 0,35 | 0,35 | 1,02× | -0,01 | ruído |
| retail | 0.01 | 0,35 | 0,33 | 1,03× | -0,01 | ruído |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,35× (mín. 0,88×, máx. 4,27×); soma 72,4 → 35,7 ms; 14 melhores, 0 piores, 10 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,82 | 0,63 | 2,87× | -1,19 | melhor |
| T10I4D100K | 0.002 | 1,65 | 0,39 | 4,26× | -1,26 | melhor |
| T10I4D100K | 0.005 | 1,65 | 0,13 | 12,79× | -1,52 | melhor |
| T10I4D100K | 0.01 | 1,76 | 0,18 | 9,95× | -1,59 | melhor |
| accidents | 0.3 | 2,24 | 2,75 | 0,82× | 0,51 | pior |
| accidents | 0.4 | 1,81 | 1,04 | 1,75× | -0,78 | melhor |
| accidents | 0.6 | 1,64 | 0,18 | 8,91× | -1,46 | melhor |
| accidents | 0.8 | 1,66 | 0,13 | 12,40× | -1,53 | melhor |
| chess | 0.5 | 7,31 | 15,82 | 0,46× | 8,51 | pior |
| chess | 0.6 | 2,88 | 5,32 | 0,54× | 2,44 | pior |
| chess | 0.7 | 1,86 | 1,33 | 1,40× | -0,53 | melhor |
| chess | 0.8 | 1,69 | 0,33 | 5,14× | -1,36 | melhor |
| kosarak | 0.001 | 5,92 | 13,56 | 0,44× | 7,64 | pior |
| kosarak | 0.002 | 1,80 | 1,18 | 1,53× | -0,62 | melhor |
| kosarak | 0.005 | 1,70 | 0,16 | 10,68× | -1,54 | melhor |
| kosarak | 0.01 | 1,64 | 0,14 | 11,79× | -1,50 | melhor |
| mushroom | 0.05 | 19,76 | 29,45 | 0,67× | 9,69 | pior |
| mushroom | 0.1 | 4,17 | 11,62 | 0,36× | 7,45 | pior |
| mushroom | 0.2 | 1,96 | 1,57 | 1,25× | -0,40 | melhor |
| mushroom | 0.3 | 1,61 | 0,18 | 9,03× | -1,43 | melhor |
| retail | 0.001 | 1,67 | 0,23 | 7,32× | -1,44 | melhor |
| retail | 0.002 | 1,73 | 0,19 | 9,14× | -1,54 | melhor |
| retail | 0.005 | 1,66 | 0,12 | 13,76× | -1,54 | melhor |
| retail | 0.01 | 1,63 | 0,11 | 15,36× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 3,21× (mín. 0,36×, máx. 15,36×); soma 73,2 → 86,7 ms; 18 melhores, 6 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 14,71 | 12,20 | 1,21× | -2,51 | ruído |
| T10I4D100K | 0.002 | 15,78 | 11,77 | 1,34× | -4,01 | melhor |
| T10I4D100K | 0.005 | 13,02 | 8,03 | 1,62× | -4,99 | melhor |
| T10I4D100K | 0.01 | 12,68 | 14,27 | 0,89× | 1,59 | ruído |
| accidents | 0.3 | 129,95 | 123,83 | 1,05× | -6,12 | melhor |
| accidents | 0.4 | 52,84 | 45,03 | 1,17× | -7,80 | melhor |
| accidents | 0.6 | 33,50 | 25,39 | 1,32× | -8,10 | melhor |
| accidents | 0.8 | 28,14 | 20,20 | 1,39× | -7,94 | melhor |
| chess | 0.5 | 476,68 | 480,15 | 0,99× | 3,47 | pior |
| chess | 0.6 | 132,87 | 132,15 | 1,01× | -0,72 | melhor |
| chess | 0.7 | 33,42 | 32,47 | 1,03× | -0,94 | melhor |
| chess | 0.8 | 11,89 | 10,67 | 1,11× | -1,22 | melhor |
| kosarak | 0.001 | 574,24 | 563,83 | 1,02× | -10,41 | melhor |
| kosarak | 0.002 | 71,55 | 64,47 | 1,11× | -7,08 | melhor |
| kosarak | 0.005 | 36,49 | 27,94 | 1,31× | -8,55 | melhor |
| kosarak | 0.01 | 34,76 | 26,83 | 1,30× | -7,93 | melhor |
| mushroom | 0.05 | 284,75 | 283,57 | 1,00× | -1,19 | melhor |
| mushroom | 0.1 | 39,83 | 39,87 | 1,00× | 0,04 | ruído |
| mushroom | 0.2 | 13,93 | 13,13 | 1,06× | -0,80 | melhor |
| mushroom | 0.3 | 7,37 | 5,82 | 1,27× | -1,54 | melhor |
| retail | 0.001 | 10,63 | 9,19 | 1,16× | -1,44 | ruído |
| retail | 0.002 | 12,46 | 10,39 | 1,20× | -2,06 | melhor |
| retail | 0.005 | 12,41 | 9,44 | 1,31× | -2,96 | ruído |
| retail | 0.01 | 11,20 | 8,76 | 1,28× | -2,44 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,16× (mín. 0,89×, máx. 1,62×); soma 2.065,1 → 1.979,4 ms; 17 melhores, 1 piores, 6 dentro do ruído.

