Comparação `results/tmp/e3_large/raw.csv` (gpu_dynamic) → `results/tmp/e3b_large/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 24,40 | 24,50 | 1,00× | 0,11 | ruído |
| T10I4D10M | 0.0002 | 13,42 | 13,50 | 0,99× | 0,08 | ruído |
| T10I4D10M | 0.001 | 1,07 | 1,10 | 0,97× | 0,03 | ruído |
| T40I10D1M | 0.0025 | 64,14 | 64,84 | 0,99× | 0,70 | ruído |
| T40I10D1M | 0.005 | 31,45 | 31,35 | 1,00× | -0,10 | ruído |
| T40I10D1M | 0.01 | 9,13 | 9,08 | 1,00× | -0,04 | ruído |
| kosarak | 0.00085 | 35,86 | 36,07 | 0,99× | 0,22 | pior |
| kosarak | 0.001 | 3,81 | 3,90 | 0,98× | 0,10 | pior |
| kosarak | 0.002 | 1,09 | 1,15 | 0,95× | 0,06 | ruído |
| kosarak_x2 | 0.00085 | 36,17 | 36,52 | 0,99× | 0,36 | pior |
| kosarak_x2 | 0.001 | 3,78 | 3,95 | 0,96× | 0,17 | ruído |
| kosarak_x2 | 0.002 | 1,10 | 1,13 | 0,97× | 0,03 | ruído |
| kosarak_x4 | 0.00085 | 36,30 | 36,56 | 0,99× | 0,26 | ruído |
| kosarak_x4 | 0.001 | 3,78 | 3,92 | 0,97× | 0,13 | pior |
| kosarak_x4 | 0.002 | 1,09 | 1,13 | 0,96× | 0,04 | pior |
| kosarak_x8 | 0.00085 | 36,23 | 36,51 | 0,99× | 0,28 | pior |
| kosarak_x8 | 0.001 | 3,78 | 3,85 | 0,98× | 0,07 | pior |
| kosarak_x8 | 0.002 | 1,08 | 1,14 | 0,95× | 0,06 | pior |
| webdocs | 0.08 | 63,35 | 63,28 | 1,00× | -0,07 | ruído |
| webdocs | 0.1 | 23,90 | 24,13 | 0,99× | 0,24 | ruído |
| webdocs | 0.2 | 3,08 | 3,10 | 0,99× | 0,02 | ruído |

**Resumo (transferencia_d2h):** 21 configurações; média geométrica da razão 0,98× (mín. 0,95×, máx. 1,00×); soma 398,0 → 400,7 ms; 0 melhores, 8 piores, 13 dentro do ruído.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 3,17 | 2,94 | 1,08× | -0,23 | ruído |
| T10I4D10M | 0.0002 | 1,38 | 1,37 | 1,01× | -0,02 | ruído |
| T10I4D10M | 0.001 | 0,78 | 0,74 | 1,05× | -0,04 | ruído |
| T40I10D1M | 0.0025 | 52,07 | 41,35 | 1,26× | -10,73 | melhor |
| T40I10D1M | 0.005 | 17,32 | 10,85 | 1,60× | -6,47 | melhor |
| T40I10D1M | 0.01 | 0,45 | 0,44 | 1,02× | -0,01 | ruído |
| kosarak | 0.00085 | 68,83 | 53,67 | 1,28× | -15,16 | melhor |
| kosarak | 0.001 | 14,41 | 7,25 | 1,99× | -7,15 | melhor |
| kosarak | 0.002 | 1,22 | 1,02 | 1,19× | -0,19 | melhor |
| kosarak_x2 | 0.00085 | 70,56 | 55,14 | 1,28× | -15,42 | melhor |
| kosarak_x2 | 0.001 | 14,64 | 7,14 | 2,05× | -7,50 | melhor |
| kosarak_x2 | 0.002 | 1,18 | 1,16 | 1,02× | -0,02 | ruído |
| kosarak_x4 | 0.00085 | 67,59 | 54,97 | 1,23× | -12,62 | melhor |
| kosarak_x4 | 0.001 | 13,93 | 6,84 | 2,04× | -7,10 | melhor |
| kosarak_x4 | 0.002 | 1,07 | 0,97 | 1,10× | -0,10 | melhor |
| kosarak_x8 | 0.00085 | 68,88 | 54,69 | 1,26× | -14,19 | melhor |
| kosarak_x8 | 0.001 | 13,03 | 6,81 | 1,91× | -6,21 | melhor |
| kosarak_x8 | 0.002 | 1,14 | 1,11 | 1,03× | -0,03 | ruído |
| webdocs | 0.08 | 17,98 | 9,39 | 1,92× | -8,60 | melhor |
| webdocs | 0.1 | 3,42 | 3,38 | 1,01× | -0,03 | ruído |
| webdocs | 0.2 | 0,25 | 0,22 | 1,14× | -0,03 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,31× (mín. 1,01×, máx. 2,05×); soma 433,3 → 321,4 ms; 13 melhores, 0 piores, 8 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 2.732,74 | 2.705,28 | 1,01× | -27,46 | melhor |
| T10I4D10M | 0.0002 | 1.298,69 | 1.278,90 | 1,02× | -19,79 | ruído |
| T10I4D10M | 0.001 | 384,89 | 375,18 | 1,03× | -9,70 | ruído |
| T40I10D1M | 0.0025 | 4.409,59 | 4.328,72 | 1,02× | -80,87 | ruído |
| T40I10D1M | 0.005 | 2.055,28 | 2.044,91 | 1,01× | -10,38 | ruído |
| T40I10D1M | 0.01 | 695,96 | 690,00 | 1,01× | -5,97 | ruído |
| kosarak | 0.00085 | 419,22 | 403,49 | 1,04× | -15,73 | melhor |
| kosarak | 0.001 | 69,97 | 62,73 | 1,12× | -7,24 | melhor |
| kosarak | 0.002 | 40,98 | 41,38 | 0,99× | 0,40 | ruído |
| kosarak_x2 | 0.00085 | 444,35 | 428,75 | 1,04× | -15,59 | melhor |
| kosarak_x2 | 0.001 | 93,73 | 87,74 | 1,07× | -5,99 | melhor |
| kosarak_x2 | 0.002 | 64,31 | 64,12 | 1,00× | -0,19 | ruído |
| kosarak_x4 | 0.00085 | 490,95 | 512,46 | 0,96× | 21,51 | ruído |
| kosarak_x4 | 0.001 | 141,84 | 132,02 | 1,07× | -9,83 | melhor |
| kosarak_x4 | 0.002 | 109,27 | 109,06 | 1,00× | -0,20 | ruído |
| kosarak_x8 | 0.00085 | 583,89 | 566,30 | 1,03× | -17,59 | ruído |
| kosarak_x8 | 0.001 | 230,15 | 219,70 | 1,05× | -10,46 | melhor |
| kosarak_x8 | 0.002 | 196,23 | 196,12 | 1,00× | -0,12 | ruído |
| webdocs | 0.08 | 12.129,95 | 12.080,19 | 1,00× | -49,76 | ruído |
| webdocs | 0.1 | 4.239,11 | 4.168,57 | 1,02× | -70,53 | melhor |
| webdocs | 0.2 | 657,57 | 645,98 | 1,02× | -11,59 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,02× (mín. 0,96×, máx. 1,12×); soma 31.488,7 → 31.141,6 ms; 8 melhores, 0 piores, 13 dentro do ruído.

