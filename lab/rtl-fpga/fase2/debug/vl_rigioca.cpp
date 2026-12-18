// T10 B2 (docs/rtl-fpga/fase2/DEBUG-B.md §2 punto 2): rigioco in Verilator dalla nostra fotografia. Main nostro attorno
// a un modello Verilator NON modificato, compilato con --vpi --public-flat-rw e le opzioni di traccia di A. Scrive lo
// stato con vpi_put_value (registri e voci di memoria per nome VPI), fa eval, poi rigioca i cicli [s, N) con gli
// ingressi registrati e scrive una VCD con un punto per ciclo, preso prima del fronte come vl_traccia.cpp.
// "vl_top.h" (scritto da debug_b.py) include l'header del modello, definisce VTOP, CLK (nome del clock) e la macro
// METTI_INGRESSI(t, v) che assegna gli ingressi del ciclo dai valori v[0..] (ordine del file degli ingressi).
// File di stato: una riga per voce, "R nome esadecimale" o "M nome indice esadecimale".
// File degli ingressi: prima riga il numero di ingressi, poi una riga per ciclo con i valori in esadecimale.
// Uso: vl_rigioca stato ingressi s N uscita.vcd
#include <cctype>
#include "vl_top.h"
#include "verilated.h"
#include "verilated_vcd_c.h"
#include "verilated_vpi.h"
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

static int errori = 0;

static std::string pulito(const std::string& esa) {   // cifre esadecimali minuscole, senza zeri in testa
    std::string x;
    for (char ch : esa) x += (char)std::tolower((unsigned char)ch);
    size_t i = x.find_first_not_of('0');
    return i == std::string::npos ? "0" : x.substr(i);
}

static void metti(vpiHandle h, const std::string& esa, const std::string& nome) {
    s_vpi_value v;
    v.format = vpiHexStrVal;
    v.value.str = const_cast<PLI_BYTE8*>(esa.c_str());
    vpi_put_value(h, &v, nullptr, vpiNoDelay);
    s_vpi_value r;                              // rilettura: la scrittura deve essere arrivata
    r.format = vpiHexStrVal;
    vpi_get_value(h, &r);
    if (pulito(r.value.str) != pulito(esa)) {     // tutte le larghezze, anche oltre 64 bit
        std::fprintf(stderr, "rilettura diversa: %s scritto %s letto %s\n", nome.c_str(), esa.c_str(), r.value.str);
        ++errori;
    }
}

int main(int argc, char** argv) {
    if (argc != 6) { std::fprintf(stderr, "uso: vl_rigioca stato ingressi s N uscita.vcd\n"); return 2; }
    long s = std::atol(argv[3]), n = std::atol(argv[4]);
    if (s < 0 || n <= s) { std::fprintf(stderr, "serve 0 <= s < N\n"); return 2; }
    VerilatedContext* ctx = new VerilatedContext;
    ctx->traceEverOn(true);
    VTOP* t = new VTOP{ctx};
    t->CLK = 0;
    t->eval();
    // stato
    std::ifstream fs(argv[1]);
    if (!fs) { std::fprintf(stderr, "file di stato non trovato\n"); return 2; }
    std::string riga;
    long scritti = 0;
    while (std::getline(fs, riga)) {
        std::istringstream in(riga);
        std::string tipo, nome, esa;
        long indice = 0;
        in >> tipo >> nome;
        if (tipo == "M") in >> indice;
        in >> esa;
        if (esa.empty()) continue;
        vpiHandle h = vpi_handle_by_name(const_cast<PLI_BYTE8*>(nome.c_str()), nullptr);
        if (!h) { std::fprintf(stderr, "nome VPI non trovato: %s\n", nome.c_str()); ++errori; continue; }
        if (tipo == "M") {
            vpiHandle e = vpi_handle_by_index(h, static_cast<PLI_INT32>(indice));
            if (!e) { std::fprintf(stderr, "voce non trovata: %s[%ld]\n", nome.c_str(), indice); ++errori; continue; }
            metti(e, esa, nome + "[" + std::to_string(indice) + "]");
        } else {
            metti(h, esa, nome);
        }
        ++scritti;
    }
    if (errori) { std::fprintf(stderr, "%d errori nello stato\n", errori); return 3; }
    t->eval();
    // ingressi
    std::ifstream fi(argv[2]);
    if (!fi) { std::fprintf(stderr, "file degli ingressi non trovato\n"); return 2; }
    int ni = 0;
    fi >> ni;
    std::vector<std::vector<uint64_t>> ing;
    for (long k = s; k < n; ++k) {
        std::vector<uint64_t> v(ni);
        for (int i = 0; i < ni; ++i) {
            std::string x;
            if (!(fi >> x)) { std::fprintf(stderr, "ingressi finiti al ciclo %ld\n", k); return 3; }
            v[i] = std::strtoull(x.c_str(), nullptr, 16);
        }
        ing.push_back(v);
    }
    VerilatedVcdC* tf = new VerilatedVcdC;
    t->trace(tf, 99);
    tf->open(argv[5]);
    for (long k = s; k < n; ++k) {
        const std::vector<uint64_t>& v = ing[k - s];
        METTI_INGRESSI(t, v);
        t->CLK = 0; t->eval();
        tf->dump(static_cast<uint64_t>(k));
        t->CLK = 1; t->eval();
        t->CLK = 0;
    }
    tf->dump(static_cast<uint64_t>(n));          // un tempo n in più, come vl_traccia.cpp
    tf->close();
    delete tf;
    std::printf("voci scritte %ld, cicli %ld\n", scritti, n - s);
    t->final();
    delete t;
    delete ctx;
    return 0;
}
