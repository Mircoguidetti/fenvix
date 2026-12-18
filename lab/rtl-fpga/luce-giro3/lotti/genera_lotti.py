"""Prototipo "lotti" (luce giro 3, idea L1): da FNX-IR a C++ che simula K test insieme, B per istruzione.

Idea: Verilator fa un'istruzione x86 per ogni operazione del chip e per un solo test, e su chip grandi la CPU resta
ferma il 76% del tempo ad aspettare istruzioni (front-end bound, RIPORTATO da ARMOR, arXiv 2608.08462). Qui ogni
operazione del chip diventa un'istruzione vettoriale che lavora su B test diversi (corsie) nello stesso momento:
l'istruzione si legge una volta e serve B test. È il "lotto" di RTLflow (GPU) portato sulla CPU con le istruzioni SIMD.

Uso:  python3 -I genera_lotti.py CHIP.fnx USCITA.h
Il file generato definisce la classe `Lotti` (B = BL corsie per blocco, scelto con -DBL) con:
  - T[valore][parola] per ogni blocco: vettori di B parole da 64 bit (estensione vettoriale di GCC/clang);
  - eval(blocco): calcola tutte le operazioni, le uscite e i valori futuri di quel blocco;
  - fronte(blocco): registri <- valori futuri, scritture delle memorie nell'ordine del file (l'ultima vince);
  - imposta / leggi: ingressi e uscite di una corsia.
Semantica uguale a fase1/fnxir/interprete.py sulle operazioni accettate: si controlla con prova_lotti.py. Rifiuta
(si ferma con un messaggio) mul, div e shrs larghi, confronti con segno larghi, spostamenti con quantità oltre 64 bit
su valori fino a 64 bit, scritture di memoria con en/indirizzo/dato presi da un registro.
Non tocca i file del motore, del compilatore né dell'interprete: li legge da fuori (fnx.py).
"""
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase1', 'fnxir'))
import fnx as FNX  # noqa: E402


def nparole(w):
    return (w + 63) // 64


class Generatore:
    def __init__(self, f):
        self.f = f
        self.off = {}   # id del valore -> prima parola in T
        n = 0
        ids = [i for i, _n, _w in f.ingressi] + list(f.regs) + list(f.nodi)
        for i in ids:
            self.off[i] = n
            n += nparole(f.larghezze[i])
        self.nt = n
        self.righe = []
        self.locali = False

    # ---------- aiuti ----------
    def p(self, i, k=0):
        """parola k del valore i (vettore V): in eval i nodi sono variabili locali (il compilatore le tiene nei
        registri o le scarta), ingressi e registri stanno in T; fuori da eval tutto sta in T."""
        if self.locali and i in self.f.nodi:
            return f'v{i}_{k}'
        return f'T[{self.off[i] + k}]'

    def emetti(self, s):
        self.righe.append('    ' + s)

    @staticmethod
    def m(w):
        return (1 << w) - 1 if w < 64 else (1 << 64) - 1

    def maschera(self, expr, w):
        return expr if w % 64 == 0 else f'(({expr}) & (V)(0x{self.m(w % 64):x}ULL))'

    # ---------- operazioni ----------
    def op(self, i, nome, w, args, interi):
        f = self.f
        nw = nparole(w)
        ws = [f.larghezze[a] for a in args] if nome != 'memr' else []
        stretto = w <= 64 and all(x <= 64 for x in ws)
        d = self.p(i)
        if nome == 'const':
            v = interi[0] & ((1 << w) - 1)
            for k in range(nw):
                self.emetti(f'{self.p(i, k)} = (V)(0x{(v >> (64 * k)) & ((1 << 64) - 1):x}ULL);')
            return
        if nome in ('and', 'or', 'xor'):
            o = {'and': '&', 'or': '|', 'xor': '^'}[nome]
            for k in range(nw):
                self.emetti(f'{self.p(i, k)} = {self.p(args[0], k)} {o} {self.p(args[1], k)};')
            return
        if nome == 'mux':
            # maschera = -c (c vale 0 o 1): tutti 1 se c = 1, senza salti
            self.emetti(f'{{ V c_ = (V)0 - {self.p(args[0])};')
            for k in range(nw):
                self.emetti(f'  {self.p(i, k)} = ({self.p(args[1], k)} & c_) | ({self.p(args[2], k)} & ~c_);')
            self.emetti('}')
            return
        if nome in ('eq', 'ne') and not stretto:
            n_a = nparole(ws[0])
            acc = ' | '.join(f'({self.p(args[0], k)} ^ {self.p(args[1], k)})' for k in range(n_a))
            cmp = '==' if nome == 'eq' else '!='
            self.emetti(f'{d} = (V)((acc_t)(({acc}) {cmp} (V)0)) & (V)1ULL;'.replace('acc_t', 'SV'))
            return
        if nome == 'extract' and (w > 64 or ws[0] > 64):
            lo = interi[0]
            for k in range(nw):
                b = lo + 64 * k                    # primo bit di questa parola d'uscita nel valore sorgente
                q, r = divmod(b, 64)
                n_src = nparole(ws[0])
                parte = f'({self.p(args[0], q)} >> {r})' if r else self.p(args[0], q)
                if r and q + 1 < n_src:
                    parte = f'({parte} | ({self.p(args[0], q + 1)} << {64 - r}))'
                larg = min(64, w - 64 * k)
                self.emetti(f'{self.p(i, k)} = {self.maschera(parte, larg)};')
            return
        if nome == 'concat' and not stretto:
            # il primo argomento sono i bit alti: si scrive dal basso
            self.emetti('{')
            for k in range(nw):
                self.emetti(f'  V w{k}_ = (V)0ULL;')
            pos = 0
            for a, wa in reversed(list(zip(args, ws))):
                for ka in range(nparole(wa)):
                    larg = min(64, wa - 64 * ka)
                    b = pos + 64 * ka
                    q, r = divmod(b, 64)
                    src = self.p(a, ka)
                    self.emetti(f'  w{q}_ |= ({src} << {r});' if r else f'  w{q}_ |= {src};')
                    if r and r + larg > 64:
                        self.emetti(f'  w{q + 1}_ |= ({src} >> {64 - r});')
                pos += wa
            for k in range(nw):
                self.emetti(f'  {self.p(i, k)} = w{k}_;')
            self.emetti('}')
            return
        if nome == 'repl' and not stretto:
            # come una concat dello stesso argomento ripetuto
            n = w // ws[0]
            self.op(i, 'concat', w, [args[0]] * n, [])
            return
        if nome == 'memr':
            mid, ind = args
            md = f.mems[mid]
            nwm = nparole(md['larghezza'])
            # indirizzo: parola bassa; se l'indirizzo ha più di 64 bit le parole alte devono essere 0
            alti = ' | '.join(f'{self.p(ind, k)}[l]' for k in range(1, nparole(f.larghezze[ind])))
            cond = f'a < {md["profondita"]}ULL' + (f' && ({alti}) == 0' if alti else '')
            self.emetti(f'for (int l = 0; l < B; ++l) {{ uint64_t a = {self.p(ind)}[l]; bool ok = {cond};')
            for k in range(nwm):
                self.emetti(f'  {self.p(i, k)}[l] = ok ? M{mid}[(a * {nwm} + {k}) * NC + base + l] : 0; }}'
                            if k == nwm - 1 else
                            f'  {self.p(i, k)}[l] = ok ? M{mid}[(a * {nwm} + {k}) * NC + base + l] : 0;')
            if nwm == 0:
                self.emetti('}')
            return
        if not stretto:
            if nome in ('add', 'sub'):
                self.emetti('{ V c_ = (V)0ULL;')
                for k in range(nw):
                    a, b = self.p(args[0], k), self.p(args[1], k)
                    if nome == 'add':
                        self.emetti(f'  {{ V s_ = {a} + {b}; V c1_ = (V)(s_ < {a}) & (V)1ULL; V s2_ = s_ + c_; '
                                    f'c_ = c1_ | ((V)(s2_ < s_) & (V)1ULL); {self.p(i, k)} = s2_; }}')
                    else:
                        self.emetti(f'  {{ V s_ = {a} - {b}; V c1_ = (V)({a} < {b}) & (V)1ULL; V s2_ = s_ - c_; '
                                    f'c_ = c1_ | ((V)(s_ < c_) & (V)1ULL); {self.p(i, k)} = s2_; }}')
                self.emetti(f'  {self.p(i, nw - 1)} = {self.maschera(self.p(i, nw - 1), w - 64 * (nw - 1))}; }}')
                return
            if nome in ('ult', 'ule', 'ugt', 'uge'):
                # confronto dalla parola alta
                n_a = nparole(ws[0])
                x, y = (args[0], args[1]) if nome in ('ult', 'uge') else (args[1], args[0])
                self.emetti('{ V lt_ = (V)0ULL, eq_ = (V)1ULL;')
                for k in reversed(range(n_a)):
                    a, b = self.p(x, k), self.p(y, k)
                    self.emetti(f'  lt_ |= eq_ & ((V)({a} < {b}) & (V)1ULL); eq_ &= (V)({a} == {b}) & (V)1ULL;')
                res = {'ult': 'lt_', 'ugt': 'lt_', 'uge': '(lt_ ^ (V)1ULL)', 'ule': '(lt_ ^ (V)1ULL)'}[nome]
                self.emetti(f'  {d} = {res}; }}')
                return
            if nome in ('shl', 'shru') and ws[0] > 64:
                # spostamento largo: corsia per corsia (raro nei chip provati)
                n_a = nparole(ws[0])
                nsh = nparole(ws[1])
                alti = ' | '.join(f'{self.p(args[1], k)}[l]' for k in range(1, nsh))
                self.emetti(f'for (int l = 0; l < B; ++l) {{ uint64_t s = {self.p(args[1])}[l];'
                            + (f' if ({alti}) s = ~0ULL;' if alti else ''))
                self.emetti(f'  uint64_t src[{n_a}], dst[{n_a}];')
                for k in range(n_a):
                    self.emetti(f'  src[{k}] = {self.p(args[0], k)}[l];')
                self.emetti(f'  sposta_{nome}(dst, src, {n_a}, {w}, s);')
                for k in range(n_a):
                    self.emetti(f'  {self.p(i, k)}[l] = dst[{k}];')
                self.emetti('}')
                return
            raise SystemExit(f'operazione larga non gestita: {nome} w={w} ws={ws}')
        # ---------- valori fino a 64 bit ----------
        a = [self.p(x) for x in args]
        if nome in ('add', 'sub', 'mul'):
            o = {'add': '+', 'sub': '-', 'mul': '*'}[nome]
            self.emetti(f'{d} = {self.maschera(f"{a[0]} {o} {a[1]}", w)};')
        elif nome in ('eq', 'ne', 'ult', 'ule', 'ugt', 'uge'):
            o = {'eq': '==', 'ne': '!=', 'ult': '<', 'ule': '<=', 'ugt': '>', 'uge': '>='}[nome]
            self.emetti(f'{d} = (V)({a[0]} {o} {a[1]}) & (V)1ULL;')
        elif nome in ('slt', 'sle', 'sgt', 'sge'):
            o = {'slt': '<', 'sle': '<=', 'sgt': '>', 'sge': '>='}[nome]
            self.emetti(f'{d} = (V)(segno({a[0]}, {ws[0]}) {o} segno({a[1]}, {ws[1]})) & (V)1ULL;')
        elif nome == 'extract':
            self.emetti(f'{d} = {self.maschera(f"{a[0]} >> {interi[0]}" if interi[0] else a[0], w)};')
        elif nome == 'concat':
            parti, sp = [], 0
            for x, wx in reversed(list(zip(a, ws))):
                parti.append(f'({x} << {sp})' if sp else x)
                sp += wx
            self.emetti(f'{d} = {" | ".join(parti)};')
        elif nome == 'repl':
            parti = [f'({a[0]} << {ws[0] * k})' if k else a[0] for k in range(w // ws[0])]
            self.emetti(f'{d} = {" | ".join(parti)};')
        elif nome in ('shl', 'shru'):
            # quantità >= w: risultato 0 (ops.py); le parole alte della quantità contano
            nsh = nparole(ws[1])
            alti = ' | '.join(self.p(args[1], k) for k in range(1, nsh))
            ok = f'(V)({a[1]} < (V){w}ULL)' + (f' & (V)(({alti}) == (V)0ULL)' if alti else '')
            o = '<<' if nome == 'shl' else '>>'
            self.emetti(f'{d} = {self.maschera(f"({a[0]} {o} ({a[1]} & (V)63ULL))", w)} & {ok};')
        elif nome == 'shrs':
            nsh = nparole(ws[1])
            alti = ' | '.join(self.p(args[1], k) for k in range(1, nsh))
            n = f'{a[1]}' if not alti else f'({a[1]} | ((V)(({alti}) != (V)0ULL)))'   # se alto: spostamento massimo
            self.emetti(f'{{ V n_ = {n}; n_ = (V)(n_ < (V){w}ULL) & n_ | ~(V)(n_ < (V){w}ULL) & (V){w}ULL; '
                        f'n_ = (V)(n_ > (V)63ULL) & (V)63ULL | ~(V)(n_ > (V)63ULL) & n_; '
                        f'{d} = {self.maschera(f"(V)(segno({a[0]}, {w}) >> (SV)n_)", w)}; }}')
        elif nome in ('divu', 'divs', 'modu', 'mods'):
            self.emetti(f'for (int l = 0; l < B; ++l) {d}[l] = div1({a[0]}[l], {a[1]}[l], {w}, '
                        f'{int(nome[3] == "s")}, {int(nome.startswith("mod"))});')
        else:
            raise SystemExit(f'operazione non gestita: {nome}')

    def genera(self):
        f = self.f
        self.locali = True
        for i, (nome, w, args, interi) in f.nodi.items():
            self.emetti('V ' + ', '.join(f'v{i}_{k}' for k in range(nparole(w))) + ';')
            self.op(i, nome, w, args, interi)
        # dopo eval servono in T: uscite (banco), valori futuri dei registri e operandi delle scritture (fronte)
        servono = {v for _n, v in f.uscite} | {d['next'] for d in f.regs.values()}
        for md in f.mems.values():
            for en, ind, dato in md['scritture']:
                servono |= {en, ind, dato}
        for i in f.nodi:
            if i in servono or os.environ.get("LOTTI_TUTTI"):
                for k in range(nparole(f.larghezze[i])):
                    self.emetti(f'T[{self.off[i] + k}] = v{i}_{k};')
        self.locali = False
        return self.righe


TESTA = r'''// Generato da luce-giro3/lotti/genera_lotti.py da {sorgente}: NON modificare a mano.
#pragma once
#include <cstdint>
#include <cstring>
#include <vector>

#ifndef BL
#define BL 8
#endif
struct Lotti {{
    static constexpr int B = BL;            // corsie per blocco (per istruzione vettoriale)
    typedef uint64_t V __attribute__((vector_size(8 * BL)));
    typedef int64_t SV __attribute__((vector_size(8 * BL)));
#define BC(x) (V{{}} + (uint64_t)(x))      // scalare ripetuto in tutte le corsie
    static constexpr int NT = {nt};          // parole da 64 bit per corsia
    int NB, NC;                             // blocchi, corsie in tutto (NB * B)
    std::vector<V> Tb;                      // NB * NT vettori
    std::vector<V> Rn;                      // valori futuri dei registri, per blocco
{mem_decl}

    static inline SV segno(V x, int w) {{ return w == 64 ? (SV)x : ((SV)(x << (uint64_t)(64 - w))) >> (int64_t)(64 - w); }}
    static inline uint64_t div1(uint64_t x, uint64_t y, int w, int s, int resto) {{
        uint64_t m = w == 64 ? ~0ULL : ((1ULL << w) - 1);
        if (y == 0) return 0;
        if (!s) return (resto ? x % y : x / y) & m;
        if ((w == 32 || w == 64) && x == (1ULL << (w - 1)) && y == m) return 0;   // come Verilator 5.054 (ops.py)
        int64_t sx = w == 64 ? (int64_t)x : ((int64_t)(x << (64 - w))) >> (64 - w);
        int64_t sy = w == 64 ? (int64_t)y : ((int64_t)(y << (64 - w))) >> (64 - w);
        uint64_t ax = sx < 0 ? 0 - (uint64_t)sx : (uint64_t)sx, ay = sy < 0 ? 0 - (uint64_t)sy : (uint64_t)sy;
        uint64_t q = ax / ay; if ((sx < 0) != (sy < 0)) q = 0 - q;
        uint64_t r = (uint64_t)sx - q * (uint64_t)sy;
        return (resto ? r : q) & m;
    }}
    static inline void sposta_shl(uint64_t* d, const uint64_t* s, int n, int w, uint64_t k) {{
        for (int i = 0; i < n; ++i) d[i] = 0;
        if (k >= (uint64_t)w) return;
        int q = k / 64, r = k % 64;
        for (int i = n - 1; i >= q; --i) {{ d[i] = s[i - q] << r; if (r && i - q - 1 >= 0) d[i] |= s[i - q - 1] >> (64 - r); }}
        if (w % 64) d[n - 1] &= (1ULL << (w % 64)) - 1;
    }}
    static inline void sposta_shru(uint64_t* d, const uint64_t* s, int n, int w, uint64_t k) {{
        for (int i = 0; i < n; ++i) d[i] = 0;
        if (k >= (uint64_t)w) return;
        int q = k / 64, r = k % 64;
        for (int i = 0; i + q < n; ++i) {{ d[i] = s[i + q] >> r; if (r && i + q + 1 < n) d[i] |= s[i + q + 1] << (64 - r); }}
    }}

    explicit Lotti(int nb) : NB(nb), NC(nb * B), Tb((size_t)nb * NT), Rn((size_t)nb * {nrw}) {{
{mem_init}
        reset_stato();
    }}
    void reset_stato() {{
        for (int b = 0; b < NB; ++b) {{
            V* T = &Tb[(size_t)b * NT];
            for (int k = 0; k < NT; ++k) T[k] = BC(0);
{reg_init}
        }}
    }}
    // valore di una corsia (parola k)
    uint64_t leggi(int off, int c, int k = 0) const {{ return Tb[(size_t)(c / B) * NT + off + k][c % B]; }}
    void scrivi(int off, int c, uint64_t v, int k = 0) {{ Tb[(size_t)(c / B) * NT + off + k][c % B] = v; }}

    void eval(int blocco) {{
        V* T = &Tb[(size_t)blocco * NT];
        const int base = blocco * B;
        (void)base;
{corpo}
    }}
    void fronte(int blocco) {{
        V* T = &Tb[(size_t)blocco * NT];
        V* R = &Rn[(size_t)blocco * {nrw}];
        const int base = blocco * B;
        (void)base; (void)R;
{fronte}
    }}
}};
'''


_SCALARE = re.compile(r'\(V\)(?:\((0x[0-9a-f]+ULL|[0-9]+ULL)\)|(0x[0-9a-f]+ULL|[0-9]+ULL|[0-9]+))')


def _bc(riga):
    """(V)numero -> BC(numero): le estensioni vettoriali non convertono uno scalare in vettore con il cast"""
    return _SCALARE.sub(lambda m: f'BC({m.group(1) or m.group(2)})', riga)


def genera_file(f, sorgente):
    g = Generatore(f)
    corpo = g.genera()
    # memorie: M<id>[ (indirizzo * parole + k) * NC + corsia ]
    mem_decl, mem_init = [], []
    for mid, md in f.mems.items():
        nwm = nparole(md['larghezza'])
        mem_decl.append(f'    std::vector<uint64_t> M{mid};   // {md["nome"]}: {md["profondita"]} x {md["larghezza"]} bit')
        mem_init.append(f'        M{mid}.assign((size_t){md["profondita"]} * {nwm} * NC, 0);')
    reg_init = []
    for i, d in f.regs.items():
        for k in range(nparole(d['larghezza'])):
            v = (d['init'] >> (64 * k)) & ((1 << 64) - 1)
            if v:
                reg_init.append(f'            T[{g.off[i] + k}] = (V)0x{v:x}ULL;')
    # fronte: prima si copiano tutti i valori futuri (un registro può essere il valore futuro di un altro), poi le memorie
    fr, nrw = [], 0
    for i, d in f.regs.items():
        for k in range(nparole(d['larghezza'])):
            fr.append(f'        R[{nrw}] = T[{g.off[d["next"]] + k}];')
            nrw += 1
    j = 0
    for i, d in f.regs.items():
        for k in range(nparole(d['larghezza'])):
            fr.append(f'        T[{g.off[i] + k}] = R[{j}];')
            j += 1
    # scritture delle memorie: valori di en/indirizzo/dato calcolati in eval (sono nodi o stato già letti); l'ordine
    # del file conta (l'ultima vince). Gli indirizzi e i dati restano validi perché i nodi non cambiano nel fronte, ma
    # i registri sì: se en/indirizzo/dato è un registro si usa il valore prima della copia (salvato qui sotto).
    regs = set(f.regs)
    scr = []
    for mid, md in f.mems.items():
        nwm = nparole(md['larghezza'])
        for en, ind, dato in md['scritture']:
            scr.append((mid, md, nwm, en, ind, dato))
    usa_reg = any(x in regs for _m, _d, _n, en, ind, dato in scr for x in (en, ind, dato))
    if usa_reg:
        raise SystemExit('scrittura di memoria con en/indirizzo/dato presi da un registro: non gestita nel prototipo')
    for mid, md, nwm, en, ind, dato in scr:
        alti = ' | '.join(f'{g.p(ind, k)}[l]' for k in range(1, nparole(f.larghezze[ind])))
        cond = f'{g.p(en)}[l] && a < {md["profondita"]}ULL' + (f' && ({alti}) == 0' if alti else '')
        fr.append(f'        for (int l = 0; l < B; ++l) {{ uint64_t a = {g.p(ind)}[l]; if ({cond}) {{')
        for k in range(nwm):
            fr.append(f'            M{mid}[(a * {nwm} + {k}) * NC + base + l] = {g.p(dato, k)}[l];')
        fr.append('        } }')
    corpo = [_bc(x) for x in corpo]
    fr = [_bc(x) for x in fr]
    reg_init = [_bc(x) for x in reg_init]
    testo = TESTA.format(sorgente=os.path.basename(sorgente), nt=g.nt, mem_decl='\n'.join(mem_decl),
                         mem_init='\n'.join(mem_init), reg_init='\n'.join(reg_init), corpo='\n'.join(corpo),
                         fronte='\n'.join(fr), nrw=max(nrw, 1))
    return testo, g


def offsets(f, g):
    """righe 'tipo nome offset parole' per il banco"""
    r = []
    for i, n, w in f.ingressi:
        r.append(f'in {n} {g.off[i]} {nparole(w)}')
    for n, v in f.uscite:
        r.append(f'out {n} {g.off[v]} {nparole(f.larghezze[v])}')
    for i, d in f.regs.items():
        r.append(f'reg {d["nome"]} {g.off[i]} {nparole(d["larghezza"])}')
    for mid, md in f.mems.items():
        r.append(f'mem {md["nome"]} {mid} {md["profondita"]} {nparole(md["larghezza"])}')
    return r


def main():
    sorgente, uscita = sys.argv[1], sys.argv[2]
    f = FNX.leggi_testo(open(sorgente).read())
    testo, g = genera_file(f, sorgente)
    open(uscita, 'w').write(testo)
    open(os.path.splitext(uscita)[0] + '.mappa', 'w').write('\n'.join(offsets(f, g)) + '\n')
    print(f'{sorgente}: {len(f.nodi)} operazioni, {g.nt} parole per corsia -> {uscita}')


if __name__ == '__main__':
    main()
