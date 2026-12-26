// G2 (PIANO-v4 fase 5): ricerca per nome in C++, sopra il modello del motore usato da fuori (fase2/modello/motore.cpp,
// non cambiato). Legge le sezioni dei nomi del file `.fnxm` (IN, REG, OUT, MEM, SCAMBI; formato di
// fase2/modello/esporta.py, saltando il resto con gli stessi conteggi che legge motore.cpp) e dà, per ogni nome, i posti
// (core, registro) delle sue parole da 16 bit. Con questi posti legge e scrive lo stato da fuori, con le funzioni C del
// motore (fnxm_leggi_v, fnxm_scrivi_v, fnxm_scrivi_c, fnxm_stato).
//
// Regole (le stesse del motore e di veloce.py):
// - un ingresso si scrive in tutti i posti di ogni sua parola, con C = 0 (veloce.Macchina.scrivi_ingressi);
// - un registro si legge dal padrone; si scrive nel padrone e in tutte le copie, con C = 0 (a fine Vcycle il motore
//   controlla che ogni copia sia uguale al padrone);
// - un'uscita si legge solo dalla fotografia di fine Vcycle (fnxm_stato), perché una sua parola può stare su un posto
//   di arrivo dello scambio (motore.cpp, fine(): "un'uscita può stare su un registro di arrivo dello scambio"); lo
//   stesso vale per un registro con il padrone su un posto di arrivo dello scambio (controllato al caricamento);
// - una memoria si legge dalla fotografia (fnxm_stato); **non si scrive**: il motore non ha una funzione C che scriva
//   le memorie (motore.cpp, extern "C": solo fnxm_scrivi_v e fnxm_scrivi_c, che scrivono i registri dei core).
//   Serve una funzione in più nel motore (dipendenza scritta in RISULTATI.md).
// - un programma con il contenuto iniziale delle memorie (versione 101) e letture anticipate: **neanche i registri si
//   scrivono**. Un registro di una lettura anticipata tiene la parola letta il ciclo prima: cambiando il registro da cui
//   viene il suo indirizzo resterebbe quella vecchia, e qui non c'è come rifarla.
// Tre elenchi di nomi separati, come nel FNX-IR (fnx.py: ingressi, uscite, stato): ingressi (fnxn_trova_in), uscite
// (fnxn_trova_out) e stato, cioè registri e memorie (fnxn_trova). Così un ingresso, un'uscita e un registro possono
// avere lo stesso nome, qualunque sia il nome (revisioni gstack dei giri 1 e 2, B1).
// Nello stato un nome si cerca così com'è; se non c'è, con i `.` cambiati in `/` (nel FNX-IR i percorsi sono con `/`,
// nei banchi SystemVerilog con `.`). Se le due forme danno due nomi diversi, la ricerca si ferma (nome ambiguo).
// fnxn_trova_esatto cerca nello stato senza cambiare i `.` (il guscio generato, che ha i nomi esatti del FNX-IR).
#include "nomi.h"

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <map>
#include <set>
#include <sstream>
#include <string>
#include <vector>

extern "C" {
int fnxm_leggi_v(void *m, int core, int r);
void fnxm_scrivi_v(void *m, int core, int r, int x);
void fnxm_scrivi_c(void *m, int core, int r, int x);
long fnxm_parole_stato(void *m);
void fnxm_stato(void *m, uint16_t *out);
}

namespace {

struct Posto { int core, r; };

struct Voce {
    std::string nome;
    int tipo = 0;                                  // FNXN_IN, FNXN_REG, FNXN_OUT, FNXN_MEM
    int w = 0, np = 0;                             // larghezza, parole da 16 bit (per voce, nelle memorie)
    std::vector<std::vector<Posto>> ingresso;      // ingressi: per parola, i posti
    std::vector<Posto> padrone;                    // registri e uscite: un posto per parola
    std::vector<std::vector<Posto>> copie;         // registri
    long offset = 0;                               // posizione nella fotografia (fnxm_stato)
    bool da_foto = false;                          // si legge dalla fotografia
    int prof = 0;                                  // memorie: profondità
};

struct Errore { std::string testo; };

struct Lettore {
    std::istringstream in;
    explicit Lettore(const std::string &s) : in(s) {}
    long n() {
        long x;
        if (!(in >> x)) throw Errore{"file .fnxm malformato: numero atteso"};
        return x;
    }
    std::string s() {
        std::string x;
        if (!(in >> x)) throw Errore{"file .fnxm malformato: testo atteso"};
        return x;
    }
    void parola(const char *atteso) {
        std::string x = s();
        if (x != atteso) throw Errore{std::string("file .fnxm malformato: atteso ") + atteso + ", trovato " + x};
    }
};

std::string da_hex(const std::string &h) {        // come motore.cpp: '-' = testo vuoto
    if (h == "-") return "";
    if (h.size() % 2) throw Errore{"file .fnxm: nome in esadecimale di lunghezza dispari"};
    std::string s;
    for (size_t i = 0; i < h.size(); i += 2) {
        char *fine = nullptr;
        std::string due = h.substr(i, 2);
        long c = strtol(due.c_str(), &fine, 16);
        if (*fine) throw Errore{"file .fnxm: nome non esadecimale"};
        s.push_back((char)c);
    }
    return s;
}

struct Nomi {
    std::vector<Voce> voci;
    std::map<std::string, int> indice[3];          // 0 = stato (registri e memorie), 1 = ingressi, 2 = uscite
    static int elenco(int tipo) { return tipo == FNXN_IN ? 1 : tipo == FNXN_OUT ? 2 : 0; }
    long parole_stato = 0;
    long anticipate = 0;                           // letture anticipate di un programma con immagini
    int R = 0, ncore = 0;
    std::string errore;
    std::vector<uint16_t> foto;                    // buffer per fnxm_stato

    Posto posto(Lettore &r) {
        Posto p{(int)r.n(), (int)r.n()};
        if (p.core < 0 || p.core >= ncore || p.r < 0 || p.r >= R) throw Errore{"file .fnxm: posto fuori dai limiti"};
        return p;
    }
    void aggiungi(Voce v) {
        auto &ix = indice[elenco(v.tipo)];
        if (ix.count(v.nome)) throw Errore{"nome ripetuto nel file .fnxm: " + v.nome};
        ix[v.nome] = (int)voci.size();
        voci.push_back(std::move(v));
    }

    explicit Nomi(const std::string &testo) {
        Lettore r(testo);
        r.parola("FNXM");
        long versione = r.n();
        if (versione != 1 && versione != 101) throw Errore{"file .fnxm: versione diversa da 1 e 101"};
        r.parola("P");
        long P[8];
        for (auto &x : P) x = r.n();               // F NX NY R W P L vcpl
        R = (int)P[3];
        r.parola("OPS");
        long nops = r.n();
        for (long i = 0; i < nops; i++) r.s();
        r.parola("CORE");
        ncore = (int)r.n();
        for (int i = 0; i < ncore; i++) {
            r.n(); r.n();                          // fpga, core
            for (int t = 0; t < 32; t++) r.n();    // tabella
            long ni = r.n();
            for (long j = 0; j < 2 * ni; j++) r.n();
        }
        r.parola("E");
        long ne = r.n();
        for (long i = 0; i < ne; i++) {            // ciclo core op + 13 campi + testo
            for (int j = 0; j < 16; j++) r.n();
            r.s();
        }
        r.parola("IN");
        long nin = r.n();
        for (long i = 0; i < nin; i++) {
            Voce v; v.tipo = FNXN_IN; v.nome = da_hex(r.s()); v.w = (int)r.n(); v.np = (int)r.n();
            if (v.np < 1 || v.w <= 16 * (v.np - 1) || v.w > 16 * v.np) throw Errore{"larghezza di un ingresso"};
            for (int j = 0; j < v.np; j++) {
                long m = r.n();
                std::vector<Posto> ps;
                for (long q = 0; q < m; q++) ps.push_back(posto(r));
                v.ingresso.push_back(ps);
            }
            aggiungi(v);
        }
        for (int tipo : {FNXN_REG, FNXN_OUT}) {
            r.parola(tipo == FNXN_REG ? "REG" : "OUT");
            long n = r.n();
            for (long i = 0; i < n; i++) {
                Voce v; v.tipo = tipo; v.nome = da_hex(r.s()); v.w = (int)r.n(); v.np = (int)r.n();
                long ncopie = r.n();
                if (v.np < 1 || v.w <= 16 * (v.np - 1) || v.w > 16 * v.np || ncopie < 0)
                    throw Errore{"larghezza di un nome"};
                for (int j = 0; j < v.np; j++) v.padrone.push_back(posto(r));
                for (long q = 0; q < ncopie; q++) {
                    std::vector<Posto> c;
                    for (int j = 0; j < v.np; j++) c.push_back(posto(r));
                    v.copie.push_back(c);
                }
                v.offset = parole_stato;
                parole_stato += v.np;
                v.da_foto = tipo == FNXN_OUT;
                aggiungi(v);
            }
        }
        r.parola("MEM");
        long nm = r.n();
        for (long i = 0; i < nm; i++) {
            Voce v; v.tipo = FNXN_MEM; v.nome = da_hex(r.s());
            long core = r.n(); v.w = (int)r.n(); v.prof = (int)r.n(); v.np = (int)r.n(); r.n();   // base; se è divisa il banco
            if (core == -1) {                      // divisa fra più core: nella fotografia è una memoria come le altre, i pezzi li conosce il motore
                long pezzi = r.n();
                if (pezzi < 2) throw Errore{"memoria divisa in meno di due pezzi"};
                for (long j = 0; j < pezzi; j++) { core = r.n(); r.n(); if (core < 0 || core >= ncore) break; }
            }
            if (core < 0 || core >= ncore || v.np < 1 || v.prof < 1 || v.w <= 16 * (v.np - 1) || v.w > 16 * v.np)
                throw Errore{"memoria fuori dai limiti"};
            v.offset = parole_stato;
            parole_stato += (long)v.prof * v.np;
            v.da_foto = true;
            aggiungi(v);
        }
        r.parola("SCAMBI");
        long ns = r.n();
        std::set<std::pair<int, int>> arrivi;
        for (long i = 0; i < ns; i++) {
            r.n(); r.n();
            long nd = r.n();
            for (long j = 0; j < nd; j++) { Posto p = posto(r); arrivi.insert({p.core, p.r}); }
        }
        if (versione == 101) {                     // il contenuto lo carica il motore: qui si salta con gli stessi conteggi
            r.parola("IMAGES");
            long ni = r.n();
            if (ni < 1) throw Errore{"file .fnxm: versione 101 senza immagini"};
            for (long i = 0; i < ni; i++) {
                long m = r.n(), nv = r.n();
                if (m < 0 || m >= nm) throw Errore{"file .fnxm: immagine di una memoria che non c'è"};
                for (long j = 0; j < nv * (1 + voci[voci.size() - (size_t)(nm - m)].np); j++) r.n();
            }
            r.parola("LOADABLE");
            long nl = r.n();
            for (long i = 0; i < nl; i++) r.n();
            r.parola("DERIVED");
            anticipate = r.n();
        }
        r.parola("FINE");
        for (auto &v : voci)
            if (v.tipo == FNXN_REG)
                for (auto &p : v.padrone)
                    if (arrivi.count({p.core, p.r})) v.da_foto = true;
        foto.resize((size_t)parole_stato);
    }

    int trova_in(int quale, const std::string &nome) {
        auto a = indice[quale].find(nome);
        if (a != indice[quale].end()) return a->second;
        errore = std::string(quale == 1 ? "ingresso" : quale == 2 ? "uscita" : "nome") + " sconosciuto: " + nome;
        return -1;
    }
    int trova(const std::string &nome) {
        auto &ix = indice[0];
        auto a = ix.find(nome);
        std::string con_barre = nome;
        for (auto &c : con_barre) if (c == '.') c = '/';
        auto b = ix.find(con_barre);
        if (a != ix.end() && b != ix.end() && a->second != b->second) {
            errore = "nome ambiguo: " + nome + " e " + con_barre + " sono due nomi diversi";
            return -1;
        }
        if (a != ix.end()) return a->second;
        if (b != ix.end()) return b->second;
        errore = "nome sconosciuto: " + nome;
        return -1;
    }

    bool larghezza_ok(const Voce &v, const uint16_t *parole) {
        int resto = v.w - 16 * (v.np - 1);         // bit validi nell'ultima parola, 1..16
        return resto == 16 || (parole[v.np - 1] >> resto) == 0;
    }
};

thread_local std::string errore_caricamento;

}  // namespace

extern "C" {

void *fnxn_carica(const char *testo) {
    try {
        return new Nomi(testo);
    } catch (Errore &e) {
        errore_caricamento = e.testo;
    } catch (std::exception &e) {
        errore_caricamento = std::string("file .fnxm malformato: ") + e.what();
    }
    return nullptr;
}
const char *fnxn_errore_caricamento() { return errore_caricamento.c_str(); }
void fnxn_libera(void *n) { delete (Nomi *)n; }
const char *fnxn_errore(void *n) { return ((Nomi *)n)->errore.c_str(); }
int fnxn_quanti(void *n) { return (int)((Nomi *)n)->voci.size(); }

int fnxn_trova(void *nn, const char *nome) { return ((Nomi *)nn)->trova(nome); }
int fnxn_trova_esatto(void *nn, const char *nome) { return ((Nomi *)nn)->trova_in(0, nome); }
int fnxn_trova_in(void *nn, const char *nome) { return ((Nomi *)nn)->trova_in(1, nome); }
int fnxn_trova_out(void *nn, const char *nome) { return ((Nomi *)nn)->trova_in(2, nome); }

// descrizione della voce i: tipo, larghezza, parole da 16 bit (per voce nelle memorie), profondità (memorie, altrimenti
// 1) e nome; -1 se i è fuori lista
int fnxn_descrivi(void *nn, int i, int *tipo, int *w, int *np, int *prof, const char **nome) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size()) { n->errore = "voce fuori lista"; return -1; }
    const Voce &v = n->voci[i];
    *tipo = v.tipo; *w = v.w; *np = v.np; *prof = v.tipo == FNXN_MEM ? v.prof : 1;
    *nome = v.nome.c_str();
    return 0;
}

// true se la voce i si legge dalla fotografia di fine Vcycle (uscite, memorie, registri con il padrone su un posto di
// arrivo dello scambio): fra due Vcycle una scrittura non si vede in lettura fino al Vcycle dopo
int fnxn_da_foto(void *nn, int i) {
    Nomi *n = (Nomi *)nn;
    return i >= 0 && i < (int)n->voci.size() && n->voci[i].da_foto;
}

// where entry i starts in the picture of the state (fnxm_stato); -1 for an input or an entry that is not there
long fnxn_offset(void *nn, int i) {
    Nomi *n = (Nomi *)nn;
    return i >= 0 && i < (int)n->voci.size() && n->voci[i].tipo != FNXN_IN ? n->voci[i].offset : -1;
}

// legge la voce i (per una memoria, la voce `voce`) in parole[0 .. np-1], parola 0 = bit 0..15; 0 = fatto
int fnxn_leggi(void *nn, void *m, int i, long voce, uint16_t *parole) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size()) { n->errore = "voce fuori lista"; return 1; }
    const Voce &v = n->voci[i];
    if (v.tipo == FNXN_IN) { n->errore = v.nome + ": è un ingresso, si scrive e non si legge"; return 1; }
    if (v.tipo == FNXN_MEM && (voce < 0 || voce >= v.prof)) {
        n->errore = v.nome + ": voce " + std::to_string(voce) + " fuori dalla profondità " + std::to_string(v.prof);
        return 1;
    }
    if (!v.da_foto) {
        for (int j = 0; j < v.np; j++) parole[j] = (uint16_t)fnxm_leggi_v(m, v.padrone[j].core, v.padrone[j].r);
        return 0;
    }
    if (fnxm_parole_stato(m) != n->parole_stato) {
        n->errore = "il file .fnxm dei nomi non è quello caricato nel motore (parole dello stato diverse)";
        return 1;
    }
    fnxm_stato(m, n->foto.data());
    long da = v.offset + (v.tipo == FNXN_MEM ? voce * v.np : 0);
    memcpy(parole, n->foto.data() + da, sizeof(uint16_t) * v.np);
    return 0;
}

// scrive la voce i (ingresso o registro) da parole[0 .. np-1]; 0 = fatto. Si ferma se un bit è acceso sopra la
// larghezza, per un'uscita (non è stato: la calcola il Vcycle) e per una memoria (vedi sopra)
int fnxn_scrivi(void *nn, void *m, int i, const uint16_t *parole) {
    Nomi *n = (Nomi *)nn;
    if (i < 0 || i >= (int)n->voci.size()) { n->errore = "voce fuori lista"; return 1; }
    const Voce &v = n->voci[i];
    if (v.tipo == FNXN_OUT) { n->errore = v.nome + ": è un'uscita, la calcola il Vcycle"; return 1; }
    if (v.tipo == FNXN_MEM) {
        n->errore = v.nome + ": il motore non ha una funzione C per scrivere le memorie (serve fnxm_scrivi_m)";
        return 1;
    }
    if (!n->larghezza_ok(v, parole)) {
        n->errore = v.nome + ": bit accesi sopra la larghezza " + std::to_string(v.w);
        return 1;
    }
    if (v.tipo == FNXN_IN) {
        for (int j = 0; j < v.np; j++)
            for (auto &p : v.ingresso[j]) { fnxm_scrivi_v(m, p.core, p.r, parole[j]); fnxm_scrivi_c(m, p.core, p.r, 0); }
        return 0;
    }
    if (n->anticipate) {
        n->errore = v.nome + ": il programma ha il contenuto iniziale di una memoria (immagine) e letture anticipate: un registro non si scrive da fuori";
        return 1;
    }
    for (int j = 0; j < v.np; j++) {
        fnxm_scrivi_v(m, v.padrone[j].core, v.padrone[j].r, parole[j]);
        fnxm_scrivi_c(m, v.padrone[j].core, v.padrone[j].r, 0);
#ifndef NOMI_ROTTO   // versione rotta apposta per prova_nomi.py --rotto: le copie non si scrivono
        for (auto &c : v.copie) { fnxm_scrivi_v(m, c[j].core, c[j].r, parole[j]); fnxm_scrivi_c(m, c[j].core, c[j].r, 0); }
#endif
    }
    return 0;
}

}  // extern "C"
