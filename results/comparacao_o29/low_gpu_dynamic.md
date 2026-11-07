Comparação `results/low_support/raw.csv` (gpu_dynamic) → `results/tmp/go29_low/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h_ordenacao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 11,47 | 11,47 | 1,00× | 0,00 | ruído |
| T10I4D100K | 5e-05 | 3,26 | 3,27 | 1,00× | 0,01 | ruído |
| T10I4D100K | 0.0001 | 1,40 | 1,39 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.0002 | 1,15 | 1,15 | 1,00× | -0,00 | ruído |
| accidents | 0.1 | 37,58 | 37,62 | 1,00× | 0,04 | ruído |
| accidents | 0.15 | 6,81 | 6,81 | 1,00× | -0,00 | ruído |
| accidents | 0.2 | 2,51 | 2,51 | 1,00× | 0,00 | ruído |
| accidents | 0.3 | 1,26 | 1,24 | 1,01× | -0,02 | ruído |
| chess | 0.35 | 50,36 | 50,35 | 1,00× | -0,01 | ruído |
| chess | 0.4 | 18,72 | 18,74 | 1,00× | 0,01 | ruído |
| chess | 0.45 | 7,04 | 7,04 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 3,34 | 3,34 | 1,00× | -0,00 | ruído |
| kosarak | 0.00085 | 29,64 | 29,60 | 1,00× | -0,05 | ruído |
| kosarak | 0.0009 | 6,63 | 6,63 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 3,37 | 3,37 | 1,00× | 0,00 | ruído |
| kosarak | 0.002 | 1,06 | 1,04 | 1,02× | -0,02 | ruído |
| mushroom | 0.01 | 297,46 | 297,47 | 1,00× | 0,01 | ruído |
| mushroom | 0.02 | 64,17 | 64,15 | 1,00× | -0,02 | ruído |
| mushroom | 0.03 | 27,35 | 27,30 | 1,00× | -0,06 | melhor |
| mushroom | 0.05 | 9,02 | 8,99 | 1,00× | -0,03 | ruído |
| retail | 3e-05 | 88,22 | 88,31 | 1,00× | 0,08 | ruído |
| retail | 5e-05 | 4,50 | 4,30 | 1,05× | -0,20 | ruído |
| retail | 0.0001 | 1,58 | 1,58 | 0,99× | 0,01 | ruído |
| retail | 0.0002 | 0,71 | 0,71 | 1,00× | -0,00 | ruído |

**Resumo (transferencia_d2h_ordenacao):** 24 configurações; média geométrica da razão 1,00× (mín. 0,99×, máx. 1,05×); soma 678,6 → 678,4 ms; 1 melhores, 0 piores, 23 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 165,03 | 163,52 | 1,01× | -1,51 | ruído |
| T10I4D100K | 5e-05 | 54,31 | 54,07 | 1,00× | -0,25 | ruído |
| T10I4D100K | 0.0001 | 26,94 | 27,75 | 0,97× | 0,81 | ruído |
| T10I4D100K | 0.0002 | 17,21 | 17,48 | 0,98× | 0,26 | ruído |
| accidents | 0.1 | 448,43 | 443,55 | 1,01× | -4,89 | ruído |
| accidents | 0.15 | 120,98 | 118,94 | 1,02× | -2,04 | ruído |
| accidents | 0.2 | 70,07 | 69,95 | 1,00× | -0,12 | ruído |
| accidents | 0.3 | 34,45 | 33,99 | 1,01× | -0,46 | ruído |
| chess | 0.35 | 341,00 | 339,11 | 1,01× | -1,89 | ruído |
| chess | 0.4 | 166,11 | 166,05 | 1,00× | -0,06 | ruído |
| chess | 0.45 | 65,91 | 65,80 | 1,00× | -0,11 | ruído |
| chess | 0.5 | 34,19 | 34,23 | 1,00× | 0,05 | ruído |
| kosarak | 0.00085 | 352,88 | 352,98 | 1,00× | 0,11 | ruído |
| kosarak | 0.0009 | 98,05 | 98,19 | 1,00× | 0,14 | ruído |
| kosarak | 0.001 | 65,05 | 64,20 | 1,01× | -0,85 | ruído |
| kosarak | 0.002 | 40,37 | 39,25 | 1,03× | -1,12 | ruído |
| mushroom | 0.01 | 1.139,67 | 1.138,43 | 1,00× | -1,24 | ruído |
| mushroom | 0.02 | 259,42 | 259,90 | 1,00× | 0,49 | ruído |
| mushroom | 0.03 | 120,48 | 121,01 | 1,00× | 0,53 | ruído |
| mushroom | 0.05 | 53,78 | 53,35 | 1,01× | -0,43 | ruído |
| retail | 3e-05 | 388,89 | 389,87 | 1,00× | 0,98 | ruído |
| retail | 5e-05 | 49,68 | 46,22 | 1,07× | -3,46 | ruído |
| retail | 0.0001 | 23,18 | 22,95 | 1,01× | -0,23 | ruído |
| retail | 0.0002 | 14,72 | 14,39 | 1,02× | -0,33 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,01× (mín. 0,97×, máx. 1,07×); soma 4.150,8 → 4.135,2 ms; 0 melhores, 0 piores, 24 dentro do ruído.

