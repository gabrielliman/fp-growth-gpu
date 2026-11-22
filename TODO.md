# TODO

Lista do que falta, em ordem de prioridade. Cada item diz o estado atual, o que
fazer e como verificar. Os comandos estão detalhados em [TUTORIAL.md](TUTORIAL.md).
O plano das próximas etapas, com protocolo de testes e registro de cada
mudança, está em [docs/plano_proximos_passos.md](docs/plano_proximos_passos.md).

Legenda: **[exp]** experimento a rodar · **[bug]** correção · **[impl]**
implementação nova · **[doc]** documentação · **[perf]** otimização.

---

## 1. Pendências imediatas

### 1.1 [exp] Refazer o conjunto de suportes reduzidos com a correção da mineração — feito

- **Resultado:** `results/low_support/` (600 execuções válidas, Apriori e Eclat
  sem timeout) e `reports/relatorio_fases_suporte_reduzido.md`. Núcleo 7,0× e
  ponta a ponta 1,5× (médias geométricas).
- **Revelou uma regressão** (ver 1.5): no retail com suporte baixo a mineração
  da GPU ficou até 528× mais lenta que antes do dimensionamento das arenas
  pela necessidade, por milhares de estouros de arena.

### 1.2 [exp] Refazer o teste de estresse da dinâmica — feito

- **Resultado:** `results/stress_dynamic.txt`, versão final (commit 34f1970,
  com a saída ordenada na GPU): 420 execuções, 0 problemas (GPU x4, só
  corretude).

### 1.3 [exp] kosarak sem o limite de 20 GB de RAM — rodado; limite é a RAM da saída

- **Resultado** (`results/kosarak_ext/README.md`): com `FPG_MEM_LIMIT=auto`
  (~42 GB) só kosarak 0,0008 (53 M itemsets) roda; de 0,00075 para baixo até o
  sequencial estoura a memória. Em 0,0008 a mineração dinâmica é 6,3× mais
  rápida que o sequencial.
- **Próximos passos possíveis:**
  1. modo "só mineração" (sem `--out`, sem guardar todos os itemsets no host,
     validando por contagem e soma dos suportes) para medir a mineração em
     0,00075–0,0006;
  2. saída em fluxo (escrever em lotes e ordenar externamente) para não
     depender da RAM.

### 1.4 [perf] Escrita da saída da GPU mais lenta que a do sequencial — parcial

- **Diagnóstico:** a escrita ordena as linhas por comparação; a do sequencial
  chega quase em ordem (DFS), a da GPU embaralhada pelas reservas atômicas.
- **Feito:** a GPU ordena a saída por uma chave de 16 bytes da linha canônica
  (radix sort do CUB) antes da cópia. Nos casos densos do conjunto padrão a
  escrita da saída da GPU ficou mais rápida que a do sequencial (chess 0,5:
  254 contra 337 ms).
- **Aberto:** kosarak 0,0008 (53 M itemsets) continua mais lento (ordenação
  ~39 s contra ~25 s): 99,9 % das linhas vizinhas têm os mesmos 8 primeiros
  bytes e prefixos comuns maiores que 16 bytes, então nenhuma chave curta
  ajuda. Saídas: ordenar as linhas inteiras na GPU (comparador sobre os ids,
  que reproduza a ordem do texto) ou gerar o texto já ordenado na GPU.
  Diagnóstico disponível com `FPG_WRITE_PROFILE=1`.

### 1.5 [bug] Arena pequena demais com muitos itens frequentes (retail) — feito

- **Sintoma:** retail 0,0002 a 0,00003 com 5–13 mil estouros de arena; a
  mineração dinâmica foi de 5,6 ms para 2.958 ms em retail 0,0002.
- **Causa:** a pilha de quadros era reservada para `n_items` níveis (6.686
  quadros, ~600 KB em retail 0,0002) e a arena era `max(2·necessidade,
  pilha + 16 KB)`, sobrando 16 KB de área de trabalho.
- **Correção:** a pilha é dimensionada pelo caminho mais longo da árvore (um
  sufixo nunca é mais longo que a maior transação) e somada à área de
  trabalho. Retail 0,0002: 2.958 → 5,0 ms; 0,00003: 8.805 → 439 ms.
- **Medido:** padrão neutro; reduzido com mineração dinâmica somada de 24,3 s
  para 3,0 s, e a dinâmica passou a ganhar da CPU nas 24 configurações.
  Estresse 420/420 e teste novo na suíte (seção 5).

---

## 2. Otimizações identificadas (headroom)

Medidas e justificativas em `reports/relatorio_fases_suporte_padrao.md`
(seções 8.5, 9.5, 12, 13 e 14).

| # | Fase | Melhoria | Ganho esperado |
| --- | --- | --- | --- |
| 2.1 | mineração | ~~dimensionar arenas e pool pela necessidade~~ **feito**; reduzir o que resta da preparação | ~1–3 ms por execução nas configurações pequenas |
| 2.2 | mineração | ~~saída em passada única~~ **feito** (otimista; desde o TODO 2.13, a tentativa que estoura a capacidade é abortada e repetida com 8× a capacidade, até o orçamento; acima dele, duas passadas; desde 2026-11-07 a capacidade de itens da retentativa acompanha o comprimento médio medido na tentativa abortada: mushroom 0,02 1,78× na dinâmica e 1,51× na estática; e os ganchos de teste e a checagem de aborto saíram do caminho quente: estática 1–2 % mais rápida) | — |
| 2.3 | mineração | ~~árvores condicionais gigantes (accidents)~~ **feito** (etapa 4.2: pré-construção conjunta pela grade inteira das árvores de primeiro nível das raízes gigantes, uma tarefa por filho; mineração de accidents 1,6–3,2×, webdocs 0,2 2,8×, T40I10D1M 1,9–2,8×, T10I4D10M 0,0001 5,4×). ~~(a, b) regra de escolha das raízes~~ **feito** (2026-11-07: modelo de tempo — pré-construção contra caminho crítico e reserva das arenas — no lugar da parte por bloco, e critério de arena pela base filtrada estimada por amostragem e pelo comprimento médio do caminho filtrado: kosarak 0,005 7,3 → 6,4 ms (0 raízes em vez de 115), T10I4D10M 0,001 142 → 129 ms (16 em vez de 429), webdocs 0,2 44 → 29 ms, T40I10D1M 0,01 1,03×; resíduo: T10I4D10M 0,0002 0,98×, 3 raízes de árvore média que o modelo não separa das quase vazias; NOTES). ~~(c) arena grande no accidents 0,3~~ **feito em parte** (2026-11-07: a arena é dimensionada por um limite superior exato, com os nós da árvore condicional limitados pelos nós de itens menores; accidents 0,3 5,7 → 3,3 GB, mineração 1,12–1,15×, 0,4–0,6 1,12–1,16×). Resta: accidents 0,1–0,2 ainda com ~9 GB (a varredura de --arena-kb mostra 8–16 MB por bloco como o melhor, contra ~23 MB) | — |
| 2.4 | mineração | ~~investigar `grain` 64 em mushroom 0,1~~ **feito** (etapa 4.3: a causa era o pool da fila, que só crescia e esgotava com grain pequeno; pool reciclado por classes de tamanho e `--grain auto` (padrão: grain mínimo 16 e publicação só com menos de 2 × blocos tarefas na fila). Varredura em 59 configurações: auto a até 10 % do melhor grain fixo em todas acima de 2 ms, média geométrica 1,018 do melhor; o 64 fixo dava 1,156 e até 3,7×). Não foi possível uma regra só com grandezas anteriores à mineração: mushroom 0,05 e 0,01 têm árvores quase iguais e pedem grains opostos | — |
| 2.5 | construção | ~~ordenação lexicográfica por radix híbrido~~ **feito** (etapa 4.1: radix de vários ranks por chave de 64 bits em rodadas + cauda por comparação; `--build-sort=auto`: construção 1,3–1,5× mais rápida em média geométrica, T10I4D10M 2,4×, sem perda nas árvores pequenas). Resta: retail com poucos itens (common 0,01–0,002) ficaria ~0,2 ms mais rápido com radix, mas o auto escolhe merge pela faixa de tamanho | — |
| 2.6 | construção | escrita dos nós coalescida (warp por transação longa ou expansão por scan) | essa subetapa usa 10 % da banda |
| 2.7 | contagem, pré-proc., construção | ~~alocador com cache~~ **feito** (memory pool do CUDA); ~~carregamento dos módulos~~ **feito** (`CUDA_MODULE_LOADING=EAGER` em `init_gpu`, medido em `inicializacao_gpu`, fora do total) | — |
| 2.8 | saída | ~~montar o CSR de itemsets em bloco~~ **feito**: a saída é compactada na GPU (scan + gather) e copiada direto para o `ItemsetList` | — |
| 2.9 | escrita | ~~buffer único~~, ~~qualquer ordem~~, ~~ordem canônica na GPU~~, ~~formatação/ordenação paralela no host~~ e ~~piso do buffer de E/S zerado~~ **feitos** (etapas 3.2 e 3.3: saída da GPU 2,3× mais rápida no common, 1,2× no low). ~~ordenar as saídas pequenas~~ **feito** (2026-11-07: no host não compensava — um std::sort por comparação já custa ~0,3 ms com 2 mil linhas —; até 4.096 linhas, um kernel de um bloco só no lugar das ~15 chamadas do caminho geral: ordenação 0,30 → 0,06–0,09 ms nas saídas de até ~600 linhas, 1,5× em média geométrica no common). Falta: a ordenação canônica em si nas saídas enormes (~300 ms em mushroom 0,01) | ~1 ms por execução nas configurações pequenas (NOTES, 2026-10-29) |
| 2.10 | leitura | parsing na GPU; nas bases de poucos MB, menos threads ou leitura sequencial (o custo fixo das threads anula o ganho e oscila com a carga da máquina: retail 4,4–8,8 ms) | parsing paralelo na CPU (etapa 3.1) e cópia de cada parte direto para a GPU (etapa 3.3) feitos: leitura + H2D da GPU 1,41× no large (webdocs 456 → 334 ms); retail/T10I4D100K não ganharam (NOTES, 2026-10-29) |
| 2.11 | H2D e D2H | ~~D2H do texto em pedaços sobreposta à gravação~~ e ~~H2D por parte durante a leitura~~ **feitos** (etapa 3.3, sem *pinned*: buffers pagináveis com páginas grandes, ~17 GB/s, sem os ~9 ms de reserva). *Pinned* testado e descartado | — |
| 2.13 | mineração | ~~por que o Apriori minera mais rápido no webdocs~~ **resolvido**: o custo estava nos estouros, não nas árvores largas do kernel principal (webdocs 0,08: lançamento principal 140 ms; 678 estouros em série, cada um com projeção, construção e lançamento próprios, ~10,6 s, com construções que falhavam depois de 60–200 ms). Feito: falha antecipada na construção condicional, pré-construção nas árvores dos estouros, passada única abortável com capacidade crescente e estouros em lote (`--estouros lote`: árvores de todos os conjuntos estourados construídas juntas a partir da árvore global ou da árvore pré-construída da raiz, mineradas num lançamento só; histograma em memória compartilhada na extração). Mineração dinâmica webdocs 0,08 11,0 → 1,78 s, 0,1 3,3 → 0,70 s (lotes limitados pela memória disponível; um conjunto que não cabe volta ao caminho em série); no núcleo, o FP-Growth em GPU ganha do Apriori em GPU em todas as bases grandes (webdocs 0,08 1,6×, 0,1 2,3×; T40I10D1M 1,9–2,5×). ~~Pré-construção do T40I10D1M 0,01~~ **feito** (2026-11-07: atômicos dos kernels de nós e de cabeçalho agregados no warp, e a árvore conjunta sem o cabeçalho que ninguém usa: pré-construção 153 → ~120 ms; mineração T40I10D1M 1,09–1,15×, T10I4D10M 0,0001–0,0002 1,13–1,14×, webdocs 0,08 1,12×). Resta na pré-construção: a construção conjunta (~55 ms) e a extração (~33 ms) do T40I10D1M 0,01 | — |
| 2.12 | mineração | ~~caminhos únicos por código de Gray~~ **feito, neutro** (resumo em código de Gray, O(1) por itemset; escrita pelos bits ligados e `popcount_prefix` sem divisão de 64 bits): 1,00× em todos os conjuntos, inclusive sem saída. Os caminhos únicos dessas bases são curtos (~5 itens no mushroom 0,01): uma máscara por thread. O kosarak 0,00075 sem saída já tinha caído de 48,8 para 14,4 s (Borgelt 12,9 s) com as etapas 3 e 4; o que resta são 459 M construções condicionais pequenas (~1,3 itemset cada): caminho seria construir árvores pequenas mais barato (ex.: projeção direta em memória compartilhada abaixo de um tamanho) | — |

### 2.14 Pendências de ganho marginal (avaliadas em 2026-11-07)

**Todos os itens abaixo têm ganho marginal**: poucos milissegundos, ou poucos
por cento em uma ou duas configurações. Com a saída idêntica ao sequencial em
todas as execuções, o estresse 560/560 e o FP-Growth em GPU à frente do Apriori
em GPU em todas as bases grandes, o trabalho já está consolidado; estes itens só
valem se o artigo precisar de um número específico. Ordem: do maior ao menor
retorno esperado.

| Item | Onde | Ganho esperado (marginal) | Por que não foi feito |
| --- | --- | --- | --- |
| Primeira tentativa da passada única jogada fora (saídas de 4–32 M itemsets) | T40I10D1M 0,0025 (434 ms), kosarak 0,00085 e réplicas (66 ms), accidents 0,1 (85 ms), chess 0,4, T10I4D100K 0,00003, mushroom 0,05: 28–38 % da mineração | 1,4–1,6× na mineração em ~12 configurações médias; nulo nas outras | começar com 32 M itemsets resolve, mas a reserva de ~1,5 GB custa ~2,9 ms em toda execução (total do common 0,81×) e tira memória dos lotes de estouros do webdocs (0,87–0,91×): descartado (NOTES, 2026-11-07). Falta um buffer que cresça sem reservar tudo antes (memória virtual mapeada sob demanda) ou uma tentativa abortada que se possa retomar |
| Ordenação canônica das saídas enormes (resto do 1.4) | kosarak 0,0008 (53 M itemsets), fora dos conjuntos principais; mushroom 0,01 (~300 ms de 1,1 s) | ordenação ~39 → ~25 s no kosarak 0,0008; 1 configuração dos conjuntos principais | exige ordenar linhas inteiras na GPU (comparador sobre os ids); o maior esforço da lista |
| Construção conjunta e extração da pré-construção | T40I10D1M 0,01: ~55 e ~33 ms de ~120 ms | ~5–10 % da mineração em 3–4 configurações do large | o que sobrou é ordenação e subida de ponteiros, já perto da banda |
| Arena do accidents 0,1–0,2 (resto do 2.3 c) | ~9 GB; a varredura mostra 8–16 MB por bloco como o melhor | poucos por cento em 2 configurações | precisa de um limite mais justo dentro das árvores prontas, bem mais complexo que o atual |
| Resíduo do T10I4D10M 0,0002 na escolha das raízes | 3 raízes de subárvore média | ~2 % (306 contra 313 ms) em 1 configuração | o que separa essas raízes (tamanho da árvore condicional) só se conhece depois de construí-la |
| Resto da preparação (2.1) | bases pequenas | ~1–3 ms por execução, menos que a oscilação da leitura (2.10) | some no ruído do total |

## 3. Melhorias de método

- ~~**[exp] Experimentos do artigo no código final**~~ **feito** (2026-11-22):
  ablação (`bench.py ablacao`, 7 variantes × 69 configurações dos três
  conjuntos, 2.760 execuções válidas), memória de pico (`bench.py memoria`,
  RSS do host das 7 implementações e VRAM, 483 execuções), varreduras de
  grain (com `auto`) e de blocos refeitas, varredura de grain da etapa 4.3
  e só-mineração da GPU refeitas. Relatório:
  `reports/relatorio_ablacao_memoria.md` (figuras j e k). Falta medir a
  memória de GPU do Apriori e do Eclat (não instrumentados).
- ~~**[exp] Baseline multi-thread na CPU**~~ **feito** (etapa 1): `fpg_omp`
  (mineração paralela por item, 24 threads) e o Borgelt estão no benchmark
  (`cpu_omp`, `cpu_borgelt`) e nos relatórios.
- **[exp] Contadores de hardware:** o Nsight Compute exige permissão de
  administrador (`ERR_NVGPUCTRPERM`) e o Nsight Systems desta máquina está sem
  o importador. Com acesso, medir a banda e a ocupação reais de cada kernel no
  lugar das estimativas por tráfego mínimo.
- **[doc] Relatórios históricos:** `reports/fase0.md` … `fase6.md` descrevem
  o estado de cada fase quando ela foi concluída (números da época). Não
  atualizar; servem de histórico.

## 4. Feito recentemente (contexto)

- **Comparação com Apriori e Eclat em GPU** (antigos 1.4 e 1.5): o bug do
  Eclat era `next_j` não reiniciado ao passar ao próximo membro da classe (só o
  primeiro membro gerava candidatos). Os dois baselines estão no benchmark
  (`gpu_apriori`, `gpu_eclat`, com timeout por execução e coluna `status`), nas
  figuras f e g e na seção 12 do relatório por fase. Falta rodá-los no conjunto
  reduzido (junto com 1.1).
- **Custos fixos da GPU:** arenas e pool dimensionados pela necessidade,
  passada única otimista na mineração, memory pool do CUDA para todas as
  alocações, ordenação de bloco para até 16 K transações. Antes/depois na
  seção 9.5 do relatório (`results/pre_opt/` guarda a rodada anterior).
- **Atenção:** com o memory pool, a memória de pico medida por
  `cudaMemGetInfo` (`mem_construcao_MB`, `mem_gpu_pico_MB`) reflete o
  crescimento do pool, não cada alocação; compare com cuidado com rodadas antigas.
- Suportes padrão (os mais usados na literatura FIMI) são o conjunto principal
  (`results/`); os reduzidos viram experimento complementar (`FPG_SET=low`).
- Todas as medições usam uma única GPU, a do slot PCIe x16 (`FPG_GPU_BUS`);
  cada execução registra o barramento. A outra GPU (x4) pode ser usada só para
  testes de corretude, nunca para medir tempo.
- Correção: arenas e pool da mineração eram zerados fora do cronômetro
  (10–34 ms por execução invisíveis no CSV). Agora a preparação é medida
  (`mineracao_preparacao`).
