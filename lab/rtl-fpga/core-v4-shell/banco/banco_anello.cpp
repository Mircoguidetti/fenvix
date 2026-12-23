// L'anello da solo (fnx4_anello.sv): righe e crediti a caso, anche tutti insieme; quello che esce deve essere quello che è entrato.
// Righe: stesso ordine, stessi campi, quelle per l'host mai fuori. Crediti: quelli della macchina nello stesso ordine, più uno per ogni
// ultima riga verso l'host. Uso: Vfnx4_anello SEME CICLI; esce con 0 se torna tutto.
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <map>
#include <random>
#include <tuple>
#include "Vfnx4_anello.h"

using Riga = std::tuple<int, int, uint32_t, int, int, uint32_t, uint32_t>;
int main(int argc, char **argv) {
    std::mt19937 r(atoi(argv[1]));
    const long cicli = atol(argv[2]);
    auto *t = new Vfnx4_anello;
    std::deque<Riga> righe;                       // attese in uscita
    std::deque<int> crediti;                      // dalla macchina, in ordine; numeri pari
    std::map<int, long> host;                     // crediti dell'host che mancano; numeri dispari
    long n_righe = 0, n_host = 0, n_cred = 0, piene = 0, cr_fermi = 0;
    int pt = 50, pc = 50, ph = 33, pu = 50, pe = 25;     // per cento: riga, credito, riga per l'host, ultima riga, credito per l'host
    auto errore = [&](const char *c, long k) { printf("ERRORE al ciclo %ld: %s\n", k, c); exit(1); };
    auto ciclo = [&] { t->clk = 0; t->eval(); t->clk = 1; t->eval(); };
    t->rst = 1; t->tx_v = t->cr_v = 0; t->freno = 0; ciclo(); ciclo(); t->rst = 0;
    bool tx_su = false, cr_su = false;            // come la macchina: una voce offerta resta ferma finché non è presa
    for (long k = 0; k < cicli; k++) {
        const bool scarica = k > cicli - 4000;    // alla fine tutto deve uscire
        if (k % 500 == 0) { pt = r() % 101; pc = r() % 101; t->freno = scarica || r() % 2 ? 0 : r() % 12;
            ph = 33; pu = 50; pe = 25;
            if (r() % 3 == 0) { pt = pc = ph = pu = 100; pe = 0; t->freno = 0; }      // i crediti dell'host passano prima: la fila degli altri si riempie
        }
        if (scarica) pt = pc = 0;
        if (!tx_su && (int)(r() % 100) < pt) {
            tx_su = true;
            t->tx_a = (int)(r() % 100) < ph ? 255 : r() % 255;
            t->tx_lotto = (r() % 32768) * 2 + 1; t->tx_corsa = r(); t->tx_k = r(); t->tx_riga = r(); t->tx_ultima = (int)(r() % 100) < pu;
            for (int i = 0; i < 16; i++) t->tx_d[i] = r();
        }
        if (!cr_su && (int)(r() % 100) < pc) { cr_su = true; t->cr_a = (int)(r() % 100) < pe ? 255 : r() % 255; t->cr_lotto = (r() % 32768) * 2; }
        t->tx_v = tx_su; t->cr_v = cr_su;
        t->clk = 0; t->eval();
        if (tx_su && t->tx_pronto) {
            tx_su = false;
            if (t->tx_a == 255) { n_host++; if (t->tx_ultima) host[t->tx_lotto]++; }
            else {
                uint32_t d = 0; for (int i = 0; i < 16; i++) d = d * 31 + t->tx_d[i];
                righe.emplace_back(t->tx_lotto, t->tx_corsa, t->tx_k, t->tx_riga, t->tx_ultima, d, 0); n_righe++;
            }
        } else if (tx_su) piene++;
        if (cr_su && t->cr_pronto) { cr_su = false; if (t->cr_a != 255) crediti.push_back(t->cr_lotto); }
        else if (cr_su) cr_fermi++;
        t->clk = 1; t->eval();
        if (t->rx_v) {
            uint32_t d = 0; for (int i = 0; i < 16; i++) d = d * 31 + t->rx_d[i];
            if (righe.empty() || righe.front() != Riga(t->rx_lotto, t->rx_corsa, t->rx_k, t->rx_riga, t->rx_ultima, d, 0)) errore("riga sbagliata o di troppo", k);
            righe.pop_front();
        }
        if (t->cred_v) {
            n_cred++;
            if (t->cred_lotto & 1) { if (host[t->cred_lotto]-- <= 0) errore("credito dell'host di troppo", k); }
            else { if (crediti.empty() || crediti.front() != t->cred_lotto) errore("credito sbagliato o di troppo", k); crediti.pop_front(); }
        }
    }
    for (auto &x : host) if (x.second) errore("un credito dell'host non è tornato", cicli);
    if (!righe.empty()) errore("righe non uscite", cicli);
    if (!crediti.empty()) errore("crediti non usciti", cicli);
    if (t->n_righe != n_righe || t->n_host != n_host) errore("conti delle righe", cicli);
    if (t->piena != (piene > 0)) errore("piena", cicli);
    printf("%ld %ld %ld %ld %ld\n", n_righe, n_host, n_cred, piene, cr_fermi);
    return 0;
}
