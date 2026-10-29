Comparação `results/raw.csv` (gpu_dynamic) → `results/tmp/e3_common/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 6,08 | 5,14 | 1,18× | -0,94 | ruído |
| T10I4D100K | 0.002 | 5,44 | 5,89 | 0,92× | 0,45 | ruído |
| T10I4D100K | 0.005 | 6,11 | 4,90 | 1,25× | -1,21 | ruído |
| T10I4D100K | 0.01 | 4,64 | 8,31 | 0,56× | 3,67 | ruído |
| accidents | 0.3 | 18,25 | 14,20 | 1,29× | -4,05 | melhor |
| accidents | 0.4 | 18,31 | 14,07 | 1,30× | -4,24 | melhor |
| accidents | 0.6 | 18,45 | 14,34 | 1,29× | -4,11 | melhor |
| accidents | 0.8 | 18,59 | 14,50 | 1,28× | -4,09 | melhor |
| chess | 0.5 | 0,79 | 0,84 | 0,94× | 0,05 | ruído |
| chess | 0.6 | 0,79 | 0,86 | 0,91× | 0,08 | pior |
| chess | 0.7 | 0,79 | 0,84 | 0,94× | 0,05 | pior |
| chess | 0.8 | 0,79 | 1,61 | 0,49× | 0,82 | ruído |
| kosarak | 0.001 | 21,90 | 16,98 | 1,29× | -4,92 | melhor |
| kosarak | 0.002 | 21,36 | 16,84 | 1,27× | -4,52 | melhor |
| kosarak | 0.005 | 21,97 | 16,97 | 1,29× | -5,00 | melhor |
| kosarak | 0.01 | 21,29 | 17,47 | 1,22× | -3,82 | melhor |
| mushroom | 0.05 | 0,99 | 1,05 | 0,95× | 0,06 | pior |
| mushroom | 0.1 | 0,99 | 1,06 | 0,94× | 0,07 | ruído |
| mushroom | 0.2 | 0,99 | 1,05 | 0,93× | 0,07 | pior |
| mushroom | 0.3 | 1,00 | 1,03 | 0,96× | 0,04 | ruído |
| retail | 0.001 | 4,92 | 5,99 | 0,82× | 1,07 | ruído |
| retail | 0.002 | 6,22 | 7,13 | 0,87× | 0,90 | ruído |
| retail | 0.005 | 7,24 | 6,06 | 1,20× | -1,19 | ruído |
| retail | 0.01 | 4,62 | 5,06 | 0,91× | 0,44 | ruído |

**Resumo (leitura):** 24 configurações; média geométrica da razão 1,01× (mín. 0,49×, máx. 1,30×); soma 212,5 → 182,2 ms; 8 melhores, 4 piores, 12 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,28 | 0,10 | 2,97× | -0,19 | melhor |
| T10I4D100K | 0.002 | 0,28 | 0,09 | 3,29× | -0,20 | melhor |
| T10I4D100K | 0.005 | 0,29 | 0,10 | 2,83× | -0,18 | melhor |
| T10I4D100K | 0.01 | 0,28 | 0,11 | 2,46× | -0,17 | melhor |
| accidents | 0.3 | 2,46 | 0,40 | 6,16× | -2,06 | melhor |
| accidents | 0.4 | 2,48 | 0,38 | 6,57× | -2,10 | melhor |
| accidents | 0.6 | 2,46 | 0,39 | 6,30× | -2,07 | melhor |
| accidents | 0.8 | 2,47 | 0,39 | 6,34× | -2,08 | melhor |
| chess | 0.5 | 0,09 | 0,06 | 1,40× | -0,03 | melhor |
| chess | 0.6 | 0,09 | 0,06 | 1,43× | -0,03 | melhor |
| chess | 0.7 | 0,09 | 0,06 | 1,43× | -0,03 | melhor |
| chess | 0.8 | 0,09 | 0,09 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 1,90 | 0,29 | 6,57× | -1,61 | melhor |
| kosarak | 0.002 | 1,90 | 0,31 | 6,20× | -1,59 | melhor |
| kosarak | 0.005 | 1,90 | 0,31 | 6,19× | -1,59 | melhor |
| kosarak | 0.01 | 1,90 | 0,31 | 6,13× | -1,59 | melhor |
| mushroom | 0.05 | 0,12 | 0,07 | 1,69× | -0,05 | melhor |
| mushroom | 0.1 | 0,12 | 0,07 | 1,81× | -0,05 | melhor |
| mushroom | 0.2 | 0,12 | 0,07 | 1,77× | -0,05 | melhor |
| mushroom | 0.3 | 0,12 | 0,06 | 1,90× | -0,06 | melhor |
| retail | 0.001 | 0,27 | 0,09 | 3,02× | -0,18 | melhor |
| retail | 0.002 | 0,26 | 0,10 | 2,60× | -0,16 | melhor |
| retail | 0.005 | 0,26 | 0,11 | 2,46× | -0,16 | melhor |
| retail | 0.01 | 0,26 | 0,10 | 2,74× | -0,17 | melhor |

**Resumo (transferencia_h2d):** 24 configurações; média geométrica da razão 2,99× (mín. 1,00×, máx. 6,57×); soma 20,5 → 4,1 ms; 23 melhores, 0 piores, 1 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 0,02 | 0,05 | 0,42× | 0,03 | pior |
| T10I4D100K | 0.002 | 0,02 | 0,05 | 0,43× | 0,03 | pior |
| T10I4D100K | 0.005 | 0,02 | 0,05 | 0,42× | 0,03 | pior |
| T10I4D100K | 0.01 | 0,02 | 0,06 | 0,33× | 0,04 | pior |
| accidents | 0.3 | 0,05 | 0,10 | 0,47× | 0,05 | pior |
| accidents | 0.4 | 0,05 | 0,10 | 0,49× | 0,05 | pior |
| accidents | 0.6 | 0,04 | 0,10 | 0,35× | 0,07 | pior |
| accidents | 0.8 | 0,05 | 0,10 | 0,50× | 0,05 | pior |
| chess | 0.5 | 0,01 | 0,04 | 0,29× | 0,03 | pior |
| chess | 0.6 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| chess | 0.7 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| chess | 0.8 | 0,01 | 0,05 | 0,23× | 0,04 | pior |
| kosarak | 0.001 | 0,12 | 0,15 | 0,78× | 0,03 | pior |
| kosarak | 0.002 | 0,12 | 0,15 | 0,78× | 0,03 | pior |
| kosarak | 0.005 | 0,12 | 0,15 | 0,80× | 0,03 | pior |
| kosarak | 0.01 | 0,12 | 0,16 | 0,79× | 0,03 | pior |
| mushroom | 0.05 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| mushroom | 0.1 | 0,01 | 0,04 | 0,30× | 0,03 | pior |
| mushroom | 0.2 | 0,01 | 0,04 | 0,28× | 0,03 | pior |
| mushroom | 0.3 | 0,01 | 0,04 | 0,31× | 0,03 | pior |
| retail | 0.001 | 0,03 | 0,05 | 0,55× | 0,02 | pior |
| retail | 0.002 | 0,03 | 0,06 | 0,47× | 0,03 | pior |
| retail | 0.005 | 0,03 | 0,06 | 0,52× | 0,03 | pior |
| retail | 0.01 | 0,03 | 0,05 | 0,53× | 0,03 | pior |

**Resumo (contagem):** 24 configurações; média geométrica da razão 0,43× (mín. 0,23×, máx. 0,80×); soma 0,9 → 1,8 ms; 0 melhores, 24 piores, 0 dentro do ruído.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,12 | 1,06 | 1,05× | -0,06 | melhor |
| T10I4D100K | 0.002 | 0,83 | 0,77 | 1,07× | -0,06 | melhor |
| T10I4D100K | 0.005 | 0,58 | 0,58 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.01 | 0,35 | 0,38 | 0,92× | 0,03 | pior |
| accidents | 0.3 | 3,13 | 1,31 | 2,39× | -1,82 | melhor |
| accidents | 0.4 | 0,91 | 0,84 | 1,09× | -0,07 | melhor |
| accidents | 0.6 | 0,59 | 0,59 | 1,01× | -0,00 | ruído |
| accidents | 0.8 | 0,35 | 0,33 | 1,06× | -0,02 | ruído |
| chess | 0.5 | 7,04 | 3,84 | 1,83× | -3,20 | melhor |
| chess | 0.6 | 4,50 | 1,52 | 2,97× | -2,99 | melhor |
| chess | 0.7 | 1,48 | 1,12 | 1,31× | -0,35 | melhor |
| chess | 0.8 | 0,79 | 0,92 | 0,86× | 0,13 | ruído |
| kosarak | 0.001 | 15,22 | 3,83 | 3,97× | -11,39 | melhor |
| kosarak | 0.002 | 1,43 | 1,12 | 1,28× | -0,31 | melhor |
| kosarak | 0.005 | 0,37 | 0,35 | 1,06× | -0,02 | ruído |
| kosarak | 0.01 | 0,36 | 0,36 | 1,01× | -0,00 | ruído |
| mushroom | 0.05 | 20,32 | 11,42 | 1,78× | -8,89 | melhor |
| mushroom | 0.1 | 9,50 | 2,24 | 4,23× | -7,25 | melhor |
| mushroom | 0.2 | 1,80 | 1,16 | 1,55× | -0,64 | melhor |
| mushroom | 0.3 | 0,68 | 0,69 | 0,99× | 0,01 | ruído |
| retail | 0.001 | 0,47 | 0,44 | 1,06× | -0,03 | melhor |
| retail | 0.002 | 0,45 | 0,43 | 1,06× | -0,03 | ruído |
| retail | 0.005 | 0,35 | 0,33 | 1,06× | -0,02 | ruído |
| retail | 0.01 | 0,35 | 0,34 | 1,05× | -0,02 | melhor |

**Resumo (transferencia_d2h):** 24 configurações; média geométrica da razão 1,35× (mín. 0,86×, máx. 4,23×); soma 73,0 → 36,0 ms; 14 melhores, 1 piores, 9 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,73 | 0,62 | 2,81× | -1,12 | melhor |
| T10I4D100K | 0.002 | 1,70 | 0,36 | 4,70× | -1,34 | melhor |
| T10I4D100K | 0.005 | 1,73 | 0,14 | 12,73× | -1,60 | melhor |
| T10I4D100K | 0.01 | 1,59 | 0,16 | 10,16× | -1,43 | melhor |
| accidents | 0.3 | 2,28 | 2,59 | 0,88× | 0,31 | pior |
| accidents | 0.4 | 1,85 | 1,04 | 1,78× | -0,81 | melhor |
| accidents | 0.6 | 1,74 | 0,21 | 8,41× | -1,53 | melhor |
| accidents | 0.8 | 1,64 | 0,12 | 13,42× | -1,52 | melhor |
| chess | 0.5 | 7,34 | 15,56 | 0,47× | 8,22 | pior |
| chess | 0.6 | 2,87 | 5,30 | 0,54× | 2,42 | pior |
| chess | 0.7 | 1,90 | 1,32 | 1,44× | -0,58 | melhor |
| chess | 0.8 | 1,72 | 0,44 | 3,93× | -1,28 | melhor |
| kosarak | 0.001 | 6,00 | 14,01 | 0,43× | 8,01 | pior |
| kosarak | 0.002 | 1,82 | 1,22 | 1,49× | -0,60 | melhor |
| kosarak | 0.005 | 1,67 | 0,16 | 10,32× | -1,51 | melhor |
| kosarak | 0.01 | 1,64 | 0,13 | 12,91× | -1,51 | melhor |
| mushroom | 0.05 | 19,92 | 29,53 | 0,67× | 9,61 | pior |
| mushroom | 0.1 | 4,16 | 11,98 | 0,35× | 7,82 | pior |
| mushroom | 0.2 | 1,98 | 1,68 | 1,18× | -0,30 | melhor |
| mushroom | 0.3 | 1,68 | 0,20 | 8,54× | -1,48 | melhor |
| retail | 0.001 | 1,70 | 0,23 | 7,33× | -1,47 | melhor |
| retail | 0.002 | 1,62 | 0,15 | 10,47× | -1,46 | melhor |
| retail | 0.005 | 1,70 | 0,13 | 13,28× | -1,57 | melhor |
| retail | 0.01 | 1,64 | 0,11 | 15,06× | -1,53 | melhor |

**Resumo (escrita):** 24 configurações; média geométrica da razão 3,20× (mín. 0,35×, máx. 15,06×); soma 73,6 → 87,4 ms; 18 melhores, 6 piores, 0 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 14,22 | 11,82 | 1,20× | -2,41 | ruído |
| T10I4D100K | 0.002 | 12,89 | 11,77 | 1,10× | -1,12 | ruído |
| T10I4D100K | 0.005 | 12,57 | 9,61 | 1,31× | -2,96 | ruído |
| T10I4D100K | 0.01 | 10,56 | 13,07 | 0,81× | 2,52 | ruído |
| accidents | 0.3 | 88,58 | 86,71 | 1,02× | -1,87 | ruído |
| accidents | 0.4 | 56,71 | 49,19 | 1,15× | -7,52 | melhor |
| accidents | 0.6 | 36,75 | 29,40 | 1,25× | -7,35 | melhor |
| accidents | 0.8 | 28,70 | 20,82 | 1,38× | -7,88 | melhor |
| chess | 0.5 | 34,61 | 40,38 | 0,86× | 5,77 | pior |
| chess | 0.6 | 16,27 | 15,42 | 1,06× | -0,85 | melhor |
| chess | 0.7 | 9,23 | 7,95 | 1,16× | -1,28 | melhor |
| chess | 0.8 | 7,15 | 7,25 | 0,99× | 0,10 | ruído |
| kosarak | 0.001 | 79,70 | 70,10 | 1,14× | -9,60 | melhor |
| kosarak | 0.002 | 48,24 | 41,53 | 1,16× | -6,71 | melhor |
| kosarak | 0.005 | 38,47 | 30,20 | 1,27× | -8,27 | melhor |
| kosarak | 0.01 | 36,25 | 29,23 | 1,24× | -7,02 | melhor |
| mushroom | 0.05 | 67,30 | 68,03 | 0,99× | 0,73 | ruído |
| mushroom | 0.1 | 26,12 | 26,37 | 0,99× | 0,25 | ruído |
| mushroom | 0.2 | 12,41 | 11,35 | 1,09× | -1,07 | melhor |
| mushroom | 0.3 | 7,48 | 5,99 | 1,25× | -1,49 | melhor |
| retail | 0.001 | 11,51 | 10,90 | 1,06× | -0,61 | ruído |
| retail | 0.002 | 12,37 | 11,32 | 1,09× | -1,05 | ruído |
| retail | 0.005 | 12,56 | 9,72 | 1,29× | -2,83 | ruído |
| retail | 0.01 | 9,78 | 8,46 | 1,16× | -1,31 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,12× (mín. 0,81×, máx. 1,38×); soma 690,4 → 626,6 ms; 11 melhores, 1 piores, 12 dentro do ruído.

