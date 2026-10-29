#pragma once
// Representação de itemsets minerados e escrita da saída.
//
// Formato canônico: uma linha por itemset, itens em ordem crescente de id
// original separados por espaço, seguidos de " (suporte)". As linhas são
// ordenadas lexicograficamente (ordem de bytes, igual a `LC_ALL=C sort`).
//
// Saída em qualquer ordem (--out-order=any, etapa 3.2 do plano): as mesmas
// linhas, mas na ordem em que a mineração as produz e com os itens na ordem da
// busca, como o Borgelt escreve. Valida-se pelo resumo (fpg_canon --summary) ou
// convertendo para a forma canônica (fpg_canon), fora do tempo medido.

#include <cstdint>
#include <cstdio>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

#include "common/fimi.hpp"
#include "common/summary.hpp"

namespace fpg {

// Itemsets em CSR. Os itens podem estar como ranks ou ids originais, conforme
// quem produziu; to_canonical_lines recebe a tabela rank -> id quando preciso.
//
// Texto da saída que ainda está em outro lugar (na GPU): write grava tudo em f
// (em pedaços, sem trazer o texto inteiro para o host); fetch copia para dst
// (bytes() bytes), quando é preciso intercalar ou conferir.
struct DeviceText {
    virtual ~DeviceText() = default;
    virtual size_t bytes() const = 0;
    virtual void write(FILE* f) const = 0;
    virtual void fetch(char* dst) const = 0;
};

// Saída já formatada: linhas prontas (ids originais), somadas aos itemsets em
// CSR, no host (`text`) ou na GPU (`device_text`, é como a GPU devolve a saída;
// os dois não se misturam). `n_text` é o número de linhas formatadas. Com
// `text_sorted`, as linhas já estão na forma canônica e ordenadas (saída
// canônica da GPU) e write_canonical só as intercala com as do CSR; sem ele
// (qualquer ordem), só write_any aceita o texto.
//
// Modo resumo (--no-output): com `summary` definido, add() só acumula o resumo
// da saída (summary.hpp) e não guarda nada. `summary_ids`, se definido,
// traduz os itens (ranks) para ids originais.
struct ItemsetList {
    std::vector<int32_t> items;
    std::vector<int64_t> offsets{0};
    std::vector<int32_t> support;
    std::vector<char, DefaultInitAllocator<char>> text;  // sem zerar em resize
    uint64_t n_text = 0;
    bool text_sorted = false;
    std::shared_ptr<const DeviceText> device_text;
    OutputSummary* summary = nullptr;
    const int32_t* summary_ids = nullptr;

    // Itemsets em CSR (sem contar os de `text`).
    size_t size() const { return support.size(); }
    // Todos os itemsets, inclusive os já formatados.
    size_t n_all() const { return support.size() + n_text; }
    void add(const int32_t* it, int len, int32_t sup) {
        if (summary) {
            uint64_t s = 0;
            for (int k = 0; k < len; ++k) s += item_mix(summary_ids ? summary_ids[it[k]] : it[k]);
            summary->add_set(s, len, sup);
            return;
        }
        items.insert(items.end(), it, it + len);
        offsets.push_back(static_cast<int64_t>(items.size()));
        support.push_back(sup);
    }
    void append(const ItemsetList& o) {
        int64_t base = static_cast<int64_t>(items.size());
        items.insert(items.end(), o.items.begin(), o.items.end());
        for (size_t i = 1; i < o.offsets.size(); ++i) offsets.push_back(base + o.offsets[i]);
        support.insert(support.end(), o.support.begin(), o.support.end());
    }
};

// Converte para linhas canônicas ordenadas. Se rank_to_id não for vazio, os
// itens são ranks e são traduzidos para ids originais.
std::vector<std::string> to_canonical_lines(const ItemsetList& sets, const std::vector<int32_t>& rank_to_id);

void write_lines(const std::string& path, const std::vector<std::string>& lines);

// Threads da escrita (formatação e ordenação): FPG_WRITE_THREADS ou todas as da máquina.
int write_threads();

// Escreve a saída canônica de `sets` em `path`, com o mesmo resultado (byte a
// byte) que write_lines(path, to_canonical_lines(sets, rank_to_id)), mas com
// todas as linhas num único buffer de texto e um vetor de (chave, posição) para
// a ordenação: ~45 bytes por itemset em vez de ~80, e sem snprintf. Se `sets`
// tem texto já ordenado (text_sorted), as linhas do CSR são intercaladas com
// ele; texto fora de ordem é erro.
void write_canonical(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id);

// Escreve os itemsets em CSR na ordem em que estão, com os itens na ordem em que
// estão (traduzidos por rank_to_id, se não vazio), e depois `sets.text`. Sem
// ordenar: é a saída em qualquer ordem.
void write_any(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id);

enum class OutOrder { Canonical, Any };

// "canonical" ou "any" (opção --out-order); outro valor é erro.
inline OutOrder parse_out_order(const std::string& s) {
    if (s == "canonical") return OutOrder::Canonical;
    if (s == "any") return OutOrder::Any;
    throw std::runtime_error("--out-order deve ser canonical ou any");
}

inline void write_output(const std::string& path, const ItemsetList& sets, const std::vector<int32_t>& rank_to_id,
                         OutOrder order) {
    if (order == OutOrder::Any) write_any(path, sets, rank_to_id);
    else write_canonical(path, sets, rank_to_id);
}

// Lê linhas "i1 i2 ... (suporte)", com itens e linhas em qualquer ordem, e
// chama add(itens, n, suporte) para cada uma. O conjunto vazio (linha só com o
// suporte) é descartado. Aceita o texto em pedaços (feed várias vezes) e
// lança std::runtime_error se o formato estiver errado.
class ItemsetTextParser {
public:
    template <class Add>
    void feed(const char* buf, size_t n, Add&& add) {
        for (size_t i = 0; i < n; ++i) {
            const char c = buf[i];
            if (c >= '0' && c <= '9') {
                cur_ = (cur_ < 0 ? 0 : cur_ * 10) + (c - '0');
                if (cur_ > INT32_MAX) throw std::runtime_error("número fora de int32");
            } else if (c == '(') {
                if (in_sup_) throw std::runtime_error("suporte malformado");
                if (cur_ >= 0) line_.push_back(static_cast<int32_t>(cur_));
                cur_ = -1;
                in_sup_ = true;
            } else if (c == ')') {
                if (!in_sup_ || cur_ < 0) throw std::runtime_error("suporte malformado");
                if (!line_.empty()) add(line_.data(), static_cast<int>(line_.size()), static_cast<int32_t>(cur_));
                line_.clear();
                cur_ = -1;
                in_sup_ = false;
            } else {
                if (cur_ >= 0 && !in_sup_) line_.push_back(static_cast<int32_t>(cur_));
                if (!in_sup_) cur_ = -1;
                if (c != ' ' && c != '\n' && c != '\r' && c != '\t') throw std::runtime_error("caractere inválido");
            }
        }
    }
    // Erro se o texto terminou no meio de uma linha.
    void finish() const {
        if (!line_.empty() || in_sup_ || cur_ >= 0) throw std::runtime_error("última linha sem suporte");
    }

private:
    std::vector<int32_t> line_;
    int64_t cur_ = -1;
    bool in_sup_ = false;
};

// Linhas canônicas ordenadas de `sets`, inclusive as de `sets.text`.
std::vector<std::string> to_canonical_lines_all(const ItemsetList& sets, const std::vector<int32_t>& rank_to_id);

}  // namespace fpg
