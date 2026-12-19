"""Luce giro 5, piano A (`docs/rtl-fpga/luce-giro5-ia/PIANO-tile-condiviso.md`): lotti con il codice dei tile uguali
scritto una volta sola e chiamato per ogni tile.

Usa da fuori, senza cambiarli: le operazioni del generatore del giro 4 (`GeneratorePezzi.op`, che a sua volta usa il
giro 3) e la testa del file del giro 3 (`G3.TESTA`). La classe `Lotti` generata ha la stessa interfaccia di oggi
(`Lotti(int)`, `NB`, `B`, `NT`, `scrivi`, `leggi`, `eval`, `fronte`), quindi `banco_lotti_rocket.cpp` e `fai.sh` del
giro 4 vanno così come sono.

Stato T di un blocco: [parte fuori: ingressi, registri, nodi][tile 0][tile 1]...; ogni tile ha la stessa disposizione:
[porte][registri][nodi]. Una porta è un valore di fuori letto dal tile (in un nodo, in un `next` o in una scrittura di
memoria); si copia nella regione del tile prima di ogni turno di tile e prima del fronte.
Turni: fuori 0, tile 1, fuori 2, tile 3, ...; ogni nodo nel primo turno possibile dopo i suoi argomenti, per i tile il
massimo fra le copie (punto fisso). Dentro un turno l'ordine del file. I turni di tile sono spezzati in pezzi di
`--pezzo` nodi (funzione `tile_J`, chiamata per ogni tile con la base del tile); quelli di fuori in pezzi `fuori_J`.
Memorie dei tile: un vettore per memoria del tile 0, con il tile nell'indice.
Fronte: scritture delle memorie (fuori, poi i tile), poi R = valori futuri di tutti, poi registri = R.

Uso: python3 -I genera_tile.py CHIP.fnx CHIP.ist.json CARTELLA [--pezzo 4000] [--espressione RE]
  -> CARTELLA/lotti.h, CARTELLA/*.cpp, CARTELLA/banco.cpp (copia del banco del giro 4), CARTELLA/modello.mappa
"""
import argparse
import json
import os
import re
import shutil
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
R0 = os.path.join(QUI, '..', '..')
LG = os.path.join(R0, 'luce-giro4', 'lotti_grandi')
sys.path[:0] = [QUI, LG, os.path.join(R0, 'luce-giro3', 'lotti'), os.path.join(R0, 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
import genera_lotti as G3  # noqa: E402
import genera_lotti_pezzi as G4  # noqa: E402
import tile_comuni as TC  # noqa: E402

npar = G3.nparole


class Gen(G4.GeneratorePezzi):
    """`p()` secondo la parte che si sta scrivendo: fuori (offset assoluti) o tile (offset relativi a Tt, dal tile 0)"""

    def __init__(self, f, off, rel, porta):
        G3.Generatore.__init__(self, f)
        self.qui = set()
        self.off, self.rel, self.porta = off, rel, porta
        self.modo = 'fuori'

    def p(self, i, k=0):
        if self.locali and i in self.qui:
            return f'v{i}_{k}'
        if self.modo == 'fuori':
            return f'T[{self.off[i] + k}]'
        if i in self.rel:
            return f'Tt[{self.rel[i] + k}]'
        return f'Tt[{self.porta[i] + k}]'


def turni(f, d):
    """turno di ogni nodo (fuori pari, tile dispari); per i tile lo stesso turno in tutte le copie"""
    t0 = d.tile[0]['nodi']
    copie = {}       # id -> posizione k nel tile
    for t in range(d.nt):
        for k, i in enumerate(d.tile[t]['nodi']):
            copie[i] = k
    tk = [1] * len(t0)               # turno del nodo k dei tile (dispari)
    tf = {i: 0 for i in f.nodi if i not in copie}   # turno dei nodi di fuori (pari)
    giri = 0
    while True:
        giri += 1
        cambio = False
        for i, (nome, _w, args, _int) in f.nodi.items():
            pronto = -1
            for j, x in enumerate(args):
                if nome == 'memr' and j == 0:
                    continue
                if x in f.nodi:
                    pronto = max(pronto, tk[copie[x]] if x in copie else tf[x])
            if i in copie:
                k = copie[i]
                nuovo = max(1, pronto if pronto % 2 == 1 else pronto + 1)
                if nuovo > tk[k]:
                    tk[k], cambio = nuovo, True
            else:
                nuovo = max(0, pronto if pronto % 2 == 0 else pronto + 1)
                if nuovo > tf[i]:
                    tf[i], cambio = nuovo, True
        if not cambio:
            break
        if giri > 50:
            raise SystemExit('turni: il punto fisso non si ferma')
    return tk, tf, copie, giri


def genera(f, d, cartella, pezzo):
    os.makedirs(cartella, exist_ok=True)
    nt_tile = d.nt
    t0 = d.tile[0]
    tk, tf, copie, giri = turni(f, d)
    # ---------- porte: valori di fuori letti dal tile (nodi, next, scritture) ----------
    usi = []          # (descrittore, valore nel tile t) per t, per trovare le porte e controllare la coerenza
    for k, i in enumerate(t0['nodi']):
        nome, _w, args, _int = f.nodi[i]
        for j, x in enumerate(args):
            if not (nome == 'memr' and j == 0):
                usi.append((('n', k, j), lambda t, k=k, j=j: f.nodi[d.tile[t]['nodi'][k]][2][j]))
    for k, i in enumerate(t0['regs']):
        usi.append((('r', k), lambda t, k=k: f.regs[d.tile[t]['regs'][k]]['next']))
    for k, mid in enumerate(t0['mems']):
        for s, scr in enumerate(f.mems[mid]['scritture']):
            for j in range(3):
                usi.append((('m', k, s, j), lambda t, k=k, s=s, j=j: f.mems[d.tile[t]['mems'][k]]['scritture'][s][j]))
    porte = {}        # valore di fuori nel tile 0 -> numero di porta
    sorgenti = []     # per porta: [valore nel tile t per t]
    for _desc, val in usi:
        x0 = val(0)
        if d.dove.get(x0, (None,))[0] == 0:
            continue
        if d.dove.get(x0) is not None:
            raise SystemExit(f'il tile 0 legge un valore di un altro tile: {x0}')
        vt = [val(t) for t in range(nt_tile)]
        for t, x in enumerate(vt):
            if d.dove.get(x) is not None:
                raise SystemExit(f'il tile {t} legge un valore di un tile: {x}')
        if x0 in porte:
            if sorgenti[porte[x0]] != vt:
                raise SystemExit(f'porta {x0}: valori diversi da tile a tile per usi diversi')
            continue
        porte[x0] = len(sorgenti)
        sorgenti.append(vt)
    # ---------- disposizione ----------
    off = {}
    n = 0
    fuori_regs = [i for i in f.regs if i not in d.dove]
    fuori_nodi = [i for i in f.nodi if i not in d.dove]
    for i in [i for i, _n, _w in f.ingressi] + fuori_regs + fuori_nodi:
        off[i] = n
        n += npar(f.larghezze[i])
    base0 = n
    rel, porta = {}, {}      # id del tile 0 -> offset relativo; valore di fuori del tile 0 -> offset della porta
    m = 0
    porta_k = []
    for x0, j in sorted(porte.items(), key=lambda z: z[1]):
        porta[x0] = m
        porta_k.append(m)
        m += npar(f.larghezze[x0])
    for i in t0['regs'] + t0['nodi']:
        rel[i] = m
        m += npar(f.larghezze[i])
    S = m
    basi = [base0 + t * S for t in range(nt_tile)]
    for t in range(nt_tile):
        for k, i in enumerate(d.tile[t]['regs']):
            off[i] = basi[t] + rel[t0['regs'][k]]
        for k, i in enumerate(d.tile[t]['nodi']):
            off[i] = basi[t] + rel[t0['nodi'][k]]
    NT = base0 + nt_tile * S
    g = Gen(f, off, rel, porta)
    g.nt = NT
    tile0_mem = set(t0['mems'])
    mem_tile_k = {mid: k for k, mid in enumerate(t0['mems'])}
    rx_mem = re.compile(r'\bM(\d+)\[')

    def mem_tile(riga):
        """nel codice del tile: M<mid>[x] -> M<mid>[tile * dimensione + x]"""
        def sost(mo):
            mid = int(mo.group(1))
            if mid not in tile0_mem:
                raise SystemExit(f'il codice di un tile usa una memoria di fuori: M{mid}')
            md = f.mems[mid]
            return f'M{mid}[(size_t)tt * {md["profondita"] * npar(md["larghezza"])} * NC + '
        return rx_mem.sub(sost, riga)

    # pezzi dei turni
    ordine_fuori = {}
    for i in fuori_nodi:
        ordine_fuori.setdefault(tf[i], []).append(i)
    ordine_tile = {}
    for k, i in enumerate(t0['nodi']):
        ordine_tile.setdefault(tk[k], []).append(i)
    tutti_turni = sorted(set(ordine_fuori) | set(ordine_tile))
    pezzi = []        # (tipo, turno, [id]) ; per i tile gli id sono del tile 0
    for s in tutti_turni:
        lista = ordine_fuori.get(s, []) if s % 2 == 0 else ordine_tile.get(s, [])
        for a in range(0, len(lista), pezzo):
            pezzi.append(('fuori' if s % 2 == 0 else 'tile', s, lista[a:a + pezzo]))
    pos = {}          # id (fuori o tile 0) -> numero del pezzo
    for j, (_tipo, _s, ids) in enumerate(pezzi):
        for i in ids:
            pos[i] = j

    def chiave(x):
        """il valore come lo vede il codice: per un nodo di un tile t, il nodo corrispondente del tile 0"""
        dd = d.dove.get(x)
        if dd is None:
            return x
        return t0['nodi'][dd[2]] if dd[1] == 'n' else t0['regs'][dd[2]]

    salva = set()
    for i, (nome, _w, args, _int) in f.nodi.items():
        pi = pos[chiave(i)]
        for j, x in enumerate(args):
            if nome == 'memr' and j == 0:
                continue
            if x in f.nodi and pos[chiave(x)] != pi:
                salva.add(chiave(x))
    for _n, v in f.uscite:
        salva.add(chiave(v))
    for r in f.regs.values():
        salva.add(chiave(r['next']))
    for md in f.mems.values():
        for s in md['scritture']:
            salva |= {chiave(x) for x in s}
    for vt in sorgenti:                 # sorgenti delle porte (valori di fuori)
        salva |= set(vt)
    salva = {x for x in salva if x in f.nodi}

    file_cpp = []
    decl, chiamate = [], []
    for j, (tipo, s, ids) in enumerate(pezzi):
        g.modo = tipo
        g.righe, g.qui, g.locali = [], set(ids), True
        for i in ids:
            nome, w, args, interi = f.nodi[i]
            g.emetti('V ' + ', '.join(f'v{i}_{k}' for k in range(npar(w))) + ';')
            g.op(i, nome, w, args, interi)
        for i in ids:
            if i in salva:
                for k in range(npar(f.larghezze[i])):
                    g.emetti(f'{"T" if tipo == "fuori" else "Tt"}[{(off if tipo == "fuori" else rel)[i] + k}] = v{i}_{k};')
        g.locali = False
        righe = [G3._bc(x) for x in g.righe]
        if tipo == 'tile':
            righe = [mem_tile(x) for x in righe]
            firma = f'void Lotti::tile_{j}(V* Tt, int tt, int base)'
            decl.append(f'    void tile_{j}(V* Tt, int tt, int base);')
        else:
            firma = f'void Lotti::fuori_{j}(V* T, int base)'
            decl.append(f'    void fuori_{j}(V* T, int base);')
        nome_file = f'{tipo}_{j}.cpp'
        with open(os.path.join(cartella, nome_file), 'w') as o:
            o.write(f'#include "lotti.h"\n{firma} {{\n    (void)base;' + (' (void)tt;' if tipo == 'tile' else '')
                    + '\n' + '\n'.join(righe) + '\n}\n')
        file_cpp.append(nome_file)
        chiamate.append((tipo, s, j))

    # copia delle porte (per ogni tile, ogni porta)
    copia_porte = []
    for t in range(nt_tile):
        for x0, pj in porte.items():
            x = sorgenti[pj][t]
            for k in range(npar(f.larghezze[x0])):
                copia_porte.append(f'        T[{basi[t] + porta[x0] + k}] = T[{off[x] + k}];')
    for x0, pj in porte.items():
        for t in range(nt_tile):
            x = sorgenti[pj][t]
            if f.larghezze[x] != f.larghezze[x0]:
                raise SystemExit('porta con larghezze diverse')
    with open(os.path.join(cartella, 'porte.cpp'), 'w') as o:
        o.write('#include "lotti.h"\nvoid Lotti::porte(V* T) {\n' + '\n'.join(copia_porte) + '\n}\n')
    file_cpp.append('porte.cpp')

    # corpo di eval
    corpo = []
    turno_prec = None
    for tipo, s, j in chiamate:
        if tipo == 'tile' and turno_prec != s:
            corpo.append('        porte(T);')
        turno_prec = s
        if tipo == 'fuori':
            corpo.append(f'        fuori_{j}(T, base);')
        else:
            corpo.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) tile_{j}(T + {base0} + (size_t)tt * {S}, tt, base);')
    corpo.append('        porte(T);')

    # ---------- fronte ----------
    # R: [fuori][tile 0][tile 1]...
    nr_fuori = sum(npar(f.regs[i]['larghezza']) for i in fuori_regs)
    nr_tile = sum(npar(f.regs[i]['larghezza']) for i in t0['regs'])
    NR = nr_fuori + nt_tile * nr_tile

    def scritture(mids, modo):
        g.modo = modo
        out = []
        for mid in mids:
            md = f.mems[mid]
            nwm = npar(md['larghezza'])
            for en, ind, dato in md['scritture']:
                alti = ' | '.join(f'{g.p(ind, k)}[l]' for k in range(1, npar(f.larghezze[ind])))
                cond = f'{g.p(en)}[l] && a < {md["profondita"]}ULL' + (f' && ({alti}) == 0' if alti else '')
                blocco = [f'        for (int l = 0; l < B; ++l) {{ uint64_t a = {g.p(ind)}[l]; if ({cond}) {{']
                for k in range(nwm):
                    blocco.append(f'            M{mid}[(a * {nwm} + {k}) * NC + base + l] = {g.p(dato, k)}[l];')
                blocco.append('        } }')
                blocco = [G3._bc(x) for x in blocco]
                if modo == 'tile':
                    blocco = [mem_tile(x) for x in blocco]
                out.append('\n'.join(blocco))   # una scrittura intera per elemento: il fronte si spezza solo fra scritture
        return out

    def copia_r(regs, modo):
        g.modo = modo
        a, b, j = [], [], 0
        T = 'T' if modo == 'fuori' else 'Tt'
        for i in regs:
            r = f.regs[i]
            for k in range(npar(r['larghezza'])):
                a.append(f'        R[{j}] = {g.p(r["next"], k)};')
                b.append(f'        {T}[{(off if modo == "fuori" else rel)[i] + k}] = R[{j}];')
                j += 1
        return a, b

    fa, fb = copia_r(fuori_regs, 'fuori')
    ta, tb = copia_r(t0['regs'], 'tile')
    fronte_file = []

    def scrivi_fronte(nome, firma, righe, tile):
        parti = [righe[x:x + 20000] for x in range(0, len(righe), 20000)] or [[]]
        nomi = []
        for q, pz in enumerate(parti):
            fn = f'{nome}_{q}'
            with open(os.path.join(cartella, fn + '.cpp'), 'w') as o:
                o.write(f'#include "lotti.h"\nvoid Lotti::{fn}({firma}) {{\n    (void)base; (void)R;'
                        + (' (void)tt; (void)Tt;' if tile else ' (void)T;') + '\n' + '\n'.join(pz) + '\n}\n')
            file_cpp.append(fn + '.cpp')
            decl.append(f'    void {fn}({firma});')
            nomi.append(fn)
        return nomi
    sf = scrivi_fronte('fr_memf', 'V* T, V* R, int base', scritture([m for m in f.mems if m not in d.mem_dove], 'fuori'), False)
    st = scrivi_fronte('fr_memt', 'V* Tt, V* R, int tt, int base', scritture(t0['mems'], 'tile'), True)
    ra = scrivi_fronte('fr_rf', 'V* T, V* R, int base', fa, False)
    rta = scrivi_fronte('fr_rt', 'V* Tt, V* R, int tt, int base', ta, True)
    rb = scrivi_fronte('fr_tf', 'V* T, V* R, int base', fb, False)
    rtb = scrivi_fronte('fr_tt', 'V* Tt, V* R, int tt, int base', tb, True)
    fr = []
    tile_arg = f'T + {base0} + (size_t)tt * {S}'
    r_tile = f'R + {nr_fuori} + (size_t)tt * {nr_tile}'
    for x in sf:
        fr.append(f'        {x}(T, R, base);')
    for x in st:
        fr.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) {x}({tile_arg}, {r_tile}, tt, base);')
    for x in ra:
        fr.append(f'        {x}(T, R, base);')
    for x in rta:
        fr.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) {x}({tile_arg}, {r_tile}, tt, base);')
    for x in rb:
        fr.append(f'        {x}(T, R, base);')
    for x in rtb:
        fr.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) {x}({tile_arg}, {r_tile}, tt, base);')

    # ---------- testa ----------
    mem_decl, mem_init = [], []
    for mid, md in f.mems.items():
        if mid in d.mem_dove and mid not in tile0_mem:
            continue
        nwm = npar(md['larghezza'])
        volte = nt_tile if mid in tile0_mem else 1
        mem_decl.append(f'    std::vector<uint64_t> M{mid};   // {md["nome"]}: {md["profondita"]} x {md["larghezza"]} bit'
                        + (f', {volte} tile' if volte > 1 else ''))
        mem_init.append(f'        M{mid}.assign((size_t){volte} * {md["profondita"]} * {nwm} * NC, 0);')
    reg_init = []
    for i, r in f.regs.items():
        for k in range(npar(r['larghezza'])):
            v = (r['init'] >> (64 * k)) & ((1 << 64) - 1)
            if v:
                reg_init.append(G3._bc(f'            T[{off[i] + k}] = (V)0x{v:x}ULL;'))
    testo = G3.TESTA.format(sorgente=os.path.basename(f.nome if hasattr(f, 'nome') else 'chip'), nt=NT,
                            mem_decl='\n'.join(mem_decl), mem_init='\n'.join(mem_init), reg_init='\n'.join(reg_init),
                            corpo='', fronte='', nrw=max(NR, 1))
    testo = testo.replace('// Generato da luce-giro3/lotti/genera_lotti.py', '// Generato da luce-giro5-ia/tile/genera_tile.py '
                          '(testa del giro 3)')
    mo = re.search(r'    void eval\(int blocco\) \{\n.*?\n    \}\n    void fronte\(int blocco\) \{\n.*?\n    \}\n\};\n', testo, re.S)
    nuovo = ('\n'.join(decl) + '\n    void porte(V* T);\n'
             '    void eval(int blocco) {\n        V* T = &Tb[(size_t)blocco * NT];\n        const int base = blocco * B;\n'
             + '\n'.join(corpo) + '\n    }\n'
             '    void fronte(int blocco) {\n        V* T = &Tb[(size_t)blocco * NT];\n'
             f'        V* R = &Rn[(size_t)blocco * {max(NR, 1)}];\n        const int base = blocco * B;\n'
             + '\n'.join(fr) + '\n    }\n};\n')
    testo = testo[:mo.start()] + nuovo + testo[mo.end():]
    with open(os.path.join(cartella, 'lotti.h'), 'w') as o:
        o.write(testo)
    with open(os.path.join(cartella, 'modello.mappa'), 'w') as o:
        o.write('\n'.join(G3.offsets(f, g)) + '\n')
    shutil.copy(os.path.join(LG, 'banco_lotti_rocket.cpp'), os.path.join(cartella, 'banco.cpp'))
    n_tile_turni = sorted(set(tk))
    info = {
        'tile': nt_tile, 'nodi_per_tile': len(t0['nodi']), 'nodi_fuori': len(fuori_nodi),
        'turni_tile': {s: len(ordine_tile[s]) for s in n_tile_turni},
        'turni_fuori': {s: len(ordine_fuori[s]) for s in sorted(ordine_fuori)},
        'giri_punto_fisso': giri, 'porte': len(porte), 'parole_porte': S - sum(npar(f.larghezze[i]) for i in t0['regs'] + t0['nodi']),
        'NT': NT, 'NT_tile': S, 'R': NR, 'pezzi': {'fuori': sum(1 for p in pezzi if p[0] == 'fuori'),
                                                    'tile': sum(1 for p in pezzi if p[0] == 'tile')},
    }
    with open(os.path.join(cartella, 'info.json'), 'w') as o:
        json.dump(info, o, indent=1)
    return info


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('ist')
    a.add_argument('cartella')
    a.add_argument('--pezzo', type=int, default=4000)
    a.add_argument('--espressione', default=TC.ESPRESSIONE)
    x = a.parse_args()
    f = FNX.leggi_testo(open(x.fnx).read())
    d = TC.Divisione(f, json.load(open(x.ist)), x.espressione)
    # le copie devono essere uguali; la sola differenza ammessa è un argomento che in tutte e due le copie è una
    # costante di fuori con valore diverso (il numero dell'hart): quei valori passano dalle porte
    for z in d.controlla():
        if z[1] != 'nodo' or len(z[3][2]) != len(z[4][2]) or z[3][:2] != z[4][:2] or z[3][3] != z[4][3] or any(
                u != v and not (u[0] == 'const' and v[0] == 'const' and u[1] == v[1]) for u, v in zip(z[3][2], z[4][2])):
            raise SystemExit(f'tile non uguali: {z}')
    print(json.dumps(genera(f, d, x.cartella, x.pezzo)))


if __name__ == '__main__':
    main()
