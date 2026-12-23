// Calendario a lista di una FPGA: le stesse regole di fase2/compilatore/calendario.py (`_priorita`, `_calendario`), scritte in C++
// per poterlo rifare centinaia di volte, più due cose dello scambio con V = 1 (PIANO.md §2):
//   testa[n]  il nodo n non parte prima di quel ciclo (un XRCV: la scadenza del suo lotto);
//   coda[n]   cicli fra l'emissione di n e la fine del periodo (un XSEND: L + X - scadenza di chi riceve, mai meno di L).
// Con testa = 0 e coda = quella del compilatore dà gli stessi tempi del compilatore, nodo per nodo (prova in prove.py).
#include <algorithm>
#include <cstdint>
#include <queue>
#include <tuple>
#include <vector>
using namespace std;

extern "C" {

// prio[n] = cammino più lungo da n alla fine del periodo. Torna 0, o -1 se c'è un cerchio.
int priorita(int n, const int32_t *inizio, const int32_t *succ, const int32_t *peso, const int32_t *coda, int32_t *prio) {
    vector<int> pred(n, 0), ordine;
    for (int i = 0; i < inizio[n]; i++) pred[succ[i]]++;
    ordine.reserve(n);
    for (int i = 0; i < n; i++) if (!pred[i]) ordine.push_back(i);
    for (size_t q = 0; q < ordine.size(); q++)
        for (int i = inizio[ordine[q]]; i < inizio[ordine[q] + 1]; i++) if (!--pred[succ[i]]) ordine.push_back(succ[i]);
    if ((int)ordine.size() != n) return -1;
    for (int q = n - 1; q >= 0; q--) {
        int z = ordine[q], p = coda[z];
        for (int i = inizio[z]; i < inizio[z + 1]; i++) p = max(p, peso[i] + prio[succ[i]]);
        prio[z] = p;
    }
    return 0;
}

// teste[n] = primo ciclo possibile di n contando solo le dipendenze (e un'istruzione per ciclo nello stesso core).
int teste(int n, const int32_t *core, const int32_t *inizio, const int32_t *succ, const int32_t *peso, const int32_t *testa, int32_t *out) {
    vector<int> pred(n, 0), coda;
    for (int i = 0; i < inizio[n]; i++) pred[succ[i]]++;
    for (int i = 0; i < n; i++) { out[i] = testa[i]; if (!pred[i]) coda.push_back(i); }
    for (size_t q = 0; q < coda.size(); q++) {
        int z = coda[q];
        for (int i = inizio[z]; i < inizio[z + 1]; i++) {
            int s = succ[i];
            out[s] = max(out[s], out[z] + max(peso[i], core[s] == core[z] ? 1 : 0));
            if (!--pred[s]) coda.push_back(s);
        }
    }
    return (int)coda.size() == n ? 0 : -1;
}

// Jackson per core: minimo della fine più tarda con quelle teste e code. Limite: nessun calendario fa meno.
void jackson(int n, int nc, const int32_t *core, const int32_t *testa, const int32_t *prio, int32_t *minimo) {
    vector<vector<pair<int, int>>> per(nc);
    for (int i = 0; i < n; i++) per[core[i]].push_back({testa[i], prio[i]});
    for (int c = 0; c < nc; c++) {
        auto &v = per[c];
        sort(v.begin(), v.end());
        priority_queue<int> h;
        int t = 0, fine = 0;
        for (size_t i = 0; i < v.size() || !h.empty(); t++) {
            if (h.empty() && v[i].first > t) t = v[i].first;
            while (i < v.size() && v[i].first <= t) h.push(v[i++].second);
            fine = max(fine, t + h.top());
            h.pop();
        }
        minimo[c] = fine;
    }
}

// dest[n] >= 0: messaggio sulla rete (invio, copia) verso quel core. Torna l'ultimo ciclo di emissione, o -1.
int calendario(int n, int NX, int NY, int L, const int32_t *core, const int32_t *dest, const int32_t *inizio, const int32_t *succ,
               const int32_t *peso, const int32_t *testa, const int32_t *prio, int32_t *t_di) {
    typedef tuple<int, int, int> T3;
    typedef pair<int, int> P2;
    int nc = NX * NY, fatti = 0, t = 0;
    vector<int> pronto(testa, testa + n), manca(n, 0);
    for (int i = 0; i < inizio[n]; i++) manca[succ[i]]++;
    priority_queue<T3, vector<T3>, greater<T3>> attesa;
    for (int i = 0; i < n; i++) if (!manca[i]) attesa.push(T3(testa[i], -prio[i], i));
    vector<priority_queue<P2, vector<P2>, greater<P2>>> libero(nc);
    vector<int> attivi;                                 // i core con qualcosa di pronto, nell'ordine in cui lo diventano
    vector<char> attivo(nc, 0);
    vector<vector<char>> filo(2 * nc), arrivo(nc);
    auto occupato = [](vector<char> &v, int q) { return q < (int)v.size() && v[q]; };
    auto occupa = [](vector<char> &v, int q) { if (q >= (int)v.size()) v.resize(q + 4096, 0); v[q] = 1; };
    vector<P2> scartati;
    vector<int> via;
    while (fatti < n) {
        while (!attesa.empty() && get<0>(attesa.top()) <= t) {
            int m = get<2>(attesa.top()), p = get<1>(attesa.top());
            attesa.pop();
            libero[core[m]].push({p, m});
            if (!attivo[core[m]]) { attivo[core[m]] = 1; attivi.push_back(core[m]); }
        }
        for (int c : attivi) {
            auto &h = libero[c];
            scartati.clear();
            int emesso = -1;
            while (!h.empty()) {
                P2 q = h.top();
                h.pop();
                int m = q.second;
                if (dest[m] >= 0) {
                    via.clear();
                    int x = c % NX, y = c / NX, dx = (dest[m] % NX - x + NX) % NX, dy = (dest[m] / NX - y + NY) % NY;
                    for (int i = 0; i < dx; i++) { via.push_back(2 * (y * NX + x)); x = (x + 1) % NX; }
                    for (int i = 0; i < dy; i++) { via.push_back(2 * (y * NX + x) + 1); y = (y + 1) % NY; }
                    int arr = t + L + (int)via.size();
                    bool scontro = occupato(arrivo[dest[m]], arr);
                    for (size_t i = 0; i < via.size() && !scontro; i++) scontro = occupato(filo[via[i]], t + L + (int)i);
                    if (scontro) { scartati.push_back(q); continue; }
                    for (size_t i = 0; i < via.size(); i++) occupa(filo[via[i]], t + L + (int)i);
                    occupa(arrivo[dest[m]], arr);
                }
                emesso = m;
                break;
            }
            for (auto &q : scartati) h.push(q);
            if (emesso < 0) continue;
            t_di[emesso] = t;
            fatti++;
            for (int i = inizio[emesso]; i < inizio[emesso + 1]; i++) {
                int s = succ[i];
                pronto[s] = max(pronto[s], t + peso[i]);
                if (!--manca[s]) attesa.push(T3(max(pronto[s], core[s] == c ? t + 1 : t), -prio[s], s));
            }
        }
        size_t w = 0;
        for (int c : attivi) if (libero[c].empty()) attivo[c] = 0; else attivi[w++] = c;
        attivi.resize(w);
        if (!attivi.empty()) t++;
        else if (!attesa.empty()) t = max(t + 1, get<0>(attesa.top()));
        else if (fatti < n) return -1;
    }
    return t;
}
}
