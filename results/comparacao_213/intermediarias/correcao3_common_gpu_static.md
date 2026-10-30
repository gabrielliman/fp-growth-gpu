Comparação rodada das correções 1 e 2 (common, não versionada) (gpu_static) → rodada da correção 3 sem o ajuste (common, não versionada) (gpu_static). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 3,05 | 3,11 | 0,98× | 0,06 | ruído |
| T10I4D100K | 0.002 | 2,88 | 2,90 | 0,99× | 0,03 | ruído |
| T10I4D100K | 0.005 | 1,17 | 1,27 | 0,92× | 0,10 | ruído |
| T10I4D100K | 0.01 | 1,13 | 1,03 | 1,09× | -0,09 | ruído |
| accidents | 0.3 | 98,41 | 100,93 | 0,98× | 2,52 | pior |
| accidents | 0.4 | 21,34 | 21,43 | 1,00× | 0,08 | ruído |
| accidents | 0.6 | 3,46 | 3,42 | 1,01× | -0,04 | ruído |
| accidents | 0.8 | 0,67 | 0,66 | 1,01× | -0,01 | ruído |
| chess | 0.5 | 465,44 | 477,16 | 0,98× | 11,72 | pior |
| chess | 0.6 | 124,19 | 127,58 | 0,97× | 3,39 | pior |
| chess | 0.7 | 27,54 | 28,35 | 0,97× | 0,81 | pior |
| chess | 0.8 | 6,86 | 7,06 | 0,97× | 0,20 | pior |
| kosarak | 0.001 | 527,09 | 537,89 | 0,98× | 10,79 | pior |
| kosarak | 0.002 | 39,42 | 38,82 | 1,02× | -0,59 | ruído |
| kosarak | 0.005 | 4,32 | 4,36 | 0,99× | 0,03 | ruído |
| kosarak | 0.01 | 2,84 | 2,84 | 1,00× | -0,00 | ruído |
| mushroom | 0.05 | 242,63 | 151,36 | 1,60× | -91,27 | melhor |
| mushroom | 0.1 | 22,51 | 23,05 | 0,98× | 0,54 | pior |
| mushroom | 0.2 | 6,37 | 6,54 | 0,97× | 0,17 | ruído |
| mushroom | 0.3 | 1,27 | 1,29 | 0,98× | 0,02 | ruído |
| retail | 0.001 | 1,37 | 1,28 | 1,07× | -0,09 | ruído |
| retail | 0.002 | 1,03 | 1,01 | 1,02× | -0,02 | ruído |
| retail | 0.005 | 0,78 | 0,77 | 1,01× | -0,01 | ruído |
| retail | 0.01 | 0,52 | 0,52 | 1,00× | 0,00 | ruído |

**Resumo (mineracao):** 24 configurações; média geométrica da razão 1,01× (mín. 0,92×, máx. 1,60×); soma 1.606,3 → 1.544,6 ms; 1 melhores, 7 piores, 16 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 4,57 | 4,63 | 0,99× | 0,06 | ruído |
| T10I4D100K | 0.002 | 4,39 | 4,41 | 1,00× | 0,02 | ruído |
| T10I4D100K | 0.005 | 2,66 | 2,77 | 0,96× | 0,11 | ruído |
| T10I4D100K | 0.01 | 2,58 | 2,47 | 1,04× | -0,11 | ruído |
| accidents | 0.3 | 101,82 | 104,34 | 0,98× | 2,52 | pior |
| accidents | 0.4 | 24,70 | 24,77 | 1,00× | 0,07 | ruído |
| accidents | 0.6 | 6,32 | 6,27 | 1,01× | -0,05 | ruído |
| accidents | 0.8 | 2,79 | 2,78 | 1,00× | -0,01 | ruído |
| chess | 0.5 | 466,98 | 478,69 | 0,98× | 11,71 | pior |
| chess | 0.6 | 125,71 | 129,11 | 0,97× | 3,40 | pior |
| chess | 0.7 | 28,82 | 29,63 | 0,97× | 0,81 | pior |
| chess | 0.8 | 7,92 | 8,11 | 0,98× | 0,19 | pior |
| kosarak | 0.001 | 532,63 | 543,43 | 0,98× | 10,80 | pior |
| kosarak | 0.002 | 44,14 | 43,52 | 1,01× | -0,62 | ruído |
| kosarak | 0.005 | 8,57 | 8,59 | 1,00× | 0,02 | ruído |
| kosarak | 0.01 | 6,80 | 6,79 | 1,00× | -0,01 | ruído |
| mushroom | 0.05 | 244,02 | 152,74 | 1,60× | -91,28 | melhor |
| mushroom | 0.1 | 23,94 | 24,48 | 0,98× | 0,54 | pior |
| mushroom | 0.2 | 7,76 | 7,93 | 0,98× | 0,17 | ruído |
| mushroom | 0.3 | 2,36 | 2,38 | 1,00× | 0,01 | ruído |
| retail | 0.001 | 2,93 | 2,86 | 1,03× | -0,07 | ruído |
| retail | 0.002 | 2,55 | 2,53 | 1,01× | -0,03 | ruído |
| retail | 0.005 | 2,20 | 2,17 | 1,01× | -0,03 | ruído |
| retail | 0.01 | 1,88 | 1,89 | 1,00× | 0,00 | ruído |

**Resumo (nucleo):** 24 configurações; média geométrica da razão 1,01× (mín. 0,96×, máx. 1,60×); soma 1.659,1 → 1.597,3 ms; 1 melhores, 7 piores, 16 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 0.001 | 12,73 | 13,08 | 0,97× | 0,35 | ruído |
| T10I4D100K | 0.002 | 11,06 | 12,66 | 0,87× | 1,60 | ruído |
| T10I4D100K | 0.005 | 8,76 | 8,97 | 0,98× | 0,21 | ruído |
| T10I4D100K | 0.01 | 9,78 | 9,95 | 0,98× | 0,17 | ruído |
| accidents | 0.3 | 121,26 | 123,81 | 0,98× | 2,55 | pior |
| accidents | 0.4 | 41,78 | 41,14 | 1,02× | -0,64 | ruído |
| accidents | 0.6 | 22,36 | 22,22 | 1,01× | -0,13 | ruído |
| accidents | 0.8 | 18,22 | 18,72 | 0,97× | 0,50 | ruído |
| chess | 0.5 | 481,96 | 493,83 | 0,98× | 11,87 | pior |
| chess | 0.6 | 134,25 | 137,69 | 0,98× | 3,43 | pior |
| chess | 0.7 | 32,75 | 33,60 | 0,97× | 0,85 | pior |
| chess | 0.8 | 10,58 | 10,80 | 0,98× | 0,22 | pior |
| kosarak | 0.001 | 562,25 | 573,95 | 0,98× | 11,70 | pior |
| kosarak | 0.002 | 64,11 | 64,11 | 1,00× | 0,00 | ruído |
| kosarak | 0.005 | 27,05 | 27,03 | 1,00× | -0,02 | ruído |
| kosarak | 0.01 | 25,02 | 25,71 | 0,97× | 0,69 | ruído |
| mushroom | 0.05 | 282,60 | 193,64 | 1,46× | -88,96 | melhor |
| mushroom | 0.1 | 33,33 | 33,94 | 0,98× | 0,61 | pior |
| mushroom | 0.2 | 12,32 | 12,56 | 0,98× | 0,24 | ruído |
| mushroom | 0.3 | 5,01 | 5,06 | 0,99× | 0,05 | ruído |
| retail | 0.001 | 11,89 | 10,72 | 1,11× | -1,17 | ruído |
| retail | 0.002 | 11,26 | 11,58 | 0,97× | 0,32 | ruído |
| retail | 0.005 | 8,04 | 10,80 | 0,74× | 2,76 | pior |
| retail | 0.01 | 8,70 | 10,62 | 0,82× | 1,92 | ruído |

**Resumo (total):** 24 configurações; média geométrica da razão 0,98× (mín. 0,74×, máx. 1,46×); soma 1.957,1 → 1.906,2 ms; 1 melhores, 8 piores, 15 dentro do ruído.

