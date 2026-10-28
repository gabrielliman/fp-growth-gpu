// fpg_canon: converte uma saída "i1 i2 ... (suporte)" com itens e linhas em
// qualquer ordem (ex.: fpgrowth de Borgelt com -v" (%a)") para o formato
// canônico de write_canonical. O conjunto vazio, se presente, é descartado.
// uso: fpg_canon <entrada> <saida>
// Imprime no stderr "itemsets=N soma_suportes=S".

#include <cstdio>
#include <exception>
#include <stdexcept>
#include <string>
#include <vector>

#include "common/output.hpp"

int main(int argc, char** argv) try {
    if (argc != 3) {
        std::fprintf(stderr, "uso: fpg_canon <entrada> <saida>\n");
        return 1;
    }
    FILE* f = std::fopen(argv[1], "rb");
    if (!f) throw std::runtime_error(std::string("não foi possível abrir ") + argv[1]);
    fpg::ItemsetList sets;
    std::vector<int32_t> line;
    std::vector<char> buf(1 << 22);
    int64_t cur = -1, sum = 0;
    bool in_sup = false;
    size_t n;
    while ((n = std::fread(buf.data(), 1, buf.size(), f)) > 0) {
        for (size_t i = 0; i < n; ++i) {
            const char c = buf[i];
            if (c >= '0' && c <= '9') {
                cur = (cur < 0 ? 0 : cur * 10) + (c - '0');
            } else if (c == '(') {
                if (in_sup) throw std::runtime_error("suporte malformado");
                if (cur >= 0) line.push_back(static_cast<int32_t>(cur));
                cur = -1;
                in_sup = true;
            } else if (c == ')') {
                if (!in_sup || cur < 0) throw std::runtime_error("suporte malformado");
                if (!line.empty()) {
                    sets.add(line.data(), static_cast<int>(line.size()), static_cast<int32_t>(cur));
                    sum += cur;
                }
                line.clear();
                cur = -1;
                in_sup = false;
            } else {
                if (cur >= 0 && !in_sup) line.push_back(static_cast<int32_t>(cur));
                if (!in_sup) cur = -1;
                if (c != ' ' && c != '\n' && c != '\r' && c != '\t') throw std::runtime_error("caractere inválido");
            }
        }
    }
    std::fclose(f);
    if (!line.empty() || in_sup) throw std::runtime_error("última linha sem suporte");
    fpg::write_canonical(argv[2], sets, {});
    std::fprintf(stderr, "itemsets=%zu soma_suportes=%lld\n", sets.size(), (long long)sum);
    return 0;
} catch (const std::exception& e) {
    std::fprintf(stderr, "erro: %s\n", e.what());
    return 1;
}
