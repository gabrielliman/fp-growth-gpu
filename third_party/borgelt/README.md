# fpgrowth de Christian Borgelt

`fpgrowth-6.21.tar.gz`: versão 6.21 (2022-11-22) do FP-Growth de Christian
Borgelt, com as bibliotecas de que ele depende (`util`, `math`, `tract`,
`apriori`), como distribuída em <https://borgelt.net/fpgrowth.html>. Licença
MIT (`fpgrowth/doc/mit-license.txt` dentro do arquivo).

Usado de duas formas:

- **referência de corretude** do sequencial (`scripts/check_reference.sh`);
- **baseline de CPU** nos benchmarks (implementação `cpu_borgelt`).

Compilação: `./scripts/build_borgelt.sh` extrai o arquivo em `build/borgelt/`
e gera `build/fpgrowth_borgelt` com as flags do makefile do autor
(`-O3 -funroll-loops -DNDEBUG`) mais `-march=native`.
