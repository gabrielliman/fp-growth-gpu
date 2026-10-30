Comparação `results/pre_212/no_output/raw_antes_mesmo_dia.csv` (binário da etapa 4.3) (gpu_dynamic) → `results/no_output/raw.csv` (gpu_dynamic). Tempos em ms (mediana); razão = antes/depois (> 1 = ficou mais rápido); "efeito" = diferença maior que 2× o maior IQR das repetições.

### mineracao

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 70,43 | 70,04 | 1,01× | -0,39 | ruído |
| accidents | 0.1 | 238,25 | 237,86 | 1,00× | -0,39 | ruído |
| chess | 0.35 | 155,18 | 154,72 | 1,00× | -0,47 | melhor |
| kosarak | 0.00075 | 14.391,24 | 14.416,03 | 1,00× | 24,78 | ruído |
| kosarak | 0.0008 | 1.360,65 | 1.351,72 | 1,01× | -8,93 | ruído |
| kosarak | 0.00085 | 171,47 | 169,70 | 1,01× | -1,76 | ruído |
| mushroom | 0.01 | 72,95 | 75,86 | 0,96× | 2,91 | ruído |
| retail | 3e-05 | 105,94 | 106,41 | 1,00× | 0,47 | ruído |

**Resumo (mineracao):** 8 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,01×); soma 16.566,1 → 16.582,3 ms; 1 melhores, 0 piores, 7 dentro do ruído.

### nucleo

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 71,87 | 71,48 | 1,01× | -0,40 | ruído |
| accidents | 0.1 | 242,89 | 242,51 | 1,00× | -0,38 | ruído |
| chess | 0.35 | 156,72 | 156,25 | 1,00× | -0,48 | melhor |
| kosarak | 0.00075 | 14.397,05 | 14.421,82 | 1,00× | 24,77 | ruído |
| kosarak | 0.0008 | 1.366,41 | 1.357,47 | 1,01× | -8,94 | ruído |
| kosarak | 0.00085 | 177,13 | 175,31 | 1,01× | -1,81 | ruído |
| mushroom | 0.01 | 74,36 | 77,29 | 0,96× | 2,94 | ruído |
| retail | 3e-05 | 107,59 | 108,07 | 1,00× | 0,48 | ruído |

**Resumo (nucleo):** 8 configurações; média geométrica da razão 1,00× (mín. 0,96×, máx. 1,01×); soma 16.594,0 → 16.610,2 ms; 1 melhores, 0 piores, 7 dentro do ruído.

### total

| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| T10I4D100K | 3e-05 | 77,29 | 78,09 | 0,99× | 0,79 | ruído |
| accidents | 0.1 | 257,39 | 259,15 | 0,99× | 1,76 | ruído |
| chess | 0.35 | 158,16 | 157,67 | 1,00× | -0,49 | melhor |
| kosarak | 0.00075 | 14.415,05 | 14.440,14 | 1,00× | 25,09 | ruído |
| kosarak | 0.0008 | 1.385,04 | 1.375,59 | 1,01× | -9,44 | ruído |
| kosarak | 0.00085 | 195,51 | 194,67 | 1,00× | -0,84 | ruído |
| mushroom | 0.01 | 75,90 | 78,86 | 0,96× | 2,96 | ruído |
| retail | 3e-05 | 114,68 | 116,98 | 0,98× | 2,30 | ruído |

**Resumo (total):** 8 configurações; média geométrica da razão 0,99× (mín. 0,96×, máx. 1,01×); soma 16.679,0 → 16.701,1 ms; 1 melhores, 0 piores, 7 dentro do ruído.

