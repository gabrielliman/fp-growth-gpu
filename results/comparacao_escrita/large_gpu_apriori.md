Comparação `results/large/raw.csv` (gpu_apriori) → `results/tmp/write_large/raw.csv` (gpu_apriori). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 46,67 | 22,74 | 2,05× | -23,93 | melhor |
| T10I4D10M | 0.0002 | 11,87 | 11,18 | 1,06× | -0,70 | ruído |
| T10I4D10M | 0.001 | 3,60 | 3,75 | 0,96× | 0,15 | pior |
| T40I10D1M | 0.0025 | 1.996,40 | 1.093,22 | 1,83× | -903,17 | melhor |
| T40I10D1M | 0.005 | 465,52 | 246,36 | 1,89× | -219,16 | melhor |
| T40I10D1M | 0.01 | 3,10 | 3,33 | 0,93× | 0,23 | pior |
| kosarak | 0.00085 | 2.673,49 | 1.323,09 | 2,02× | -1.350,41 | melhor |
| kosarak | 0.001 | 199,85 | 87,30 | 2,29× | -112,55 | melhor |
| kosarak | 0.002 | 7,08 | 8,66 | 0,82× | 1,58 | ruído |
| kosarak_x2 | 0.00085 | 2.637,29 | 1.339,50 | 1,97× | -1.297,79 | melhor |
| kosarak_x2 | 0.001 | 200,36 | 91,64 | 2,19× | -108,72 | melhor |
| kosarak_x2 | 0.002 | 7,01 | 8,07 | 0,87× | 1,07 | ruído |
| kosarak_x4 | 0.00085 | 2.667,48 | 1.352,48 | 1,97× | -1.315,00 | melhor |
| kosarak_x4 | 0.001 | 199,34 | 94,93 | 2,10× | -104,40 | melhor |
| kosarak_x4 | 0.002 | 6,49 | 7,19 | 0,90× | 0,71 | ruído |
| kosarak_x8 | 0.00085 | 2.682,36 | 1.342,01 | 2,00× | -1.340,35 | melhor |
| kosarak_x8 | 0.001 | 198,91 | 87,43 | 2,28× | -111,48 | melhor |
| kosarak_x8 | 0.002 | 5,92 | 6,87 | 0,86× | 0,96 | pior |
| webdocs | 0.08 | 398,59 | 197,59 | 2,02× | -200,99 | melhor |
| webdocs | 0.1 | 40,78 | 20,03 | 2,04× | -20,75 | melhor |
| webdocs | 0.2 | 1,51 | 1,54 | 0,98× | 0,03 | ruído |

**Resumo (escrita):** 21 configurações; média geométrica da razão 1,51× (mín. 0,82×, máx. 2,29×); soma 14.453,6 → 7.348,9 ms; 13 melhores, 3 piores, 5 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 12.991,14 | 12.983,14 | 1,00× | -8,01 | ruído |
| T10I4D10M | 0.0002 | 5.060,99 | 5.076,85 | 1,00× | 15,85 | ruído |
| T10I4D10M | 0.001 | 1.872,89 | 1.869,44 | 1,00× | -3,45 | ruído |
| T40I10D1M | 0.0025 | 6.259,21 | 5.356,50 | 1,17× | -902,71 | melhor |
| T40I10D1M | 0.005 | 1.903,68 | 1.669,35 | 1,14× | -234,33 | melhor |
| T40I10D1M | 0.01 | 663,36 | 661,12 | 1,00× | -2,24 | ruído |
| kosarak | 0.00085 | 6.535,05 | 5.081,98 | 1,29× | -1.453,07 | melhor |
| kosarak | 0.001 | 768,88 | 661,72 | 1,16× | -107,15 | melhor |
| kosarak | 0.002 | 154,75 | 155,84 | 0,99× | 1,10 | ruído |
| kosarak_x2 | 0.00085 | 7.990,24 | 6.672,33 | 1,20× | -1.317,92 | melhor |
| kosarak_x2 | 0.001 | 1.150,84 | 1.043,81 | 1,10× | -107,03 | melhor |
| kosarak_x2 | 0.002 | 274,87 | 277,09 | 0,99× | 2,21 | ruído |
| kosarak_x4 | 0.00085 | 11.346,82 | 10.004,93 | 1,13× | -1.341,89 | melhor |
| kosarak_x4 | 0.001 | 1.838,45 | 1.740,19 | 1,06× | -98,26 | melhor |
| kosarak_x4 | 0.002 | 533,45 | 531,20 | 1,00× | -2,24 | ruído |
| kosarak_x8 | 0.00085 | 18.260,69 | 16.954,40 | 1,08× | -1.306,28 | melhor |
| kosarak_x8 | 0.001 | 3.324,93 | 3.227,73 | 1,03× | -97,20 | melhor |
| kosarak_x8 | 0.002 | 1.042,60 | 1.041,94 | 1,00× | -0,65 | ruído |
| webdocs | 0.08 | 3.733,87 | 3.544,89 | 1,05× | -188,97 | melhor |
| webdocs | 0.1 | 2.222,58 | 2.217,95 | 1,00× | -4,63 | ruído |
| webdocs | 0.2 | 1.219,18 | 1.233,12 | 0,99× | 13,95 | ruído |

**Resumo (total):** 21 configurações; média geométrica da razão 1,06× (mín. 0,99×, máx. 1,29×); soma 89.148,5 → 82.005,5 ms; 11 melhores, 0 piores, 10 dentro do ruído.

