# kosarak abaixo de 0,00085 sem o limite fixo de 20 GB

Conjunto `FPG_SET=kosarak_ext`, `FPG_MEM_LIMIT=auto` (RAM disponível menos 8 GB,
em cgroup; ~42 GB nesta rodada), `REPS=2`, `FPG_TIMEOUT=1200`, GPU x16,
versão do commit 0d04bd4.

| minsup | itemsets | resultado |
| --- | ---: | --- |
| 0,0008 | 53.377.634 | as 5 implementações terminaram e bateram com o sequencial |
| 0,00075 · 0,0007 · 0,00065 · 0,0006 | — | o sequencial (referência) foi morto pelo OOM killer do kernel dentro do cgroup, com 42 GB de pico, após 4–7 min; sem referência, as outras implementações não rodaram (`status=sem_referencia`) |

Medianas em 0,0008 (ms):

| impl | mineração | escrita | total |
| --- | ---: | ---: | ---: |
| seq | 35.289 | 33.296 | 69.142 |
| gpu_dynamic | 5.578 | 53.387 | 61.488 |
| gpu_static | 194.353 | 40.855 | 237.749 |
| gpu_apriori | 50.246 | 30.160 | 80.799 |
| gpu_eclat | 32.203 | 38.968 | 71.501 |

Conclusões:

- O limite de profundidade é a RAM do host para guardar e escrever a saída
  (o `ItemsetList` com todos os itemsets e o buffer da escrita canônica), igual
  para todas as implementações.
- A mineração dinâmica é 6,3× mais rápida que o sequencial; a estática é a
  mais lenta, porque o desbalanceamento cresce com o tamanho.
- A escrita da mesma saída leva 33 s quando vem do sequencial e 53 s quando
  vem da GPU dinâmica: a ordenação das linhas é sensível à ordem de entrada
  (o sequencial emite quase em ordem; a GPU, embaralhado pelas reservas
  atômicas). Ver TODO.
