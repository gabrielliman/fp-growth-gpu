// fpg_canon: converte uma saída "i1 i2 ... (suporte)" com itens e linhas em
// qualquer ordem (ex.: fpgrowth de Borgelt com -v" (%a)") para o formato
// canônico de write_canonical. O conjunto vazio, se presente, é descartado.
// uso: fpg_canon <entrada> <saida>
//      fpg_canon --summary <entrada>   (só o resumo da saída, summary.hpp)
// Imprime no stderr "itemsets=N soma_suportes=S hash_saida=H".

#include <cstdio>
#include <exception>
#include <stdexcept>
#include <string>
#include <vector>

#include "common/output.hpp"

int main(int argc, char** argv) try {
    const bool only_summary = argc == 3 && std::string(argv[1]) == "--summary";
    if (argc != 3) {
        std::fprintf(stderr, "uso: fpg_canon <entrada> <saida> | fpg_canon --summary <entrada>\n");
        return 1;
    }
    const char* in = only_summary ? argv[2] : argv[1];
    FILE* f = std::fopen(in, "rb");
    if (!f) throw std::runtime_error(std::string("não foi possível abrir ") + in);
    fpg::OutputSummary summary;
    fpg::ItemsetList sets;
    fpg::ItemsetTextParser parser;
    std::vector<char> buf(1 << 22);
    int64_t sum = 0;
    size_t n;
    while ((n = std::fread(buf.data(), 1, buf.size(), f)) > 0)
        parser.feed(buf.data(), n, [&](const int32_t* it, int len, int32_t sup) {
            if (only_summary) summary.add(it, len, sup);
            else sets.add(it, len, sup);
            sum += sup;
        });
    std::fclose(f);
    parser.finish();
    if (only_summary) {
        std::fprintf(stderr, "itemsets=%llu", (unsigned long long)summary.n);
        summary.print(stderr);
        std::fprintf(stderr, "\n");
        return 0;
    }
    fpg::write_canonical(argv[2], sets, {});
    std::fprintf(stderr, "itemsets=%zu soma_suportes=%lld\n", sets.size(), (long long)sum);
    return 0;
} catch (const std::exception& e) {
    std::fprintf(stderr, "erro: %s\n", e.what());
    return 1;
}
