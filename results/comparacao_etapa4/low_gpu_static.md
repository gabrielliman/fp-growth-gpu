Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/e4_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### construcao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 1,08 | 1,09 | 0,99× | 0,01 | ruído |
| T10I4D100K | 5e-05 | 1,14 | 1,15 | 1,00× | 0,00 | ruído |
| T10I4D100K | 0.0001 | 1,17 | 1,15 | 1,02× | -0,02 | ruído |
| T10I4D100K | 0.0002 | 1,08 | 1,16 | 0,92× | 0,09 | ruído |
| accidents | 0.1 | 5,90 | 2,90 | 2,04× | -3,00 | melhor |
| accidents | 0.15 | 5,69 | 2,48 | 2,30× | -3,22 | melhor |
| accidents | 0.2 | 5,48 | 2,29 | 2,40× | -3,20 | melhor |
| accidents | 0.3 | 5,06 | 1,78 | 2,84× | -3,27 | melhor |
| chess | 0.35 | 1,27 | 1,28 | 0,99× | 0,01 | ruído |
| chess | 0.4 | 1,26 | 1,28 | 0,98× | 0,02 | ruído |
| chess | 0.45 | 1,26 | 1,29 | 0,98× | 0,03 | pior |
| chess | 0.5 | 1,22 | 1,29 | 0,95× | 0,06 | pior |
| kosarak | 0.00085 | 4,22 | 3,49 | 1,21× | -0,72 | melhor |
| kosarak | 0.0009 | 4,14 | 3,47 | 1,19× | -0,67 | melhor |
| kosarak | 0.001 | 4,19 | 3,41 | 1,23× | -0,78 | melhor |
| kosarak | 0.002 | 3,65 | 2,65 | 1,38× | -1,00 | melhor |
| mushroom | 0.01 | 1,90 | 1,14 | 1,67× | -0,76 | melhor |
| mushroom | 0.02 | 1,89 | 1,15 | 1,65× | -0,74 | melhor |
| mushroom | 0.03 | 1,90 | 1,14 | 1,66× | -0,76 | melhor |
| mushroom | 0.05 | 1,88 | 1,14 | 1,66× | -0,75 | melhor |
| retail | 3e-05 | 1,21 | 1,23 | 0,99× | 0,01 | ruído |
| retail | 5e-05 | 1,21 | 1,21 | 1,00× | 0,00 | ruído |
| retail | 0.0001 | 1,29 | 1,29 | 1,00× | 0,00 | ruído |
| retail | 0.0002 | 1,29 | 1,28 | 1,00× | -0,00 | ruído |

**Resumo (construcao):** 24 configurações; média geométrica da razão 1,29× (mín. 0,92×, máx. 2,84×); soma 60,4 → 41,7 ms; 12 melhores, 2 piores, 10 dentro do ruído.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 282,81 | 286,93 | 0,99× | 4,12 | pior |
| T10I4D100K | 5e-05 | 53,23 | 54,18 | 0,98× | 0,95 | pior |
| T10I4D100K | 0.0001 | 16,11 | 16,57 | 0,97× | 0,46 | ruído |
| T10I4D100K | 0.0002 | 5,76 | 6,17 | 0,93× | 0,41 | pior |
| accidents | 0.1 | 9.514,52 | 9.541,66 | 1,00× | 27,13 | pior |
| accidents | 0.15 | 1.072,66 | 1.079,42 | 0,99× | 6,76 | pior |
| accidents | 0.2 | 536,07 | 536,68 | 1,00× | 0,61 | pior |
| accidents | 0.3 | 97,09 | 97,26 | 1,00× | 0,17 | ruído |
| chess | 0.35 | 6.065,68 | 6.099,30 | 0,99× | 33,62 | pior |
| chess | 0.4 | 2.827,44 | 2.855,35 | 0,99× | 27,91 | pior |
| chess | 0.45 | 882,43 | 885,75 | 1,00× | 3,32 | pior |
| chess | 0.5 | 457,67 | 461,38 | 0,99× | 3,71 | pior |
| kosarak | 0.00085 | 9.363,33 | 9.391,79 | 1,00× | 28,46 | ruído |
| kosarak | 0.0009 | 931,64 | 935,91 | 1,00× | 4,27 | ruído |
| kosarak | 0.001 | 519,94 | 522,94 | 0,99× | 3,01 | ruído |
| kosarak | 0.002 | 37,97 | 37,79 | 1,00× | -0,18 | ruído |
| mushroom | 0.01 | 5.952,67 | 5.944,98 | 1,00× | -7,69 | melhor |
| mushroom | 0.02 | 963,69 | 963,49 | 1,00× | -0,21 | melhor |
| mushroom | 0.03 | 359,30 | 358,15 | 1,00× | -1,15 | melhor |
| mushroom | 0.05 | 239,70 | 239,06 | 1,00× | -0,64 | melhor |
| retail | 3e-05 | 5.612,17 | 5.688,32 | 0,99× | 76,15 | pior |
| retail | 5e-05 | 400,03 | 403,71 | 0,99× | 3,67 | ruído |
| retail | 0.0001 | 30,55 | 30,84 | 0,99× | 0,29 | ruído |
| retail | 0.0002 | 3,80 | 3,84 | 0,99× | 0,04 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 0,99× (mín. 0,93×, máx. 1,00×); soma 46.226,3 → 46.441,5 ms; 4 melhores, 11 piores, 9 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 331,19 | 335,46 | 0,99× | 4,27 | pior |
| T10I4D100K | 5e-05 | 74,75 | 76,46 | 0,98× | 1,71 | ruído |
| T10I4D100K | 0.0001 | 32,15 | 32,53 | 0,99× | 0,38 | ruído |
| T10I4D100K | 0.0002 | 18,24 | 18,82 | 0,97× | 0,58 | ruído |
| accidents | 0.1 | 9.649,30 | 9.674,84 | 1,00× | 25,54 | pior |
| accidents | 0.15 | 1.121,58 | 1.127,68 | 0,99× | 6,10 | pior |
| accidents | 0.2 | 568,80 | 567,15 | 1,00× | -1,64 | ruído |
| accidents | 0.3 | 123,32 | 121,22 | 1,02× | -2,10 | melhor |
| chess | 0.35 | 6.222,19 | 6.254,97 | 0,99× | 32,78 | pior |
| chess | 0.4 | 2.893,50 | 2.921,91 | 0,99× | 28,41 | pior |
| chess | 0.45 | 912,12 | 916,02 | 1,00× | 3,90 | pior |
| chess | 0.5 | 473,97 | 478,08 | 0,99× | 4,12 | pior |
| kosarak | 0.00085 | 9.481,44 | 9.509,89 | 1,00× | 28,45 | ruído |
| kosarak | 0.0009 | 981,94 | 985,35 | 1,00× | 3,42 | ruído |
| kosarak | 0.001 | 558,35 | 558,96 | 1,00× | 0,60 | ruído |
| kosarak | 0.002 | 64,62 | 62,67 | 1,03× | -1,94 | ruído |
| mushroom | 0.01 | 6.891,49 | 6.890,31 | 1,00× | -1,17 | ruído |
| mushroom | 0.02 | 1.185,29 | 1.185,08 | 1,00× | -0,21 | ruído |
| mushroom | 0.03 | 457,58 | 454,71 | 1,01× | -2,87 | melhor |
| mushroom | 0.05 | 279,00 | 278,20 | 1,00× | -0,79 | ruído |
| retail | 3e-05 | 5.875,05 | 5.951,66 | 0,99× | 76,62 | pior |
| retail | 5e-05 | 423,04 | 428,07 | 0,99× | 5,03 | ruído |
| retail | 0.0001 | 43,57 | 43,20 | 1,01× | -0,37 | ruído |
| retail | 0.0002 | 15,53 | 13,35 | 1,16× | -2,19 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,97×, máx. 1,16×); soma 48.678,0 → 48.886,6 ms; 2 melhores, 8 piores, 14 dentro do ruído.

