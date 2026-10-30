Comparação `results/pre_212/no_output/raw_antes_mesmo_dia.csv` (binário da etapa 4.3) (cpu_borgelt) → `results/no_output/raw.csv` (cpu_borgelt). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 576,71 | 571,19 | 1,01× | -5,52 | ruído |
| accidents | 0.1 | 2.001,88 | 1.956,69 | 1,02× | -45,19 | ruído |
| chess | 0.35 | 251,59 | 256,90 | 0,98× | 5,31 | pior |
| kosarak | 0.00075 | 12.800,51 | 12.745,27 | 1,00× | -55,24 | ruído |
| kosarak | 0.0008 | 2.808,49 | 2.828,25 | 0,99× | 19,76 | ruído |
| kosarak | 0.00085 | 1.582,03 | 1.577,43 | 1,00× | -4,60 | ruído |
| mushroom | 0.01 | 879,76 | 886,27 | 0,99× | 6,51 | ruído |
| retail | 3e-05 | 532,43 | 530,15 | 1,00× | -2,28 | ruído |

**Resumo (mineracao):** 8 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 21.433,4 → 21.352,2 ms; 0 melhores, 1 piores, 7 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 592,66 | 587,09 | 1,01× | -5,57 | ruído |
| accidents | 0.1 | 2.209,58 | 2.164,42 | 1,02× | -45,16 | ruído |
| chess | 0.35 | 252,85 | 258,18 | 0,98× | 5,33 | pior |
| kosarak | 0.00075 | 12.988,76 | 12.934,04 | 1,00× | -54,71 | ruído |
| kosarak | 0.0008 | 2.995,90 | 3.015,74 | 0,99× | 19,84 | ruído |
| kosarak | 0.00085 | 1.769,86 | 1.763,98 | 1,00× | -5,87 | ruído |
| mushroom | 0.01 | 881,41 | 887,98 | 0,99× | 6,57 | ruído |
| retail | 3e-05 | 548,77 | 546,46 | 1,00× | -2,32 | ruído |

**Resumo (nucleo):** 8 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 22.239,8 → 22.157,9 ms; 0 melhores, 1 piores, 7 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 611,84 | 606,21 | 1,01× | -5,64 | ruído |
| accidents | 0.1 | 2.369,21 | 2.325,96 | 1,02× | -43,25 | ruído |
| chess | 0.35 | 254,47 | 259,99 | 0,98× | 5,52 | pior |
| kosarak | 0.00075 | 13.223,13 | 13.166,37 | 1,00× | -56,76 | ruído |
| kosarak | 0.0008 | 3.229,84 | 3.251,95 | 0,99× | 22,11 | ruído |
| kosarak | 0.00085 | 2.004,37 | 1.996,68 | 1,00× | -7,70 | ruído |
| mushroom | 0.01 | 884,06 | 890,59 | 0,99× | 6,53 | ruído |
| retail | 3e-05 | 578,84 | 576,40 | 1,00× | -2,44 | ruído |

**Resumo (total):** 8 configurações; média geométrica da razão 1,00× (mín. 0,98×, máx. 1,02×); soma 23.155,8 → 23.074,1 ms; 0 melhores, 1 piores, 7 dentro do ruído.

