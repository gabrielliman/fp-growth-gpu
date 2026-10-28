# Modo só-mineração (`--no-output`): GPU × CPU sem o custo da saída

Etapa 2.1 de `docs/plano_proximos_passos.md`. Todas as implementações rodam com `--no-output`: os itemsets não são guardados nem escritos e, na GPU, não são copiados para o host. A corretude é verificada pelo **resumo da saída** (número de itemsets, soma dos suportes e um hash de 64 bits independente da ordem, `src/common/summary.hpp`), comparado com o do sequencial; se o sequencial não termina em 10 min, com o do OpenMP, cuja saída é idêntica. O Borgelt escreve a saída em `/dev/null` (formata cada itemset como texto, sem custo de disco: o equivalente ao nosso hash por itemset) e é validado pela contagem (a saída completa dele é validada nas rodadas com saída). Gerado por `scripts/relatorio_no_output.py` a partir de `results/no_output/`; mediana de 5 execuções na RTX 4090 do slot x16.

Por que este modo: nas rodadas com saída, a escrita canônica (ordenação de dezenas de milhões de linhas) decide o tempo total, e o Borgelt, que escreve sem ordenar, vence a GPU ponta a ponta em 13 das 24 configurações do conjunto reduzido. Sem a saída, sobra o que de fato se acelera: contagem, pré-processamento, construção e mineração.

## 1. Núcleo (contagem → mineração), ms

Para o Borgelt: pré-processamento + mineração (ele conta os itens durante a leitura e constrói a FP-tree dentro da mineração).

| Dataset | minsup | Itemsets | Sequencial | Borgelt | OpenMP | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 1.836 | 261 | 300 | 3.260 | 153 | 12× | 1,7× | 2,0× |
| mushroom | 0,01 | 90,75 M | 3.250 | 895 | 527 | 1.552 | 70,0 | 46× | 13× | 7,5× |
| accidents | 0,1 | 10,69 M | 4.953 | 2.172 | 982 | 5.039 | 549 | 9,0× | 4,0× | 1,8× |
| T10I4D100K | 0,00003 | 6,17 M | 1.537 | 588 | 184 | 148 | 71,1 | 22× | 8,3× | 2,6× |
| retail | 0,00003 | 20,65 M | 2.272 | 547 | 458 | 3.062 | 240 | 9,5× | 2,3× | 1,9× |
| kosarak | 0,00085 | 6,46 M | 5.816 | 1.754 | 1.337 | 4.977 | 167 | 35× | 11× | 8,0× |
| kosarak | 0,0008 | 53,38 M | 40.592 | 3.001 | 8.593 | 50.597 | 2.208 | 18× | 1,4× | 3,9× |
| kosarak | 0,00075 | 595,85 M | 401.375 | 12.715 | 88.676 | 578.495 | 49.130 | 8,2× | 0,3× | 1,8× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial | 8,2× | 46× | 16× | 0 de 8 |
| Borgelt | 0,3× | 13× | 3,0× | 1 de 8 |
| OpenMP | 1,8× | 8,0× | 3,0× | 0 de 8 |

## 2. Tempo total sem saída (leitura → mineração), ms

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU estática | GPU dinâmica | GPU vs. Borgelt | leitura (GPU) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,35 | 1.837 | 263 | 302 | 3.261 | 154 | 1,7× | 0,913 |
| mushroom | 0,01 | 3.252 | 897 | 528 | 1.553 | 71,9 | 12× | 1,17 |
| accidents | 0,1 | 5.045 | 2.332 | 1.072 | 5.127 | 639 | 3,7× | 85,3 |
| T10I4D100K | 0,00003 | 1.546 | 607 | 192 | 157 | 80,4 | 7,6× | 8,35 |
| retail | 0,00003 | 2.282 | 576 | 471 | 3.076 | 250 | 2,3× | 9,14 |
| kosarak | 0,00085 | 5.975 | 1.983 | 1.503 | 5.133 | 322 | 6,2× | 152 |
| kosarak | 0,0008 | 40.752 | 3.235 | 8.752 | 50.754 | 2.363 | 1,4× | 152 |
| kosarak | 0,00075 | 401.532 | 12.949 | 88.833 | 578.652 | 49.284 | 0,3× | 151 |

No tempo total sem saída entram a leitura (CPU, uma thread, igual em todas as nossas implementações) e, na GPU, a cópia H2D; a leitura é a próxima fase a atacar (etapa 3.1).

## Nota: o Borgelt sem arquivo de saída não enumera os itemsets

Sem arquivo de saída (`fpg_borgelt --count-only`), o Borgelt só conta: com a poda de extensões perfeitas, k itens presentes em todas as transações de uma base condicional valem 2^k itemsets somados de uma vez, sem gerar cada um. Por isso esse modo não se compara com o nosso `--no-output`, que calcula o hash de cada itemset. Fica registrado porque é uma vantagem algorítmica real quando só a contagem interessa (a GPU poderia fazer o mesmo no modo de contagem):

| Dataset | minsup | Itemsets | Borgelt, só contagem (mineração, ms) | Borgelt em /dev/null (mineração, ms) |
| --- | --- | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 55,1 | 260 |
| mushroom | 0,01 | 90,75 M | 11,3 | 893 |
| accidents | 0,1 | 10,69 M | 1.655 | 1.964 |
| T10I4D100K | 0,00003 | 6,17 M | 449 | 572 |
| retail | 0,00003 | 20,65 M | 275 | 529 |
| kosarak | 0,00085 | 6,46 M | 1.433 | 1.568 |
| kosarak | 0,0008 | 53,38 M | 1.828 | 2.812 |
| kosarak | 0,00075 | 595,85 M | — | 12.526 |

## 3. Quanto a saída custa (configurações também no conjunto reduzido)

"Com saída" vem de `results/low_support/` (rodada consolidada anterior, no mesmo dia; entre rodadas há deriva de 5–15%, então só diferenças grandes contam). Na GPU, "mineração com saída" inclui escrever os itemsets na memória da GPU, compactá-los e ordená-los; D2H e escrita são as etapas seguintes.

| Dataset | minsup | GPU: mineração sem saída | GPU: mineração com saída | GPU: D2H + escrita | Seq.: mineração sem saída | Seq.: mineração com saída | Seq.: escrita | Borgelt sem saída | Borgelt com saída |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,35 | 151 | 284 | 3.998 | 1.834 | 2.462 | 4.871 | 263 | 412 |
| mushroom | 0,01 | 67,9 | 230 | 37.167 | 3.246 | 6.519 | 41.513 | 897 | 1.812 |
| accidents | 0,1 | 541 | 825 | 3.535 | 4.443 | 5.005 | 4.652 | 2.332 | 2.498 |
| T10I4D100K | 0,00003 | 69,7 | 133 | 810 | 1.472 | 1.689 | 1.362 | 607 | 655 |
| retail | 0,00003 | 238 | 421 | 6.141 | 2.215 | 3.173 | 10.336 | 576 | 871 |
| kosarak | 0,00085 | 160 | 287 | 2.471 | 5.424 | 5.686 | 3.024 | 1.983 | 2.119 |

