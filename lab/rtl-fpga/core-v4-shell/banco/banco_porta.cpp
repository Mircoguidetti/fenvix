// La porta dell'host della macchina v4 come la vede il ponte (fnx4_per_cl.sv, un core, nessun programma): richieste a caso, anche a ogni
// ciclo, avvii compresi, contro un modello di tre registri. Uso:
// Vfnx_macchina SEME CICLI     rc 1 e una riga ERRORE al primo sbaglio
// Controlla: h_ack esattamente RIT cicli dopo ogni richiesta e mai altrimenti; ogni lettura prende il valore dell'ultima scrittura
// accettata prima di lei; il freno e i registri cambiano solo a motore fermo, tutti e tre nello stesso ciclo in cui si ferma o parte.
#include "Vfnx_macchina.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <random>
using U = unsigned long long;
static const int RIT = 7;

int main(int argc, char **argv) {
    if (argc != 3) return 2;
    std::mt19937_64 g(strtoull(argv[1], nullptr, 10));
    const long cicli = atol(argv[2]);
    auto r = [&](int n) { return int(g() % unsigned(n)); };
    Verilated::randReset(2);
    Verilated::randSeed(atoi(argv[1]) + 1);
    Vfnx_macchina d;
    struct Chiesta { bool v, conta; U vuole; const char *cosa; } fila[RIT + 1] = {};
    // il modello: la richiesta conta nel ciclo in cui arriva ai registri della macchina, uguale per tutti; `corre`: dallo stato letto
    U vcpl = 0, freno = 0, reg5 = 0;
    bool sa = false;                                      // il registro del core è stato scritto
    long letture = 0, avvii = 0, rifiutate = 0, accettate = 0, reset = 0;
    int rst = 5, densita = 50;
    d.clk = 0;
    // la prova va a giri: riposo → scrive e legge a motore fermo → avvio → subito dopo, a distanza a caso, un comando → riposo → controlla
    enum { FERMO, AVVIO, DOPO, ATTESA, LEGGE } fase = FERMO;
    int resta = 40, conta = 0;
    U nuovo = 0;
    int quale = 0, quante = 0;
    U letto[4] = {};
    for (long t = 0; t < cicli; t++) {
        bool req = false, we = false, contalo = false;
        unsigned a = 0;
        U wd = g(), vuole = 0;
        const char *cosa = "";
        const unsigned A_VCPL = 0x80000000u, A_AVVIO = 0x80000001u, A_ERR = 0x80000003u, A_N = 0x80000007u, A_FRENO = 0xE0000000u, A_CORE = 5u;
        auto legge = [&](unsigned dove, U v, const char *c) { req = true; a = dove; contalo = true; vuole = v; cosa = c; letture++; };
        auto scrive = [&](unsigned dove, U v) { req = we = true; a = dove; wd = v; };
        if (rst) { rst--; if (!rst) { vcpl = freno = 0; fase = FERMO; resta = 30; conta = 0; } }
        else if (fase == FERMO) {                         // a motore fermo: tutto deve funzionare, anche a ogni ciclo
            if (resta-- == 0) { fase = AVVIO; conta = 0; }
            else if (r(100) < densita) switch (r(6)) {
                case 0: vcpl = 20 + U(r(20)); scrive(A_VCPL, vcpl); break;
                case 1: freno = U(r(65536)); scrive(A_FRENO, freno); break;
                case 2: reg5 = U(r(65536)); sa = true; scrive(A_CORE, reg5); break;
                case 3: legge(A_VCPL, vcpl, "vcpl"); break;
                case 4: legge(A_FRENO, freno, "freno"); break;
                default: if (sa) legge(A_CORE, reg5, "registro del core");
            }
        } else if (fase == AVVIO) {                       // vcpl e N, poi l'avvio, senza spazi
            if (conta == 0) { vcpl = 20 + U(r(20)); scrive(A_VCPL, vcpl); }
            else if (conta == 1) scrive(A_N, 1 + U(r(3)));
            else if (conta == 2) { scrive(A_ERR, 0xFF); quante = r(4) == 0 ? r(200) : r(6); }
            else { scrive(A_AVVIO, U(r(65536))); avvii++; fase = DOPO; }
            conta++;
        } else if (fase == DOPO) {                        // il comando a distanza `quante` dall'avvio, anche il ciclo dopo
            if (quante-- == 0) {
                quale = r(3);
                nuovo = U(r(65536)) | 0x8000;             // diverso da quello di prima
                if (quale == 0) { nuovo = 50 + U(r(50)); scrive(A_VCPL, nuovo); }
                else if (quale == 1) { if (nuovo == freno) nuovo ^= 1; scrive(A_FRENO, nuovo); }
                else { if (nuovo == reg5) nuovo ^= 1; if (!sa) reg5 = nuovo ^ 1; scrive(A_CORE, nuovo); }
                fase = ATTESA; resta = 100 * 4 + 200;
            }
        } else if (fase == ATTESA) {                      // la corsa finisce: poi si legge cosa è cambiato
            if (resta-- == 0) { fase = LEGGE; conta = 0; }
        } else {
            static const unsigned DOVE[4] = {0x80000000u, 0xE0000000u, 5u, 0x80000003u};
            if (conta < 4) { req = true; a = DOVE[conta]; }
            else if (conta == 4 + RIT + 1) {
                const bool vietato = letto[3] & 1;
                const U ora = letto[quale], era = quale == 0 ? vcpl : quale == 1 ? freno : reg5;
                const bool cambiato = ora == nuovo;
                if (quale == 2 && !sa && vietato) {}      // non si sapeva cosa c'era
                else if (!cambiato && ora != era) { printf("ERRORE al ciclo %ld: registro %d vale %llx\n", t, quale, ora); return 1; }
                else if (cambiato == vietato) { printf("ERRORE al ciclo %ld: registro %d %s, ma bit 0 degli errori = %d\n", t, quale, cambiato ? "scritto" : "non scritto", vietato); return 1; }
                (vietato ? rifiutate : accettate)++;
                if (cambiato) { (quale == 0 ? vcpl : quale == 1 ? freno : reg5) = nuovo; if (quale == 2) sa = true; }
                fase = FERMO; resta = r(60); densita = r(3) == 0 ? 100 : 20 + r(80);
                if (r(20) == 0) { rst = 1 + r(3); reset++; }
            }
            conta++;
        }
        d.rst = rst != 0; d.h_req = req && !rst; d.h_we = we; d.h_addr = a; d.h_wd = wd;
        d.clk = 0;
        d.eval();
        if (rst) for (auto &x : fila) x.v = false;
        const Chiesta c = fila[RIT];
        if (!rst && d.h_ack != c.v) { printf("ERRORE al ciclo %ld: h_ack = %d\n", t, d.h_ack); return 1; }
        if (!rst && c.v && c.conta && d.h_rd != c.vuole) { printf("ERRORE al ciclo %ld: %s letto %llx, atteso %llx\n", t, c.cosa, U(d.h_rd), c.vuole); return 1; }
        if (fase == LEGGE && conta - 1 >= RIT && conta - 1 < RIT + 4) letto[conta - 1 - RIT] = d.h_rd;
        for (int k = RIT; k > 1; k--) fila[k] = fila[k - 1];
        fila[1] = {req && !rst, contalo, vuole, cosa};
        d.clk = 1;
        d.eval();
    }
    if (rifiutate < cicli / 5000 || accettate < cicli / 100000 || letture < cicli / 200 || reset < cicli / 100000) { printf("ERRORE: prova troppo vuota: %ld %ld %ld %ld\n", rifiutate, accettate, letture, reset); return 1; }
    printf("%ld letture, %ld avvii, comandi dopo l'avvio: %ld rifiutati e %ld presi, %ld reset\n", letture, avvii, rifiutate, accettate, reset);
}
