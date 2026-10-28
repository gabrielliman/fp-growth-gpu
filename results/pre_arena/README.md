Medições anteriores à correção do tamanho da arena da mineração (TODO 1.5,
commit a8245e9): a pilha de quadros era reservada para n_items níveis e a
arena era max(2·necessidade, pilha + 16 KB), o que causava milhares de
estouros no retail com suporte baixo.

Usadas como "antes" em scripts/compare_runs.py e no relatório.
