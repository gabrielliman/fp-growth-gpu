Comparação `results/low_support/raw.csv` (gpu_static) → `results/tmp/go29_low/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h_ordenacao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 11,47 | 11,48 | 1,00× | 0,01 | ruído |
| T10I4D100K | 5e-05 | 3,27 | 3,26 | 1,00× | -0,01 | ruído |
| T10I4D100K | 0.0001 | 1,39 | 1,39 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0002 | 1,17 | 1,17 | 1,00× | -0,00 | ruído |
| accidents | 0.1 | 36,67 | 36,70 | 1,00× | 0,03 | ruído |
| accidents | 0.15 | 6,80 | 6,78 | 1,00× | -0,02 | ruído |
| accidents | 0.2 | 2,51 | 2,52 | 1,00× | 0,00 | ruído |
| accidents | 0.3 | 1,21 | 1,21 | 1,00× | -0,00 | ruído |
| chess | 0.35 | 48,29 | 48,30 | 1,00× | 0,00 | ruído |
| chess | 0.4 | 18,34 | 18,34 | 1,00× | 0,00 | ruído |
| chess | 0.45 | 6,66 | 6,64 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 3,12 | 3,11 | 1,00× | -0,01 | ruído |
| kosarak | 0.00085 | 28,58 | 28,59 | 1,00× | 0,00 | ruído |
| kosarak | 0.0009 | 6,59 | 6,60 | 1,00× | 0,01 | ruído |
| kosarak | 0.001 | 3,37 | 3,37 | 1,00× | -0,00 | ruído |
| kosarak | 0.002 | 1,04 | 1,04 | 1,00× | 0,00 | ruído |
| mushroom | 0.01 | 293,83 | 293,85 | 1,00× | 0,01 | ruído |
| mushroom | 0.02 | 64,25 | 64,26 | 1,00× | 0,01 | ruído |
| mushroom | 0.03 | 26,76 | 26,75 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 8,74 | 8,73 | 1,00× | -0,01 | ruído |
| retail | 3e-05 | 88,05 | 88,04 | 1,00× | -0,00 | ruído |
| retail | 5e-05 | 4,29 | 4,30 | 1,00× | 0,01 | ruído |
| retail | 0.0001 | 1,58 | 1,58 | 1,00× | -0,00 | ruído |
| retail | 0.0002 | 0,71 | 0,71 | 1,00× | 0,00 | ruído |

**Resumo (transferencia_d2h_ordenacao):** 24 configurações; média geométrica da razão 1,00× (mín. 1,00×, máx. 1,00×); soma 668,7 → 668,7 ms; 0 melhores, 0 piores, 24 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 245,41 | 245,61 | 1,00× | 0,20 | ruído |
| T10I4D100K | 5e-05 | 76,34 | 77,07 | 0,99× | 0,73 | ruído |
| T10I4D100K | 0.0001 | 32,36 | 31,33 | 1,03× | -1,03 | ruído |
| T10I4D100K | 0.0002 | 17,89 | 16,90 | 1,06× | -0,99 | ruído |
| accidents | 0.1 | 5.753,00 | 5.779,84 | 1,00× | 26,84 | pior |
| accidents | 0.15 | 1.148,53 | 1.148,91 | 1,00× | 0,38 | ruído |
| accidents | 0.2 | 576,87 | 577,26 | 1,00× | 0,39 | ruído |
| accidents | 0.3 | 120,55 | 120,69 | 1,00× | 0,14 | ruído |
| chess | 0.35 | 3.628,94 | 3.646,49 | 1,00× | 17,55 | pior |
| chess | 0.4 | 1.857,45 | 1.865,74 | 1,00× | 8,29 | pior |
| chess | 0.45 | 932,62 | 937,10 | 1,00× | 4,49 | pior |
| chess | 0.5 | 486,40 | 488,60 | 1,00× | 2,20 | pior |
| kosarak | 0.00085 | 5.531,53 | 5.564,45 | 0,99× | 32,92 | ruído |
| kosarak | 0.0009 | 1.002,32 | 1.001,05 | 1,00× | -1,27 | ruído |
| kosarak | 0.001 | 565,92 | 565,89 | 1,00× | -0,02 | ruído |
| kosarak | 0.002 | 63,14 | 63,22 | 1,00× | 0,08 | ruído |
| mushroom | 0.01 | 5.738,46 | 5.732,80 | 1,00× | -5,66 | ruído |
| mushroom | 0.02 | 759,03 | 759,34 | 1,00× | 0,31 | ruído |
| mushroom | 0.03 | 302,98 | 302,96 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 193,19 | 193,76 | 1,00× | 0,57 | ruído |
| retail | 3e-05 | 3.339,12 | 3.327,18 | 1,00× | -11,93 | ruído |
| retail | 5e-05 | 436,24 | 438,23 | 1,00× | 1,99 | ruído |
| retail | 0.0001 | 46,37 | 46,24 | 1,00× | -0,13 | ruído |
| retail | 0.0002 | 14,35 | 14,16 | 1,01× | -0,19 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,06×); soma 32.869,0 → 32.944,8 ms; 0 melhores, 5 piores, 19 dentro do ruído.

