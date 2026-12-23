// Il calendario della corsia, veloce. Stesse regole di tre programmi Python usati da fuori, nello stesso ordine (così i numeri
// sono uguali, `prove.py`): il grafo di `fase2/compilatore/calendario.py` (`pianifica`), il calendario a lista di
// `corsia-calendario/calendario_corsia.py` (`calendario_lista`, `migliora`, `affina`) e i banchi di `registri/calendario_vincolato.py`.
// Perché: un calendario di lr10 in Python chiede 7 secondi, qui 0,2; così si può cercare più a lungo su tutte le FPGA.
// Una catena di riporto va nella corsia intera: un SEND azzera il riporto (ISA §4).
//
// Uso: corsia FILE.bin USCITA.cal --giri G0 [--passi S --giri-passo G --pazienza Q --catene C] [--parti FILE] [--Lf 4 --salto 4 --nf 8 --registri 256]
//   FILE.bin da `prepara.py`. Senza --passi: nessuna corsia (o quella di --parti), solo la priorità corretta, G0 giri.
//   Con --passi: a ogni passo le istruzioni della catena critica (delle C catene che finiscono più tardi) vanno nella corsia, poi G giri; si ferma dopo Q passi senza migliorare.
// Scrive il calendario migliore in USCITA.cal e una riga JSON con i numeri.
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <map>
#include <numeric>
#include <queue>
#include <set>
#include <string>
#include <tuple>
#include <unordered_map>
#include <vector>
using namespace std;
typedef pair<int, int> Coppia;

enum { CALCOLO, INVIO, SCRIVI, COPIA, XINVIO };          // tipo di nodo, come in calendario.py
enum { ALTRO, COSTANTE, INGRESSO, STATO };               // da dove viene un valore
const int L = 14, CICLI = 12000;                         // CICLI: più lungo di così non è un programma (P_MAX 4.096)

struct Istr { int core, rd, mem_tipo, mem, riporto, n, legge[4]; };   // mem_tipo 1 LLD, 2 LST
struct Parola { int x, next, fuori; };                   // parola di stato; fuori: va mandata a un'altra FPGA
struct Nodo { int tipo, core, dest, k, x, h; };

static int NX, NY, BASE, Lf = 4, SALTO = 4, NF = 8, PROF = 256;      // BASE: il core della corsia; PROF: registri per banco
static vector<int> genere, uscita, next_di;
static vector<Istr> istr;
static vector<Parola> stato;
static int n_mem;
static vector<int> fuori;                                // parole mandate alle altre FPGA, in ordine come sorted(esporta)

static vector<Nodo> nodi;
static vector<int> da, a, costo;                         // archi nell'ordine in cui nascono
static vector<int> s0, sv, sc, p0, pv, pc;               // successori e predecessori (inizio, nodo, contributo)
static vector<int> padrone;
static vector<vector<int>> copie;
static vector<char> dato_host;                           // costante o ingresso letto dalla corsia

static vector<int> T, extra, posto, porta, banco;        // calendario corrente

static void muori(const string &m) { fprintf(stderr, "corsia: %s\n", m.c_str()); exit(1); }
static int pipe_(int c) { return c == BASE ? Lf : L; }
static int salti(int x, int y) {
    if (x == BASE || y == BASE) return SALTO;
    return (y % NX - x % NX + NX) % NX + (y / NX - x / NX + NY) % NY;
}
static bool manda(const Nodo &z) { return z.tipo == INVIO || z.tipo == COPIA; }
static int durata(const Nodo &z) { return pipe_(z.core) + (manda(z) ? z.h + 1 : 0); }

// ---------------------------------------------------------------- grafo, come calendario.pianifica
static void grafo() {
    int nv = genere.size();
    nodi.clear(); da.clear(); a.clear(); costo.clear();
    padrone.assign(nv, -1); copie.assign(nv, {}); dato_host.assign(nv, 0);
    vector<int> fatto(nv, -1), ultima_lst(n_mem, -1);
    vector<vector<int>> lld(n_mem);
    unordered_map<long long, int> invio;
    unordered_map<long long, vector<int>> letture;       // (parola di stato, core) -> nodi che la leggono
    auto chiave = [](int x, int c) { return (long long)x << 16 | c; };
    auto arco = [](int x, int y, int c) { da.push_back(x); a.push_back(y); costo.push_back(c); };
    auto serve = [&](int x, int c, int chi) {
        if (genere[x] == COSTANTE || genere[x] == INGRESSO) { if (c == BASE) dato_host[x] = 1; return; }
        if (genere[x] == STATO) { letture[chiave(x, c)].push_back(chi); return; }
        int src = fatto[x];
        if (src < 0) muori("valore letto prima di essere fatto");
        int o = nodi[src].core;
        if (o == c) { arco(src, chi, pipe_(o)); return; }
        auto v = invio.find(chiave(x, c));
        int i;
        if (v == invio.end()) {
            i = nodi.size();
            nodi.push_back({INVIO, o, c, -1, x, salti(o, c)});
            arco(src, i, pipe_(o));
            invio[chiave(x, c)] = i;
        } else i = v->second;
        arco(i, chi, durata(nodi[i]));
    };
    int c0 = BASE;
    for (int k = 0; k < (int)istr.size(); k++) {
        const Istr &d = istr[k];
        c0 = min(c0, d.core);
        int z = nodi.size();
        nodi.push_back({CALCOLO, d.core, -1, k, -1, 0});
        for (int i = 0; i < d.n; i++)
            if (find(d.legge, d.legge + i, d.legge[i]) == d.legge + i) serve(d.legge[i], d.core, z);
        if (d.rd >= 0) fatto[d.rd] = z;
        if (d.mem_tipo == 1) lld[d.mem].push_back(z);
        if (d.mem_tipo == 2) {
            for (int l : lld[d.mem]) arco(l, z, 1);
            if (ultima_lst[d.mem] >= 0) arco(ultima_lst[d.mem], z, 1);
            ultima_lst[d.mem] = z;
        }
    }
    vector<map<int, int>> lettori(nv);
    for (auto &p : letture) lettori[p.first >> 16][p.first & 0xFFFF] = p.second.size();
    for (const Parola &s : stato) {
        int o = c0;
        if (fatto[s.next] >= 0) o = nodi[fatto[s.next]].core;
        else if (!lettori[s.x].empty()) {
            int n = -1;
            for (auto &p : lettori[s.x]) if (p.second > n) { n = p.second; o = p.first; }
        }
        padrone[s.x] = o;
        for (auto &p : lettori[s.x]) if (p.first != o) copie[s.x].push_back(p.first);
        int w = nodi.size();
        nodi.push_back({SCRIVI, o, -1, -1, s.x, 0});
        serve(s.next, o, w);
        auto v = letture.find(chiave(s.x, o));
        if (v != letture.end()) for (int r : v->second) arco(r, w, 1);
        for (int c : copie[s.x]) {
            int q = nodi.size();
            nodi.push_back({COPIA, o, c, -1, s.x, salti(o, c)});
            serve(s.next, o, q);
            for (int r : letture[chiave(s.x, c)]) arco(r, q, 0);
        }
    }
    for (int x : fuori) {
        int q = nodi.size();
        nodi.push_back({XINVIO, padrone[x], -1, -1, x, 0});
        serve(next_di[x], padrone[x], q);
    }
    int N = nodi.size(), M = da.size();
    s0.assign(N + 1, 0); p0.assign(N + 1, 0);
    for (int e = 0; e < M; e++) { s0[da[e] + 1]++; p0[a[e] + 1]++; }
    for (int i = 0; i < N; i++) { s0[i + 1] += s0[i]; p0[i + 1] += p0[i]; }
    sv.resize(M); sc.resize(M); pv.resize(M); pc.resize(M);
    vector<int> q = s0;
    for (int e = 0; e < M; e++) { sv[q[da[e]]] = a[e]; sc[q[da[e]]++] = costo[e]; }
    q = p0;                                              // predecessori in ordine di nodo, come catena_critica
    for (int i = 0; i < N; i++) for (int e = s0[i]; e < s0[i + 1]; e++) { pv[q[sv[e]]] = i; pc[q[sv[e]]++] = sc[e]; }
    extra.assign(N, 0);
}

static vector<int> ordine_topologico() {
    int N = nodi.size();
    vector<int> manca(N), ord;
    ord.reserve(N);
    for (int i = 0; i < N; i++) if (!(manca[i] = p0[i + 1] - p0[i])) ord.push_back(i);
    for (size_t i = 0; i < ord.size(); i++)
        for (int e = s0[ord[i]]; e < s0[ord[i] + 1]; e++) if (!--manca[sv[e]]) ord.push_back(sv[e]);
    if ((int)ord.size() != N) muori("dipendenze in cerchio");
    return ord;
}

static int legge(int i, int *o) {                        // campi fisici, come calendario_vincolato.letture
    const Nodo &z = nodi[i];
    if (z.tipo == CALCOLO) { const Istr &d = istr[z.k]; copy(d.legge, d.legge + d.n, o); return d.n; }
    if (z.tipo == INVIO) { o[0] = z.x; return 1; }
    o[0] = o[1] = next_di[z.x];
    return z.tipo == SCRIVI ? 2 : 1;
}

// ---------------------------------------------------------------- calendario a lista con i banchi della corsia
static int calendario(const vector<int> &ord) {
    int N = nodi.size(), nv = genere.size();
    vector<int> prio(N), pronto(N, 0), manca(N);
    for (int i = N - 1; i >= 0; i--) {
        int z = ord[i], p = durata(nodi[z]) + extra[z];
        for (int e = s0[z]; e < s0[z + 1]; e++) p = max(p, sc[e] + prio[sv[e]]);
        prio[z] = p;
    }
    // banchi: 0..NF-1 degli arrivi, NF..2NF-1 dei posti; i valori fissi si mettono prima
    vector<int> resta(nv, 0), vivi(2 * NF, 0);
    vector<char> fisso(nv, 0);
    banco.assign(nv, -1);
    auto metti = [&](int x, int primo) {
        int b = primo;
        for (int j = primo; j < primo + NF; j++) if (vivi[j] < vivi[b]) b = j;
        banco[x] = b; vivi[b]++; fisso[x] = 1;
    };
    for (int x = 0; x < nv; x++) for (int c : copie[x]) if (c == BASE) metti(x, 0);
    for (int x = 0; x < nv; x++) if (padrone[x] == BASE) metti(x, NF);
    for (int g : {COSTANTE, INGRESSO}) for (int x = 0; x < nv; x++) if (dato_host[x] && genere[x] == g) metti(x, NF);
    int o[4];
    for (int i = 0; i < N; i++) if (nodi[i].core == BASE) {
        int n = legge(i, o);
        for (int j = 0; j < n; j++) if (find(o, o + j, o[j]) == o + j) resta[o[j]]++;
    }
    typedef tuple<int, int, int> Terna;                  // (pronto dal ciclo, -priorità, nodo)
    priority_queue<Terna, vector<Terna>, greater<Terna>> attesa;
    for (int i = 0; i < N; i++) if (!(manca[i] = p0[i + 1] - p0[i])) attesa.push({0, -prio[i], i});
    vector<priority_queue<Coppia, vector<Coppia>, greater<Coppia>>> libero(BASE + 1);
    vector<int> fila;                                    // core con nodi pronti, nell'ordine in cui Python li tiene (un dict)
    static vector<unsigned char> filo, arrivi;           // collegamenti del toro e arrivi, per ciclo
    static vector<unsigned> porte;
    filo.assign((size_t)CICLI * BASE * 2, 0); arrivi.assign((size_t)CICLI * (BASE + 1), 0); porte.assign(CICLI, 0);
    T.assign(N, -1); posto.assign(N, -1); porta.assign(N, -1);
    vector<vector<int>> usa(2 * NF, vector<int>(4));
    vector<Coppia> scartati;
    vector<int> emessi;
    int fatti = 0, t = 0, fine = 1;
    while (fatti < N) {
        while (!attesa.empty() && get<0>(attesa.top()) <= t) {
            int p = get<1>(attesa.top()), n = get<2>(attesa.top()), c = nodi[n].core;
            attesa.pop();
            if (libero[c].empty()) fila.push_back(c);
            libero[c].push({p, n});
        }
        if (t > CICLI - 200) return CICLI;               // troppo lungo: non è mai il migliore
        size_t tenuti = 0;
        for (size_t q = 0; q < fila.size(); q++) {
            int c = fila[q];
            auto &h = libero[c];
            bool corsia = c == BASE;
            int posti = corsia ? NF : 1;
            unsigned slot = corsia ? (1u << NF) - 1 : 0;
            if (corsia) for (auto &v : usa) fill(v.begin(), v.end(), -1);
            scartati.clear(); emessi.clear();
            while (!h.empty() && (int)emessi.size() < posti) {
                Coppia cima = h.top();
                h.pop();
                int n = cima.second, s = -1, j = -1, nl = 0;
                const Nodo &z = nodi[n];
                auto prova = [&]() {                     // le scelte per emettere n adesso; falso se non si può
                    if (corsia) {
                        nl = legge(n, o);
                        for (int f = 0; f < nl; f++) {
                            int u = usa[banco[o[f]]][f];
                            if (u >= 0 && u != o[f]) return false;
                        }
                        if (z.tipo == SCRIVI) {
                            s = banco[z.x] - NF;
                            if (!(slot >> s & 1)) return false;
                        } else {
                            for (int x = 0; x < NF; x++) if (slot >> x & 1) {
                                if (z.tipo == CALCOLO) {
                                    if (vivi[NF + x] < PROF && (s < 0 || vivi[NF + x] < vivi[NF + s])) s = x;
                                } else if (s < 0) s = x;
                            }
                            if (s < 0) return false;
                        }
                    }
                    if (!manda(z)) return true;
                    int arr = t + pipe_(z.core) + z.h;
                    unsigned char &na = arrivi[(size_t)arr * (BASE + 1) + z.dest];
                    if (na >= (z.dest == BASE ? NF : 1)) return false;
                    if (!corsia && z.dest != BASE) {     // toro: prima x, poi y; prima si guarda, poi si occupa
                        for (int passata = 0; passata < 2; passata++) {
                            int x = c % NX, y = c / NX, r = t + L;
                            while (x != z.dest % NX) {
                                unsigned char &l = filo[((size_t)r * BASE + y * NX + x) * 2];
                                if (passata) l = 1; else if (l) return false;
                                x = (x + 1) % NX; r++;
                            }
                            while (y != z.dest / NX) {
                                unsigned char &l = filo[((size_t)r * BASE + y * NX + x) * 2 + 1];
                                if (passata) l = 1; else if (l) return false;
                                y = (y + 1) % NY; r++;
                            }
                        }
                    }
                    if (z.dest == BASE) {                // porta d'arrivo della corsia
                        if (z.tipo == COPIA) {
                            j = banco[z.x];
                            if (porte[arr] >> j & 1) return false;
                        } else {
                            for (int x = 0; x < NF; x++)
                                if (!(porte[arr] >> x & 1) && vivi[x] < PROF && (j < 0 || vivi[x] < vivi[j])) j = x;
                            if (j < 0) return false;
                        }
                        porte[arr] |= 1u << j;
                    }
                    na++;
                    return true;
                };
                if (!prova()) { scartati.push_back(cima); continue; }
                if (corsia) {
                    posto[n] = s;
                    slot &= ~(1u << s);
                    for (int f = 0; f < nl; f++) usa[banco[o[f]]][f] = o[f];
                    if (z.tipo == CALCOLO && istr[z.k].rd >= 0) { banco[istr[z.k].rd] = NF + s; vivi[NF + s]++; }
                    for (int f = 0; f < nl; f++)
                        if (find(o, o + f, o[f]) == o + f && !--resta[o[f]] && !uscita[o[f]] && !fisso[o[f]]) vivi[banco[o[f]]]--;
                }
                if (j >= 0) { porta[n] = j; if (z.tipo == INVIO) { banco[z.x] = j; vivi[j]++; } }
                emessi.push_back(n);
            }
            for (Coppia &x : scartati) h.push(x);
            if (!h.empty()) fila[tenuti++] = c;
            for (int n : emessi) {
                T[n] = t;
                fatti++;
                fine = max(fine, t + durata(nodi[n]));
            }
            for (int n : emessi)
                for (int e = s0[n]; e < s0[n + 1]; e++) {
                    int s = sv[e];
                    pronto[s] = max(pronto[s], t + sc[e]);
                    if (!--manca[s]) attesa.push({max(pronto[s], nodi[s].core == c ? t + 1 : t), -prio[s], s});
                }
        }
        fila.resize(tenuti);
        if (!fila.empty()) t++;
        else if (!attesa.empty()) t = max(t + 1, get<0>(attesa.top()));
    }
    return fine;
}

static vector<Coppia> catena_critica() {                 // (nodo, cicli di attesa dopo che era pronto)
    int z = 0, m = -1;
    for (int i = 0; i < (int)nodi.size(); i++) if (T[i] + durata(nodi[i]) > m) { m = T[i] + durata(nodi[i]); z = i; }
    vector<Coppia> v;
    while (p0[z + 1] > p0[z]) {
        int p = -1, quando = -1;
        for (int e = p0[z]; e < p0[z + 1]; e++) if (T[pv[e]] + pc[e] > quando) { quando = T[pv[e]] + pc[e]; p = pv[e]; }
        v.push_back({z, T[z] - quando});
        z = p;
    }
    v.push_back({z, T[z]});
    return v;
}

static vector<int> catene(int quante) {                  // le catene critiche dei nodi che finiscono più tardi; con 1 è `catena_critica`
    vector<int> per_fine(nodi.size()), v;
    iota(per_fine.begin(), per_fine.end(), 0);
    auto prima = [&](int x, int y) { return make_pair(-(T[x] + durata(nodi[x])), x) < make_pair(-(T[y] + durata(nodi[y])), y); };
    int m = min((int)per_fine.size(), 50 * quante);
    partial_sort(per_fine.begin(), per_fine.begin() + m, per_fine.end(), prima);
    vector<char> visto(nodi.size(), 0);
    for (int i = 0; i < m && quante; i++) {
        int z = per_fine[i];
        if (visto[z]) continue;
        quante--;
        while (!visto[z]) {
            visto[z] = 1;
            v.push_back(z);
            int p = -1, quando = -1;
            for (int e = p0[z]; e < p0[z + 1]; e++) if (T[pv[e]] + pc[e] > quando) { quando = T[pv[e]] + pc[e]; p = pv[e]; }
            if (p >= 0) z = p;
        }
    }
    return v;
}

static int migliora(int giri, vector<int> &storia) {     // come calendario_corsia.migliora
    vector<int> ord = ordine_topologico(), migliore_extra;
    int migliore = 1 << 30;
    storia.clear();
    extra.assign(nodi.size(), 0);
    for (int g = 0; g <= giri; g++) {
        int v = calendario(ord);
        storia.push_back(v);
        if (v < migliore) { migliore = v; migliore_extra = extra; }
        if (v < CICLI) for (Coppia &p : catena_critica()) extra[p.first] += p.second;
    }
    extra = migliore_extra;
    if (calendario(ord) != migliore) muori("il calendario rifatto non è uguale");
    return migliore;
}

// ---------------------------------------------------------------- limite del grafo, come calendario_corsia.limite
static int limite() {
    vector<int> ord = ordine_topologico(), testa(nodi.size(), 0), coda(nodi.size());
    for (int z : ord) for (int e = s0[z]; e < s0[z + 1]; e++) testa[sv[e]] = max(testa[sv[e]], testa[z] + sc[e]);
    int m = 0;
    vector<vector<Coppia>> per_core(BASE + 1);
    for (int i = ord.size() - 1; i >= 0; i--) {
        int z = ord[i];
        coda[z] = durata(nodi[z]);
        for (int e = s0[z]; e < s0[z + 1]; e++) coda[z] = max(coda[z], sc[e] + coda[sv[e]]);
        m = max(m, coda[z]);
        per_core[nodi[z].core].push_back({testa[z], coda[z]});
    }
    for (int c = 0; c <= BASE; c++) {
        auto &v = per_core[c];
        if (v.empty()) continue;
        if (c == BASE) {
            int t = 1 << 30, q = 1 << 30;
            for (Coppia &x : v) { t = min(t, x.first); q = min(q, x.second); }
            m = max(m, t + ((int)v.size() + NF - 1) / NF - 1 + q);
            continue;
        }
        sort(v.begin(), v.end());                        // regola di Jackson: un nodo per ciclo
        priority_queue<int> h;
        size_t i = 0;
        for (int t = 0; i < v.size() || !h.empty(); t++) {
            if (h.empty() && v[i].first > t) t = v[i].first;
            while (i < v.size() && v[i].first <= t) h.push(v[i++].second);
            m = max(m, t + h.top());
            h.pop();
        }
    }
    return m;
}

// ---------------------------------------------------------------- catene di riporto
static vector<int> padre;
static int radice(int x) { while (padre[x] != x) x = padre[x] = padre[padre[x]]; return x; }
static void leggi_catene() {
    vector<int> prod(genere.size(), -1);
    padre.resize(istr.size());
    iota(padre.begin(), padre.end(), 0);
    for (int k = 0; k < (int)istr.size(); k++) if (istr[k].rd >= 0) prod[istr[k].rd] = k;
    for (int k = 0; k < (int)istr.size(); k++) if (istr[k].riporto >= 0 && prod[istr[k].riporto] >= 0) padre[radice(k)] = radice(prod[istr[k].riporto]);
}
static void chiudi_catene() {                            // un'istruzione nella corsia ci porta tutta la sua catena
    set<int> dentro;
    for (int k = 0; k < (int)istr.size(); k++) if (istr[k].core == BASE) dentro.insert(radice(k));
    for (int k = 0; k < (int)istr.size(); k++) if (dentro.count(radice(k))) {
        if (istr[k].mem_tipo) muori("una catena di riporto con un'istruzione di memoria");
        istr[k].core = BASE;
    }
}

static void scrivi_calendario(const char *nome, int vcpl) {
    string parte = string(nome) + ".parte";
    FILE *f = fopen(parte.c_str(), "wb");
    if (!f) muori("non si scrive " + parte);
    int testa[6] = {(int)nodi.size(), (int)genere.size(), vcpl, Lf, SALTO, NF};
    bool ok = fwrite(testa, 4, 6, f) == 6;
    for (size_t i = 0; i < nodi.size(); i++) {
        int r[8] = {nodi[i].tipo, nodi[i].core, nodi[i].dest, nodi[i].k, nodi[i].x, T[i], posto[i], porta[i]};
        ok = ok && fwrite(r, 4, 8, f) == 8;
    }
    ok = ok && fwrite(banco.data(), 4, banco.size(), f) == banco.size();
    if (fclose(f) || !ok) muori("scrittura di " + parte);
    if (rename(parte.c_str(), nome)) muori("rename di " + parte);
}

static string elenco(const vector<int> &v) {
    string s = "[";
    for (size_t i = 0; i < v.size(); i++) s += (i ? "," : "") + to_string(v[i]);
    return s + "]";
}

int main(int argc, char **argv) {
    if (argc < 3) muori("uso: corsia FILE.bin USCITA.cal --giri G0 [--passi S --giri-passo G --pazienza Q] [--parti FILE]");
    map<string, int> opz = {{"--giri", 0}, {"--passi", 0}, {"--giri-passo", 2}, {"--pazienza", 8}, {"--catene", 1}, {"--Lf", 4}, {"--salto", 4}, {"--nf", 8}, {"--registri", 256}};
    const char *parti = nullptr;
    for (int i = 3; i + 1 < argc; i += 2) {
        if (string(argv[i]) == "--parti") parti = argv[i + 1];
        else if (opz.count(argv[i])) opz[argv[i]] = atoi(argv[i + 1]);
        else muori(string("opzione ") + argv[i]);
    }
    if (argc % 2 == 0) muori("un'opzione senza valore");
    Lf = opz["--Lf"]; SALTO = opz["--salto"]; NF = opz["--nf"]; PROF = opz["--registri"];
    if (NF < 1 || NF > 16) muori("nf da 1 a 16");
    auto inizio = chrono::steady_clock::now();
    FILE *f = fopen(argv[1], "rb");
    if (!f) muori(string("manca ") + argv[1]);
    auto intero = [&]() { int x; if (fread(&x, 4, 1, f) != 1) muori("file corto"); return x; };
    NX = intero(); NY = intero(); BASE = NX * NY;
    int nv = intero();
    genere.resize(nv); uscita.resize(nv); next_di.assign(nv, -1);
    for (int &x : genere) x = intero();
    for (int &x : uscita) x = intero();
    n_mem = intero();
    istr.resize(intero());
    for (Istr &d : istr) {
        d.core = intero(); d.rd = intero(); d.mem_tipo = intero(); d.mem = intero(); d.riporto = intero(); d.n = intero();
        for (int &x : d.legge) x = intero();
    }
    stato.resize(intero());
    for (Parola &s : stato) { s.x = intero(); s.next = intero(); s.fuori = intero(); next_di[s.x] = s.next; }
    fclose(f);
    for (Parola &s : stato) if (s.fuori) fuori.push_back(s.x);
    sort(fuori.begin(), fuori.end());
    leggi_catene();
    if (parti) {                                         // istruzioni già nella corsia (per le prove contro Python)
        FILE *g = fopen(parti, "rb");
        if (!g) muori(string("manca ") + parti);
        for (int k; fread(&k, 4, 1, g) == 1;) istr.at(k).core = BASE;
        fclose(g);
        chiudi_catene();
    }
    vector<int> storia, passi, primi;
    grafo();
    int migliore = migliora(opz["--giri"], primi), lim = limite(), al_passo = 0;
    int nella_corsia = 0, partenza = migliore;
    for (Istr &d : istr) nella_corsia += d.core == BASE;
    scrivi_calendario(argv[2], migliore);
    // la fermata confronta calendari con gli stessi giri, come `affina`
    int pari = 1 << 30, fermi = 0;
    if (opz["--passi"]) pari = migliora(opz["--giri-passo"], storia);
    for (int p = 1; p <= opz["--passi"]; p++) {
        int nuovi = 0;
        for (int x : catene(opz["--catene"])) {
            const Nodo &z = nodi[x];
            if (z.tipo == CALCOLO && z.core != BASE && !istr[z.k].mem_tipo) { istr[z.k].core = BASE; nuovi++; }
        }
        if (!nuovi) break;
        chiudi_catene();
        grafo();
        int v = migliora(opz["--giri-passo"], storia);
        passi.push_back(v);
        if (v >= CICLI) break;                           // la corsia è piena (registri o posti)
        if (v < migliore) {
            migliore = v; al_passo = p; lim = limite();
            nella_corsia = 0;
            for (Istr &d : istr) nella_corsia += d.core == BASE;
            scrivi_calendario(argv[2], v);
        }
        if (v < pari) { pari = v; fermi = 0; }
        else if (++fermi >= opz["--pazienza"]) break;
    }
    double sec = chrono::duration<double>(chrono::steady_clock::now() - inizio).count();
    printf("{\"vcpl\": %d, \"limite\": %d, \"istruzioni_corsia\": %d, \"al_passo\": %d, \"partenza\": %d, \"giri\": %s, \"passi\": %s, \"secondi\": %.0f, "
           "\"Lf\": %d, \"salto\": %d, \"nf\": %d, \"giri_passo\": %d, \"pazienza\": %d, \"catene\": %d}\n", migliore, lim, nella_corsia, al_passo, partenza,
           elenco(primi).c_str(), elenco(passi).c_str(), sec, Lf, SALTO, NF, opz["--giri-passo"], opz["--pazienza"], opz["--catene"]);
}
