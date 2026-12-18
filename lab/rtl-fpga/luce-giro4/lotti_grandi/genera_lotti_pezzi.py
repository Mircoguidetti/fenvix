"""Luce giro 4, idea 1 sui chip grandi: il generatore dei lotti del giro 3 (`luce-giro3/lotti/genera_lotti.py`,
usato da fuori, non cambiato) con eval spezzato in pezzi, per chip da centinaia di migliaia di operazioni.

Differenza dal giro 3: i nodi sono divisi in pezzi di `--pezzo` nodi nell'ordine del file (che è topologico: ogni nodo
usa solo valori già definiti, `fnx.py`). Dentro un pezzo i nodi sono variabili locali come nel giro 3; un nodo letto
da un pezzo successivo, o che serve dopo eval (uscite, valori futuri, scritture di memoria), si salva in T alla fine
del suo pezzo. Ogni pezzo è una funzione `eval_J` in un file .cpp suo (si compilano in parallelo); `eval` le chiama in
ordine. Il fronte è quello del giro 3 con le scritture delle memorie messe prima della copia dei registri, spezzato in
funzioni da circa 20.000 righe. Le operazioni sono quelle del giro 3, più le operazioni larghe (65-127 bit) e lo
shrs oltre 127 bit; prove contro l'interprete: `prova_larghe.py` (operazioni larghe, anche con eval in pezzi piccoli e
poche uscite) e `prova_giro3_con_pezzi.py` (le prove casuali del giro 3 con questo generatore).

Uso: python3 -I genera_lotti_pezzi.py CHIP.fnx CARTELLA [--pezzo 4000]
  -> CARTELLA/lotti.h, CARTELLA/pezzo_J.cpp, CARTELLA/fronte_J.cpp, CARTELLA/modello.mappa
"""
import argparse
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', '..', 'luce-giro3', 'lotti'), os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
import genera_lotti as G3  # noqa: E402

_G3_GENERA_FILE = G3.genera_file


class GeneratorePezzi(G3.Generatore):
    def __init__(self, f):
        super().__init__(f)
        self.qui = set()

    def p(self, i, k=0):
        if self.locali and i in self.qui:
            return f'v{i}_{k}'
        return f'T[{self.off[i] + k}]'

    LARGHE = {'mul': '*', 'add': '+', 'sub': '-', 'divu': None, 'divs': None, 'modu': None, 'mods': None,
              'shrs': None, 'ult': '<', 'ule': '<=', 'ugt': '>', 'uge': '>=', 'slt': '<', 'sle': '<=', 'sgt': '>',
              'sge': '>='}

    DEL_GIRO3 = {'add', 'sub', 'ult', 'ule', 'ugt', 'uge'}    # larghe già fatte dal giro 3: restano sue

    def op(self, i, nome, w, args, interi):
        """Aggiunta al giro 3: le operazioni aritmetiche, i confronti e `shrs` con valori fra 65 e 127 bit (Rocket:
        moltiplicatore 64 x 64 con segno esteso a 66 bit, spostamento con segno a 65 bit), corsia per corsia con
        __int128, con la semantica di `fase1/fnxir/ops.py`. Il resto va al giro 3 senza cambi."""
        ws = [self.f.larghezze[a] for a in args] if nome != 'memr' else []
        largo = w > 64 or any(x > 64 for x in ws)
        oltre = w >= 128 or any(x >= 128 for x in ws)
        if nome == 'shrs' and oltre:
            return self._shrs_lungo(i, w, args, ws)
        if not largo or nome not in self.LARGHE or oltre or nome in self.DEL_GIRO3:
            return super().op(i, nome, w, args, interi)   # oltre 127 bit: come il giro 3 (gestisce o rifiuta)

        def val(x, wx):
            if wx <= 64:
                return f'(U)({self.p(x)}[l])'
            return f'(((U){self.p(x, 1)}[l] << 64) | (U){self.p(x)}[l])'

        def sx(e, wx):
            return f'(((S)(({e}) << {128 - wx})) >> {128 - wx})'
        A, Bv = val(args[0], ws[0]), val(args[1], ws[1])
        m = f'(((U)1 << {w}) - 1)'
        o = self.LARGHE[nome]
        if nome in ('mul', 'add', 'sub'):
            e = f'(({A}) {o} ({Bv})) & {m}'
        elif nome in ('ult', 'ule', 'ugt', 'uge'):
            e = f'(U)(({A}) {o} ({Bv}))'
        elif nome in ('slt', 'sle', 'sgt', 'sge'):
            e = f'(U)({sx(A, ws[0])} {o} {sx(B_ := Bv, ws[1])})'
        elif nome == 'shrs':
            e = (f'(({Bv}) >= (U){w} ? ({sx(A, w)} < 0 ? {m} : (U)0) : ((U)({sx(A, w)} >> (int)({Bv})) & {m}))')
        else:
            resto = nome.startswith('mod')
            if nome in ('divu', 'modu'):
                e = f'(({Bv}) == 0 ? (U)0 : ((({A}) {"%" if resto else "/"} ({Bv})) & {m}))'
            else:
                xs, ys = sx(A, w), sx(Bv, w)
                self.emetti(f'for (int l = 0; l < B; ++l) {{ typedef unsigned __int128 U; typedef __int128 S;')
                self.emetti(f'  S x_ = {xs}, y_ = {ys}; U r_ = 0;')
                self.emetti('  if (y_ != 0) { U ax = x_ < 0 ? (U)0 - (U)x_ : (U)x_, ay = y_ < 0 ? (U)0 - (U)y_ : (U)y_;')
                self.emetti('    S q_ = (S)(ax / ay); if ((x_ < 0) != (y_ < 0)) q_ = -q_;')
                self.emetti(f'    r_ = (U)({"x_ - q_ * y_" if resto else "q_"}) & {m}; }}')
                self._scrivi(i, w)
                return
        self.emetti(f'for (int l = 0; l < B; ++l) {{ typedef unsigned __int128 U; typedef __int128 S; U r_ = {e};')
        self._scrivi(i, w)

    def _shrs_lungo(self, i, w, args, ws):
        """shrs oltre 127 bit: con il segno a 1, sra(x, n) = NOT shru(NOT x, n) sulla larghezza w (n >= w dà tutti 1,
        come ops.py: con_segno(x) >> min(n, w)); con il segno a 0 è shru. Usa sposta_shru del giro 3."""
        n_a, nsh = G3.nparole(w), G3.nparole(ws[1])
        alti = ' | '.join(f'{self.p(args[1], k)}[l]' for k in range(1, nsh))
        r = (w - 1) % 64
        self.emetti(f'for (int l = 0; l < B; ++l) {{ uint64_t s = {self.p(args[1])}[l];'
                    + (f' if ({alti}) s = ~0ULL;' if alti else ''))
        self.emetti(f'  uint64_t src[{n_a}], dst[{n_a}]; int neg = ({self.p(args[0], n_a - 1)}[l] >> {r}) & 1;')
        for k in range(n_a):
            self.emetti(f'  src[{k}] = neg ? ~{self.p(args[0], k)}[l] : {self.p(args[0], k)}[l];')
        if w % 64:
            self.emetti(f'  src[{n_a - 1}] &= 0x{(1 << (w % 64)) - 1:x}ULL;')
        self.emetti(f'  sposta_shru(dst, src, {n_a}, {w}, s);')
        for k in range(n_a):
            self.emetti(f'  {self.p(i, k)}[l] = neg ? ~dst[{k}] : dst[{k}];')
        if w % 64:
            self.emetti(f'  {self.p(i, n_a - 1)}[l] &= 0x{(1 << (w % 64)) - 1:x}ULL;')
        self.emetti('}')

    def _scrivi(self, i, w):
        self.emetti(f'  {self.p(i, 0)}[l] = (uint64_t)r_;' + (f' {self.p(i, 1)}[l] = (uint64_t)(r_ >> 64);'
                                                              if w > 64 else '') + ' }')

    PEZZO_PROVA = None      # per le prove: eval in pezzi di questa misura, ognuno in un blocco { } suo

    def genera(self):
        """eval per genera_file del giro 3 e per le prove: stessa strada dei pezzi. Con PEZZO_PROVA i pezzi stanno in
        blocchi { } separati, così un valore letto da un altro pezzo deve passare da T come nei file dei pezzi."""
        if not self.PEZZO_PROVA:
            return self.pezzi(len(self.f.nodi) + 1)[0]
        out = []
        for corpo in self.pezzi(self.PEZZO_PROVA):
            out += ['{'] + corpo + ['}']
        return out

    def _scritture(self):
        """le scritture delle memorie; durante genera_file sono tolte da f.mems e messe da parte in f._scritture_vere"""
        vere = getattr(self.f, '_scritture_vere', None)
        return vere if vere is not None else {mid: md['scritture'] for mid, md in self.f.mems.items()}

    def pezzi(self, n):
        f = self.f
        ordine = list(f.nodi)
        pos = {i: j // n for j, i in enumerate(ordine)}
        dopo = {v for _n, v in f.uscite} | {d['next'] for d in f.regs.values()}
        for scritture in self._scritture().values():
            for en, ind, dato in scritture:
                dopo |= {en, ind, dato}
        letto_fuori = set()
        for i, (_nome, _w, args, _interi) in f.nodi.items():
            for a in args:
                if a in pos and pos[a] != pos[i]:
                    letto_fuori.add(a)
        salva = dopo | letto_fuori
        out = []
        for j in range(0, len(ordine), n):
            blocco = ordine[j:j + n]
            self.righe, self.qui, self.locali = [], set(blocco), True
            for i in blocco:
                nome, w, args, interi = f.nodi[i]
                self.emetti('V ' + ', '.join(f'v{i}_{k}' for k in range(G3.nparole(w))) + ';')
                self.op(i, nome, w, args, interi)
            for i in blocco:
                if i in salva:
                    for k in range(G3.nparole(f.larghezze[i])):
                        self.emetti(f'T[{self.off[i] + k}] = v{i}_{k};')
            self.locali = False
            out.append([G3._bc(x) for x in self.righe])
        return out


def genera_file(f, sorgente):
    """Come `G3.genera_file`, con una differenza: nel fronte le scritture delle memorie vengono PRIMA della copia dei
    registri, così en/indirizzo/dato possono essere anche registri (valore del ciclo, prima del fronte). Il giro 3 le
    metteva dopo e rifiutava quel caso (il Rocket a 64 core lo ha). Le scritture non toccano registri né nodi, quindi
    l'ordine fra scritture e copia non cambia altro; l'ordine fra le scritture resta quello del file."""
    # trucco: G3.genera_file rifiuta le scritture da registro; le togliamo, poi le rimettiamo noi davanti
    scritture = {mid: list(md['scritture']) for mid, md in f.mems.items()}
    for md in f.mems.values():
        md['scritture'] = []
    f._scritture_vere = scritture           # pezzi() salva in T anche en/indirizzo/dato delle scritture
    try:
        testo, g = _G3_GENERA_FILE(f, sorgente)
    finally:
        for mid, md in f.mems.items():
            md['scritture'] = scritture[mid]
        del f._scritture_vere
    fr = []
    for mid, md in f.mems.items():
        nwm = G3.nparole(md['larghezza'])
        for en, ind, dato in md['scritture']:
            alti = ' | '.join(f'{g.p(ind, k)}[l]' for k in range(1, G3.nparole(f.larghezze[ind])))
            cond = f'{g.p(en)}[l] && a < {md["profondita"]}ULL' + (f' && ({alti}) == 0' if alti else '')
            fr.append(f'        for (int l = 0; l < B; ++l) {{ uint64_t a = {g.p(ind)}[l]; if ({cond}) {{')
            for k in range(nwm):
                fr.append(f'            M{mid}[(a * {nwm} + {k}) * NC + base + l] = {g.p(dato, k)}[l];')
            fr.append('        } }')
    fr = [G3._bc(x) for x in fr]
    segno = '        (void)base; (void)R;\n'
    a = testo.index('    void fronte(int blocco) {')
    b = testo.index(segno, a) + len(segno)
    testo = testo[:b] + ('\n'.join(fr) + '\n' if fr else '') + testo[b:]
    return testo, g


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('cartella')
    a.add_argument('--pezzo', type=int, default=4000)
    x = a.parse_args()
    f = FNX.leggi_testo(open(x.fnx).read())
    os.makedirs(x.cartella, exist_ok=True)
    # testa e fronte dal generatore del giro 3 (stesso testo), poi eval e fronte spostati nei file dei pezzi
    G3.Generatore = GeneratorePezzi          # genera_file del giro 3 usa le stesse op (con il mul largo)
    testo, g3 = genera_file(f, x.fnx)
    g = GeneratorePezzi(f)
    assert g.off == g3.off and g.nt == g3.nt
    pezzi = g.pezzi(x.pezzo)
    m = re.search(r'    void eval\(int blocco\) \{\n.*?\n    \}\n    void fronte\(int blocco\) \{\n(.*?)\n    \}\n\};\n',
                  testo, re.S)
    corpo_fronte = m.group(1).split('\n')
    testa_fronte = [r for r in corpo_fronte[:4]]
    righe_fronte = corpo_fronte[4:]   # scritture delle memorie, poi copia dei registri
    # istruzioni intere (un ciclo `for` di una scrittura va da "for" a "} }"), poi pezzi da circa 20.000 righe
    istr, cur = [], []
    for r in righe_fronte:
        cur.append(r)
        if not r.startswith('        for') or cur[0].startswith('        for') and r.endswith('} }'):
            if not cur[0].startswith('        for') or r.endswith('} }'):
                istr.append(cur)
                cur = []
    assert not cur
    fr_pezzi, pz = [], []
    for st in istr:
        pz.extend(st)
        if len(pz) >= 20000:
            fr_pezzi.append(pz)
            pz = []
    fr_pezzi = (fr_pezzi + [pz]) if pz or not fr_pezzi else fr_pezzi
    decl = '\n'.join(f'    void eval_{j}(V* T, int base);' for j in range(len(pezzi)))
    decl += '\n' + '\n'.join(f'    void fronte_{j}(V* T, V* R, int base);' for j in range(len(fr_pezzi)))
    chiama = '\n'.join(f'        eval_{j}(T, base);' for j in range(len(pezzi)))
    chiama_f = '\n'.join(f'        fronte_{j}(T, R, base);' for j in range(len(fr_pezzi)))
    nuovo = (f'{decl}\n    void eval(int blocco) {{\n        V* T = &Tb[(size_t)blocco * NT];\n'
             f'        const int base = blocco * B;\n{chiama}\n    }}\n'
             f'    void fronte(int blocco) {{\n' + '\n'.join(testa_fronte) + f'\n{chiama_f}\n    }}\n}};\n')
    testo = testo[:m.start()] + nuovo + testo[m.end():]
    open(os.path.join(x.cartella, 'lotti.h'), 'w').write(testo)
    for j, righe in enumerate(pezzi):
        with open(os.path.join(x.cartella, f'pezzo_{j}.cpp'), 'w') as o:
            o.write(f'#include "lotti.h"\nvoid Lotti::eval_{j}(V* T, int base) {{\n    (void)base;\n'
                    + '\n'.join(righe) + '\n}\n')
    for j, righe in enumerate(fr_pezzi):
        with open(os.path.join(x.cartella, f'fronte_{j}.cpp'), 'w') as o:
            o.write(f'#include "lotti.h"\nvoid Lotti::fronte_{j}(V* T, V* R, int base) {{\n    (void)base; (void)R;\n'
                    + '\n'.join(righe) + '\n}\n')
    open(os.path.join(x.cartella, 'modello.mappa'), 'w').write('\n'.join(G3.offsets(f, g)) + '\n')
    print(f'nodi {len(f.nodi)}, pezzi {len(pezzi)}, fronte {len(fr_pezzi)}, NT {g.nt}')


if __name__ == '__main__':
    main()
