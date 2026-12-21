"""Luce giro 5, piano B (`docs/rtl-fpga/luce-giro5-ia/RISULTATO-16tile.md` §5 punto 2): lotti con il codice dei tile
scritto una volta (come `tile/genera_tile.py`) e lo stato in PAROLE STRETTE.

Differenze da `tile/genera_tile.py` (copiato qui e cambiato; l'originale non si tocca):
- Lo stato non è più un solo vettore T di parole da 64 bit per corsia, ma 4 vettori, uno per larghezza:
  T1 (1 byte per corsia: valori fino a 8 bit), T2 (fino a 16), T4 (fino a 32), T8 (8 byte: fino a 64 bit, e tutte le
  parole dei valori più larghi, una dopo l'altra come oggi).
- Nei vettori stanno SOLO le parole che servono fuori dalle variabili locali: ingressi, registri, nodi salvati (letti
  da un altro pezzo, uscite, valori futuri, operandi delle scritture, sorgenti delle porte), porte dei tile e le poche
  copie R. I nodi che restano nelle variabili locali non hanno più un posto in memoria ("compatte").
- I conti restano quelli del giro 3 e 4 (stesse funzioni `op`, usate da fuori), sempre su vettori da 64 bit nei
  registri della CPU: si converte solo quando si legge da T1/T2/T4 (`L1/L2/L4`, estensione con zeri) e quando si
  salva (`S1/S2/S4`, si tengono i byte bassi; il valore sta già nella sua larghezza perché le operazioni mascherano).
- Fronte: scritture delle memorie, poi registri = valori futuri DIRETTAMENTE (i nodi e gli ingressi non cambiano nel
  fronte); la copia R serve solo per i registri il cui valore futuro è un altro registro (prima si salvano in R, poi
  le copie dirette, poi i registri da R).
- `leggi`/`scrivi` e `modello.mappa` usano un offset codificato: (indice della larghezza << 28) | posizione. Il banco
  del giro 4 (`banco_lotti_rocket.cpp`) e `fai.sh` si usano così come sono.

Uso: python3 -I genera_strette.py CHIP.fnx CHIP.ist.json CARTELLA [--pezzo 4000] [--espressione RE]
  -> CARTELLA/lotti.h, CARTELLA/*.cpp, CARTELLA/banco.cpp (copia del banco del giro 4), CARTELLA/modello.mappa,
     CARTELLA/info.json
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
sys.path[:0] = [os.path.join(QUI, '..', 'tile'), LG, os.path.join(R0, 'luce-giro3', 'lotti'),
                os.path.join(R0, 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
import genera_lotti as G3  # noqa: E402
import genera_lotti_pezzi as G4  # noqa: E402
import genera_tile as GT  # noqa: E402
import tile_comuni as TC  # noqa: E402

npar = G3.nparole
CLASSI = (1, 2, 4, 8)
INDICE = {1: 0, 2: 1, 4: 2, 8: 3}
SPOSTA = 28                      # posizione massima in una larghezza: 2^28 parole


def classe(w):
    """byte per corsia di una parola di un valore largo w bit (oltre 64 bit: parole da 8 byte)"""
    return 1 if w <= 8 else 2 if w <= 16 else 4 if w <= 32 else 8


class Gen(G4.GeneratorePezzi):
    """`p()` dà il valore come vettore da 64 bit: variabile locale, oppure lettura (con conversione) da T1/T2/T4/T8
    della parte fuori (posizione assoluta) o del tile (posizione relativa a Tt, dal tile 0)"""

    def __init__(self, f, pos, rel, porta):
        G3.Generatore.__init__(self, f)
        self.qui = set()
        self.pos, self.rel, self.porta = pos, rel, porta
        self.modo = 'fuori'

    def posto(self, i):
        c = classe(self.f.larghezze[i])
        if self.modo == 'fuori':
            return c, self.pos[i], f'T{c}'
        if i in self.rel:
            return c, self.rel[i], f'Tt{c}'
        return c, self.porta[i], f'Tt{c}'

    def p(self, i, k=0):
        if self.locali and i in self.qui:
            return f'v{i}_{k}'
        c, q, a = self.posto(i)
        return f'{a}[{q + k}]' if c == 8 else f'L{c}({a}[{q}])'

    def cella(self, i, k=0):
        """la parola in memoria (per copie fra parole della stessa larghezza, senza conversione)"""
        _c, q, a = self.posto(i)
        return f'{a}[{q + k}]'

    def salva(self, i, k=0):
        c, q, a = self.posto(i)
        return f'{a}[{q + k}] = v{i}_{k};' if c == 8 else f'{a}[{q}] = S{c}(v{i}_{k});'


class Posti:
    """posti in T1/T2/T4/T8 (una zona: fuori, oppure la regione di un tile)"""

    def __init__(self):
        self.n = {c: 0 for c in CLASSI}

    def prendi(self, w):
        c = classe(w)
        q = self.n[c]
        self.n[c] += npar(w) if c == 8 else 1
        return q


def genera(f, d, cartella, pezzo):
    os.makedirs(cartella, exist_ok=True)
    # fai.sh compila tutti i .cpp della cartella, salta i .o già fatti in obj_B e collega tutti gli obj_B/*.o: file di
    # una generazione vecchia (sorgenti, oggetti o eseguibili) darebbero un eseguibile misto senza errori
    vecchi = [x for x in os.listdir(cartella) if (x.endswith('.cpp') and x != 'banco.cpp') or x.startswith('obj_')
              or x.startswith('lotti_')]
    if vecchi:
        raise SystemExit(f'la cartella {cartella} ha già file di una generazione vecchia ({", ".join(sorted(vecchi)[:5])}...): '
                         'usarne una vuota')
    nt_tile = d.nt
    t0 = d.tile[0]
    tk, tf, copie, giri = GT.turni(f, d)
    # ---------- porte: valori di fuori letti dal tile (nodi, next, scritture) — come genera_tile ----------
    usi = []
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
    porte, sorgenti = {}, []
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
    for x0, pj in porte.items():
        for t in range(nt_tile):
            if f.larghezze[sorgenti[pj][t]] != f.larghezze[x0]:
                raise SystemExit('porta con larghezze diverse')

    fuori_regs = [i for i in f.regs if i not in d.dove]
    fuori_nodi = [i for i in f.nodi if i not in d.dove]
    # ---------- pezzi dei turni (come genera_tile) ----------
    ordine_fuori, ordine_tile = {}, {}
    for i in fuori_nodi:
        ordine_fuori.setdefault(tf[i], []).append(i)
    for k, i in enumerate(t0['nodi']):
        ordine_tile.setdefault(tk[k], []).append(i)
    pezzi = []
    for s in sorted(set(ordine_fuori) | set(ordine_tile)):
        lista = ordine_fuori.get(s, []) if s % 2 == 0 else ordine_tile.get(s, [])
        for a in range(0, len(lista), pezzo):
            pezzi.append(('fuori' if s % 2 == 0 else 'tile', s, lista[a:a + pezzo]))
    pos_pezzo = {}
    for j, (_tipo, _s, ids) in enumerate(pezzi):
        for i in ids:
            pos_pezzo[i] = j

    def chiave(x):
        dd = d.dove.get(x)
        if dd is None:
            return x
        return t0['nodi'][dd[2]] if dd[1] == 'n' else t0['regs'][dd[2]]

    salva = set()
    for i, (nome, _w, args, _int) in f.nodi.items():
        pi = pos_pezzo[chiave(i)]
        for j, x in enumerate(args):
            if nome == 'memr' and j == 0:
                continue
            if x in f.nodi and pos_pezzo[chiave(x)] != pi:
                salva.add(chiave(x))
    for _n, v in f.uscite:
        salva.add(chiave(v))
    for r in f.regs.values():
        salva.add(chiave(r['next']))
    for md in f.mems.values():
        for s in md['scritture']:
            salva |= {chiave(x) for x in s}
    for vt in sorgenti:
        salva |= set(vt)
    salva = {x for x in salva if x in f.nodi}

    # ---------- disposizione compatta per larghezza ----------
    # registri che hanno per valore futuro un altro registro: serve una copia R (un posto in più, stessa larghezza)
    con_r = {i for i, r in f.regs.items() if r['next'] in f.regs}
    zf = Posti()
    pos = {}
    for i, _n, w in f.ingressi:
        pos[i] = zf.prendi(w)
    for i in fuori_regs:
        pos[i] = zf.prendi(f.larghezze[i])
    for _tipo, _s, ids in pezzi:
        if _tipo == 'fuori':
            for i in ids:
                if i in salva:
                    pos[i] = zf.prendi(f.larghezze[i])
    rpos = {}                                  # registro -> posto della sua copia R
    for i in fuori_regs:
        if i in con_r:
            rpos[i] = zf.prendi(f.larghezze[i])
    zt = Posti()
    rel, porta = {}, {}
    for x0, _j in sorted(porte.items(), key=lambda z: z[1]):
        porta[x0] = zt.prendi(f.larghezze[x0])
    for i in t0['regs']:
        rel[i] = zt.prendi(f.larghezze[i])
    for _tipo, _s, ids in pezzi:
        if _tipo == 'tile':
            for i in ids:
                if i in salva:
                    rel[i] = zt.prendi(f.larghezze[i])
    rrel = {}
    for i in t0['regs']:
        if i in con_r:
            rrel[i] = zt.prendi(f.larghezze[i])
    base0 = dict(zf.n)
    S = dict(zt.n)
    NT = {c: base0[c] + nt_tile * S[c] for c in CLASSI}
    for c in CLASSI:
        if NT[c] >= 1 << SPOSTA:
            raise SystemExit(f'troppe parole da {c} byte: {NT[c]}')

    def base(c, t):
        return base0[c] + t * S[c]
    # posizioni assolute dei valori dei tile (per i pezzi di fuori, le porte e la mappa)
    for t in range(nt_tile):
        for k, i in enumerate(d.tile[t]['regs']):
            pos[i] = base(classe(f.larghezze[i]), t) + rel[t0['regs'][k]]
        for k, i in enumerate(d.tile[t]['nodi']):
            if t0['nodi'][k] in rel:
                pos[i] = base(classe(f.larghezze[i]), t) + rel[t0['nodi'][k]]
    g = Gen(f, pos, rel, porta)

    tile0_mem = set(t0['mems'])
    rx_mem = re.compile(r'\bM(\d+)\[')

    def mem_tile(riga):
        def sost(mo):
            mid = int(mo.group(1))
            if mid not in tile0_mem:
                raise SystemExit(f'il codice di un tile usa una memoria di fuori: M{mid}')
            md = f.mems[mid]
            return f'M{mid}[(size_t)tt * {md["profondita"] * npar(md["larghezza"])} * NC + '
        return rx_mem.sub(sost, riga)

    ARG_F = 'V1* T1, V2* T2, V4* T4, V* T8'
    ARG_T = 'V1* Tt1, V2* Tt2, V4* Tt4, V* Tt8'
    PASSA_F = 'T1, T2, T4, T8'
    PASSA_T = ', '.join(f'T{c} + {base0[c]} + (size_t)tt * {S[c]}' for c in CLASSI)
    VOID_F = ' (void)T1; (void)T2; (void)T4; (void)T8;'
    VOID_T = ' (void)Tt1; (void)Tt2; (void)Tt4; (void)Tt8; (void)tt;'

    file_cpp, decl, chiamate = [], [], []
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
                    g.emetti(g.salva(i, k))
        g.locali = False
        righe = [G3._bc(x) for x in g.righe]
        if tipo == 'tile':
            righe = [mem_tile(x) for x in righe]
            firma = f'void Lotti::tile_{j}({ARG_T}, int tt, int base)'
            decl.append(f'    void tile_{j}({ARG_T}, int tt, int base);')
            vuoti = VOID_T
        else:
            firma = f'void Lotti::fuori_{j}({ARG_F}, int base)'
            decl.append(f'    void fuori_{j}({ARG_F}, int base);')
            vuoti = VOID_F
        nome_file = f'{tipo}_{j}.cpp'
        with open(os.path.join(cartella, nome_file), 'w') as o:
            o.write(f'#include "lotti.h"\n{firma} {{\n    (void)base;{vuoti}\n' + '\n'.join(righe) + '\n}\n')
        file_cpp.append(nome_file)
        chiamate.append((tipo, s, j))

    # copia delle porte (stessa larghezza: copia della parola, senza conversione)
    g.modo = 'fuori'
    copia_porte = []
    for t in range(nt_tile):
        for x0, pj in porte.items():
            x = sorgenti[pj][t]
            c = classe(f.larghezze[x0])
            for k in range(npar(f.larghezze[x0]) if c == 8 else 1):
                copia_porte.append(f'    T{c}[{base(c, t) + porta[x0] + k}] = {g.cella(x, k)};')
    with open(os.path.join(cartella, 'porte.cpp'), 'w') as o:
        o.write(f'#include "lotti.h"\nvoid Lotti::porte({ARG_F}) {{\n   {VOID_F}\n' + '\n'.join(copia_porte) + '\n}\n')
    file_cpp.append('porte.cpp')

    corpo = []
    turno_prec = None
    for tipo, s, j in chiamate:
        if tipo == 'tile' and turno_prec != s:
            corpo.append(f'        porte({PASSA_F});')
        turno_prec = s
        if tipo == 'fuori':
            corpo.append(f'        fuori_{j}({PASSA_F}, base);')
        else:
            corpo.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) tile_{j}({PASSA_T}, tt, base);')
    corpo.append(f'        porte({PASSA_F});')

    # ---------- fronte ----------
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
                out.append('\n'.join(blocco))
        return out

    def registri(regs, modo, rposti):
        """tre liste: R = registro letto come valore futuro; copie dirette; registro = R"""
        g.modo = modo
        Tn = 'T' if modo == 'fuori' else 'Tt'
        a, b, c3 = [], [], []
        for i in regs:
            r = f.regs[i]
            w = r['larghezza']
            c = classe(w)
            for k in range(npar(w) if c == 8 else 1):
                dst = g.cella(i, k)
                src = g.cella(r['next'], k)
                if i in con_r:
                    rr = f'{Tn}{c}[{rposti[i] + k}]'
                    a.append(f'        {rr} = {src};')
                    c3.append(f'        {dst} = {rr};')
                else:
                    b.append(f'        {dst} = {src};')
        return a, b, c3

    fa, fb, fc = registri(fuori_regs, 'fuori', rpos)
    ta, tb, tc = registri(t0['regs'], 'tile', rrel)

    def scrivi_fronte(nome, tile, righe):
        parti = [righe[x:x + 20000] for x in range(0, len(righe), 20000)] or [[]]
        nomi = []
        for q, pz in enumerate(parti):
            fn = f'{nome}_{q}'
            firma = f'{ARG_T}, int tt, int base' if tile else f'{ARG_F}, int base'
            with open(os.path.join(cartella, fn + '.cpp'), 'w') as o:
                o.write(f'#include "lotti.h"\nvoid Lotti::{fn}({firma}) {{\n    (void)base;'
                        + (VOID_T if tile else VOID_F) + '\n' + '\n'.join(pz) + '\n}\n')
            file_cpp.append(fn + '.cpp')
            decl.append(f'    void {fn}({firma});')
            nomi.append((fn, tile))
        return nomi
    sequenza = (scrivi_fronte('fr_memf', False, scritture([m for m in f.mems if m not in d.mem_dove], 'fuori'))
                + scrivi_fronte('fr_memt', True, scritture(t0['mems'], 'tile'))
                + scrivi_fronte('fr_raf', False, fa) + scrivi_fronte('fr_rat', True, ta)
                + scrivi_fronte('fr_dirf', False, fb) + scrivi_fronte('fr_dirt', True, tb)
                + scrivi_fronte('fr_rbf', False, fc) + scrivi_fronte('fr_rbt', True, tc))
    fr = []
    for fn, tile in sequenza:
        if tile:
            fr.append(f'        for (int tt = 0; tt < {nt_tile}; ++tt) {fn}({PASSA_T}, tt, base);')
        else:
            fr.append(f'        {fn}({PASSA_F}, base);')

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
    g.modo = 'fuori'
    for i, r in f.regs.items():
        c = classe(r['larghezza'])
        for k in range(npar(r['larghezza'])):
            v = (r['init'] >> (64 * k)) & ((1 << 64) - 1)
            if v:
                cella = g.cella(i, k)
                val = f'BC(0x{v:x}ULL)' if c == 8 else f'S{c}(BC(0x{v:x}ULL))'
                reg_init.append(f'            {cella} = {val};')
    aiuti = G3.TESTA[G3.TESTA.index('    static inline SV segno'):G3.TESTA.index('    explicit Lotti(')]
    aiuti = aiuti.replace('{{', '{').replace('}}', '}')
    vett = '\n'.join(f'    std::vector<V{c if c < 8 else ""}> Tb{c};' for c in CLASSI)
    nt_txt = '\n'.join(f'    static constexpr long NT{c} = {NT[c]};' for c in CLASSI)
    letture = '\n'.join(f'        case {INDICE[c]}: return Tb{c}[b * NT{c} + q][l];' for c in CLASSI)
    scritt = '\n'.join(f'        case {INDICE[c]}: Tb{c}[b * NT{c} + q][l] = ({"uint64_t" if c == 8 else f"uint{8 * c}_t"})v; return;'
                       for c in CLASSI)
    puntatori = ' '.join(f'V{c if c < 8 else ""}* T{c} = &Tb{c}[(size_t)blocco * NT{c}];' for c in CLASSI)
    testo = f'''// Generato da luce-giro5-ia/strette/genera_strette.py: NON modificare a mano.
#pragma once
#include <cstdint>
#include <cstring>
#include <vector>
#include <immintrin.h>

#ifndef BL
#define BL 8
#endif
struct Lotti {{
    static constexpr int B = BL;            // corsie per blocco (per istruzione vettoriale)
    typedef uint64_t V __attribute__((vector_size(8 * BL)));
    typedef int64_t SV __attribute__((vector_size(8 * BL)));
    typedef uint8_t V1 __attribute__((vector_size(1 * BL)));
    typedef uint16_t V2 __attribute__((vector_size(2 * BL)));
    typedef uint32_t V4 __attribute__((vector_size(4 * BL)));
#define BC(x) (V{{}} + (uint64_t)(x))      // scalare ripetuto in tutte le corsie
#if BL == 8 && defined(__AVX512F__) && defined(__AVX512BW__) && !defined(STRETTE_GENERICO)
    // GCC 13 traduce __builtin_convertvector da 8/16 bit a 64 con un'istruzione per corsia (MISURATO con objdump):
    // qui una sola istruzione AVX-512 (vpmovzx* in lettura, vpmov* in scrittura)
    static inline V L1(const V1& x) {{ return (V)_mm512_cvtepu8_epi64(_mm_loadl_epi64((const __m128i*)&x)); }}
    static inline V L2(const V2& x) {{ return (V)_mm512_cvtepu16_epi64(_mm_loadu_si128((const __m128i*)&x)); }}
    static inline V L4(const V4& x) {{ return (V)_mm512_cvtepu32_epi64(_mm256_loadu_si256((const __m256i*)&x)); }}
    static inline V1 S1(V x) {{ __m128i r = _mm512_cvtepi64_epi8((__m512i)x); V1 o; std::memcpy(&o, &r, 8); return o; }}
    static inline V2 S2(V x) {{ __m128i r = _mm512_cvtepi64_epi16((__m512i)x); V2 o; std::memcpy(&o, &r, 16); return o; }}
    static inline V4 S4(V x) {{ __m256i r = _mm512_cvtepi64_epi32((__m512i)x); V4 o; std::memcpy(&o, &r, 32); return o; }}
#else
#define L1(x) __builtin_convertvector((x), V)
#define L2(x) __builtin_convertvector((x), V)
#define L4(x) __builtin_convertvector((x), V)
#define S1(x) __builtin_convertvector((x), V1)
#define S2(x) __builtin_convertvector((x), V2)
#define S4(x) __builtin_convertvector((x), V4)
#endif
{nt_txt}
    static constexpr long NT = NT1 + NT2 + NT4 + NT8;   // parole per corsia (di larghezze diverse)
    int NB, NC;
{vett}
{chr(10).join(mem_decl)}

{aiuti}
    explicit Lotti(int nb) : NB(nb), NC(nb * B) {{
        Tb1.resize((size_t)nb * NT1); Tb2.resize((size_t)nb * NT2); Tb4.resize((size_t)nb * NT4); Tb8.resize((size_t)nb * NT8);
{chr(10).join(mem_init)}
        reset_stato();
    }}
    void reset_stato() {{
        for (int blocco = 0; blocco < NB; ++blocco) {{
            {puntatori}
            for (long k = 0; k < NT1; ++k) T1[k] = V1{{}};
            for (long k = 0; k < NT2; ++k) T2[k] = V2{{}};
            for (long k = 0; k < NT4; ++k) T4[k] = V4{{}};
            for (long k = 0; k < NT8; ++k) T8[k] = V{{}};
{chr(10).join(reg_init)}
        }}
    }}
    // offset codificato: (indice della larghezza << {SPOSTA}) | posizione; k = parola del valore (solo T8)
    uint64_t leggi(long off, int c, int k = 0) const {{
        size_t b = c / B, q = (off & ((1L << {SPOSTA}) - 1)) + k; int l = c % B;
        switch (off >> {SPOSTA}) {{
{letture}
        }}
        return 0;
    }}
    void scrivi(long off, int c, uint64_t v, int k = 0) {{
        size_t b = c / B, q = (off & ((1L << {SPOSTA}) - 1)) + k; int l = c % B;
        switch (off >> {SPOSTA}) {{
{scritt}
        }}
    }}
{chr(10).join(decl)}
    void porte({ARG_F});
    void eval(int blocco) {{
        {puntatori}
        const int base = blocco * B;
{chr(10).join(corpo)}
    }}
    void fronte(int blocco) {{
        {puntatori}
        const int base = blocco * B;
{chr(10).join(fr)}
    }}
}};
'''
    with open(os.path.join(cartella, 'lotti.h'), 'w') as o:
        o.write(testo)

    def cod(i):
        c = classe(f.larghezze[i])
        return (INDICE[c] << SPOSTA) | pos[i]
    mappa = []
    for i, n, w in f.ingressi:
        mappa.append(f'in {n} {cod(i)} {npar(w)}')
    for n, v in f.uscite:
        mappa.append(f'out {n} {cod(v)} {npar(f.larghezze[v])}')
    for i, r in f.regs.items():
        mappa.append(f'reg {r["nome"]} {cod(i)} {npar(r["larghezza"])}')
    for mid, md in f.mems.items():
        mappa.append(f'mem {md["nome"]} {mid} {md["profondita"]} {npar(md["larghezza"])}')
    with open(os.path.join(cartella, 'modello.mappa'), 'w') as o:
        o.write('\n'.join(mappa) + '\n')
    shutil.copy(os.path.join(LG, 'banco_lotti_rocket.cpp'), os.path.join(cartella, 'banco.cpp'))
    info = {
        'tile': nt_tile, 'nodi_per_tile': len(t0['nodi']), 'nodi_fuori': len(fuori_nodi),
        'turni_tile': {s: len(ordine_tile[s]) for s in sorted(ordine_tile)},
        'turni_fuori': {s: len(ordine_fuori[s]) for s in sorted(ordine_fuori)},
        'giri_punto_fisso': giri, 'porte': len(porte),
        'parole_per_corsia': {c: NT[c] for c in CLASSI}, 'parole_tile': {c: S[c] for c in CLASSI},
        'fuori': {c: base0[c] for c in CLASSI},
        'byte_per_corsia': sum(c * NT[c] for c in CLASSI),
        'registri_con_R': len(con_r),
        'pezzi': {'fuori': sum(1 for p in pezzi if p[0] == 'fuori'), 'tile': sum(1 for p in pezzi if p[0] == 'tile')},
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
    # stesso controllo di genera_tile: copie uguali, sola differenza ammessa una costante di fuori diversa
    for z in d.controlla():
        if z[1] != 'nodo' or len(z[3][2]) != len(z[4][2]) or z[3][:2] != z[4][:2] or z[3][3] != z[4][3] or any(
                u != v and not (u[0] == 'const' and v[0] == 'const' and u[1] == v[1]) for u, v in zip(z[3][2], z[4][2])):
            raise SystemExit(f'tile non uguali: {z}')
    print(json.dumps(genera(f, d, x.cartella, x.pezzo)))


if __name__ == '__main__':
    main()
