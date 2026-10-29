Comparação `results/large/raw.csv` (gpu_apriori) → `results/tmp/e3_large/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### leitura

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 174,26 | 183,26 | 0,95× | 9,00 | ruído |
| T10I4D10M | 0.0002 | 172,36 | 184,77 | 0,93× | 12,41 | pior |
| T10I4D10M | 0.001 | 164,68 | 187,19 | 0,88× | 22,51 | ruído |
| T40I10D1M | 0.0025 | 56,55 | 60,01 | 0,94× | 3,45 | pior |
| T40I10D1M | 0.005 | 56,37 | 60,68 | 0,93× | 4,31 | ruído |
| T40I10D1M | 0.01 | 56,69 | 61,28 | 0,93× | 4,59 | pior |
| kosarak | 0.00085 | 19,77 | 19,66 | 1,01× | -0,11 | ruído |
| kosarak | 0.001 | 20,03 | 19,72 | 1,02× | -0,31 | ruído |
| kosarak | 0.002 | 19,52 | 19,64 | 0,99× | 0,12 | ruído |
| kosarak_x2 | 0.00085 | 38,15 | 40,28 | 0,95× | 2,13 | pior |
| kosarak_x2 | 0.001 | 38,47 | 40,07 | 0,96× | 1,60 | ruído |
| kosarak_x2 | 0.002 | 38,02 | 39,95 | 0,95× | 1,93 | pior |
| kosarak_x4 | 0.00085 | 73,56 | 79,09 | 0,93× | 5,53 | pior |
| kosarak_x4 | 0.001 | 73,46 | 79,27 | 0,93× | 5,81 | pior |
| kosarak_x4 | 0.002 | 75,46 | 77,03 | 0,98× | 1,57 | ruído |
| kosarak_x8 | 0.00085 | 153,48 | 157,52 | 0,97× | 4,04 | ruído |
| kosarak_x8 | 0.001 | 149,60 | 155,46 | 0,96× | 5,86 | ruído |
| kosarak_x8 | 0.002 | 149,80 | 154,81 | 0,97× | 5,01 | ruído |
| webdocs | 0.08 | 358,12 | 393,19 | 0,91× | 35,07 | pior |
| webdocs | 0.1 | 360,07 | 388,01 | 0,93× | 27,94 | ruído |
| webdocs | 0.2 | 366,07 | 387,80 | 0,94× | 21,73 | ruído |

**Resumo (leitura):** 21 configurações; média geométrica da razão 0,95× (mín. 0,88×, máx. 1,02×); soma 2.614,5 → 2.788,7 ms; 0 melhores, 8 piores, 13 dentro do ruído.

### transferencia_h2d

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 51,58 | 52,12 | 0,99× | 0,54 | pior |
| T10I4D10M | 0.0002 | 51,56 | 51,91 | 0,99× | 0,35 | ruído |
| T10I4D10M | 0.001 | 47,58 | 48,04 | 0,99× | 0,46 | ruído |
| T40I10D1M | 0.0025 | 5,89 | 5,81 | 1,01× | -0,08 | ruído |
| T40I10D1M | 0.005 | 5,41 | 5,47 | 0,99× | 0,06 | ruído |
| T40I10D1M | 0.01 | 5,00 | 5,01 | 1,00× | 0,02 | ruído |
| kosarak | 0.00085 | 9,07 | 9,38 | 0,97× | 0,31 | ruído |
| kosarak | 0.001 | 7,83 | 8,18 | 0,96× | 0,36 | ruído |
| kosarak | 0.002 | 3,81 | 3,78 | 1,01× | -0,03 | ruído |
| kosarak_x2 | 0.00085 | 17,86 | 18,07 | 0,99× | 0,20 | ruído |
| kosarak_x2 | 0.001 | 15,58 | 15,50 | 1,00× | -0,07 | ruído |
| kosarak_x2 | 0.002 | 7,16 | 7,20 | 0,99× | 0,04 | ruído |
| kosarak_x4 | 0.00085 | 35,05 | 35,53 | 0,99× | 0,47 | pior |
| kosarak_x4 | 0.001 | 30,32 | 30,64 | 0,99× | 0,32 | ruído |
| kosarak_x4 | 0.002 | 13,48 | 13,64 | 0,99× | 0,16 | ruído |
| kosarak_x8 | 0.00085 | 69,70 | 69,50 | 1,00× | -0,20 | ruído |
| kosarak_x8 | 0.001 | 59,80 | 59,74 | 1,00× | -0,05 | ruído |
| kosarak_x8 | 0.002 | 26,75 | 26,69 | 1,00× | -0,06 | ruído |
| webdocs | 0.08 | 4,09 | 4,01 | 1,02× | -0,08 | ruído |
| webdocs | 0.1 | 3,01 | 3,01 | 1,00× | -0,00 | ruído |
| webdocs | 0.2 | 0,79 | 0,80 | 0,99× | 0,01 | ruído |

**Resumo (transferencia_h2d):** 21 configurações; média geométrica da razão 0,99× (mín. 0,96×, máx. 1,02×); soma 471,3 → 474,0 ms; 0 melhores, 2 piores, 19 dentro do ruído.

### contagem

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 42,61 | 42,52 | 1,00× | -0,08 | ruído |
| T10I4D10M | 0.0002 | 42,29 | 42,11 | 1,00× | -0,18 | ruído |
| T10I4D10M | 0.001 | 42,90 | 42,31 | 1,01× | -0,59 | ruído |
| T40I10D1M | 0.0025 | 16,36 | 16,25 | 1,01× | -0,11 | ruído |
| T40I10D1M | 0.005 | 16,32 | 16,51 | 0,99× | 0,19 | ruído |
| T40I10D1M | 0.01 | 16,23 | 16,26 | 1,00× | 0,03 | ruído |
| kosarak | 0.00085 | 4,18 | 3,99 | 1,05× | -0,19 | ruído |
| kosarak | 0.001 | 3,97 | 3,99 | 1,00× | 0,02 | ruído |
| kosarak | 0.002 | 4,05 | 3,98 | 1,02× | -0,07 | ruído |
| kosarak_x2 | 0.00085 | 7,24 | 7,51 | 0,96× | 0,28 | ruído |
| kosarak_x2 | 0.001 | 7,44 | 7,22 | 1,03× | -0,21 | melhor |
| kosarak_x2 | 0.002 | 7,18 | 7,47 | 0,96× | 0,29 | ruído |
| kosarak_x4 | 0.00085 | 14,42 | 14,45 | 1,00× | 0,03 | ruído |
| kosarak_x4 | 0.001 | 14,46 | 14,58 | 0,99× | 0,13 | ruído |
| kosarak_x4 | 0.002 | 14,37 | 14,36 | 1,00× | -0,00 | ruído |
| kosarak_x8 | 0.00085 | 28,90 | 28,62 | 1,01× | -0,28 | ruído |
| kosarak_x8 | 0.001 | 28,71 | 29,03 | 0,99× | 0,32 | ruído |
| kosarak_x8 | 0.002 | 28,76 | 29,32 | 0,98× | 0,56 | ruído |
| webdocs | 0.08 | 178,58 | 177,99 | 1,00× | -0,59 | ruído |
| webdocs | 0.1 | 180,52 | 178,85 | 1,01× | -1,67 | ruído |
| webdocs | 0.2 | 182,53 | 179,54 | 1,02× | -2,99 | ruído |

**Resumo (contagem):** 21 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,05×); soma 882,0 → 876,9 ms; 1 melhores, 0 piores, 20 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 22,74 | 23,15 | 0,98× | 0,40 | ruído |
| T10I4D10M | 0.0002 | 11,18 | 10,44 | 1,07× | -0,74 | ruído |
| T10I4D10M | 0.001 | 3,75 | 3,73 | 1,00× | -0,02 | ruído |
| T40I10D1M | 0.0025 | 1.093,22 | 1.087,99 | 1,00× | -5,23 | ruído |
| T40I10D1M | 0.005 | 246,36 | 235,86 | 1,04× | -10,51 | ruído |
| T40I10D1M | 0.01 | 3,33 | 2,94 | 1,13× | -0,39 | melhor |
| kosarak | 0.00085 | 1.323,09 | 1.317,49 | 1,00× | -5,60 | ruído |
| kosarak | 0.001 | 87,30 | 90,35 | 0,97× | 3,05 | ruído |
| kosarak | 0.002 | 8,66 | 6,05 | 1,43× | -2,62 | ruído |
| kosarak_x2 | 0.00085 | 1.339,50 | 1.324,51 | 1,01× | -14,98 | ruído |
| kosarak_x2 | 0.001 | 91,64 | 91,60 | 1,00× | -0,04 | ruído |
| kosarak_x2 | 0.002 | 8,07 | 7,32 | 1,10× | -0,75 | ruído |
| kosarak_x4 | 0.00085 | 1.352,48 | 1.341,15 | 1,01× | -11,33 | ruído |
| kosarak_x4 | 0.001 | 94,93 | 90,43 | 1,05× | -4,50 | ruído |
| kosarak_x4 | 0.002 | 7,19 | 5,84 | 1,23× | -1,36 | ruído |
| kosarak_x8 | 0.00085 | 1.342,01 | 1.323,78 | 1,01× | -18,23 | ruído |
| kosarak_x8 | 0.001 | 87,43 | 86,31 | 1,01× | -1,12 | ruído |
| kosarak_x8 | 0.002 | 6,87 | 5,97 | 1,15× | -0,90 | ruído |
| webdocs | 0.08 | 197,59 | 196,00 | 1,01× | -1,59 | ruído |
| webdocs | 0.1 | 20,03 | 20,62 | 0,97× | 0,59 | ruído |
| webdocs | 0.2 | 1,54 | 0,29 | 5,30× | -1,25 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,14× (mín. 0,97×, máx. 5,30×); soma 7.348,9 → 7.271,8 ms; 2 melhores, 0 piores, 19 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 12.983,14 | 13.088,49 | 0,99× | 105,35 | pior |
| T10I4D10M | 0.0002 | 5.076,85 | 5.117,90 | 0,99× | 41,05 | ruído |
| T10I4D10M | 0.001 | 1.869,44 | 1.927,80 | 0,97× | 58,35 | pior |
| T40I10D1M | 0.0025 | 5.356,50 | 5.378,77 | 1,00× | 22,27 | ruído |
| T40I10D1M | 0.005 | 1.669,35 | 1.677,38 | 1,00× | 8,03 | ruído |
| T40I10D1M | 0.01 | 661,12 | 664,68 | 0,99× | 3,56 | ruído |
| kosarak | 0.00085 | 5.081,98 | 5.138,34 | 0,99× | 56,36 | ruído |
| kosarak | 0.001 | 661,72 | 667,81 | 0,99× | 6,09 | ruído |
| kosarak | 0.002 | 155,84 | 154,73 | 1,01× | -1,12 | ruído |
| kosarak_x2 | 0.00085 | 6.672,33 | 6.706,90 | 0,99× | 34,57 | ruído |
| kosarak_x2 | 0.001 | 1.043,81 | 1.061,65 | 0,98× | 17,84 | ruído |
| kosarak_x2 | 0.002 | 277,09 | 280,08 | 0,99× | 2,99 | ruído |
| kosarak_x4 | 0.00085 | 10.004,93 | 10.013,84 | 1,00× | 8,91 | ruído |
| kosarak_x4 | 0.001 | 1.740,19 | 1.769,07 | 0,98× | 28,88 | ruído |
| kosarak_x4 | 0.002 | 531,20 | 540,91 | 0,98× | 9,70 | ruído |
| kosarak_x8 | 0.00085 | 16.954,40 | 16.936,98 | 1,00× | -17,42 | ruído |
| kosarak_x8 | 0.001 | 3.227,73 | 3.211,65 | 1,01× | -16,08 | ruído |
| kosarak_x8 | 0.002 | 1.041,94 | 1.042,02 | 1,00× | 0,08 | ruído |
| webdocs | 0.08 | 3.544,89 | 3.560,55 | 1,00× | 15,66 | ruído |
| webdocs | 0.1 | 2.217,95 | 2.228,42 | 1,00× | 10,47 | ruído |
| webdocs | 0.2 | 1.233,12 | 1.245,70 | 0,99× | 12,58 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 0,99× (mín. 0,97×, máx. 1,01×); soma 82.005,5 → 82.413,7 ms; 0 melhores, 2 piores, 19 dentro do ruído.

