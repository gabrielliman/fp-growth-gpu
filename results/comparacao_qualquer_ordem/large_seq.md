Comparação `results/large/raw.csv` (seq) → `results/tmp/any_large/raw.csv` (seq). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### escrita

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 44,12 | 8,17 | 5,40× | -35,96 | melhor |
| T10I4D10M | 0.0002 | 11,92 | 2,50 | 4,76× | -9,42 | melhor |
| T10I4D10M | 0.001 | 3,89 | 0,85 | 4,60× | -3,05 | melhor |
| T40I10D1M | 0.0025 | 1.956,71 | 240,43 | 8,14× | -1.716,28 | melhor |
| T40I10D1M | 0.005 | 449,02 | 58,97 | 7,61× | -390,05 | melhor |
| T40I10D1M | 0.01 | 2,87 | 0,70 | 4,11× | -2,17 | melhor |
| kosarak | 0.00085 | 3.065,90 | 313,13 | 9,79× | -2.752,77 | melhor |
| kosarak | 0.001 | 261,70 | 29,79 | 8,78× | -231,91 | melhor |
| kosarak | 0.002 | 6,51 | 1,20 | 5,41× | -5,30 | melhor |
| kosarak_x2 | 0.00085 | 3.076,28 | 317,26 | 9,70× | -2.759,02 | melhor |
| kosarak_x2 | 0.001 | 260,41 | 29,78 | 8,74× | -230,63 | melhor |
| kosarak_x2 | 0.002 | 6,42 | 1,21 | 5,32× | -5,21 | melhor |
| kosarak_x4 | 0.00085 | 3.064,41 | 315,34 | 9,72× | -2.749,07 | melhor |
| kosarak_x4 | 0.001 | 260,58 | 29,66 | 8,79× | -230,92 | melhor |
| kosarak_x4 | 0.002 | 6,51 | 1,23 | 5,29× | -5,28 | melhor |
| kosarak_x8 | 0.00085 | 3.050,35 | 316,84 | 9,63× | -2.733,51 | melhor |
| kosarak_x8 | 0.001 | 263,61 | 29,78 | 8,85× | -233,82 | melhor |
| kosarak_x8 | 0.002 | 6,66 | 1,26 | 5,28× | -5,40 | melhor |
| webdocs | 0.08 | 473,23 | 49,38 | 9,58× | -423,85 | melhor |
| webdocs | 0.1 | 41,11 | 6,54 | 6,29× | -34,57 | melhor |
| webdocs | 0.2 | 1,48 | 0,18 | 8,34× | -1,30 | melhor |

**Resumo (escrita):** 21 configurações; média geométrica da razão 7,05× (mín. 4,11×, máx. 9,79×); soma 16.313,7 → 1.754,2 ms; 21 melhores, 0 piores, 0 dentro do ruído.

### transferencia_d2h

Sem configurações em comum.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D10M | 0.0001 | 49.613,27 | 49.724,63 | 1,00× | 111,36 | ruído |
| T10I4D10M | 0.0002 | 41.376,15 | 40.954,69 | 1,01× | -421,46 | ruído |
| T10I4D10M | 0.001 | 28.995,25 | 29.054,21 | 1,00× | 58,96 | ruído |
| T40I10D1M | 0.0025 | 107.698,28 | 105.537,37 | 1,02× | -2.160,91 | melhor |
| T40I10D1M | 0.005 | 65.451,44 | 64.575,89 | 1,01× | -875,55 | ruído |
| T40I10D1M | 0.01 | 35.053,46 | 35.567,47 | 0,99× | 514,01 | ruído |
| kosarak | 0.00085 | 9.147,44 | 6.430,34 | 1,42× | -2.717,10 | melhor |
| kosarak | 0.001 | 1.811,11 | 1.609,09 | 1,13× | -202,02 | melhor |
| kosarak | 0.002 | 646,30 | 649,09 | 1,00× | 2,79 | ruído |
| kosarak_x2 | 0.00085 | 9.499,04 | 6.777,43 | 1,40× | -2.721,60 | melhor |
| kosarak_x2 | 0.001 | 2.133,20 | 1.911,05 | 1,12× | -222,15 | melhor |
| kosarak_x2 | 0.002 | 845,86 | 836,36 | 1,01× | -9,50 | ruído |
| kosarak_x4 | 0.00085 | 10.173,79 | 7.408,93 | 1,37× | -2.764,85 | melhor |
| kosarak_x4 | 0.001 | 2.791,59 | 2.552,37 | 1,09× | -239,22 | melhor |
| kosarak_x4 | 0.002 | 1.253,84 | 1.232,25 | 1,02× | -21,59 | ruído |
| kosarak_x8 | 0.00085 | 11.577,28 | 8.767,06 | 1,32× | -2.810,22 | melhor |
| kosarak_x8 | 0.001 | 4.105,05 | 3.838,74 | 1,07× | -266,31 | melhor |
| kosarak_x8 | 0.002 | 2.064,74 | 2.073,79 | 1,00× | 9,05 | ruído |
| webdocs | 0.08 | 108.917,80 | 108.685,83 | 1,00× | -231,97 | ruído |
| webdocs | 0.1 | 59.601,17 | 60.586,96 | 0,98× | 985,79 | pior |
| webdocs | 0.2 | 5.744,38 | 5.796,38 | 0,99× | 52,00 | pior |

**Resumo (total):** 21 configurações; média geométrica da razão 1,08× (mín. 0,98×, máx. 1,42×); soma 558.500,4 → 544.569,9 ms; 9 melhores, 2 piores, 10 dentro do ruído.

