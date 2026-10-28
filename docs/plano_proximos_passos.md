# Plano dos próximos passos

Este plano organiza o trabalho que vem depois da versão atual. Hoje o núcleo
(contagem → mineração) é **8,6× mais rápido** que o sequencial (média
geométrica) e o ponta a ponta é **2,3× mais rápido** (conjunto padrão,
`reports/relatorio_fases_suporte_padrao.md`). Esses números deixam duas
perguntas sem resposta:

1. **Contra quem estamos ganhando?** O sequencial é nosso e usa uma thread de
   24. Falta comparar com uma implementação de CPU otimizada e com uma versão
   multi-thread.
2. **E em bases grandes?** Todas as bases atuais rodam em milissegundos ou
   poucos segundos, onde os custos fixos da GPU (~ms) pesam muito. A GPU
   deveria se destacar em bases maiores, mas isso ainda não foi medido.

Por isso a ordem é **comparação justa → bases maiores → ponta a ponta →
núcleo**. Primeiro mostramos que o resultado se sustenta; depois o melhoramos.

| Etapa | Conteúdo | Usa a GPU x16? |
| --- | --- | --- |
| 0 | Protocolo e ferramenta de comparação antes/depois | não |
| 1 | Baselines de CPU fortes: Borgelt e sequencial multi-thread | sim, nos benchmarks |
| 2 | Modo só-mineração e bases grandes | sim |
| 3 | Ponta a ponta: leitura, escrita e cópia H2D | sim |
| 4 | Núcleo: construção, árvores gigantes e `grain` automático | sim |

---

## Etapa 0. Protocolo comum a toda mudança

Toda mudança das etapas 1 a 4 segue os mesmos seis passos. O objetivo é que
cada ganho (ou perda) fique registrado com o antes, o depois, a explicação e a
prova de que a saída continua correta.

### 0.1 Os seis passos

1. **Medir o "antes".** Antes de mexer no código, copie as medições atuais da
   versão de referência para `results/pre_<etapa>/` (ex.:
   `results/pre_leitura/raw_common.csv`). Se as medições atuais forem de um
   commit anterior ao que você vai modificar, rode o benchmark de novo antes.
2. **Implementar em `build-dev/`.** Nunca recompile `build/` com um benchmark
   rodando: ele troca o binário no meio da medição.
3. **Testar a corretude** (detalhes em 0.2). Se um teste falhar, a mudança não
   segue. Nunca ajuste um teste para passar.
4. **Instalar em `build/` e medir o "depois"** com o mesmo comando do "antes",
   na mesma GPU (x16, `FPG_GPU_BUS`) e com a máquina sem outros jobs pesados
   (o benchmark espera a GPU, mas não a CPU: confira `uptime` antes). **Não
   compile nem rode testes durante uma medição**: a CPU disputada contamina a
   leitura, a escrita e as implementações de CPU.

   > **Deriva entre rodadas.** A máquina é compartilhada: rodadas em momentos
   > diferentes variam ~5–15% mesmo sem mudança de código (medido em
   > 2026-10-28, ver `NOTES.md`). Diferenças desse tamanho entre rodadas não
   > são efeito. Para mudanças de efeito pequeno, meça o "antes" e o "depois"
   > na mesma rodada, intercalados: guarde o binário antigo em
   > `build-antes/` e rode as duas versões configuração a configuração.
   > Comparações entre implementações (GPU × Borgelt × OpenMP) só valem dentro
   > de uma mesma rodada.
5. **Comparar** com `scripts/compare_runs.py` (0.3) e conferir se o efeito
   bate com a explicação esperada. Um ganho sem explicação é tão suspeito
   quanto uma perda.
6. **Registrar** (0.4) e fazer um commit por mudança, com o efeito medido na
   mensagem (ex.: `leitura paralela: leitura 3,1x mais rápida, ponta a ponta
   2,3x -> 2,9x`).

### 0.2 Bateria de testes de corretude

| Teste | Comando | Quando |
| --- | --- | --- |
| Suíte | `./build-dev/tests` (596 verificações, 0 falhas) | sempre |
| Suíte com Eclat | `./build-dev/tests --with-eclat` | quando mexer em `src/common/` ou nos baselines |
| GPU × sequencial etapa a etapa | `FPG_BUILD_DIR=build-dev ./scripts/validate_gpu.sh "--mine=dynamic" chess:0.6 mushroom:0.1 retail:0.002 T10I4D100K:0.002 kosarak:0.002 accidents:0.4` (e o mesmo com `--mine=static`) | sempre que mexer em `src/gpu/` |
| Estresse da dinâmica | `FPG_BUILD_DIR=build-dev FPG_GPU_BUS=00000000:08:00.0 ./scripts/stress_dynamic.sh` (420/420, ~30 min, pode usar a GPU x4) | sempre que mexer em `mine.cu` ou `tree_core.cuh` |
| Sequencial × Borgelt | `./scripts/check_reference.sh ../ref/fpgrowth/src/fpgrowth` | sempre que mexer em `src/seq/` ou na leitura/escrita |
| Hash no benchmark | automático: toda execução do `bench.py` compara o SHA-256 da saída com o do sequencial (`valido=1`) | todo benchmark |

> `validate_gpu.sh` ainda usa `build/` fixo; aceitar `FPG_BUILD_DIR` (como
> `stress_dynamic.sh` já faz) é a primeira tarefa da etapa 0.

### 0.3 Ferramenta de comparação: `scripts/compare_runs.py` (a criar)

Hoje cada comparação antes/depois (seções 9.5 e 11 do relatório) é escrita à
mão dentro do `relatorio_fases.py`. Antes das etapas seguintes, crie um script
genérico:

```bash
$PY scripts/compare_runs.py results/pre_leitura/raw_common.csv results/raw.csv \
    --impl gpu_dynamic --etapas leitura,total --out results/pre_leitura/comparacao.md
```

Ele deve produzir, por configuração (dataset, minsup) e por etapa:

- mediana antes, mediana depois, razão (antes/depois) e diferença em ms;
- se a diferença está acima do ruído, dado pela variação entre as 5 repetições
  (ex.: diferença maior que 2× o intervalo interquartil das duas medições);
- média geométrica das razões e soma dos tempos;
- linhas inválidas (`valido=0`) destacadas, que bloqueiam a mudança.

**Teste do script:** compare `results/raw.csv` com ele mesmo (todas as razões
devem dar 1,00 e nada acima do ruído) e `results/pre_opt/raw_common.csv` com
`results/raw.csv` (deve reproduzir os números da seção 9.5 do relatório).

### 0.4 Como registrar cada mudança

Para cada mudança, três registros:

1. **`NOTES.md`:** uma entrada no diário com este formato:

   ```markdown
   ## <data> — <nome da mudança>
   - **Motivação:** qual gargalo, com o número que o mostra (ex.: "leitura é
     41 % do total do gpu_dynamic em kosarak 0,002").
   - **Hipótese:** o que deve mudar e quanto, com a conta (ex.: "parsing em 12
     threads: até ~10x na leitura; ponta a ponta deve ir de X para Y").
   - **O que foi feito:** arquivos e decisão de projeto, com as alternativas
     descartadas e por quê.
   - **Corretude:** testes da 0.2 rodados e resultado.
   - **Efeito medido:** tabela do `compare_runs.py` (resumo) e o caminho do
     arquivo completo.
   - **Explicação:** por que o efeito foi esse; se diferiu da hipótese, por quê.
   - **Efeitos colaterais:** outras etapas que mudaram (ex.: mais memória de
     pico, H2D mais lenta).
   ```

2. **Relatório:** uma seção nova em `scripts/relatorio_fases.py`, gerada a
   partir de `results/pre_<etapa>/`, como as seções 9.5 e 11. Nada de números
   digitados à mão.
3. **`TODO.md`:** marcar o item como feito, com o resultado em uma linha, e
   abrir itens novos que a mudança revelar.

Resultados negativos também são registrados (ex.: o `--split-min` do TODO 2.3,
que ficou 1,5–2× mais lento). Eles evitam que alguém repita o experimento.

---

## Etapa 1. Comparação justa com a CPU

### 1.1 FP-Growth do Borgelt como baseline de CPU

**Por quê.** O `fpgrowth` de Christian Borgelt é a implementação de CPU de
referência na área. Já o usamos para validar o sequencial, mas nunca medimos o
tempo dele. Se o nosso sequencial for mais lento que o Borgelt, o 8,6× está
inflado; se for parecido, o resultado se fortalece.

**Como fazer.**

1. Compilar o Borgelt de `../ref/fpgrowth/src` com `-O3 -march=native` e
   registrar a versão e as flags no `NOTES.md`. Copiar o binário (ou um script
   que o compile) para dentro do repositório, em `third_party/borgelt/`, para
   que o colaborador consiga reproduzir.
2. Adicionar a implementação `cpu_borgelt` em `IMPLS` de `scripts/bench.py`.
   O Borgelt não imprime nosso CSV de etapas, então:
   - criar `scripts/borgelt_run.py`, que roda
     `fpgrowth -ts -s-<abs> -v" (%a)" base.dat saida.txt`, mede o tempo de
     parede e converte as fases que o Borgelt imprime no stderr ("reading …
     [x s]", "sorting …", "writing …") para o nosso formato
     (`impl,dataset,minsup,etapa,tempo_ms`), com as etapas `leitura`,
     `pre_processamento`, `mineracao_e_escrita` e `total`;
   - converter a saída para a forma canônica com `scripts/canon.py` **fora** do
     tempo medido, para que o hash seja comparado com o do sequencial.
3. O Borgelt escreve a saída durante a mineração, então suas fases não se
   alinham com as nossas. Compare só `total` e, na etapa 2, o modo sem saída
   (o Borgelt aceita rodar sem arquivo de saída).

**Testes.** `valido=1` em todas as execuções do conjunto padrão (o hash da
saída convertida tem de bater com o do sequencial). Rodar antes
`check_reference.sh` para confirmar que a conversão funciona.

**Medir.** `FPG_IMPLS=cpu_borgelt $PY scripts/bench.py main` nos conjuntos
`common` e `low`.

**Registrar.** Nova coluna nas tabelas de comparação (`plots.py`), nova série
nas figuras f e g e uma seção no relatório: "speedup sobre o Borgelt" ao lado
de "speedup sobre o nosso sequencial". Se o Borgelt for mais rápido que o
nosso sequencial, o speedup principal do relatório passa a ser sobre ele.

### 1.2 Sequencial multi-thread (OpenMP)

**Por quê.** A GPU usa a placa inteira; o sequencial usa 1 dos 24 núcleos. Uma
versão multi-thread mostra quanto da vantagem é da GPU e quanto é só do
paralelismo.

**Como fazer.**

1. Novo binário `fpg_omp` (`src/seq/main_omp.cpp`), que reaproveita
   `fpgrowth_seq.cpp`:
   - contagem e pré-processamento: laços paralelos por transação, com
     histogramas por thread somados no fim;
   - construção: mantida sequencial na primeira versão (o tempo dela é pequeno
     frente à mineração na maioria dos casos; medir antes de paralelizar);
   - mineração: o laço sobre os itens do cabeçalho vira
     `#pragma omp parallel for schedule(dynamic, 1)`; cada item tem sua base
     condicional independente. Cada thread grava num `ItemsetList` próprio e as
     listas são concatenadas no fim. Processar os itens em ordem de custo
     decrescente (os de maior suporte primeiro) reduz o desbalanceamento, como
     na mineração estática da GPU.
2. Número de threads por `--threads N` (padrão: `OMP_NUM_THREADS`). Como a
   máquina é compartilhada, registrar no `NOTES.md` a carga (`uptime`) durante
   as medições.

**Testes.**

- Saída byte a byte idêntica à do `fpg_seq` (`cmp`) em todas as configurações
  dos dois conjuntos e nas bases de `tests/data/`, com 1, 2, 12 e 24 threads.
- Rodar 20 vezes uma configuração grande (mushroom 0,01) com 24 threads e
  conferir o hash em todas (procura condições de corrida).

**Medir.**

- Escalabilidade: tempo da mineração com 1, 2, 4, 8, 12 e 24 threads nas
  configurações `MID_SETS` de cada conjunto (novo subcomando
  `bench.py threads`, saída em `results/threads.csv`).
- Benchmark principal com `cpu_omp` (24 threads) em `IMPLS`.

**Registrar.** Figura de escalabilidade (speedup × threads, uma linha por
dataset) e o speedup da GPU sobre `cpu_omp` nas tabelas. Explicar onde a
escalabilidade satura (desbalanceamento: um item com quase toda a carga, como
em accidents; ou banda de memória).

**Critério de aceite da etapa 1.** O relatório mostra, para cada configuração,
o speedup da GPU sobre o sequencial, o Borgelt e o OpenMP, todos com
`valido=1`.

---

## Etapa 2. Bases maiores

### 2.1 Modo só-mineração (`--no-output`)

**Por quê.** Abaixo de kosarak 0,0008 o limite é a RAM do host, que precisa
guardar todos os itemsets para escrever a saída (`results/kosarak_ext/`). As
bases grandes vão bater no mesmo limite. Medir sem escrever a saída é prática
comum nos artigos da área (o próprio Borgelt tem esse modo) e isola o que
estamos acelerando.

**Como fazer.**

1. Definir em `src/common/` um **resumo da saída independente da ordem**:
   número de itemsets, soma dos suportes e um hash de 64 bits que é a soma
   (módulo 2^64) de `h(itemset)`, onde `h` combina os ids originais em ordem
   crescente e o suporte (ex.: splitmix64 encadeado). A soma não depende da
   ordem em que os itemsets aparecem, então GPU e CPU podem gerá-los em
   qualquer ordem.
2. Sequencial e OpenMP: com `--no-output`, a mineração acumula o resumo em vez
   de guardar os itemsets (memória constante).
3. GPU: com `--no-output`, os blocos acumulam o resumo em registradores e fazem
   uma redução no fim, sem escrever itemsets na memória global nem copiá-los
   para o host. Os ids originais vêm de `rank_to_id`, já disponível na GPU.
4. Imprimir o resumo no stderr (`itemsets=… soma_suportes=… hash_saida=…`) e
   fazer o `bench.py` usá-lo como critério de validade quando `--no-output`
   estiver ligado (novo conjunto de flags por `FPG_NO_OUTPUT=1`).
5. Medir o tempo com o mesmo nome de etapa, `mineracao`; a etapa `escrita`
   some.

**Testes.**

- Teste unitário do hash: o resumo calculado sobre a saída canônica de cada
  base de `tests/data/` (lida do arquivo) tem de bater com o resumo do
  `--no-output`, em `fpg_seq`, `fpg_gpu --mine=static` e
  `fpg_gpu --mine=dynamic`.
- Nas 48 configurações dos dois conjuntos, o resumo da GPU é igual ao do
  sequencial.
- Sensibilidade: mudar um suporte em 1 ou trocar um item em um itemset (teste
  forçado na suíte) muda o hash.

**Medir.** Novo conjunto `FPG_SET=no_output` com kosarak 0,0008, 0,0007,
0,0006 e 0,0005 e as configurações mais pesadas do conjunto reduzido. Comparar
a mineração com e sem saída nas configurações em que as duas rodam (o custo da
escrita dos itemsets na GPU fica visível).

**Registrar.** Seção nova no relatório com o kosarak estendido (substitui o
`results/kosarak_ext/README.md`) e a explicação de que a validação é pelo
resumo, não pelo arquivo.

### 2.2 Bases grandes: webdocs e sintéticas

**Por quê.** Mostrar como o ganho escala com o tamanho da base. Esperamos que o
speedup cresça, porque os custos fixos ficam pequenos frente ao trabalho.

**Bases.**

| Base | Tamanho | Origem |
| --- | --- | --- |
| webdocs | 1,7 M transações, 5,3 M itens distintos, ~1,4 GB | repositório FIMI (mesmo espelho do `download_data.sh`) |
| T10I4D10M | 10 M transações, média 10 itens | gerador IBM Quest |
| T40I10D1M | 1 M transações, média 40 itens (mais densa) | gerador IBM Quest |
| kosarak ×k | kosarak replicado k vezes (k = 2, 4, 8) | script nosso; escalabilidade com a mesma distribuição |

**Como fazer.**

1. Estender `scripts/download_data.sh` com o webdocs.
2. Gerador IBM Quest: procurar uma implementação de código aberto e fixá-la
   numa versão em `third_party/`. Se não houver uma confiável, escrever
   `scripts/gen_quest.py` seguindo Agrawal e Srikant (1994), com semente
   fixa. Registrar parâmetros e semente; as bases geradas não vão para o git.
3. `scripts/replicate.py data/kosarak.dat 4 > data/kosarak_x4.dat`. Com a base
   replicada k vezes e o suporte relativo fixo, os itemsets frequentes são os
   mesmos e os suportes absolutos são multiplicados por k: um teste de
   corretude barato.
4. Novo conjunto `FPG_SET=large` em `gpuutil.py`, com 3 suportes por base,
   escolhidos para que o sequencial leve entre ~10 s e ~10 min. Para o
   webdocs, usar os suportes da literatura (0,2–0,05).
5. Conferir os limites antes de rodar:
   - offsets são `int32`: até ~2,1 G itens no total (o webdocs tem ~300 M,
     cabe; T40I10D10M não caberia);
   - a GPU tem 24 GB e a base em CSR precisa caber nela junto com a árvore e
     as arenas. O `mem_gpu_pico_MB` do stderr mostra quanto sobra;
   - a RAM do host: usar `FPG_MEM_LIMIT=auto` e `--no-output` quando a saída
     não couber.

**Testes.**

- Saída (ou resumo, com `--no-output`) da GPU igual à do sequencial em todas
  as configurações.
- Base replicada: o conjunto de itemsets de `kosarak_x4` é igual ao de
  `kosarak` no mesmo suporte relativo, com os suportes ×4 (script de checagem
  sobre as duas saídas canônicas).
- `--debug` da GPU numa configuração de cada base nova (compara cada etapa
  com o sequencial).

**Medir.** `FPG_SET=large $PY scripts/bench.py main` com seq, cpu_borgelt,
cpu_omp, gpu_static e gpu_dynamic (os baselines Apriori e Eclat com timeout
de 300 s).

**Registrar.** Relatório próprio (`reports/relatorio_fases_bases_grandes.md`)
e uma figura de speedup × tamanho da base (kosarak ×1, ×2, ×4, ×8) com uma
linha para cada etapa do pipeline. É a figura que mostra se a GPU escala.

**Critério de aceite da etapa 2.** Speedups medidos e validados nas bases
grandes, e a curva de escalabilidade com o tamanho explicada.

---

## Etapa 3. Ponta a ponta

Hoje leitura e escrita rodam na CPU e limitam o ponta a ponta. Pela lei de
Amdahl, o teto do speedup ponta a ponta é `T_total_seq / (T_leitura +
T_escrita)`. Calcule esse teto por configuração antes de cada mudança (ele vai
na "hipótese" do `NOTES.md`) e confira depois quanto dele foi alcançado.

### 3.1 Leitura paralela (TODO 2.10)

**Por quê.** É a maior fase restante em kosarak e accidents.

**Como fazer.** Duas opções; começar pela primeira, que é mais simples e vale
para todas as implementações.

1. **CPU multi-thread:** ler o arquivo com `read` em um buffer, dividi-lo em
   N pedaços alinhados ao próximo `\n`, fazer o parsing de cada pedaço numa
   thread (vetores locais de itens e offsets) e juntar com um prefix sum dos
   tamanhos. Mantém a semântica atual de `read_fimi`: duplicatas removidas,
   linha final sem `\n` e erros de caractere inválido.
2. **Parsing na GPU:** copiar o texto bruto (H2D) e fazer o parsing com scans
   (posições de `\n` e de separadores → índices → conversão dos números). Só
   vale se a cópia do texto (maior que o CSR) não anular o ganho; decidir pela
   medição da opção 1.

**Testes.** CSR idêntico ao de `read_fimi` atual (comparação direta) em todas
as bases e em arquivos de borda criados para o teste: arquivo vazio, só linhas
vazias, sem `\n` final, `\r\n`, espaços duplos, item no limite de `int32`,
caractere inválido (tem de lançar erro) e uma linha maior que o pedaço de
cada thread.

**Medir.** Etapa `leitura` e `total` nos conjuntos `common` e `large`, com a
nova leitura em todas as implementações (a comparação continua justa porque
todas leem do mesmo jeito). Registrar também o speedup da leitura por número
de threads.

### 3.2 Escrita (TODOs 1.4 e 2.9)

**Por quê.** A escrita da saída da GPU ainda é mais lenta que a do sequencial
em kosarak 0,0008, porque a ordenação no host não aproveita a chave de 16
bytes quando os prefixos comuns são longos.

> **Revisto em 2026-10-28** (resultado da etapa 1): o Borgelt escreve 90 M
> itemsets (mushroom 0,01) em menos de 1,8 s, junto com a mineração, porque
> escreve na ordem da busca e reaproveita o texto do prefixo; a nossa escrita
> canônica leva 25,6 s e decide o ponta a ponta. A forma canônica é um
> requisito nosso de validação. A prioridade passa a ser o passo 0 abaixo.

**Como fazer.**

0. **Saída em qualquer ordem:** `--out` escreve os itemsets na ordem em que
   saem (sem ordenar as linhas, itens na ordem da busca), como o Borgelt; a
   validação usa o resumo da saída (`fpg_canon --summary`, etapa 2.1) ou
   converte para a forma canônica fora do tempo medido. Na GPU, gerar o texto
   no dispositivo (formatação paralela por itemset) e copiar o texto pronto.
   Medir contra o Borgelt com saída.
1. **Ordem completa na GPU:** ordenar os itemsets na GPU com um comparador
   sobre a sequência de ids que reproduza a ordem do texto (`LC_ALL=C sort` das
   linhas, ou seja, ordem lexicográfica dos dígitos decimais). Com a ordem
   completa feita na GPU, o host só formata o texto, sem ordenar.
2. **Formatação paralela no host:** dividir a lista ordenada em N faixas,
   formatar cada uma numa thread e escrever os buffers na ordem.
3. Para manter a comparação justa, a escrita paralela (passo 2) vale para
   todas as implementações; a ordenação na GPU (passo 1) é da GPU.

**Testes.** `cmp` contra o sequencial em todas as configurações dos conjuntos
`common` e `low` e em kosarak 0,0008 (é o caso que motivou a mudança). Teste
específico na suíte para a ordem lexicográfica dos dígitos: itemsets como
`{9}`, `{10}`, `{9 10}`, `{100}` e prefixos comuns longos.

**Medir.** Etapa `escrita` e `total`. Usar `FPG_WRITE_PROFILE=1` para separar
ordenação, formatação e gravação, antes e depois.

### 3.3 Memória pinned e cópia H2D sobreposta (TODO 2.11)

**Por quê.** Ganho pequeno (~1–3 ms), mas é o que pesa nas configurações em que
a GPU ainda perde, com o total do sequencial abaixo de ~20 ms.

**Como fazer.** Ler a base direto para um buffer pinned (`cudaHostAlloc`),
copiar em pedaços em um stream e lançar a contagem de cada pedaço assim que ele
chegar. Se a leitura paralela (3.1) já tiver dividido a base em pedaços, a
cópia de cada pedaço pode começar quando o parsing dele terminar.

**Testes.** Suíte, `validate_gpu.sh` e hash do benchmark (a contagem por
pedaços tem de dar os mesmos suportes).

**Medir.** Etapas `transferencia_h2d`, `contagem` e `total`, com foco nas
configurações pequenas (chess 0,8, mushroom 0,3, T10I4D100K 0,01).

**Critério de aceite da etapa 3.** O ponta a ponta sobe e cada configuração
mostra qual fração do teto de Amdahl foi alcançada.

---

## Etapa 4. Núcleo

### 4.1 Construção por radix híbrido (TODO 2.5)

**Por quê.** A ordenação lexicográfica das transações tem custo fixo de ~2–3
ms e é o que faz a construção perder nas árvores pequenas (chess, mushroom).

**Como fazer.** Ordenar primeiro com radix sort por uma chave curta (os
primeiros ranks da transação empacotados em 64 bits, ou um hash do prefixo) e
só resolver com o comparador completo os segmentos de chaves empatadas.

**Testes.** `--debug` (árvore idêntica à sequencial), a suíte e o estresse.

**Medir.** `bench_build.py` (só construção) nos dois conjuntos, e `total`.

### 4.2 Árvores condicionais gigantes (TODO 2.3)

**Por quê.** Em accidents, poucas raízes concentram a carga e a construção de
cada árvore condicional gigante roda num único bloco. O `--split-min` (mandar
essas raízes para a construção de grade inteira) ficou 1,5–2× mais lento.

**Como fazer.** Dividir uma construção entre vários blocos dentro do kernel
persistente: os blocos ociosos pegam fatias da ordenação e da contagem da
árvore gigante, com sincronização por contadores atômicos na memória global.

**Testes.** Estresse com `--arena-kb` pequeno (força estouros), `--debug` e a
suíte. Testar também com poucos blocos, para exercitar a espera entre blocos:
criar uma flag `--blocks N` (hoje o número de blocos é sempre o máximo
residente).

**Medir.** Etapa `mineracao` em accidents (todos os suportes dos dois
conjuntos) e o `desbalanceamento` do stderr (deve cair).

### 4.3 `grain` automático (TODO 2.4)

**Por quê.** Com `grain` 64 (padrão), mushroom 0,1 fica 6× pior que com 16. O
melhor `grain` depende da base e do suporte.

**Como fazer.** Usar `results/grain.csv` dos dois conjuntos para achar uma
regra a partir de grandezas conhecidas antes da mineração (número de nós da
árvore, itens frequentes, tamanho médio das bases condicionais). Implementar a
regra como padrão (`--grain auto`), mantendo o valor fixo disponível.

**Testes.** Estresse com `--grain auto` e a suíte.

**Medir.** Comparar `--grain auto` com o melhor `grain` fixo de cada
configuração (de `grain.csv`): o alvo é ficar a até 10 % do melhor em todas.

---

## Mais adiante

- **Bases maiores que a memória da GPU:** particionar as transações, construir
  e minerar por partes. Só depois da etapa 2, se as bases grandes mostrarem a
  necessidade.
- **Várias GPUs:** dividir as raízes da mineração entre as duas placas. A
  máquina tem duas RTX 4090 com links diferentes (x16 e x4), o que complica a
  medição; deixar para depois.

## Resumo dos critérios de aceite

| Etapa | Pronto quando |
| --- | --- |
| 0 | `compare_runs.py` reproduz a seção 9.5; `validate_gpu.sh` aceita `FPG_BUILD_DIR` |
| 1 | speedups sobre seq, Borgelt e OpenMP no relatório, todos válidos; figura de escalabilidade por threads |
| 2 | `--no-output` validado pelo resumo nas 48 configurações; kosarak até 0,0005; bases grandes medidas; figura de speedup × tamanho |
| 3 | leitura e escrita mais rápidas, com fração do teto de Amdahl por configuração |
| 4 | construção sem perda em árvores pequenas; desbalanceamento menor em accidents; `grain auto` a até 10 % do melhor |
