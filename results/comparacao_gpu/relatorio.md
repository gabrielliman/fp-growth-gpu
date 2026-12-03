# Comparação com FP-Growth em GPU de terceiros

Gerado por `scripts/relatorio_terceiros.py` a partir de `results/comparacao_gpu/` (`scripts/bench_terceiros.sh`). Mesma GPU (RTX 4090, slot x16), mesma campanha; medianas das execuções válidas (saída idêntica à do sequencial). Speedup = tempo da outra / tempo da nossa versão dinâmica.

- **GFPG-LLMA** (Wu et al., 2019): contagem, pré-processamento e árvore na CPU (código de Borgelt); mineração BFS na GPU; os itemsets ficam na GPU (sem transferência nem escrita). Versão com a correção da corrida no hash (`third_party/gfpg/README.md`); a original não dá saída correta.
- **fpgrowth-cuda** (nusyislam, 2026): árvore e recursão na CPU com OpenMP (24 threads); contagens na GPU.
- **PFP-growth** (Jiang e Meng, 2017) e **gpuFP-growth+** (Arour e Belkahla, 2014): sem código público, reimplementados a partir dos artigos (`src/baselines/literatura.cuh`). Contagem, pré-processamento, FP-tree e FP-array na CPU; mineração na GPU (PFP-growth: candidatos por níveis; gpuFP-growth+: um bloco por lista de item, projeção em profundidade).
- **cuda-fp-growth** (yhf8377, 2016; desenho de Wang e Yuan 2014): não roda — falha nos próprios testes unitários e nenhuma configuração cabe nos limites (um bloco; tabela de cabeçalho em memória compartilhada). Ver `third_party/README_terceiros.md`.

## common: suportes da literatura

| base | suporte | itemsets | nosso | GFPG-LLMA | fpgrowth-cuda | PFP-growth | gpuFP-growth+ | GFPG-LLMA original |
|---|---|---|---|---|---|---|---|---|
| chess | 0.8 | 8227 | ok | ok | ok | ok | ok | diferente |
| chess | 0.7 | 48731 | ok | ok | ok | ok | ok | diferente |
| chess | 0.6 | 254944 | ok | ok | ok | ok | ok | diferente |
| chess | 0.5 | 1272932 | ok | ok | ok | ok | ok | diferente |
| mushroom | 0.3 | 2735 | ok | ok | ok | ok | ok | diferente |
| mushroom | 0.2 | 53583 | ok | ok | ok | ok | ok | diferente |
| mushroom | 0.1 | 574431 | ok | ok | ok | ok | ok | diferente |
| mushroom | 0.05 | 3755511 | ok | ok | ok | ok | ok | diferente |
| accidents | 0.8 | 149 | ok | ok | ok | ok | ok | ok |
| accidents | 0.6 | 2074 | ok | ok | ok | ok | ok | diferente |
| accidents | 0.4 | 32528 | ok | ok | ok | ok | ok | diferente |
| accidents | 0.3 | 149545 | ok | ok | ok | ok | ok | diferente |
| T10I4D100K | 0.01 | 385 | ok | ok | ok | ok | ok | diferente |
| T10I4D100K | 0.005 | 1073 | ok | ok | ok | ok | ok | diferente |
| T10I4D100K | 0.002 | 13255 | ok | ok | ok | ok | ok | diferente |
| T10I4D100K | 0.001 | 27532 | ok | ok | ok | ok | ok | diferente |
| retail | 0.01 | 159 | ok | ok | ok | ok | ok | ok |
| retail | 0.005 | 580 | ok | ok | ok | ok | ok | ok |
| retail | 0.002 | 2691 | ok | ok | ok | ok | ok | ok |
| retail | 0.001 | 7589 | ok | ok | ok | ok | ok | diferente |
| kosarak | 0.01 | 383 | ok | ok | ok | ok | ok | diferente |
| kosarak | 0.005 | 1618 | ok | ok | ok | ok | ok | diferente |
| kosarak | 0.002 | 39464 | ok | ok | ok | ok | ok | diferente |
| kosarak | 0.001 | 759400 | ok | memória da GPU | ok | memória | ok | memória da GPU |

### Mineração

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| chess | 0.8 | 1.1 ms | 3.1 ms | 2.87× | 2.5 ms | 2.30× | 2.6 ms | 2.45× | 3.5 ms | 3.23× |
| chess | 0.7 | 1.7 ms | 3.6 ms | 2.13× | 5.1 ms | 3.08× | 3.7 ms | 2.21× | 16.2 ms | 9.72× |
| chess | 0.6 | 4.8 ms | 5.2 ms | 1.08× | 12.3 ms | 2.58× | 20.2 ms | 4.22× | 70.4 ms | 14.72× |
| chess | 0.5 | 16.8 ms | 11.2 ms | 0.67× | 36.3 ms | 2.16× | 236.7 ms | 14.11× | 355.3 ms | 21.18× |
| mushroom | 0.3 | 0.8 ms | 3.0 ms | 3.55× | 2.2 ms | 2.58× | 2.3 ms | 2.69× | 1.7 ms | 1.97× |
| mushroom | 0.2 | 1.1 ms | 3.8 ms | 3.34× | 7.7 ms | 6.76× | 7.2 ms | 6.31× | 95.3 ms | 83.61× |
| mushroom | 0.1 | 2.0 ms | 6.8 ms | 3.37× | 9.3 ms | 4.61× | 96.5 ms | 47.58× | 528.7 ms | 260.73× |
| mushroom | 0.05 | 9.2 ms | 27.6 ms | 2.99× | 50.4 ms | 5.46× | 657.5 ms | 71.18× | 1.73 s | 186.81× |
| accidents | 0.8 | 0.6 ms | 2.8 ms | 4.44× | 1.9 ms | 3.03× | 1.4 ms | 2.14× | 0.6 ms | 1.01× |
| accidents | 0.6 | 3.3 ms | 4.8 ms | 1.44× | 3.2 ms | 0.95× | 2.2 ms | 0.67× | 4.9 ms | 1.48× |
| accidents | 0.4 | 7.1 ms | 14.8 ms | 2.09× | 20.9 ms | 2.94× | 75.3 ms | 10.59× | 59.5 ms | 8.37× |
| accidents | 0.3 | 10.8 ms | 17.8 ms | 1.65× | 41.4 ms | 3.85× | 634.2 ms | 58.98× | 354.3 ms | 32.95× |
| T10I4D100K | 0.01 | 1.3 ms | 12.6 ms | 9.44× | 13.2 ms | 9.85× | 2.9 ms | 2.16× | 0.8 ms | 0.63× |
| T10I4D100K | 0.005 | 1.6 ms | 17.9 ms | 11.37× | 24.2 ms | 15.38× | 5.0 ms | 3.17× | 1.0 ms | 0.63× |
| T10I4D100K | 0.002 | 1.9 ms | 25.8 ms | 13.29× | 21.0 ms | 10.85× | 12.4 ms | 6.39× | 2.0 ms | 1.05× |
| T10I4D100K | 0.001 | 2.3 ms | 31.2 ms | 13.74× | 23.3 ms | 10.25× | 16.0 ms | 7.03× | 2.2 ms | 0.97× |
| retail | 0.01 | 0.8 ms | 3.1 ms | 3.74× | 3.2 ms | 3.86× | 0.9 ms | 1.12× | 0.7 ms | 0.79× |
| retail | 0.005 | 0.8 ms | 4.3 ms | 5.22× | 3.2 ms | 3.82× | 1.2 ms | 1.47× | 0.7 ms | 0.82× |
| retail | 0.002 | 1.2 ms | 10.3 ms | 8.43× | 8.2 ms | 6.74× | 2.3 ms | 1.90× | 0.8 ms | 0.62× |
| retail | 0.001 | 1.6 ms | 20.3 ms | 12.54× | 21.1 ms | 13.02× | 3.9 ms | 2.43× | 0.9 ms | 0.54× |
| kosarak | 0.01 | 4.8 ms | 7.8 ms | 1.63× | 11.4 ms | 2.40× | 2.3 ms | 0.49× | 2.9 ms | 0.60× |
| kosarak | 0.005 | 5.9 ms | 19.7 ms | 3.35× | 29.0 ms | 4.93× | 14.0 ms | 2.38× | 3.8 ms | 0.65× |
| kosarak | 0.002 | 12.7 ms | 517.2 ms | 40.83× | 91.6 ms | 7.23× | 522.5 ms | 41.25× | 110.8 ms | 8.74× |
| kosarak | 0.001 | 26.0 ms | memória da GPU | — | 182.0 ms | 7.00× | memória | — | 1.24 s | 47.85× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 4.07× (23 config.) · fpgrowth-cuda: 4.58× (24 config.) · PFP-growth: 4.61× (23 config.) · gpuFP-growth+: 4.08× (24 config.).

### Núcleo (contagem + pré-proc. + construção + mineração)

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| chess | 0.8 | 2.1 ms | 3.6 ms | 1.70× | 3.6 ms | 1.70× | 3.3 ms | 1.54× | 4.1 ms | 1.95× |
| chess | 0.7 | 3.0 ms | 4.3 ms | 1.43× | 6.5 ms | 2.16× | 4.5 ms | 1.51× | 17.1 ms | 5.69× |
| chess | 0.6 | 6.4 ms | 7.0 ms | 1.10× | 14.8 ms | 2.32× | 21.9 ms | 3.44× | 72.3 ms | 11.35× |
| chess | 0.5 | 18.3 ms | 13.5 ms | 0.73× | 39.1 ms | 2.13× | 238.8 ms | 13.02× | 357.6 ms | 19.49× |
| mushroom | 0.3 | 1.9 ms | 4.1 ms | 2.13× | 4.0 ms | 2.09× | 3.7 ms | 1.93× | 3.2 ms | 1.63× |
| mushroom | 0.2 | 2.5 ms | 5.5 ms | 2.15× | 10.5 ms | 4.11× | 9.4 ms | 3.69× | 97.7 ms | 38.35× |
| mushroom | 0.1 | 3.5 ms | 9.4 ms | 2.72× | 13.0 ms | 3.76× | 99.4 ms | 28.77× | 531.9 ms | 153.93× |
| mushroom | 0.05 | 10.7 ms | 30.9 ms | 2.89× | 54.9 ms | 5.14× | 661.1 ms | 61.91× | 1.73 s | 161.98× |
| accidents | 0.8 | 2.8 ms | 83.4 ms | 30.14× | 46.5 ms | 16.82× | 45.7 ms | 16.54× | 45.0 ms | 16.27× |
| accidents | 0.6 | 6.2 ms | 132.0 ms | 21.31× | 107.4 ms | 17.34× | 86.2 ms | 13.92× | 90.2 ms | 14.57× |
| accidents | 0.4 | 10.6 ms | 213.0 ms | 20.11× | 240.0 ms | 22.66× | 231.8 ms | 21.89× | 226.0 ms | 21.34× |
| accidents | 0.3 | 14.3 ms | 230.8 ms | 16.15× | 291.3 ms | 20.38× | 817.2 ms | 57.18× | 548.3 ms | 38.36× |
| T10I4D100K | 0.01 | 2.8 ms | 67.8 ms | 24.31× | 78.2 ms | 28.04× | 50.7 ms | 18.19× | 49.8 ms | 17.87× |
| T10I4D100K | 0.005 | 3.1 ms | 85.4 ms | 27.90× | 119.5 ms | 39.04× | 77.9 ms | 25.45× | 75.8 ms | 24.77× |
| T10I4D100K | 0.002 | 3.5 ms | 98.5 ms | 28.24× | 125.4 ms | 35.96× | 89.8 ms | 25.74× | 82.0 ms | 23.53× |
| T10I4D100K | 0.001 | 3.8 ms | 106.1 ms | 28.11× | 128.4 ms | 34.02× | 94.6 ms | 25.07× | 83.1 ms | 22.01× |
| retail | 0.01 | 2.2 ms | 12.7 ms | 5.79× | 10.3 ms | 4.70× | 7.4 ms | 3.37× | 7.3 ms | 3.35× |
| retail | 0.005 | 2.3 ms | 20.3 ms | 8.97× | 18.3 ms | 8.08× | 14.5 ms | 6.38× | 13.8 ms | 6.10× |
| retail | 0.002 | 2.7 ms | 42.3 ms | 15.52× | 44.6 ms | 16.34× | 35.8 ms | 13.11× | 34.5 ms | 12.63× |
| retail | 0.001 | 3.2 ms | 67.6 ms | 21.23× | 74.2 ms | 23.28× | 45.8 ms | 14.36× | 43.5 ms | 13.66× |
| kosarak | 0.01 | 8.7 ms | 188.4 ms | 21.62× | 94.0 ms | 10.78× | 81.4 ms | 9.34× | 83.1 ms | 9.53× |
| kosarak | 0.005 | 10.2 ms | 270.1 ms | 26.59× | 228.6 ms | 22.50× | 159.1 ms | 15.67× | 154.5 ms | 15.22× |
| kosarak | 0.002 | 17.3 ms | 894.6 ms | 51.64× | 711.6 ms | 41.08× | 823.5 ms | 47.54× | 423.6 ms | 24.45× |
| kosarak | 0.001 | 31.6 ms | memória da GPU | — | 1.15 s | 36.24× | memória | — | 1.73 s | 54.70× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 8.70× (23 config.) · fpgrowth-cuda: 10.44× (24 config.) · PFP-growth: 11.63× (23 config.) · gpuFP-growth+: 16.26× (24 config.).

### Total sem saída

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| chess | 0.8 | 3.8 ms | 5.5 ms | 1.45× | 4.9 ms | 1.29× | 9.6 ms | 2.51× | 10.5 ms | 2.75× |
| chess | 0.7 | 4.8 ms | 6.0 ms | 1.26× | 7.8 ms | 1.64× | 10.9 ms | 2.29× | 23.7 ms | 4.99× |
| chess | 0.6 | 8.2 ms | 8.7 ms | 1.06× | 16.2 ms | 1.98× | 28.3 ms | 3.46× | 79.1 ms | 9.66× |
| chess | 0.5 | 20.1 ms | 15.1 ms | 0.75× | 40.4 ms | 2.01× | 244.9 ms | 12.16× | 366.1 ms | 18.18× |
| mushroom | 0.3 | 3.9 ms | 7.1 ms | 1.84× | 6.0 ms | 1.54× | 10.2 ms | 2.63× | 9.7 ms | 2.49× |
| mushroom | 0.2 | 4.5 ms | 8.4 ms | 1.85× | 12.4 ms | 2.75× | 16.0 ms | 3.53× | 104.2 ms | 23.07× |
| mushroom | 0.1 | 5.4 ms | 12.2 ms | 2.25× | 14.9 ms | 2.76× | 106.2 ms | 19.63× | 539.6 ms | 99.78× |
| mushroom | 0.05 | 16.2 ms | 33.7 ms | 2.09× | 57.0 ms | 3.52× | 667.4 ms | 41.27× | 1.74 s | 107.86× |
| accidents | 0.8 | 18.4 ms | 251.7 ms | 13.68× | 203.3 ms | 11.05× | 67.7 ms | 3.68× | 67.4 ms | 3.66× |
| accidents | 0.6 | 21.2 ms | 301.8 ms | 14.23× | 259.7 ms | 12.25× | 110.1 ms | 5.19× | 113.2 ms | 5.34× |
| accidents | 0.4 | 26.9 ms | 381.8 ms | 14.20× | 395.6 ms | 14.71× | 256.2 ms | 9.53× | 250.7 ms | 9.32× |
| accidents | 0.3 | 29.8 ms | 398.8 ms | 13.38× | 446.5 ms | 14.98× | 841.8 ms | 28.25× | 570.9 ms | 19.16× |
| T10I4D100K | 0.01 | 8.9 ms | 87.6 ms | 9.86× | 92.5 ms | 10.42× | 62.7 ms | 7.06× | 64.1 ms | 7.22× |
| T10I4D100K | 0.005 | 9.8 ms | 105.9 ms | 10.77× | 133.9 ms | 13.61× | 90.5 ms | 9.20× | 90.3 ms | 9.18× |
| T10I4D100K | 0.002 | 9.1 ms | 118.1 ms | 12.96× | 139.5 ms | 15.30× | 102.4 ms | 11.24× | 97.5 ms | 10.69× |
| T10I4D100K | 0.001 | 11.4 ms | 125.7 ms | 10.99× | 142.3 ms | 12.45× | 107.3 ms | 9.38× | 98.0 ms | 8.57× |
| retail | 0.01 | 8.9 ms | 44.5 ms | 5.02× | 25.8 ms | 2.91× | 20.9 ms | 2.36× | 21.0 ms | 2.37× |
| retail | 0.005 | 9.2 ms | 51.7 ms | 5.61× | 34.0 ms | 3.69× | 26.0 ms | 2.82× | 27.0 ms | 2.93× |
| retail | 0.002 | 8.8 ms | 72.6 ms | 8.29× | 59.9 ms | 6.83× | 48.4 ms | 5.53× | 48.2 ms | 5.50× |
| retail | 0.001 | 9.3 ms | 99.4 ms | 10.66× | 89.5 ms | 9.60× | 60.5 ms | 6.49× | 57.0 ms | 6.11× |
| kosarak | 0.01 | 26.7 ms | 430.8 ms | 16.11× | 314.1 ms | 11.74× | 107.1 ms | 4.01× | 108.4 ms | 4.06× |
| kosarak | 0.005 | 28.2 ms | 516.6 ms | 18.34× | 449.6 ms | 15.96× | 187.3 ms | 6.65× | 181.9 ms | 6.46× |
| kosarak | 0.002 | 35.8 ms | 1.14 s | 31.75× | 933.3 ms | 26.09× | 853.5 ms | 23.86× | 454.4 ms | 12.70× |
| kosarak | 0.001 | 50.7 ms | memória da GPU | — | 1.37 s | 26.98× | memória | — | 1.77 s | 34.88× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 5.75× (23 config.) · fpgrowth-cuda: 6.44× (24 config.) · PFP-growth: 6.69× (23 config.) · gpuFP-growth+: 9.03× (24 config.).

### Total com saída escrita

| base | suporte | nosso | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|
| chess | 0.8 | 4.8 ms | 7.6 ms | 1.58× | 11.3 ms | 2.35× | 12.4 ms | 2.57× |
| chess | 0.7 | 7.0 ms | 20.3 ms | 2.89× | 22.4 ms | 3.19× | 36.1 ms | 5.16× |
| chess | 0.6 | 15.1 ms | 86.6 ms | 5.73× | 61.9 ms | 4.09× | 117.2 ms | 7.75× |
| chess | 0.5 | 33.8 ms | 417.2 ms | 12.35× | 473.1 ms | 14.01× | 664.1 ms | 19.66× |
| mushroom | 0.3 | 4.5 ms | 6.8 ms | 1.49× | 10.8 ms | 2.39× | 10.3 ms | 2.27× |
| mushroom | 0.2 | 7.3 ms | 32.2 ms | 4.41× | 27.7 ms | 3.80× | 116.7 ms | 16.02× |
| mushroom | 0.1 | 13.0 ms | 172.9 ms | 13.26× | 184.7 ms | 14.16× | 646.8 ms | 49.60× |
| mushroom | 0.05 | 51.3 ms | 1.11 s | 21.61× | 1.35 s | 26.24× | 2.70 s | 52.63× |
| accidents | 0.8 | 18.6 ms | 203.6 ms | 10.92× | 67.9 ms | 3.64× | 67.5 ms | 3.62× |
| accidents | 0.6 | 21.8 ms | 260.3 ms | 11.94× | 110.6 ms | 5.07× | 113.7 ms | 5.22× |
| accidents | 0.4 | 28.4 ms | 407.0 ms | 14.33× | 262.5 ms | 9.24× | 257.1 ms | 9.05× |
| accidents | 0.3 | 33.7 ms | 489.3 ms | 14.51× | 861.3 ms | 25.53× | 595.6 ms | 17.66× |
| T10I4D100K | 0.01 | 9.1 ms | 92.6 ms | 10.18× | 62.8 ms | 6.90× | 64.2 ms | 7.06× |
| T10I4D100K | 0.005 | 10.1 ms | 138.6 ms | 13.66× | 90.7 ms | 8.95× | 90.6 ms | 8.93× |
| T10I4D100K | 0.002 | 10.2 ms | 142.4 ms | 13.95× | 104.3 ms | 10.22× | 99.2 ms | 9.72× |
| T10I4D100K | 0.001 | 13.0 ms | 148.4 ms | 11.44× | 111.0 ms | 8.55× | 101.5 ms | 7.83× |
| retail | 0.01 | 9.1 ms | 25.9 ms | 2.85× | 21.1 ms | 2.32× | 21.2 ms | 2.33× |
| retail | 0.005 | 9.5 ms | 34.2 ms | 3.61× | 26.2 ms | 2.77× | 27.2 ms | 2.88× |
| retail | 0.002 | 9.2 ms | 60.4 ms | 6.56× | 48.8 ms | 5.29× | 49.1 ms | 5.33× |
| retail | 0.001 | 10.0 ms | 97.2 ms | 9.77× | 61.3 ms | 6.16× | 57.7 ms | 5.80× |
| kosarak | 0.01 | 27.0 ms | 314.9 ms | 11.67× | 107.3 ms | 3.98× | 108.6 ms | 4.02× |
| kosarak | 0.005 | 28.6 ms | 450.1 ms | 15.76× | 187.7 ms | 6.57× | 182.2 ms | 6.38× |
| kosarak | 0.002 | 37.9 ms | 945.8 ms | 24.97× | 860.7 ms | 22.72× | 462.4 ms | 12.21× |
| kosarak | 0.001 | 62.0 ms | 1.62 s | 26.19× | memória | — | 1.92 s | 30.98× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: fpgrowth-cuda: 8.63× (24 config.) · PFP-growth: 6.46× (23 config.) · gpuFP-growth+: 8.06× (24 config.).

## low: suportes reduzidos

| base | suporte | itemsets | nosso | GFPG-LLMA | fpgrowth-cuda | PFP-growth | gpuFP-growth+ |
|---|---|---|---|---|---|---|---|
| chess | 0.5 | 1272932 | ok | ok | ok | ok | ok |
| chess | 0.45 | 2832777 | ok | ok | ok | ok | ok |
| chess | 0.4 | 6439702 | ok | ok | ok | memória | ok |
| chess | 0.35 | 15108722 | ok | ok | ok | memória | ok |
| mushroom | 0.05 | 3755511 | ok | ok | ok | ok | ok |
| mushroom | 0.03 | 9987041 | ok | ok | ok | ok | ok |
| mushroom | 0.02 | 22558049 | ok | acesso ilegal à memória na GPU | ok | memória | ok |
| mushroom | 0.01 | 90751401 | ok | acesso ilegal à memória na GPU | ok | memória | ok |
| accidents | 0.3 | 149545 | ok | ok | ok | ok | ok |
| accidents | 0.2 | 889883 | ok | ok | ok | memória | ok |
| accidents | 0.15 | 2676381 | ok | ok | ok | memória | ok |
| accidents | 0.1 | 10691549 | ok | ok | ok | memória | ok |
| T10I4D100K | 0.0002 | 129875 | ok | memória da GPU | ok | ok | ok |
| T10I4D100K | 0.0001 | 411365 | ok | memória da GPU | ok | ok | ok |
| T10I4D100K | 5e-05 | 1923259 | ok | memória da GPU | ok | ok | ok |
| T10I4D100K | 3e-05 | 6169853 | ok | memória da GPU | ok | ok | ok |
| retail | 0.0002 | 67186 | ok | mais de MAX_FI=2200 itens frequentes | ok | ok | ok |
| retail | 0.0001 | 240852 | ok | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | ok | ok | ok |
| retail | 5e-05 | 1506775 | ok | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | ok | ok | ok |
| retail | 3e-05 | 20647331 | ok | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | ok | ok | ok |
| kosarak | 0.002 | 39464 | ok | ok | ok | ok | ok |
| kosarak | 0.001 | 759400 | ok | memória da GPU | ok | memória | ok |
| kosarak | 0.0009 | 1791642 | ok | memória da GPU | ok | memória | ok |
| kosarak | 0.00085 | 6457878 | ok | memória da GPU | ok | memória | ok |

### Mineração

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| chess | 0.5 | 16.7 ms | 11.2 ms | 0.67× | 37.0 ms | 2.22× | 236.6 ms | 14.17× | 355.3 ms | 21.28× |
| chess | 0.45 | 33.6 ms | 22.6 ms | 0.67× | 67.0 ms | 2.00× | 752.6 ms | 22.42× | 834.6 ms | 24.86× |
| chess | 0.4 | 90.7 ms | 53.4 ms | 0.59× | 119.1 ms | 1.31× | memória | — | 8.83 s | 97.37× |
| chess | 0.35 | 168.3 ms | 121.0 ms | 0.72× | 236.4 ms | 1.40× | memória | — | 18.07 s | 107.37× |
| mushroom | 0.05 | 9.2 ms | 27.6 ms | 3.00× | 54.2 ms | 5.90× | 657.6 ms | 71.54× | 1.73 s | 188.22× |
| mushroom | 0.03 | 13.1 ms | 82.9 ms | 6.32× | 108.9 ms | 8.30× | 1.59 s | 120.77× | 3.94 s | 299.91× |
| mushroom | 0.02 | 23.0 ms | acesso ilegal à memória na GPU | — | 251.9 ms | 10.96× | memória | — | 8.26 s | 359.72× |
| mushroom | 0.01 | 161.1 ms | acesso ilegal à memória na GPU | — | 956.3 ms | 5.94× | memória | — | 25.50 s | 158.34× |
| accidents | 0.3 | 10.4 ms | 18.0 ms | 1.74× | 39.7 ms | 3.83× | 634.1 ms | 61.18× | 353.4 ms | 34.10× |
| accidents | 0.2 | 32.7 ms | 51.2 ms | 1.57× | 179.9 ms | 5.50× | memória | — | 4.28 s | 130.83× |
| accidents | 0.15 | 66.7 ms | 78.4 ms | 1.18× | 329.3 ms | 4.94× | memória | — | 14.44 s | 216.48× |
| accidents | 0.1 | 263.8 ms | 180.2 ms | 0.68× | 828.8 ms | 3.14× | memória | — | 132.02 s | 500.52× |
| T10I4D100K | 0.0002 | 5.4 ms | memória da GPU | — | 42.3 ms | 7.82× | 25.2 ms | 4.65× | 6.6 ms | 1.21× |
| T10I4D100K | 0.0001 | 11.5 ms | memória da GPU | — | 45.8 ms | 3.99× | 33.1 ms | 2.88× | 9.8 ms | 0.85× |
| T10I4D100K | 5e-05 | 30.9 ms | memória da GPU | — | 69.7 ms | 2.26× | 48.9 ms | 1.58× | 32.8 ms | 1.06× |
| T10I4D100K | 3e-05 | 107.7 ms | memória da GPU | — | 109.2 ms | 1.01× | 78.3 ms | 0.73× | 234.0 ms | 2.17× |
| retail | 0.0002 | 4.6 ms | mais de MAX_FI=2200 itens frequentes | — | 107.4 ms | 23.13× | 8.6 ms | 1.86× | 2.2 ms | 0.48× |
| retail | 0.0001 | 8.8 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 179.7 ms | 20.46× | 12.6 ms | 1.44× | 15.4 ms | 1.76× |
| retail | 5e-05 | 21.9 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 275.8 ms | 12.59× | 26.0 ms | 1.19× | 315.6 ms | 14.41× |
| retail | 3e-05 | 109.7 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 587.6 ms | 5.35× | 151.8 ms | 1.38× | 6.87 s | 62.61× |
| kosarak | 0.002 | 12.6 ms | 518.4 ms | 41.12× | 94.8 ms | 7.52× | 526.1 ms | 41.74× | 110.3 ms | 8.75× |
| kosarak | 0.001 | 25.8 ms | memória da GPU | — | 189.2 ms | 7.34× | memória | — | 1.30 s | 50.27× |
| kosarak | 0.0009 | 45.7 ms | memória da GPU | — | 235.4 ms | 5.15× | memória | — | 2.30 s | 50.33× |
| kosarak | 0.00085 | 217.5 ms | memória da GPU | — | 348.7 ms | 1.60× | memória | — | 12.50 s | 57.47× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 1.69× (11 config.) · fpgrowth-cuda: 4.62× (24 config.) · PFP-growth: 6.82× (14 config.) · gpuFP-growth+: 26.86× (24 config.).

### Núcleo (contagem + pré-proc. + construção + mineração)

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| chess | 0.5 | 18.3 ms | 13.3 ms | 0.73× | 39.8 ms | 2.17× | 238.7 ms | 13.04× | 357.7 ms | 19.55× |
| chess | 0.45 | 35.2 ms | 24.8 ms | 0.71× | 70.0 ms | 1.99× | 755.1 ms | 21.48× | 837.5 ms | 23.82× |
| chess | 0.4 | 92.3 ms | 56.1 ms | 0.61× | 122.2 ms | 1.32× | memória | — | 8.84 s | 95.77× |
| chess | 0.35 | 169.8 ms | 124.0 ms | 0.73× | 240.0 ms | 1.41× | memória | — | 18.07 s | 106.41× |
| mushroom | 0.05 | 10.6 ms | 30.9 ms | 2.90× | 58.7 ms | 5.53× | 661.1 ms | 62.23× | 1.73 s | 163.23× |
| mushroom | 0.03 | 14.6 ms | 86.6 ms | 5.94× | 113.5 ms | 7.78× | 1.59 s | 108.95× | 3.94 s | 270.23× |
| mushroom | 0.02 | 24.4 ms | acesso ilegal à memória na GPU | — | 256.6 ms | 10.53× | memória | — | 8.27 s | 339.40× |
| mushroom | 0.01 | 162.4 ms | acesso ilegal à memória na GPU | — | 961.1 ms | 5.92× | memória | — | 25.51 s | 157.02× |
| accidents | 0.3 | 13.9 ms | 229.6 ms | 16.50× | 303.1 ms | 21.78× | 813.7 ms | 58.47× | 544.7 ms | 39.15× |
| accidents | 0.2 | 36.7 ms | 421.5 ms | 11.50× | 910.8 ms | 24.85× | memória | — | 4.67 s | 127.39× |
| accidents | 0.15 | 70.9 ms | 538.7 ms | 7.60× | 1.28 s | 18.12× | memória | — | 15.01 s | 211.83× |
| accidents | 0.1 | 268.4 ms | 717.4 ms | 2.67× | 2.02 s | 7.54× | memória | — | 132.78 s | 494.69× |
| T10I4D100K | 0.0002 | 6.8 ms | memória da GPU | — | 172.5 ms | 25.20× | 101.5 ms | 14.84× | 85.7 ms | 12.52× |
| T10I4D100K | 0.0001 | 13.0 ms | memória da GPU | — | 172.8 ms | 13.32× | 109.2 ms | 8.42× | 88.2 ms | 6.80× |
| T10I4D100K | 5e-05 | 32.4 ms | memória da GPU | — | 196.2 ms | 6.06× | 124.9 ms | 3.86× | 111.3 ms | 3.44× |
| T10I4D100K | 3e-05 | 109.2 ms | memória da GPU | — | 234.7 ms | 2.15× | 154.5 ms | 1.42× | 312.0 ms | 2.86× |
| retail | 0.0002 | 6.3 ms | mais de MAX_FI=2200 itens frequentes | — | 194.9 ms | 31.14× | 78.8 ms | 12.59× | 95.6 ms | 15.27× |
| retail | 0.0001 | 10.5 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 272.6 ms | 25.94× | 85.8 ms | 8.16× | 92.2 ms | 8.78× |
| retail | 5e-05 | 23.6 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 371.3 ms | 15.77× | 102.0 ms | 4.33× | 390.3 ms | 16.57× |
| retail | 3e-05 | 111.4 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 682.8 ms | 6.13× | 229.8 ms | 2.06× | 6.95 s | 62.40× |
| kosarak | 0.002 | 17.3 ms | 896.9 ms | 51.95× | 715.1 ms | 41.42× | 951.5 ms | 55.11× | 487.1 ms | 28.21× |
| kosarak | 0.001 | 31.3 ms | memória da GPU | — | 1.18 s | 37.60× | memória | — | 1.76 s | 56.16× |
| kosarak | 0.0009 | 51.3 ms | memória da GPU | — | 1.45 s | 28.22× | memória | — | 2.89 s | 56.41× |
| kosarak | 0.00085 | 223.1 ms | memória da GPU | — | 1.58 s | 7.08× | memória | — | 13.03 s | 58.41× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 3.43× (11 config.) · fpgrowth-cuda: 9.29× (24 config.) · PFP-growth: 12.97× (14 config.) · gpuFP-growth+: 44.44× (24 config.).

### Total sem saída

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| chess | 0.5 | 20.1 ms | 15.1 ms | 0.75× | 41.1 ms | 2.05× | 244.7 ms | 12.19× | 366.0 ms | 18.24× |
| chess | 0.45 | 36.9 ms | 26.6 ms | 0.72× | 71.3 ms | 1.93× | 761.1 ms | 20.60× | 850.3 ms | 23.02× |
| chess | 0.4 | 97.5 ms | 58.2 ms | 0.60× | 123.6 ms | 1.27× | memória | — | 8.86 s | 90.95× |
| chess | 0.35 | 175.1 ms | 125.6 ms | 0.72× | 241.4 ms | 1.38× | memória | — | 18.14 s | 103.60× |
| mushroom | 0.05 | 16.0 ms | 33.8 ms | 2.11× | 60.7 ms | 3.80× | 667.2 ms | 41.68× | 1.75 s | 109.23× |
| mushroom | 0.03 | 20.0 ms | 90.0 ms | 4.50× | 115.5 ms | 5.78× | 1.60 s | 79.80× | 3.98 s | 199.01× |
| mushroom | 0.02 | 29.8 ms | acesso ilegal à memória na GPU | — | 258.6 ms | 8.69× | memória | — | 8.35 s | 280.37× |
| mushroom | 0.01 | 176.0 ms | acesso ilegal à memória na GPU | — | 963.0 ms | 5.47× | memória | — | 25.80 s | 146.55× |
| accidents | 0.3 | 29.6 ms | 396.7 ms | 13.38× | 462.1 ms | 15.58× | 837.2 ms | 28.24× | 565.4 ms | 19.07× |
| accidents | 0.2 | 52.4 ms | 584.6 ms | 11.16× | 1.06 s | 20.31× | memória | — | 4.70 s | 89.72× |
| accidents | 0.15 | 86.8 ms | 705.7 ms | 8.13× | 1.44 s | 16.53× | memória | — | 15.06 s | 173.44× |
| accidents | 0.1 | 287.6 ms | 885.8 ms | 3.08× | 2.18 s | 7.56× | memória | — | 133.07 s | 462.72× |
| T10I4D100K | 0.0002 | 13.2 ms | memória da GPU | — | 186.7 ms | 14.11× | 115.0 ms | 8.69× | 100.3 ms | 7.58× |
| T10I4D100K | 0.0001 | 20.7 ms | memória da GPU | — | 186.8 ms | 9.03× | 123.8 ms | 5.98× | 102.1 ms | 4.94× |
| T10I4D100K | 5e-05 | 39.6 ms | memória da GPU | — | 210.1 ms | 5.30× | 139.2 ms | 3.51× | 128.4 ms | 3.24× |
| T10I4D100K | 3e-05 | 118.9 ms | memória da GPU | — | 248.5 ms | 2.09× | 168.2 ms | 1.41× | 341.5 ms | 2.87× |
| retail | 0.0002 | 13.4 ms | mais de MAX_FI=2200 itens frequentes | — | 210.1 ms | 15.71× | 92.4 ms | 6.91× | 108.2 ms | 8.09× |
| retail | 0.0001 | 17.6 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 287.9 ms | 16.39× | 100.9 ms | 5.74× | 105.0 ms | 5.98× |
| retail | 5e-05 | 31.2 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 387.1 ms | 12.41× | 115.4 ms | 3.70× | 407.5 ms | 13.06× |
| retail | 3e-05 | 123.0 ms | ids de item acima de GPUTREE_ITEM_BITS (13 bits) | — | 698.4 ms | 5.68× | 249.5 ms | 2.03× | 7.02 s | 57.05× |
| kosarak | 0.002 | 35.4 ms | 1.14 s | 32.19× | 935.8 ms | 26.40× | 984.0 ms | 27.76× | 518.6 ms | 14.63× |
| kosarak | 0.001 | 49.8 ms | memória da GPU | — | 1.40 s | 28.02× | memória | — | 1.79 s | 35.96× |
| kosarak | 0.0009 | 70.8 ms | memória da GPU | — | 1.67 s | 23.56× | memória | — | 2.93 s | 41.36× |
| kosarak | 0.00085 | 245.5 ms | memória da GPU | — | 1.80 s | 7.32× | memória | — | 13.08 s | 53.28× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 3.11× (11 config.) · fpgrowth-cuda: 7.48× (24 config.) · PFP-growth: 9.52× (14 config.) · gpuFP-growth+: 34.30× (24 config.).

### Total com saída escrita

| base | suporte | nosso | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|
| chess | 0.5 | 33.7 ms | 411.1 ms | 12.18× | 474.3 ms | 14.06× | 666.1 ms | 19.74× |
| chess | 0.45 | 64.2 ms | 976.9 ms | 15.22× | 1.34 s | 20.93× | 1.65 s | 25.66× |
| chess | 0.4 | 160.2 ms | 2.18 s | 13.64× | memória | — | 10.77 s | 67.23× |
| chess | 0.35 | 329.0 ms | 5.26 s | 15.99× | memória | — | 23.16 s | 70.41× |
| mushroom | 0.05 | 51.1 ms | 1.11 s | 21.66× | 1.35 s | 26.36× | 2.70 s | 52.88× |
| mushroom | 0.03 | 113.7 ms | 2.89 s | 25.41× | 3.61 s | 31.76× | 6.94 s | 61.08× |
| mushroom | 0.02 | 242.9 ms | 6.80 s | 27.98× | memória | — | 15.30 s | 62.99× |
| mushroom | 0.01 | 1.12 s | 28.58 s | 25.47× | memória | — | 65.74 s | 58.58× |
| accidents | 0.3 | 33.7 ms | 509.2 ms | 15.09× | 857.5 ms | 25.41× | 588.9 ms | 17.45× |
| accidents | 0.2 | 62.5 ms | 1.37 s | 21.92× | memória | — | 4.86 s | 77.70× |
| accidents | 0.15 | 113.3 ms | 2.45 s | 21.58× | memória | — | 15.86 s | 139.94× |
| accidents | 0.1 | 400.4 ms | 7.12 s | 17.78× | memória | — | 138.39 s | 345.62× |
| T10I4D100K | 0.0002 | 16.7 ms | 215.5 ms | 12.94× | 128.4 ms | 7.71× | 114.7 ms | 6.89× |
| T10I4D100K | 0.0001 | 27.9 ms | 264.6 ms | 9.47× | 157.1 ms | 5.62× | 140.4 ms | 5.02× |
| T10I4D100K | 5e-05 | 52.9 ms | 633.5 ms | 11.97× | 385.2 ms | 7.28× | 401.2 ms | 7.58× |
| T10I4D100K | 3e-05 | 158.3 ms | 1.71 s | 10.83× | 1.17 s | 7.41× | 1.64 s | 10.37× |
| retail | 0.0002 | 14.8 ms | 223.1 ms | 15.03× | 100.0 ms | 6.74× | 115.3 ms | 7.77× |
| retail | 0.0001 | 22.1 ms | 336.6 ms | 15.24× | 124.8 ms | 5.65× | 131.5 ms | 5.95× |
| retail | 5e-05 | 46.1 ms | 825.5 ms | 17.89× | 403.3 ms | 8.74× | 741.0 ms | 16.06× |
| retail | 3e-05 | 375.2 ms | 7.53 s | 20.07× | 7.75 s | 20.67× | 15.71 s | 41.89× |
| kosarak | 0.002 | 37.6 ms | 947.5 ms | 25.20× | 991.8 ms | 26.38× | 526.3 ms | 14.00× |
| kosarak | 0.001 | 61.3 ms | 1.65 s | 26.88× | memória | — | 1.95 s | 31.76× |
| kosarak | 0.0009 | 94.6 ms | 2.27 s | 24.03× | memória | — | 3.47 s | 36.69× |
| kosarak | 0.00085 | 336.6 ms | 4.24 s | 12.59× | memória | — | 15.78 s | 46.90× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: fpgrowth-cuda: 17.33× (24 config.) · PFP-growth: 12.64× (14 config.) · gpuFP-growth+: 28.96× (24 config.).

## large: bases grandes

| base | suporte | itemsets | nosso | GFPG-LLMA | fpgrowth-cuda | PFP-growth | gpuFP-growth+ |
|---|---|---|---|---|---|---|---|
| webdocs | 0.2 | 1616 | ok | ok | ok | ok | ok |
| webdocs | 0.1 | 217767 | ok | memória da GPU | ok | memória | ok |
| webdocs | 0.08 | 1484485 | ok | memória da GPU | ok | memória | ok |
| T10I4D10M | 0.001 | 32000 | ok | memória da GPU | ok | ok | ok |
| T10I4D10M | 0.0002 | 116709 | ok | memória da GPU | ok | memória | ok |
| T10I4D10M | 0.0001 | 371286 | ok | memória da GPU | ok | memória | ok |
| T40I10D1M | 0.01 | 27208 | ok | memória da GPU | ok | memória | ok |
| T40I10D1M | 0.005 | 1574040 | ok | memória da GPU | ok | memória | ok |
| T40I10D1M | 0.0025 | 6054671 | ok | memória da GPU | ok | memória | ok |
| kosarak | 0.002 | 39464 | ok | ok | ok | ok | ok |
| kosarak | 0.001 | 759400 | ok | memória da GPU | ok | memória | ok |
| kosarak | 0.00085 | 6457878 | ok | memória da GPU | ok | memória | ok |
| kosarak_x2 | 0.002 | 39464 | ok | ok | ok | ok | ok |
| kosarak_x2 | 0.001 | 759400 | ok | memória da GPU | ok | memória | ok |
| kosarak_x2 | 0.00085 | 6457878 | ok | memória da GPU | ok | memória | ok |
| kosarak_x4 | 0.002 | 39464 | ok | ok | ok | ok | ok |
| kosarak_x4 | 0.001 | 759400 | ok | memória da GPU | ok | memória | ok |
| kosarak_x4 | 0.00085 | 6457878 | ok | memória da GPU | ok | memória | ok |
| kosarak_x8 | 0.002 | 39464 | ok | ok | ok | ok | ok |
| kosarak_x8 | 0.001 | 759400 | ok | memória da GPU | ok | memória | ok |
| kosarak_x8 | 0.00085 | 6457878 | ok | memória da GPU | ok | memória | ok |

### Mineração

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| webdocs | 0.2 | 27.8 ms | 197.0 ms | 7.09× | 941.1 ms | 33.87× | 312.4 ms | 11.24× | 67.7 ms | 2.44× |
| webdocs | 0.1 | 568.8 ms | memória da GPU | — | 7.28 s | 12.79× | memória | — | 29.91 s | 52.58× |
| webdocs | 0.08 | 1.37 s | memória da GPU | — | 14.45 s | 10.53× | memória | — | 185.84 s | 135.33× |
| T10I4D10M | 0.001 | 114.0 ms | memória da GPU | — | 5.54 s | 48.54× | 1.48 s | 12.94× | 92.1 ms | 0.81× |
| T10I4D10M | 0.0002 | 266.6 ms | memória da GPU | — | 7.46 s | 27.96× | memória | — | 121.5 ms | 0.46× |
| T10I4D10M | 0.0001 | 367.3 ms | memória da GPU | — | 9.04 s | 24.62× | memória | — | 193.3 ms | 0.53× |
| T40I10D1M | 0.01 | 220.6 ms | memória da GPU | — | 5.47 s | 24.78× | memória | — | 199.8 ms | 0.91× |
| T40I10D1M | 0.005 | 523.2 ms | memória da GPU | — | 11.01 s | 21.05× | memória | — | 7.51 s | 14.36× |
| T40I10D1M | 0.0025 | 1.31 s | memória da GPU | — | 17.41 s | 13.28× | memória | — | 24.23 s | 18.49× |
| kosarak | 0.002 | 12.6 ms | 518.3 ms | 41.01× | 88.7 ms | 7.02× | 522.4 ms | 41.34× | 108.8 ms | 8.61× |
| kosarak | 0.001 | 25.8 ms | memória da GPU | — | 188.3 ms | 7.29× | memória | — | 1.29 s | 49.96× |
| kosarak | 0.00085 | 217.0 ms | memória da GPU | — | 358.4 ms | 1.65× | memória | — | 12.85 s | 59.20× |
| kosarak_x2 | 0.002 | 12.8 ms | 517.4 ms | 40.55× | 90.2 ms | 7.07× | 522.5 ms | 40.95× | 109.2 ms | 8.56× |
| kosarak_x2 | 0.001 | 26.0 ms | memória da GPU | — | 184.4 ms | 7.10× | memória | — | 1.32 s | 50.84× |
| kosarak_x2 | 0.00085 | 218.4 ms | memória da GPU | — | 356.8 ms | 1.63× | memória | — | 12.57 s | 57.57× |
| kosarak_x4 | 0.002 | 12.6 ms | 527.3 ms | 41.78× | 89.2 ms | 7.07× | 522.4 ms | 41.39× | 108.8 ms | 8.62× |
| kosarak_x4 | 0.001 | 25.1 ms | memória da GPU | — | 181.7 ms | 7.25× | memória | — | 1.32 s | 52.79× |
| kosarak_x4 | 0.00085 | 216.8 ms | memória da GPU | — | 356.5 ms | 1.64× | memória | — | 12.71 s | 58.64× |
| kosarak_x8 | 0.002 | 12.5 ms | 526.2 ms | 42.19× | 92.5 ms | 7.42× | 528.0 ms | 42.32× | 118.6 ms | 9.51× |
| kosarak_x8 | 0.001 | 24.9 ms | memória da GPU | — | 184.4 ms | 7.41× | memória | — | 1.33 s | 53.62× |
| kosarak_x8 | 0.00085 | 219.1 ms | memória da GPU | — | 355.8 ms | 1.62× | memória | — | 12.65 s | 57.74× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 29.08× (5 config.) · fpgrowth-cuda: 8.71× (21 config.) · PFP-growth: 27.49× (6 config.) · gpuFP-growth+: 13.31× (21 config.).

### Núcleo (contagem + pré-proc. + construção + mineração)

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| webdocs | 0.2 | 68.1 ms | 3.52 s | 51.71× | 6.90 s | 101.29× | 3.40 s | 49.95× | 3.20 s | 47.01× |
| webdocs | 0.1 | 649.3 ms | memória da GPU | — | 36.74 s | 56.59× | memória | — | 40.01 s | 61.62× |
| webdocs | 0.08 | 1.47 s | memória da GPU | — | 49.33 s | 33.57× | memória | — | 197.81 s | 134.64× |
| T10I4D10M | 0.001 | 173.8 ms | memória da GPU | — | 37.43 s | 215.37× | 13.87 s | 79.79× | 12.40 s | 71.34× |
| T10I4D10M | 0.0002 | 326.6 ms | memória da GPU | — | 39.36 s | 120.53× | memória | — | 12.49 s | 38.26× |
| T10I4D10M | 0.0001 | 427.2 ms | memória da GPU | — | 41.01 s | 95.99× | memória | — | 12.49 s | 29.22× |
| T40I10D1M | 0.01 | 245.7 ms | memória da GPU | — | 22.48 s | 91.48× | memória | — | 6.60 s | 26.88× |
| T40I10D1M | 0.005 | 548.9 ms | memória da GPU | — | 28.23 s | 51.43× | memória | — | 14.03 s | 25.56× |
| T40I10D1M | 0.0025 | 1.34 s | memória da GPU | — | 34.72 s | 25.97× | memória | — | 30.78 s | 23.02× |
| kosarak | 0.002 | 17.3 ms | 895.9 ms | 51.84× | 701.7 ms | 40.60× | 822.5 ms | 47.59× | 418.0 ms | 24.19× |
| kosarak | 0.001 | 31.4 ms | memória da GPU | — | 1.14 s | 36.48× | memória | — | 1.77 s | 56.44× |
| kosarak | 0.00085 | 222.6 ms | memória da GPU | — | 1.57 s | 7.05× | memória | — | 13.37 s | 60.04× |
| kosarak_x2 | 0.002 | 23.5 ms | 1.13 s | 48.05× | 1.11 s | 47.36× | 996.1 ms | 42.39× | 597.5 ms | 25.43× |
| kosarak_x2 | 0.001 | 38.9 ms | memória da GPU | — | 1.78 s | 45.81× | memória | — | 2.09 s | 53.89× |
| kosarak_x2 | 0.00085 | 231.9 ms | memória da GPU | — | 2.25 s | 9.70× | memória | — | 13.40 s | 57.79× |
| kosarak_x4 | 0.002 | 31.5 ms | 1.59 s | 50.30× | 1.90 s | 60.24× | 1.35 s | 42.84× | 949.7 ms | 30.12× |
| kosarak_x4 | 0.001 | 47.9 ms | memória da GPU | — | 3.02 s | 62.89× | memória | — | 2.71 s | 56.50× |
| kosarak_x4 | 0.00085 | 240.6 ms | memória da GPU | — | 3.64 s | 15.11× | memória | — | 14.17 s | 58.89× |
| kosarak_x8 | 0.002 | 47.6 ms | 2.50 s | 52.58× | 3.50 s | 73.62× | 2.07 s | 43.48× | 1.68 s | 35.27× |
| kosarak_x8 | 0.001 | 69.1 ms | memória da GPU | — | 5.48 s | 79.31× | memória | — | 3.92 s | 56.68× |
| kosarak_x8 | 0.00085 | 264.8 ms | memória da GPU | — | 6.35 s | 23.97× | memória | — | 15.38 s | 58.06× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 50.87× (5 config.) · fpgrowth-cuda: 46.49× (21 config.) · PFP-growth: 49.65× (6 config.) · gpuFP-growth+: 44.28× (21 config.).

### Total sem saída

| base | suporte | nosso | GFPG-LLMA | speedup | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|---|---|
| webdocs | 0.2 | 403.1 ms | 16.93 s | 42.00× | 12.13 s | 30.10× | 4.98 s | 12.36× | 3.83 s | 9.50× |
| webdocs | 0.1 | 985.7 ms | memória da GPU | — | 41.97 s | 42.58× | memória | — | 40.65 s | 41.23× |
| webdocs | 0.08 | 1.80 s | memória da GPU | — | 54.66 s | 30.32× | memória | — | 198.51 s | 110.11× |
| T10I4D10M | 0.001 | 320.6 ms | memória da GPU | — | 39.11 s | 121.97× | 14.35 s | 44.76× | 12.85 s | 40.07× |
| T10I4D10M | 0.0002 | 475.4 ms | memória da GPU | — | 41.04 s | 86.33× | memória | — | 12.94 s | 27.21× |
| T10I4D10M | 0.0001 | 581.6 ms | memória da GPU | — | 42.70 s | 73.42× | memória | — | 12.93 s | 22.23× |
| T40I10D1M | 0.01 | 300.0 ms | memória da GPU | — | 23.06 s | 76.87× | memória | — | 6.87 s | 22.91× |
| T40I10D1M | 0.005 | 606.3 ms | memória da GPU | — | 28.83 s | 47.55× | memória | — | 14.30 s | 23.59× |
| T40I10D1M | 0.0025 | 1.42 s | memória da GPU | — | 35.30 s | 24.78× | memória | — | 31.06 s | 21.80× |
| kosarak | 0.002 | 36.1 ms | 1.14 s | 31.53× | 924.1 ms | 25.58× | 852.4 ms | 23.60× | 450.5 ms | 12.47× |
| kosarak | 0.001 | 50.2 ms | memória da GPU | — | 1.37 s | 27.21× | memória | — | 1.80 s | 35.92× |
| kosarak | 0.00085 | 245.2 ms | memória da GPU | — | 1.79 s | 7.31× | memória | — | 13.43 s | 54.76× |
| kosarak_x2 | 0.002 | 58.8 ms | 1.61 s | 27.32× | 1.56 s | 26.56× | 1.05 s | 17.78× | 643.7 ms | 10.95× |
| kosarak_x2 | 0.001 | 74.4 ms | memória da GPU | — | 2.23 s | 30.03× | memória | — | 2.15 s | 28.87× |
| kosarak_x2 | 0.00085 | 270.9 ms | memória da GPU | — | 2.70 s | 9.96× | memória | — | 13.48 s | 49.75× |
| kosarak_x4 | 0.002 | 99.0 ms | 2.53 s | 25.55× | 2.81 s | 28.42× | 1.44 s | 14.53× | 1.04 s | 10.48× |
| kosarak_x4 | 0.001 | 115.3 ms | memória da GPU | — | 3.93 s | 34.08× | memória | — | 2.80 s | 24.29× |
| kosarak_x4 | 0.00085 | 310.2 ms | memória da GPU | — | 4.55 s | 14.66× | memória | — | 14.28 s | 46.05× |
| kosarak_x8 | 0.002 | 178.5 ms | 4.38 s | 24.56× | 5.34 s | 29.90× | 2.23 s | 12.52× | 1.84 s | 10.31× |
| kosarak_x8 | 0.001 | 201.4 ms | memória da GPU | — | 7.30 s | 36.27× | memória | — | 4.08 s | 20.27× |
| kosarak_x8 | 0.00085 | 398.2 ms | memória da GPU | — | 8.18 s | 20.55× | memória | — | 15.56 s | 39.09× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: GFPG-LLMA: 29.60× (5 config.) · fpgrowth-cuda: 31.77× (21 config.) · PFP-growth: 18.66× (6 config.) · gpuFP-growth+: 25.84× (21 config.).

### Total com saída escrita

| base | suporte | nosso | fpgrowth-cuda | speedup | PFP-growth | speedup | gpuFP-growth+ | speedup |
|---|---|---|---|---|---|---|---|---|
| webdocs | 0.2 | 403.5 ms | 12.14 s | 30.09× | 4.98 s | 12.34× | 3.83 s | 9.49× |
| webdocs | 0.1 | 992.0 ms | 42.03 s | 42.37× | memória | — | 40.68 s | 41.00× |
| webdocs | 0.08 | 1.82 s | 55.18 s | 30.33× | memória | — | 198.86 s | 109.30× |
| T10I4D10M | 0.001 | 322.2 ms | 39.12 s | 121.41× | 14.35 s | 44.55× | 12.85 s | 39.88× |
| T10I4D10M | 0.0002 | 477.2 ms | 41.07 s | 86.06× | memória | — | 12.95 s | 27.14× |
| T10I4D10M | 0.0001 | 584.9 ms | 42.77 s | 73.12× | memória | — | 12.96 s | 22.16× |
| T40I10D1M | 0.01 | 301.4 ms | 23.07 s | 76.56× | memória | — | 6.88 s | 22.82× |
| T40I10D1M | 0.005 | 624.3 ms | 29.31 s | 46.94× | memória | — | 14.67 s | 23.50× |
| T40I10D1M | 0.0025 | 1.49 s | 37.23 s | 24.94× | memória | — | 32.80 s | 21.97× |
| kosarak | 0.002 | 38.2 ms | 939.5 ms | 24.57× | 859.6 ms | 22.48× | 457.8 ms | 11.97× |
| kosarak | 0.001 | 61.6 ms | 1.61 s | 26.05× | memória | — | 1.97 s | 31.91× |
| kosarak | 0.00085 | 338.1 ms | 4.19 s | 12.39× | memória | — | 15.74 s | 46.56× |
| kosarak_x2 | 0.002 | 61.1 ms | 1.57 s | 25.73× | 1.05 s | 17.27× | 652.4 ms | 10.68× |
| kosarak_x2 | 0.001 | 86.3 ms | 2.48 s | 28.74× | memória | — | 2.31 s | 26.76× |
| kosarak_x2 | 0.00085 | 365.2 ms | 5.05 s | 13.82× | memória | — | 15.81 s | 43.29× |
| kosarak_x4 | 0.002 | 101.1 ms | 2.82 s | 27.94× | 1.45 s | 14.31× | 1.04 s | 10.33× |
| kosarak_x4 | 0.001 | 126.1 ms | 4.18 s | 33.12× | memória | — | 2.96 s | 23.45× |
| kosarak_x4 | 0.00085 | 402.7 ms | 6.90 s | 17.14× | memória | — | 16.63 s | 41.28× |
| kosarak_x8 | 0.002 | 180.4 ms | 5.35 s | 29.64× | 2.24 s | 12.44× | 1.85 s | 10.24× |
| kosarak_x8 | 0.001 | 212.2 ms | 7.55 s | 35.60× | memória | — | 4.25 s | 20.02× |
| kosarak_x8 | 0.00085 | 490.4 ms | 10.57 s | 21.55× | memória | — | 17.90 s | 36.51× |

Média geométrica do speedup (tempo deles / nosso) onde os dois rodam: fpgrowth-cuda: 33.00× (21 config.) · PFP-growth: 18.34× (6 config.) · gpuFP-growth+: 24.84× (21 config.).
