// Sposta gruppi di pozzi fra le 8 FPGA partendo da una divisione data, guardando il lavoro urgente vero (sposta_urgenti.py).
// Costo = K x T / 4 x (istruzioni urgenti / T)^4, sommato sulle FPGA (togliere un'istruzione urgente vale K x (urgenti / T)^3: tanto alla più
// carica, poco alle altre) + istruzioni in tutto (con le copie) + C x parole scambiate
//         + B x (istruzioni sopra il limite per FPGA). B sale da 0,3 a 50: all'inizio un gruppo grande può passare prima che
//         altri gli facciano posto. Ogni conto è esatto e si aggiorna a ogni mossa; ricottura simulata. Metà delle mosse toccano la FPGA più urgente.
// Mosse: un vertice, oppure tutti i vertici di uno stesso blocco del chip (nome) che stanno nella stessa FPGA.
#include <cstdint>
#include <cmath>
#include <cstdio>
#include <random>
#include <vector>
#include <algorithm>
using std::vector; typedef int32_t I;
static const int F = 8;
struct Csr { const int64_t *i; const I *v; const I *a(I x) const { return v + i[x]; } const I *z(I x) const { return v + i[x + 1]; } I n(I x) const { return i[x + 1] - i[x]; } };
struct Stato {
    I nv, nr, no; Csr coni, regs, letti, cr; const I *parole16; const I *padrone, *peso;     // peso = istruzioni di ogni operazione (pesi.py), in centesimi; parole16 = sedicesimi di parola (i contatori impacchettati valgono 1)
    vector<I> b, quanti[F], cop[F], lett;     // quanti[p][x] vertici di p con l'operazione x; cop[p][x] registri mandati da p che dipendono da x
    int64_t ops[F] = {}, urg[F] = {}, parole = 0;
    bool mandato(I r) const { for (int q = 0; q < F; q++) if (q != b[padrone[r]] && lett[r * F + q]) return true; return false; }
    int altri(I r) const { int n = 0; for (int q = 0; q < F; q++) n += q != b[padrone[r]] && lett[r * F + q]; return n; }
    void copri(int p, I r, int s) { auto &c = cop[p]; for (const I *x = cr.a(r); x != cr.z(r); x++) { if (s > 0) urg[p] += c[*x]++ ? 0 : peso[*x]; else urg[p] -= --c[*x] ? 0 : peso[*x]; } }
    void inizia() {
        lett.assign((size_t)nr * F, 0);
        for (int p = 0; p < F; p++) quanti[p].assign(no, 0), cop[p].assign(no, 0);
        for (I v = 0; v < nv; v++) {
            for (const I *x = coni.a(v); x != coni.z(v); x++) ops[b[v]] += quanti[b[v]][*x]++ ? 0 : peso[*x];
            for (const I *r = letti.a(v); r != letti.z(v); r++) if (padrone[*r] != v) lett[*r * F + b[v]]++;
        }
        for (I r = 0; r < nr; r++) if (int n = altri(r)) parole += (int64_t)n * parole16[r], copri(b[padrone[r]], r, 1);
    }
    void muovi(I v, int q) {
        int p = b[v]; if (p == q) return;
        for (const I *x = coni.a(v); x != coni.z(v); x++) { ops[p] -= --quanti[p][*x] ? 0 : peso[*x]; ops[q] += quanti[q][*x]++ ? 0 : peso[*x]; }
        for (const I *r = regs.a(v); r != regs.z(v); r++) if (int n = altri(*r)) parole -= (int64_t)n * parole16[*r], copri(p, *r, -1);
        for (const I *r = letti.a(v); r != letti.z(v); r++) if (padrone[*r] != v) {
            int prima = altri(*r); lett[*r * F + p]--; lett[*r * F + q]++; int dopo = altri(*r);
            parole += (int64_t)(dopo - prima) * parole16[*r];
            if (!prima && dopo) copri(b[padrone[*r]], *r, 1); else if (prima && !dopo) copri(b[padrone[*r]], *r, -1);
        }
        b[v] = q;
        for (const I *r = regs.a(v); r != regs.z(v); r++) if (int n = altri(*r)) parole += (int64_t)n * parole16[*r], copri(q, *r, 1);
    }
};
extern "C" void sposta(I nv, I nr, I no, const int64_t *ci, const I *cv, const int64_t *ri, const I *rv, const int64_t *li, const I *lv, const int64_t *oi, const I *ov,
                       const I *parole16, const I *padrone, const I *peso, I ng, const int64_t *gi, const I *gv, I *blocco,
                       double K, double T, double C, double limite, double caldo, double freddo, int64_t mosse, uint64_t seme, double *uscita) {
    Stato s; s.nv = nv; s.nr = nr; s.no = no; s.coni = {ci, cv}; s.regs = {ri, rv}; s.letti = {li, lv}; s.cr = {oi, ov}; s.parole16 = parole16; s.padrone = padrone; s.peso = peso;
    s.b.assign(blocco, blocco + nv); s.inizia();
    Csr gruppi{gi, gv};
    auto costo = [&](double B) { double c = C * s.parole / 16; for (int p = 0; p < F; p++) c += K * T / 4 * std::pow(s.urg[p] / 100. / T, 4) + s.ops[p] / 100. + B * std::max(0., s.ops[p] / 100. - limite); return c; };
    std::mt19937_64 g(seme); std::uniform_real_distribution<double> U(0, 1);
    double meglio = costo(50); vector<I> tenuta = s.b, mossi; int64_t prese = 0;
    for (int64_t m = 0; m < mosse; m++) {
        double temp = caldo * std::pow(freddo / caldo, (double)m / mosse), B = std::min(50., 0.3 * std::pow(50 / 0.3, 1.25 * m / mosse));
        int caldissima = std::max_element(s.urg, s.urg + F) - s.urg; bool li = g() % 2;
        double ora = costo(B);
        int q; mossi.clear(); int p;
        if (ng && g() % 20 == 0) {                    // un blocco del chip: la parte che sta nella stessa FPGA di un suo vertice
            I k = g() % ng; p = s.b[gv[gi[k] + g() % gruppi.n(k)]]; q = g() % F;
            for (const I *x = gruppi.a(k); x != gruppi.z(k); x++) if (s.b[*x] == p) mossi.push_back(*x);
        } else {                                       // un vertice, verso la FPGA di chi gli dà o di chi legge un valore
            I v = g() % nv; for (int k = 0; li && k < 100 && s.b[v] != caldissima; k++) v = g() % nv;
            p = s.b[v]; q = g() % 8 ? p : (int)(g() % F);
            if (q != p) {}
            else if (s.letti.n(v) && g() % 2) { I r = s.letti.a(v)[g() % s.letti.n(v)]; q = s.b[padrone[r]]; }
            else if (s.regs.n(v)) { I r = s.regs.a(v)[g() % s.regs.n(v)]; int k = g() % F; for (int i = 0; i < F; i++) if (s.lett[r * F + (k + i) % F]) { q = (k + i) % F; break; } }
            mossi.push_back(v);
        }
        if (p == q) continue;
        for (I v : mossi) s.muovi(v, q);
        double nuovo = costo(B);
        if (nuovo <= ora || U(g) < std::exp((ora - nuovo) / temp)) { prese++; double c = costo(50); if (c < meglio - 1e-6) meglio = c, tenuta = s.b; }
        else for (size_t i = mossi.size(); i--;) s.muovi(mossi[i], p);
    }
    std::copy(tenuta.begin(), tenuta.end(), blocco);
    uscita[0] = meglio; uscita[1] = prese;
}
