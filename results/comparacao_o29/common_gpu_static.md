Comparação `results/raw.csv` (gpu_static) → `results/tmp/go29_common/raw.csv` (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### transferencia_d2h_ordenacao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 1,04 | 1,04 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.002 | 0,75 | 0,75 | 1,00× | -0,00 | ruído |
| T10I4D100K | 0.005 | 0,55 | 0,13 | 4,19× | -0,42 | melhor |
| T10I4D100K | 0.01 | 0,31 | 0,07 | 4,31× | -0,23 | melhor |
| accidents | 0.3 | 1,21 | 1,21 | 1,00× | -0,00 | ruído |
| accidents | 0.4 | 0,82 | 0,81 | 1,01× | -0,01 | ruído |
| accidents | 0.6 | 0,55 | 0,38 | 1,46× | -0,17 | melhor |
| accidents | 0.8 | 0,29 | 0,07 | 4,05× | -0,22 | melhor |
| chess | 0.5 | 3,12 | 3,11 | 1,00× | -0,00 | ruído |
| chess | 0.6 | 1,30 | 1,29 | 1,01× | -0,01 | ruído |
| chess | 0.7 | 1,09 | 1,09 | 1,00× | -0,00 | ruído |
| chess | 0.8 | 0,75 | 0,75 | 1,00× | 0,00 | ruído |
| kosarak | 0.001 | 3,36 | 3,37 | 1,00× | 0,01 | ruído |
| kosarak | 0.002 | 1,03 | 1,05 | 0,98× | 0,02 | ruído |
| kosarak | 0.005 | 0,31 | 0,20 | 1,55× | -0,11 | melhor |
| kosarak | 0.01 | 0,30 | 0,08 | 3,76× | -0,22 | melhor |
| mushroom | 0.05 | 8,72 | 8,73 | 1,00× | 0,00 | ruído |
| mushroom | 0.1 | 1,88 | 1,88 | 1,00× | 0,01 | ruído |
| mushroom | 0.2 | 1,10 | 1,10 | 1,00× | -0,00 | ruído |
| mushroom | 0.3 | 0,63 | 0,46 | 1,36× | -0,17 | melhor |
| retail | 0.001 | 0,40 | 0,41 | 0,98× | 0,01 | ruído |
| retail | 0.002 | 0,39 | 0,27 | 1,42× | -0,12 | melhor |
| retail | 0.005 | 0,30 | 0,10 | 3,12× | -0,20 | melhor |
| retail | 0.01 | 0,30 | 0,06 | 4,77× | -0,24 | melhor |

**Resumo (transferencia_d2h_ordenacao):** 24 configurações; média geométrica da razão 1,50× (mín. 0,98×, máx. 4,77×); soma 30,5 → 28,4 ms; 10 melhores, 0 piores, 14 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 13,91 | 11,76 | 1,18× | -2,15 | melhor |
| T10I4D100K | 0.002 | 12,50 | 11,39 | 1,10× | -1,11 | ruído |
| T10I4D100K | 0.005 | 10,02 | 9,99 | 1,00× | -0,03 | ruído |
| T10I4D100K | 0.01 | 8,91 | 9,51 | 0,94× | 0,60 | ruído |
| accidents | 0.3 | 121,81 | 121,05 | 1,01× | -0,76 | ruído |
| accidents | 0.4 | 42,11 | 41,97 | 1,00× | -0,14 | ruído |
| accidents | 0.6 | 21,96 | 21,87 | 1,00× | -0,09 | ruído |
| accidents | 0.8 | 18,12 | 17,95 | 1,01× | -0,17 | ruído |
| chess | 0.5 | 488,81 | 486,08 | 1,01× | -2,73 | melhor |
| chess | 0.6 | 136,14 | 135,70 | 1,00× | -0,44 | melhor |
| chess | 0.7 | 33,10 | 33,19 | 1,00× | 0,09 | pior |
| chess | 0.8 | 10,69 | 10,68 | 1,00× | -0,01 | ruído |
| kosarak | 0.001 | 566,95 | 568,69 | 1,00× | 1,73 | ruído |
| kosarak | 0.002 | 63,33 | 63,68 | 0,99× | 0,35 | ruído |
| kosarak | 0.005 | 27,20 | 27,35 | 0,99× | 0,15 | ruído |
| kosarak | 0.01 | 25,53 | 25,13 | 1,02× | -0,39 | melhor |
| mushroom | 0.05 | 193,93 | 193,43 | 1,00× | -0,49 | ruído |
| mushroom | 0.1 | 34,33 | 33,61 | 1,02× | -0,72 | ruído |
| mushroom | 0.2 | 12,41 | 12,56 | 0,99× | 0,15 | ruído |
| mushroom | 0.3 | 5,12 | 4,88 | 1,05× | -0,24 | ruído |
| retail | 0.001 | 10,31 | 11,44 | 0,90× | 1,14 | ruído |
| retail | 0.002 | 11,00 | 11,16 | 0,99× | 0,17 | ruído |
| retail | 0.005 | 8,53 | 10,57 | 0,81× | 2,04 | ruído |
| retail | 0.01 | 9,42 | 9,37 | 1,01× | -0,05 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 1,00× (mín. 0,81×, máx. 1,18×); soma 1.886,1 → 1.883,0 ms; 4 melhores, 1 piores, 19 dentro do ruído.

