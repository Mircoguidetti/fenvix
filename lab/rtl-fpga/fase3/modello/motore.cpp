// Modello C++ del motore (docs/rtl-fpga/fase2/MODELLO-CPP.md; contratto docs/rtl-fpga/contratti/ISA.md v2).
// Copia per la fase 3 di lab/rtl-fpga/fase2/modello/motore.cpp (originale non toccato), portata alla v2
// (docs/rtl-fpga/fase3/PROGETTO-fase3.md, P1): formato .fnxm 2 con Rn; la regola del banco diviso si ricontrolla al
// caricamento (esporta.py scrive solo programmi già controllati da modello_rif: qui ferma un file fatto a mano);
// traccia facoltativa di ogni effetto con il ciclo in cui diventa visibile, nei due modi, per il confronto con il
// core RTL (fnxm_traccia_*).
//
// Esegue gli stessi programmi di motore/modello_rif.py, letti dal formato nostro `.fnxm` scritto da esporta.py
// (il caricamento e i controlli del documento restano in Python). Due modi:
//   - il primo Vcycle di una macchina gira in modo controllato: ogni regola stretta di ISA §2 punto 5 e §4, ciclo per
//     ciclo, nello stesso ordine e con lo stesso testo di modello_rif.py;
//   - dal secondo Vcycle in modo veloce: le regole che dipendono solo dal programma (letture in volo, un effetto in
//     volo per registro, collisioni, effetti dopo VCPL, caselle) sono già vere; le scritture di un ciclo si applicano
//     quando tutti i core hanno eseguito quel ciclo; restano i controlli che dipendono dai dati (indirizzi, LLD con un
//     LST in volo, bit sopra la larghezza, copie).
// Interfaccia C (extern "C") per ctypes: veloce.py. Programma a riga di comando: corri.cpp.
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <set>
#include <sstream>
#include <fstream>
#include <string>
#include <unordered_map>
#include <vector>

#ifndef SORGENTE_SHA
#define SORGENTE_SHA "sconosciuto"
#endif

namespace {

enum Op { NOP, SET, ADD, ADDC, SUB, SUBB, GETC, MUL, MULH, AND_, OR_, XOR_, SHL, SHR, SRA, FSHR, SLICE, SEQ, SLTU,
          SLTS, MUX, LUT, LLD, LST, SEND, XSEND, NUM_OP };
const char *NOMI[NUM_OP] = {"NOP", "SET", "ADD", "ADDC", "SUB", "SUBB", "GETC", "MUL", "MULH", "AND", "OR", "XOR",
                            "SHL", "SHR", "SRA", "FSHR", "SLICE", "SEQ", "SLTU", "SLTS", "MUX", "LUT", "LLD", "LST",
                            "SEND", "XSEND"};

struct Errore {
    std::string testo;
};

struct Emissione {
    int ciclo, core, op;
    int arrivo = 0;                             // SEND: ciclo d'arrivo t + L + h (calcolato al caricamento)
    int rd, a, b, c, d, k, lo, w, v, f, base, dest, slot;
    int codice = 0;                             // posizione del nome nella lista OPS del file
    int dest_i = -1, casella_i = -1;            // calcolati al caricamento: indice del core di arrivo e della casella
    std::string chi;            // "core (f, c) ciclo N TESTO", come modello_rif
};

struct Posto {
    int core, r;
};

struct Nome {
    std::string nome;
    int w;
    std::vector<Posto> parole;                 // padrone (registri) o parole (uscite)
    std::vector<std::vector<Posto>> copie;
};

struct Ingresso {
    std::string nome;
    int w;
    std::vector<std::vector<Posto>> parole;    // per ogni parola, i posti
};

struct Memoria {
    std::string nome;
    int w, prof, ppv;
    // dove sta: un pezzo solo con le voci intere una dopo l'altra, oppure (memoria divisa, ISA.md §6) una parola per voce in ogni pezzo: banchi di
    // `banco` voci, e in ogni banco un pezzo per ognuna delle ppv parole
    bool divisa = false;
    int banco = 0;
    std::vector<std::pair<int, int>> pezzi;             // (indice del core, base)
    size_t dove(int W, long voce, int parola) const {   // posto in M della parola di una voce
        if (!divisa) return (size_t)pezzi[0].first * W + pezzi[0].second + voce * ppv + parola;
        auto &x = pezzi[voce / banco * ppv + parola];
        return (size_t)x.first * W + x.second + voce % banco;
    }
    bool immagine = false;
    std::vector<std::pair<size_t, uint16_t>> contenuto;   // (posto in M, valore) delle parole che non partono da 0
};

struct Scambio {
    int f, casella;
    std::vector<Posto> dest;
};

struct Programma {
    int F, NX, NY, R, W, L, vcpl, Rn;
    long P;                                    // non usato dal modello (ISA.md: P e L non hanno campi)
    std::vector<std::pair<int, int>> fc;       // indice del core -> (fpga, core)
    std::map<std::pair<int, int>, int> indice;
    std::vector<std::vector<uint16_t>> tabella;
    std::vector<std::vector<std::pair<int, int>>> init;
    std::vector<std::string> ops;              // nomi delle istruzioni nell'ordine del file
    std::vector<Emissione> em;                 // ordinate per ciclo, poi per core (l'ordine di modello_rif)
    std::vector<size_t> inizio;                // em[inizio[t] .. inizio[t+1]) sono le emissioni del ciclo t
    std::vector<Ingresso> ingressi;
    std::vector<Nome> registri, uscite;
    std::vector<Memoria> memorie;
    std::vector<Scambio> scambi;
    std::map<std::pair<int, int>, int> casella;  // (f, casella) -> indice in scambi
};

std::string da_hex(const std::string &h) {
    std::string s;
    for (size_t i = 0; i + 1 < h.size(); i += 2) s.push_back((char)strtol(h.substr(i, 2).c_str(), nullptr, 16));
    return s;
}

std::string fc_testo(const Programma &p, int core) {
    return "(" + std::to_string(p.fc[core].first) + ", " + std::to_string(p.fc[core].second) + ")";
}

struct Lettore {
    std::istringstream in;
    explicit Lettore(const std::string &s) : in(s) {}
    long n_largo() {                            // un numero che il modello non usa (P): nessun tetto
        long x;
        if (!(in >> x)) throw Errore{"file .fnxm malformato: numero atteso"};
        return x;
    }
    long n() {
        long x;
        if (!(in >> x)) throw Errore{"file .fnxm malformato: numero atteso"};
        if (x < INT32_MIN || x > INT32_MAX)        // ogni numero del file sta in un int: nessun troncamento
            throw Errore{"file .fnxm: numero fuori dai limiti"};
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

// il file viene da esporta.py (un Programma già controllato); questi controlli fermano un file fatto a mano o
// rovinato prima che il modello legga o scriva fuori dai suoi vettori (revisione T4, giro 1)
void limite(bool ok, const char *cosa) {
    if (!ok) throw Errore{std::string("file .fnxm: ") + cosa + " fuori dai limiti"};
}

// images: chi chiama carica anche il contenuto iniziale delle memorie; se no un file che ne ha uno è un errore
Programma leggi(const std::string &testo, bool images = false) {
    Lettore r(testo);
    Programma p;
    r.parola("FNXM");
    long versione = r.n();
    if (versione == 102 && !images) throw Errore{"file .fnxm 102: memorie con un contenuto iniziale (immagine), qui non gestito"};
    if (versione != 2 && versione != 102) throw Errore{"file .fnxm: versione diversa da 2"};
    r.parola("P");
    p.F = r.n(); p.NX = r.n(); p.NY = r.n(); p.R = r.n(); p.W = r.n(); p.P = r.n_largo(); p.L = r.n(); p.vcpl = r.n();
    p.Rn = r.n();                               // 0: programma v1, senza parti
    limite(p.Rn == 0 || (p.Rn >= 1 && p.Rn <= p.R / 2 && (p.Rn & (p.Rn - 1)) == 0), "parametro Rn");
    limite(p.F >= 1 && p.F <= 8 && p.NX >= 1 && p.NY >= 1 && p.R >= 1 && p.R <= 2048 && p.W >= 1 && p.W <= 32768 &&  // tetti di modello_rif
           p.L >= 1 && p.L <= (1 << 24) && p.vcpl >= 0 && p.vcpl <= (1 << 24) && p.NX <= 2048 && p.NY <= 2048 &&
           (long)p.NX * p.NY <= 2048, "parametro");
    r.parola("OPS");
    long nops = r.n();
    std::vector<int> mappa(nops);
    for (long i = 0; i < nops; i++) {
        std::string nome = r.s();
        int j = 0;
        while (j < NUM_OP && nome != NOMI[j]) j++;
        mappa[i] = j;                           // NUM_OP: un'istruzione di isa.csv che il modello non conosce; come
        p.ops.push_back(nome);                  // modello_rif, si ferma solo se viene eseguita ("senza semantica")
    }
    r.parola("CORE");
    long nc = r.n();
    for (long i = 0; i < nc; i++) {
        int f = r.n(), c = r.n();
        limite(f >= 0 && f < p.F && c >= 0 && c < p.NX * p.NY && !p.indice.count({f, c}), "core");
        p.indice[{f, c}] = (int)i;
        p.fc.push_back({f, c});
        std::vector<uint16_t> t(32);
        for (auto &x : t) { long y = r.n(); limite(y >= 0 && y <= 0xFFFF, "tabella"); x = (uint16_t)y; }
        p.tabella.push_back(t);
        long ni = r.n();
        std::vector<std::pair<int, int>> in;
        for (long j = 0; j < ni; j++) {
            int a = r.n(); int b = r.n();
            limite(a >= 0 && a < p.R && b >= 0 && b <= 0xFFFF, "registro iniziale");
            in.push_back({a, b});
        }
        p.init.push_back(in);
    }
    r.parola("E");
    long ne = r.n();
    for (long i = 0; i < ne; i++) {
        Emissione e;
        e.ciclo = r.n(); e.core = r.n(); long o = r.n();
        if (o < 0 || o >= nops) throw Errore{"file .fnxm: codice di istruzione fuori lista"};
        e.op = mappa[o]; e.codice = (int)o;
        e.rd = r.n(); e.a = r.n(); e.b = r.n(); e.c = r.n(); e.d = r.n(); e.k = r.n(); e.lo = r.n(); e.w = r.n();
        e.v = r.n(); e.f = r.n(); e.base = r.n(); e.dest = r.n(); e.slot = r.n();
        e.chi = da_hex(r.s());
        auto reg = [&](int x) { return x >= 0 && x < p.R; };
        limite(e.ciclo >= 0 && e.ciclo <= p.vcpl && e.core >= 0 && e.core < nc, "ciclo o core di un'emissione");
        limite(reg(e.rd) && reg(e.a) && reg(e.b) && reg(e.c) && reg(e.d), "registro di un'emissione");
        limite(e.k >= 0 && e.k <= 16 && e.lo >= 0 && e.lo <= 16 && e.w >= 0 && e.w <= 16 && e.f >= 0 && e.f < 32 &&
               e.base >= 0 && e.base <= 0x7FFF && e.v >= 0 && e.v <= 0xFFFF, "campo di un'emissione");   // campo base dell'ISA
        if (!p.em.empty() && e.ciclo < p.em.back().ciclo) throw Errore{"file .fnxm: emissioni non in ordine"};
        if (p.Rn && e.op != NOP && e.op != NUM_OP) {    // ISA v2 §2 punto 5 (banco diviso)
            bool senza_rd = e.op == SEND || e.op == XSEND || e.op == LST;
            if (!(e.op == SEND ? e.rd >= p.R - p.Rn : (senza_rd || e.rd < p.R - p.Rn)))
                throw Errore{"file .fnxm: core " + fc_testo(p, e.core) + " ciclo " + std::to_string(e.ciclo) +
                             ": registro di un'emissione (ISA v2, parti) fuori dai limiti"};
        }
        p.em.push_back(e);
    }
    p.inizio.assign(p.vcpl + 2, p.em.size());
    for (size_t i = p.em.size(); i-- > 0;) p.inizio[p.em[i].ciclo] = i;
    for (int t = p.vcpl; t >= 0; t--) p.inizio[t] = std::min(p.inizio[t], p.inizio[t + 1]);
    auto posto = [&]() {
        Posto x; x.core = r.n(); x.r = r.n();
        limite(x.core >= 0 && x.core < nc && x.r >= 0 && x.r < p.R, "posto");
        return x;
    };
    r.parola("IN");
    long nin = r.n();
    for (long i = 0; i < nin; i++) {
        Ingresso g; g.nome = da_hex(r.s()); g.w = r.n();
        long np = r.n();
        limite(np >= 1 && np <= 4096 && g.w > 16 * (np - 1) && g.w <= 16 * np, "larghezza di un ingresso");
        for (long j = 0; j < np; j++) {
            long m = r.n();
            std::vector<Posto> v;
            for (long q = 0; q < m; q++) v.push_back(posto());
            g.parole.push_back(v);
        }
        p.ingressi.push_back(g);
    }
    auto nomi = [&](const char *tag, std::vector<Nome> &out) {
        r.parola(tag);
        long n = r.n();
        for (long i = 0; i < n; i++) {
            Nome x; x.nome = da_hex(r.s()); x.w = r.n();
            long np = r.n(), ncopie = r.n();
            limite(np >= 1 && np <= 4096 && x.w > 16 * (np - 1) && x.w <= 16 * np && ncopie >= 0, "larghezza di un nome");
            for (long j = 0; j < np; j++) x.parole.push_back(posto());
            for (long q = 0; q < ncopie; q++) {
                std::vector<Posto> c;
                for (long j = 0; j < np; j++) c.push_back(posto());
                x.copie.push_back(c);
            }
            out.push_back(x);
        }
    };
    nomi("REG", p.registri);
    nomi("OUT", p.uscite);
    r.parola("MEM");
    long nm = r.n();
    for (long i = 0; i < nm; i++) {
        Memoria m; m.nome = da_hex(r.s());
        long core = r.n();                      // -1: divisa, e dopo le misure ci sono i pezzi
        m.divisa = core == -1;
        m.w = r.n(); m.prof = r.n(); m.ppv = r.n();
        limite(m.ppv >= 1 && m.ppv <= 4096 && m.w > 16 * (m.ppv - 1) && m.w <= 16 * m.ppv && m.prof >= 1, "memoria");
        long np = 1;
        if (m.divisa) {
            m.banco = r.n(); np = r.n();
            limite(m.banco >= 1 && np > 1 && np == ((long)m.prof + m.banco - 1) / m.banco * m.ppv, "pezzi di una memoria");
        }
        for (long q = 0; q < np; q++) {
            if (m.divisa) core = r.n();
            long base = r.n(), voci = m.divisa ? std::min((long)m.banco, m.prof - q / m.ppv * m.banco) : (long)m.prof * m.ppv;
            limite(core >= 0 && core < nc && base >= 0 && base + voci <= p.W, "memoria");
            m.pezzi.push_back({(int)core, (int)base});
        }
        p.memorie.push_back(m);
    }
    r.parola("SCAMBI");
    long ns = r.n();
    for (long i = 0; i < ns; i++) {
        Scambio s; s.f = r.n(); s.casella = r.n();
        long nd = r.n();
        for (long j = 0; j < nd; j++) s.dest.push_back(posto());
        p.casella[{s.f, s.casella}] = (int)p.scambi.size();
        p.scambi.push_back(s);
    }
    if (versione == 102) {
        r.parola("IMAGES");
        long ni = r.n();
        limite(ni >= 1 && ni <= nm, "numero di immagini");
        for (long i = 0; i < ni; i++) {
            long q = r.n(), voci = r.n();
            limite(q >= 0 && q < nm, "memoria di un'immagine");
            Memoria &m = p.memorie[q];
            limite(!m.immagine && voci >= 0 && voci <= m.prof, "voci di un'immagine");
            m.immagine = true;
            for (long j = 0, prima = -1; j < voci; j++) {
                long e = r.n();
                limite(e > prima && e < m.prof, "voce di un'immagine");
                prima = e;
                for (int k = 0; k < m.ppv; k++) {
                    long x = r.n();
                    int alti = m.w - 16 * k;
                    limite(x >= 0 && x <= 0xFFFF && (alti >= 16 || x >> alti == 0), "valore di un'immagine");
                    if (x) m.contenuto.push_back({m.dove(p.W, e, k), (uint16_t)x});
                }
            }
        }
        r.parola("LOADABLE");
        for (long i = r.n(); i > 0; i--) { long q = r.n(); limite(q >= 0 && q < nm, "memoria da riempire"); }
        r.parola("DERIVED");
        limite(r.n() >= 0, "letture anticipate");
    }
    r.parola("FINE");
    for (auto &e : p.em) {                     // per il modo veloce: niente ricerche in una mappa a ogni istruzione
        if (e.op == SEND) {
            auto it = p.indice.find({p.fc[e.core].first, e.dest});
            if (it == p.indice.end()) throw Errore{"file .fnxm: SEND verso un core che non c'è"};
            e.dest_i = it->second;
            int x = p.fc[e.core].second % p.NX, y = p.fc[e.core].second / p.NX;
            int h = ((e.dest % p.NX - x) % p.NX + p.NX) % p.NX + ((e.dest / p.NX - y) % p.NY + p.NY) % p.NY;
            e.arrivo = e.ciclo + p.L + h;
        }
        if (e.op == XSEND) {
            auto it = p.casella.find({p.fc[e.core].first, e.slot});
            e.casella_i = it == p.casella.end() ? -1 : it->second;
        }
    }
    return p;
}

struct Effetto {
    char tipo;          // 'r' registro, 'm' memoria, 'x' casella
    int core, chi;      // chi: registro, indirizzo o indice della casella
    uint16_t val;
    uint8_t carry;
};

struct Traccia {      // un effetto: visibile dal ciclo vis; tipo 'p' pipeline, 'n' arrivo di un SEND, 'm', 'x'
    int vis, core, tipo, chi, val, carry;
};

struct Macchina {
    Programma p;
    bool traccia_attiva = false;
    std::vector<Traccia> traccia;   // effetti del Vcycle in corso (svuotata all'inizio di ogni Vcycle)
    std::vector<uint16_t> V, M;
    std::vector<uint8_t> C;
    long k = 0;                     // Vcycle già fatti
    bool solo_veloce = false;       // solo per le prove: anche il primo Vcycle nel modo veloce (test_doppio)
    std::vector<int32_t> caselle;   // valore della casella (-1 = non scritta)
    std::string errore;
    std::vector<uint16_t> foto;     // registri (padrone) e uscite letti a fine Vcycle, prima dello scambio

    explicit Macchina(Programma &&q) : p(std::move(q)) {
        size_t n = p.fc.size();
        V.assign(n * p.R, 0); C.assign(n * p.R, 0); M.assign(n * (size_t)p.W, 0);
        for (size_t c = 0; c < n; c++)
            for (auto &iv : p.init[c]) V[c * p.R + iv.first] = (uint16_t)iv.second;
        for (auto &mm : p.memorie)
            for (auto &x : mm.contenuto) M[x.first] = x.second;
    }
    uint16_t &v(int core, int r) { return V[(size_t)core * p.R + r]; }
    uint8_t &c(int core, int r) { return C[(size_t)core * p.R + r]; }
    uint16_t &m(int core, int a) { return M[(size_t)core * p.W + a]; }

    static uint16_t lut(uint16_t t, uint16_t a, uint16_t b, uint16_t c, uint16_t d) {
        uint16_t out = 0;
        for (int i = 0; i < 16; i++) {
            int idx = ((a >> i) & 1) | (((b >> i) & 1) << 1) | (((c >> i) & 1) << 2) | (((d >> i) & 1) << 3);
            out |= (uint16_t)(((t >> idx) & 1) << i);
        }
        return out;
    }
    static int s16(int x) { return x & 0x8000 ? x - 0x10000 : x; }

    // valore e riporto di un'istruzione che scrive un registro (non LLD, LST, SEND, XSEND), con letture fatte da g e gc
    template <class G, class GC>
    static void calcola(const Emissione &e, G g, GC gc, uint16_t &val, uint8_t &carry, const std::vector<uint16_t> &tab) {
        carry = 0;
        switch (e.op) {
        case SET: val = (uint16_t)e.v; break;
        case ADD: case ADDC: {
            uint32_t a = g(e.a), b = g(e.b);
            uint32_t s = a + b + (e.op == ADDC ? gc(e.c) : 0);
            val = (uint16_t)s; carry = (uint8_t)(s >> 16); break;
        }
        case SUB: case SUBB: {
            int a = g(e.a), b = g(e.b);
            int bi = e.op == SUBB ? gc(e.c) : 0;
            val = (uint16_t)(a - b - bi); carry = a < b + bi ? 1 : 0; break;
        }
        case GETC: val = gc(e.a); break;
        case MUL: { uint32_t a = g(e.a), b = g(e.b); val = (uint16_t)(a * b); break; }
        case MULH: { uint32_t a = g(e.a), b = g(e.b); val = (uint16_t)((a * b) >> 16); break; }
        case AND_: { uint16_t a = g(e.a), b = g(e.b); val = a & b; break; }
        case OR_: { uint16_t a = g(e.a), b = g(e.b); val = a | b; break; }
        case XOR_: { uint16_t a = g(e.a), b = g(e.b); val = a ^ b; break; }
        case SHL: val = (uint16_t)(g(e.a) << e.k); break;
        case SHR: val = (uint16_t)(g(e.a) >> e.k); break;
        case SRA: val = (uint16_t)(s16(g(e.a)) >> e.k); break;
        case FSHR: { uint32_t b = g(e.b); uint32_t a = g(e.a);  /* modello_rif legge prima b */ val = (uint16_t)(((b << 16) | a) >> e.k); break; }
        case SLICE: val = (uint16_t)((g(e.a) >> e.lo) & ((1u << e.w) - 1)); break;
        case SEQ: { int a = g(e.a), b = g(e.b); val = a == b; break; }
        case SLTU: { int a = g(e.a), b = g(e.b); val = a < b; break; }
        case SLTS: { int a = s16(g(e.a)), b = s16(g(e.b)); val = a < b; break; }
        case MUX: { int cc = g(e.c); uint16_t a = g(e.a), b = g(e.b); val = (cc & 1) ? a : b; break; }
        case LUT: {
            uint16_t a = g(e.a), b = g(e.b), cc = g(e.c), d = g(e.d);
            val = lut(tab[e.f], a, b, cc, d); break;
        }
        default: throw Errore{e.chi + ": istruzione " + (e.op < NUM_OP ? NOMI[e.op] : "sconosciuta") + " senza semantica"};
        }
    }

    // un Vcycle in modo controllato: la traduzione di modello_rif.Macchina._vcycle, regola per regola
    void controllato() {
        const int L = p.L;
        std::map<int, std::vector<Effetto>> effetti;
        std::unordered_map<long, std::pair<int, int>> in_volo, mem_volo;
        std::map<std::tuple<int, int, int, char>, std::string> collegamenti;
        std::map<std::tuple<int, int, int>, std::string> arrivi;
        std::set<int> scritte;
        caselle.assign(p.scambi.size(), -1);
        auto chiave = [&](int core, int r) { return (long)core * 1000003L + r; };
        int ciclo = 0;
        auto leggi = [&](int core, int r, const std::string &chi) -> uint16_t {
            auto it = in_volo.find(chiave(core, r));
            if (it != in_volo.end() && it->second.first <= ciclo && ciclo < it->second.second)
                throw Errore{chi + ": legge r" + std::to_string(r) + " del core " + fc_testo(p, core) + " al ciclo " +
                             std::to_string(ciclo) + " con una scrittura in volo (visibile dal ciclo " +
                             std::to_string(it->second.second) + ")"};
            return v(core, r);
        };
        auto scrivi = [&](int core, int r, uint16_t val, uint8_t carry, int primo, int visibile, const std::string &chi,
                          int tipo = 'p') {
            auto it = in_volo.find(chiave(core, r));
            if (it != in_volo.end() && it->second.second > ciclo)
                throw Errore{chi + ": scrive r" + std::to_string(r) + " del core " + fc_testo(p, core) +
                             " con un altro effetto in volo (visibile dal ciclo " + std::to_string(it->second.second) + ")"};
            if (visibile > p.vcpl)
                throw Errore{chi + ": effetto visibile al ciclo " + std::to_string(visibile) + ", dopo VCPL = " +
                             std::to_string(p.vcpl)};
            in_volo[chiave(core, r)] = {primo, visibile};
            effetti[visibile].push_back({'r', core, r, val, carry});
            if (traccia_attiva) traccia.push_back({visibile, core, tipo, r, val, carry});
        };
        for (ciclo = 0; ciclo <= p.vcpl; ciclo++) {
            auto it = effetti.find(ciclo);
            if (it != effetti.end()) {
                for (auto &x : it->second) {
                    if (x.tipo == 'r') { v(x.core, x.chi) = x.val; c(x.core, x.chi) = x.carry; }
                    else if (x.tipo == 'm') m(x.core, x.chi) = x.val;
                    else caselle[x.chi] = x.val;
                }
                effetti.erase(it);
            }
            for (size_t i = p.inizio[ciclo]; i < p.inizio[ciclo + 1]; i++) {
                const Emissione &e = p.em[i];
                if (e.op == NOP) continue;
                const std::string &chi = e.chi;
                int core = e.core, vis = ciclo + L;
                auto g = [&](int r) { return leggi(core, r, chi); };
                auto gc = [&](int r) -> uint8_t { leggi(core, r, chi); return c(core, r); };
                if (e.op == LLD) {
                    int ind = e.base + g(e.a);
                    if (ind >= p.W)
                        throw Errore{chi + ": indirizzo " + std::to_string(ind) + " fuori dalla memoria locale (" +
                                     std::to_string(p.W) + " parole)"};
                    auto mv = mem_volo.find(chiave(core, ind));
                    if (mv != mem_volo.end() && mv->second.first <= ciclo && ciclo < mv->second.second)
                        throw Errore{chi + ": legge l'indirizzo " + std::to_string(ind) + " con un LST in volo"};
                    scrivi(core, e.rd, m(core, ind), 0, ciclo + 1, vis, chi);
                } else if (e.op == LST) {
                    int ind = e.base + g(e.a);
                    uint16_t val = g(e.b), pr = g(e.c);
                    if (ind >= p.W)
                        throw Errore{chi + ": indirizzo " + std::to_string(ind) + " fuori dalla memoria locale (" +
                                     std::to_string(p.W) + " parole)"};
                    if (vis > p.vcpl)
                        throw Errore{chi + ": effetto visibile al ciclo " + std::to_string(vis) + ", dopo VCPL = " +
                                     std::to_string(p.vcpl)};
                    mem_volo[chiave(core, ind)] = {ciclo + 1, vis};
                    if (pr & 1) {
                        effetti[vis].push_back({'m', core, ind, val, 0});
                        if (traccia_attiva) traccia.push_back({vis, core, 'm', ind, val, 0});
                    }
                } else if (e.op == SEND) {
                    uint16_t val = g(e.a);
                    int f = p.fc[core].first;
                    int x = p.fc[core].second % p.NX, y = p.fc[core].second / p.NX;
                    int xd = e.dest % p.NX, yd = e.dest / p.NX;
                    int cc = ciclo + L;
                    const char *dirs[2] = {"x", "y"};
                    int passi[2] = {((xd - x) % p.NX + p.NX) % p.NX, ((yd - y) % p.NY + p.NY) % p.NY};
                    for (int dd = 0; dd < 2; dd++) {
                        for (int s = 0; s < passi[dd]; s++) {
                            auto kk = std::make_tuple(cc, f, y * p.NX + x, dirs[dd][0]);
                            auto ck = collegamenti.find(kk);
                            if (ck != collegamenti.end())
                                throw Errore{chi + ": collisione al ciclo " + std::to_string(cc) + " sul collegamento " +
                                             dirs[dd] + " del core " + std::to_string(y * p.NX + x) + " con " + ck->second};
                            collegamenti[kk] = chi;
                            if (dd == 0) x = (x + 1) % p.NX; else y = (y + 1) % p.NY;
                            cc++;
                        }
                    }
                    auto ka = std::make_tuple(cc, f, e.dest);
                    auto ak = arrivi.find(ka);
                    if (ak != arrivi.end())
                        throw Errore{chi + ": due arrivi al core " + std::to_string(e.dest) + " al ciclo " +
                                     std::to_string(cc) + " (con " + ak->second + ")"};
                    arrivi[ka] = chi;
                    scrivi(p.indice.at({f, e.dest}), e.rd, val, 0, ciclo + 1, cc + 1, chi, 'n');
                } else if (e.op == XSEND) {
                    uint16_t val = g(e.a);
                    auto kc = p.casella.find({p.fc[core].first, e.slot});
                    if (kc == p.casella.end())
                        throw Errore{chi + ": casella " + std::to_string(e.slot) + " non è nella tabella degli scambi"};
                    if (scritte.count(kc->second))
                        throw Errore{chi + ": casella " + std::to_string(e.slot) + " scritta due volte nello stesso Vcycle"};
                    if (vis > p.vcpl)
                        throw Errore{chi + ": effetto visibile al ciclo " + std::to_string(vis) + ", dopo VCPL = " +
                                     std::to_string(p.vcpl)};
                    scritte.insert(kc->second);
                    effetti[vis].push_back({'x', core, kc->second, val, 0});
                    if (traccia_attiva) traccia.push_back({vis, core, 'x', e.slot, val, 0});
                } else {
                    if (e.op == NUM_OP)
                        throw Errore{chi + ": istruzione " + p.ops[e.codice] + " senza semantica"};
                    uint16_t val; uint8_t carry;
                    calcola(e, g, gc, val, carry, p.tabella[core]);
                    scrivi(core, e.rd, val, carry, ciclo + 1, vis, chi);
                }
            }
        }
        if (!effetti.empty()) throw Errore{"effetti rimasti in volo dopo VCPL"};
    }

    // un Vcycle in modo veloce (dopo un primo Vcycle controllato senza errori)
    struct Scrittura { int core, r; uint16_t val; uint8_t carry; };
    struct Lst { int ind, primo, vis; };
    std::vector<Scrittura> pend;
    std::vector<std::pair<int, uint16_t>> pend_m;   // (indice in M, valore)
    std::vector<std::vector<Lst>> lst;               // per core: LST ancora in volo

    void veloce() {
        const int L = p.L;
        caselle.assign(p.scambi.size(), -1);
        if (lst.size() != p.fc.size()) lst.assign(p.fc.size(), {});
        for (auto &x : lst) x.clear();
        for (int ciclo = 0; ciclo <= p.vcpl; ciclo++) {
            size_t i0 = p.inizio[ciclo], i1 = p.inizio[ciclo + 1];
            if (i0 == i1) continue;
            pend.clear(); pend_m.clear();
            for (size_t i = i0; i < i1; i++) {
                const Emissione &e = p.em[i];
                int core = e.core;
                const uint16_t *VV = &V[(size_t)core * p.R];
                const uint8_t *CC = &C[(size_t)core * p.R];
                auto g = [&](int r) { return VV[r]; };
                auto gc = [&](int r) -> uint8_t { return CC[r]; };
                switch (e.op) {
                case NOP: break;
                case LLD: {
                    int ind = e.base + VV[e.a];
                    if (ind >= p.W)
                        throw Errore{e.chi + ": indirizzo " + std::to_string(ind) + " fuori dalla memoria locale (" +
                                     std::to_string(p.W) + " parole)"};
                    for (auto &x : lst[core])
                        if (x.ind == ind && x.primo <= ciclo && ciclo < x.vis)
                            throw Errore{e.chi + ": legge l'indirizzo " + std::to_string(ind) + " con un LST in volo"};
                    pend.push_back({core, e.rd, M[(size_t)core * p.W + ind], 0});
                    if (traccia_attiva) traccia.push_back({ciclo + L, core, 'p', e.rd, M[(size_t)core * p.W + ind], 0});
                    break;
                }
                case LST: {
                    int ind = e.base + VV[e.a];
                    uint16_t val = VV[e.b], pr = VV[e.c];
                    if (ind >= p.W)
                        throw Errore{e.chi + ": indirizzo " + std::to_string(ind) + " fuori dalla memoria locale (" +
                                     std::to_string(p.W) + " parole)"};
                    auto &q = lst[core];               // al più L - 1 in volo (una istruzione per ciclo per core)
                    size_t j = 0;
                    for (auto &x : q) if (x.vis > ciclo) q[j++] = x;
                    q.resize(j);
                    q.push_back({ind, ciclo + 1, ciclo + L});
                    if (pr & 1) {
                        pend_m.push_back({core * p.W + ind, val});
                        if (traccia_attiva) traccia.push_back({ciclo + L, core, 'm', ind, val, 0});
                    }
                    break;
                }
                case SEND:
                    pend.push_back({e.dest_i, e.rd, VV[e.a], 0});
                    if (traccia_attiva) traccia.push_back({e.arrivo + 1, e.dest_i, 'n', e.rd, VV[e.a], 0});
                    break;
                case XSEND:
                    if (e.casella_i < 0)        // solo con solo_veloce: altrimenti il primo Vcycle l'ha già fermato
                        throw Errore{e.chi + ": casella " + std::to_string(e.slot) + " non è nella tabella degli scambi"};
                    caselle[e.casella_i] = VV[e.a];
                    if (traccia_attiva) traccia.push_back({ciclo + L, core, 'x', e.slot, VV[e.a], 0});
                    break;
                case NUM_OP:            // solo con solo_veloce: altrimenti il primo Vcycle l'ha già fermato
                    throw Errore{e.chi + ": istruzione " + p.ops[e.codice] + " senza semantica"};
                default: {
                    uint16_t val; uint8_t carry;
                    calcola(e, g, gc, val, carry, p.tabella[core]);
                    pend.push_back({core, e.rd, val, carry});
                    if (traccia_attiva) traccia.push_back({ciclo + L, core, 'p', e.rd, val, carry});
                }
                }
            }
            for (auto &s : pend) { V[(size_t)s.core * p.R + s.r] = s.val; C[(size_t)s.core * p.R + s.r] = s.carry; }
            for (auto &s : pend_m) M[(size_t)s.first] = s.second;
        }
    }

    // fine del Vcycle (ISA §6 e §5), uguale per i due modi: stato per nome con i controlli, scambio, copie
    void fine() {
        for (auto &n : p.registri) valore(n.nome, n.w, n.parole);
        for (auto &n : p.uscite) valore(n.nome, n.w, n.parole);
        for (auto &mm : p.memorie)
            for (int j = 0; j < mm.prof; j++) voce(mm, j);
        std::vector<std::string> mancanti;
        for (size_t i = 0; i < p.scambi.size(); i++)
            if (caselle[i] < 0) mancanti.push_back("(" + std::to_string(p.scambi[i].f) + ", " +
                                                    std::to_string(p.scambi[i].casella) + ")");
        if (!mancanti.empty()) {
            std::string s = "[";
            for (size_t i = 0; i < mancanti.size() && i < 5; i++) s += (i ? ", " : "") + mancanti[i];
            throw Errore{"caselle dello scambio non scritte in questo Vcycle: " + s + "]"};
        }
        // lo stato per nome si legge prima dello scambio (ISA §6, come modello_rif): un'uscita può stare su un
        // registro di arrivo dello scambio
        foto.clear();
        for (auto &x : p.registri) for (auto &q : x.parole) foto.push_back(v(q.core, q.r));
        for (auto &x : p.uscite) for (auto &q : x.parole) foto.push_back(v(q.core, q.r));
        for (size_t i = 0; i < p.scambi.size(); i++)
            for (auto &d : p.scambi[i].dest) { v(d.core, d.r) = (uint16_t)caselle[i]; c(d.core, d.r) = 0; }
        for (auto &n : p.registri)
            for (auto &cp : n.copie) {
                valore(n.nome, n.w, cp);            // come modello_rif: prima i bit sopra la larghezza della copia
                for (size_t i = 0; i < cp.size(); i++)
                    if (v(cp[i].core, cp[i].r) != v(n.parole[i].core, n.parole[i].r))
                        throw Errore{"registro " + n.nome + ": una copia dopo lo scambio è diversa dal padrone"};
            }
        k++;
    }
    void valore(const std::string &nome, int w, const std::vector<Posto> &posti) {
        size_t np = posti.size();                   // bit sopra w: solo nell'ultima parola
        if (np == 0) return;
        int alti = w - 16 * (int)(np - 1);
        uint16_t x = v(posti[np - 1].core, posti[np - 1].r);
        if (alti < 16 && (x >> alti))
            throw Errore{nome + ": bit accesi sopra la larghezza " + std::to_string(w) + " (ISA.md §6, forma dei valori)"};
    }
    void voce(const Memoria &mm, int j) {
        int alti = mm.w - 16 * (mm.ppv - 1);
        uint16_t x = M[mm.dove(p.W, j, mm.ppv - 1)];
        if (alti < 16 && (x >> alti))
            throw Errore{mm.nome + "[" + std::to_string(j) + "]: bit accesi sopra la larghezza " + std::to_string(mm.w)};
    }

    void vcycle() {
        traccia.clear();
        if (k == 0 && !solo_veloce) controllato(); else veloce();
        fine();
    }

    // stato per nome in un buffer: registri (padrone), uscite, memorie, nell'ordine del file
    size_t parole_stato() const {
        size_t n = 0;
        for (auto &x : p.registri) n += x.parole.size();
        for (auto &x : p.uscite) n += x.parole.size();
        for (auto &mm : p.memorie) n += (size_t)mm.prof * mm.ppv;
        return n;
    }
    void stato(uint16_t *out) {
        size_t i = 0;
        if (foto.empty()) {                         // prima del primo Vcycle: i valori di adesso
            for (auto &x : p.registri) for (auto &q : x.parole) out[i++] = v(q.core, q.r);
            for (auto &x : p.uscite) for (auto &q : x.parole) out[i++] = v(q.core, q.r);
        } else {
            memcpy(out, foto.data(), sizeof(uint16_t) * foto.size());
            i = foto.size();
        }
        for (auto &mm : p.memorie) {
            if (mm.divisa)
                for (long e = 0; e < mm.prof; e++)
                    for (int k = 0; k < mm.ppv; k++) out[i + e * mm.ppv + k] = M[mm.dove(p.W, e, k)];
            else
                memcpy(out + i, &M[mm.dove(p.W, 0, 0)], sizeof(uint16_t) * mm.prof * mm.ppv);
            i += (size_t)mm.prof * mm.ppv;
        }
    }
};

}  // namespace

// ---------------------------------------------------------------------------------------------------------------
// interfaccia C per ctypes (veloce.py) e per corri.cpp

extern "C" {

const char *fnxm_sorgente() { return SORGENTE_SHA; }

static thread_local std::string errore_caricamento;

static void *carica(const char *testo, bool images) {
    try {
        return new Macchina(leggi(testo, images));
    } catch (Errore &e) {
        errore_caricamento = e.testo;
    } catch (std::exception &e) {
        errore_caricamento = std::string("file .fnxm malformato: ") + e.what();
    }
    return nullptr;
}
void *fnxm_carica(const char *testo) { return carica(testo, false); }
// per chi sa che le memorie possono avere un contenuto iniziale
void *fnxm_carica_images(const char *testo) { return carica(testo, true); }
const char *fnxm_errore_caricamento() { return errore_caricamento.c_str(); }
void fnxm_libera(void *mm) { delete (Macchina *)mm; }

// 0 = fatto, 1 = errore del modello (testo in fnxm_errore)
int fnxm_vcycle(void *mm) {
    Macchina *m = (Macchina *)mm;
    try {
        m->vcycle();
        return 0;
    } catch (Errore &e) {
        m->errore = e.testo;
    } catch (std::exception &e) {
        m->errore = std::string("errore interno del modello C++: ") + e.what();
    }
    return 1;
}
const char *fnxm_errore(void *mm) { return ((Macchina *)mm)->errore.c_str(); }
long fnxm_errore_lunghezza(void *mm) { return (long)((Macchina *)mm)->errore.size(); }
int fnxm_leggi_v(void *mm, int core, int r) { return ((Macchina *)mm)->v(core, r); }
int fnxm_leggi_c(void *mm, int core, int r) { return ((Macchina *)mm)->c(core, r); }
void fnxm_scrivi_v(void *mm, int core, int r, int x) { ((Macchina *)mm)->v(core, r) = (uint16_t)x; }
void fnxm_scrivi_c(void *mm, int core, int r, int x) { ((Macchina *)mm)->c(core, r) = (uint8_t)x; }
long fnxm_parole_stato(void *mm) { return (long)((Macchina *)mm)->parole_stato(); }
void fnxm_stato(void *mm, uint16_t *out) { ((Macchina *)mm)->stato(out); }
void fnxm_solo_veloce(void *mm) { ((Macchina *)mm)->solo_veloce = true; }
// traccia degli effetti dell'ultimo Vcycle: 6 interi per effetto (vis, indice del core, tipo, registro/indirizzo/casella,
// valore, riporto), nell'ordine in cui il modello li produce (il confronto li ordina)
void fnxm_traccia_attiva(void *mm, int on) { ((Macchina *)mm)->traccia_attiva = on != 0; }
long fnxm_traccia_n(void *mm) { return (long)((Macchina *)mm)->traccia.size(); }
void fnxm_traccia(void *mm, int32_t *out) {
    auto &t = ((Macchina *)mm)->traccia;
    for (size_t i = 0; i < t.size(); i++) {
        out[6 * i] = t[i].vis; out[6 * i + 1] = t[i].core; out[6 * i + 2] = t[i].tipo;
        out[6 * i + 3] = t[i].chi; out[6 * i + 4] = t[i].val; out[6 * i + 5] = t[i].carry;
    }
}

}  // extern "C"
