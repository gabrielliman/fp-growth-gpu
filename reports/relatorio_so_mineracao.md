# Modo só-mineração (`--no-output`): GPU × CPU sem o custo da saída

Etapa 2.1 de `docs/plano_proximos_passos.md`. Todas as implementações rodam com `--no-output`: os itemsets não são guardados nem escritos e, na GPU, não são copiados para o host. A corretude é verificada pelo **resumo da saída** (número de itemsets, soma dos suportes e um hash de 64 bits independente da ordem, `src/common/summary.hpp`), comparado com o do sequencial; se o sequencial não termina em 10 min, com o do OpenMP, cuja saída é idêntica. O Borgelt escreve a saída em `/dev/null` (formata cada itemset como texto, sem custo de disco: o equivalente ao nosso hash por itemset) e é validado pela contagem (a saída completa dele é validada nas rodadas com saída). Gerado por `scripts/relatorio_no_output.py` a partir de `results/no_output/`; mediana de 5 execuções na RTX 4090 do slot x16.

Por que este modo: nas rodadas com saída, a escrita canônica (ordenação de dezenas de milhões de linhas) decide o tempo total, e o Borgelt, que escreve sem ordenar, vence a GPU ponta a ponta em 13 das 24 configurações do conjunto reduzido. Sem a saída, sobra o que de fato se acelera: contagem, pré-processamento, construção e mineração.

## 1. Núcleo (contagem → mineração), ms

Para o Borgelt: pré-processamento + mineração (ele conta os itens durante a leitura e constrói a FP-tree dentro da mineração).

| Dataset | minsup | Itemsets | Sequencial | Borgelt | OpenMP | GPU estática | GPU dinâmica | GPU vs. seq. | GPU vs. Borgelt | GPU vs. OpenMP |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 1.836 | 258 | 300 | 3.260 | 156 | 12× | 1,7× | 1,9× |
| mushroom | 0,01 | 90,75 M | 3.250 | 888 | 527 | 1.552 | 77,3 | 42× | 11× | 6,8× |
| accidents | 0,1 | 10,69 M | 4.953 | 2.164 | 982 | 5.039 | 243 | 20× | 8,9× | 4,1× |
| T10I4D100K | 0,00003 | 6,17 M | 1.537 | 587 | 184 | 148 | 71,5 | 21× | 8,2× | 2,6× |
| retail | 0,00003 | 20,65 M | 2.272 | 546 | 458 | 3.062 | 108 | 21× | 5,1× | 4,2× |
| kosarak | 0,00085 | 6,46 M | 5.816 | 1.764 | 1.337 | 4.977 | 175 | 33× | 10× | 7,6× |
| kosarak | 0,0008 | 53,38 M | 40.592 | 3.016 | 8.593 | 50.597 | 1.357 | 30× | 2,2× | 6,3× |
| kosarak | 0,00075 | 595,85 M | 401.375 | 12.934 | 88.676 | 578.495 | 14.422 | 28× | 0,9× | 6,1× |

| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |
| --- | ---: | ---: | ---: | ---: |
| Sequencial | 12× | 42× | 24× | 0 de 8 |
| Borgelt | 0,9× | 11× | 4,4× | 1 de 8 |
| OpenMP | 1,9× | 7,6× | 4,5× | 0 de 8 |

## 2. Tempo total sem saída (leitura → mineração), ms

| Dataset | minsup | Sequencial | Borgelt | OpenMP | GPU estática | GPU dinâmica | GPU vs. Borgelt | leitura (GPU) |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,35 | 1.837 | 260 | 302 | 3.261 | 158 | 1,6× | 0,847 |
| mushroom | 0,01 | 3.252 | 891 | 528 | 1.553 | 78,9 | 11× | 1,04 |
| accidents | 0,1 | 5.045 | 2.326 | 1.072 | 5.127 | 259 | 9,0× | 14,1 |
| T10I4D100K | 0,00003 | 1.546 | 606 | 192 | 157 | 78,1 | 7,8× | 6,78 |
| retail | 0,00003 | 2.282 | 576 | 471 | 3.076 | 117 | 4,9× | 6,44 |
| kosarak | 0,00085 | 5.975 | 1.997 | 1.503 | 5.133 | 195 | 10× | 17,1 |
| kosarak | 0,0008 | 40.752 | 3.252 | 8.752 | 50.754 | 1.376 | 2,4× | 17,1 |
| kosarak | 0,00075 | 401.532 | 13.166 | 88.833 | 578.652 | 14.440 | 0,9× | 17,1 |

No tempo total sem saída entram a leitura (CPU, uma thread, igual em todas as nossas implementações) e, na GPU, a cópia H2D; a leitura é a próxima fase a atacar (etapa 3.1).

## Nota: o Borgelt sem arquivo de saída não enumera os itemsets

Sem arquivo de saída (`fpg_borgelt --count-only`), o Borgelt só conta: com a poda de extensões perfeitas, k itens presentes em todas as transações de uma base condicional valem 2^k itemsets somados de uma vez, sem gerar cada um. Por isso esse modo não se compara com o nosso `--no-output`, que calcula o hash de cada itemset. Fica registrado porque é uma vantagem algorítmica real quando só a contagem interessa (a GPU poderia fazer o mesmo no modo de contagem):

| Dataset | minsup | Itemsets | Borgelt, só contagem (mineração, ms) | Borgelt em /dev/null (mineração, ms) |
| --- | --- | ---: | ---: | ---: |
| chess | 0,35 | 15,11 M | 55,1 | 257 |
| mushroom | 0,01 | 90,75 M | 11,3 | 886 |
| accidents | 0,1 | 10,69 M | 1.655 | 1.957 |
| T10I4D100K | 0,00003 | 6,17 M | 449 | 571 |
| retail | 0,00003 | 20,65 M | 275 | 530 |
| kosarak | 0,00085 | 6,46 M | 1.433 | 1.577 |
| kosarak | 0,0008 | 53,38 M | 1.828 | 2.828 |
| kosarak | 0,00075 | 595,85 M | — | 12.745 |

## 3. Quanto a saída custa (configurações também no conjunto reduzido)

"Com saída" vem de `results/low_support/` (rodada consolidada anterior, no mesmo dia; entre rodadas há deriva de 5–15%, então só diferenças grandes contam). Na GPU, "mineração com saída" inclui escrever os itemsets na memória da GPU, compactá-los e ordená-los; D2H e escrita são as etapas seguintes.

| Dataset | minsup | GPU: mineração sem saída | GPU: mineração com saída | GPU: D2H + escrita | Seq.: mineração sem saída | Seq.: mineração com saída | Seq.: escrita | Borgelt sem saída | Borgelt com saída |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| chess | 0,35 | 155 | 278 | 154 | 1.834 | 2.497 | 2.120 | 260 | 383 |
| mushroom | 0,01 | 75,9 | 196 | 932 | 3.246 | 6.489 | 11.352 | 891 | 1.642 |
| accidents | 0,1 | 238 | 424 | 115 | 4.443 | 4.990 | 2.432 | 2.326 | 2.439 |
| T10I4D100K | 0,00003 | 70,0 | 134 | 41,9 | 1.472 | 1.664 | 629 | 606 | 648 |
| retail | 0,00003 | 106 | 196 | 251 | 2.215 | 3.173 | 5.707 | 576 | 807 |
| kosarak | 0,00085 | 170 | 311 | 96,1 | 5.424 | 5.744 | 1.408 | 1.997 | 2.083 |

