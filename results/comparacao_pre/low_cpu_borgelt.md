Comparação `results/pre_pre/low_support/raw.csv` (cpu_borgelt) → `results/low_support/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

Sem configurações em comum.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 14,97 | 15,72 | 0,95× | 0,75 | ruído |
| T10I4D100K | 5e-05 | 16,17 | 16,09 | 1,01× | -0,09 | ruído |
| T10I4D100K | 0.0001 | 14,94 | 15,51 | 0,96× | 0,56 | ruído |
| T10I4D100K | 0.0002 | 16,06 | 15,29 | 1,05× | -0,78 | ruído |
| accidents | 0.1 | 207,50 | 207,93 | 1,00× | 0,43 | ruído |
| accidents | 0.15 | 201,07 | 199,88 | 1,01× | -1,18 | ruído |
| accidents | 0.2 | 187,44 | 185,43 | 1,01× | -2,01 | ruído |
| accidents | 0.3 | 172,74 | 172,35 | 1,00× | -0,39 | ruído |
| chess | 0.35 | 1,27 | 1,27 | 1,00× | -0,00 | ruído |
| chess | 0.4 | 1,28 | 1,32 | 0,97× | 0,04 | pior |
| chess | 0.45 | 1,31 | 1,33 | 0,99× | 0,01 | ruído |
| chess | 0.5 | 1,41 | 1,39 | 1,01× | -0,02 | ruído |
| kosarak | 0.00085 | 187,60 | 188,16 | 1,00× | 0,56 | ruído |
| kosarak | 0.0009 | 187,10 | 186,03 | 1,01× | -1,08 | ruído |
| kosarak | 0.001 | 184,48 | 184,37 | 1,00× | -0,12 | ruído |
| kosarak | 0.002 | 173,90 | 173,63 | 1,00× | -0,27 | ruído |
| mushroom | 0.01 | 1,68 | 1,74 | 0,97× | 0,06 | ruído |
| mushroom | 0.02 | 1,69 | 1,72 | 0,98× | 0,03 | ruído |
| mushroom | 0.03 | 1,72 | 1,66 | 1,03× | -0,05 | ruído |
| mushroom | 0.05 | 1,64 | 1,70 | 0,97× | 0,06 | ruído |
| retail | 3e-05 | 16,82 | 16,85 | 1,00× | 0,03 | ruído |
| retail | 5e-05 | 15,77 | 16,04 | 0,98× | 0,27 | ruído |
| retail | 0.0001 | 15,18 | 15,90 | 0,95× | 0,73 | ruído |
| retail | 0.0002 | 14,68 | 15,30 | 0,96× | 0,62 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 0,99× (mín. 0,95×, máx. 1,05×); soma 1.638,4 → 1.636,6 ms; 0 melhores, 1 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 648,90 | 656,81 | 0,99× | 7,91 | ruído |
| T10I4D100K | 5e-05 | 412,46 | 412,82 | 1,00× | 0,36 | ruído |
| T10I4D100K | 0.0001 | 278,04 | 278,60 | 1,00× | 0,57 | ruído |
| T10I4D100K | 0.0002 | 208,28 | 205,20 | 1,01× | -3,07 | ruído |
| accidents | 0.1 | 2.471,17 | 2.460,74 | 1,00× | -10,42 | ruído |
| accidents | 0.15 | 1.340,77 | 1.322,40 | 1,01× | -18,37 | ruído |
| accidents | 0.2 | 868,35 | 875,13 | 0,99× | 6,78 | ruído |
| accidents | 0.3 | 441,41 | 442,82 | 1,00× | 1,41 | ruído |
| chess | 0.35 | 385,01 | 387,00 | 0,99× | 2,00 | ruído |
| chess | 0.4 | 174,19 | 174,11 | 1,00× | -0,08 | ruído |
| chess | 0.45 | 84,30 | 83,70 | 1,01× | -0,60 | ruído |
| chess | 0.5 | 43,27 | 42,22 | 1,02× | -1,05 | ruído |
| kosarak | 0.00085 | 2.101,78 | 2.095,62 | 1,00× | -6,17 | ruído |
| kosarak | 0.0009 | 1.800,48 | 1.792,92 | 1,00× | -7,57 | ruído |
| kosarak | 0.001 | 1.609,87 | 1.598,07 | 1,01× | -11,80 | melhor |
| kosarak | 0.002 | 968,05 | 966,24 | 1,00× | -1,81 | ruído |
| mushroom | 0.01 | 1.649,74 | 1.650,74 | 1,00× | 1,00 | ruído |
| mushroom | 0.02 | 415,60 | 417,87 | 0,99× | 2,27 | pior |
| mushroom | 0.03 | 188,44 | 188,95 | 1,00× | 0,51 | ruído |
| mushroom | 0.05 | 75,36 | 75,45 | 1,00× | 0,09 | ruído |
| retail | 3e-05 | 816,07 | 819,18 | 1,00× | 3,11 | ruído |
| retail | 5e-05 | 263,41 | 265,62 | 0,99× | 2,20 | ruído |
| retail | 0.0001 | 164,79 | 165,25 | 1,00× | 0,46 | ruído |
| retail | 0.0002 | 123,52 | 123,68 | 1,00× | 0,16 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,02×); soma 17.533,3 → 17.501,2 ms; 1 melhores, 1 piores, 22 dentro do ruído.

