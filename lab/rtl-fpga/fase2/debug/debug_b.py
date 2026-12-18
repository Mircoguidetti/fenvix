"""T10 parte B (docs/rtl-fpga/fase2/DEBUG-B.md): fotografie periodiche (B1) e rigioco in Verilator dalla nostra
fotografia (B2). Riusa debug_a.py (A, approvata) per ripartenza, rigioco, onde, riferimento Verilator e confronto.

B1: corsa del modello C++ con una coda delle ultime 2 fotografie (ogni K cicli; la prima è lo stato iniziale) e due
    anelli degli ultimi K + W cicli (ingressi e uscite). Alla fine si prende la fotografia più recente con
    s <= N - W, si riparte l'interprete da s, si rigiocano [s, N) e si confronta come A su [s, N).
B2: un modello Verilator con VPI riceve la fotografia (nomi della Mappa più i registri `interno` con la regola di nome
    del §2), fa eval e rigioca [s, N) con gli ingressi registrati (vl_rigioca.cpp); la sua VCD si confronta con due
    corse di Verilator da 0 (vl_traccia.cpp, traccia aperta a s) su tutti i nomi e tutti i cicli.
Guasti per le prove (DEBUG-B.md §3): ('fotografia',) s - 1 dichiarata come s; ('anello',) manca l'ingresso del ciclo
s; ('salta', nome VPI) voce non scritta in Verilator; ('rovescia', memoria FNX-IR) indice rovesciato; ('sposta',)
VCD del rigioco B2 spostata di un ciclo; ('scelta',) la fotografia più recente anche se s > N - W.
Uso: debug_b.py CHIP --lavoro DIR [--n N] [--w W] [--k K] [--s S] [--uscita FILE]
"""
import argparse
import collections
import os
import re
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import debug_a as A  # noqa: E402

ErroreDebug = A.ErroreDebug
# Registri `interno` (letture registrate delle memorie): nome FNX-IR -> nome Verilator (DEBUG-B.md §2, revisori)
REGOLE_INTERNO = [(re.compile(r'^(.*)_rw\d+_(ind|en|modo)_d0$'), '_RW0_', {'ind': 'raddr', 'en': 'ren', 'modo': 'rmode'}),
                  (re.compile(r'^(.*)_r\d+_(ind|en)_d0$'), '_R0_', {'ind': 'addr', 'en': 'en'})]


# --------------------------------------------------------------------------------------------------- B1

def stato_iniziale(fnx):
    it = A.interprete.Interprete(fnx)
    return {'registri': {d['nome']: it.R[i] for i, d in fnx.regs.items()},
            'memorie': {d['nome']: list(it.M[i]) for i, d in fnx.mems.items()}}


def corsa_b1(pronto, programma, n, w, k_foto, s_fisso=None, guasto=None):
    """Dà (s, fotografia, ingressi [s, N), uscite [s, N), stato finale, s atteso). Fotografie: stato che entra nel
    ciclo c, per c = 0, K, 2K, ... (o solo c = s_fisso, opzione di prova); coda delle ultime 2.
    misure['parole_stato'] è Macchina.n_stato: registri, memorie e uscite (le uscite stanno nello stesso buffer).
    misure['tempo_foto_s'] è solo la copia in Python; la lettura dello stato dal modello la fa vcycle a ogni ciclo."""
    if k_foto < w:
        raise ErroreDebug(f'serve K >= W (K {k_foto}, W {w}): con la coda di 2 fotografie può non essercene una valida')
    banco = pronto['banco']()
    m = A.veloce.Macchina(programma)
    misure = pronto.setdefault('misure_b1', {})
    misure['parole_stato'] = m.n_stato
    tempi_foto = []
    coda = collections.deque([(0, stato_iniziale(pronto['fnx']))], maxlen=2)
    if s_fisso is not None and s_fisso != 0:              # s_fisso 0: resta solo la fotografia iniziale
        coda.clear()
    lung = k_foto + w if s_fisso is None else max(k_foto + w, n - s_fisso)   # con s fisso: tutto da s a N
    anello = collections.deque(maxlen=lung)                # (ciclo, ingressi, uscite)
    s_stato = None
    for c in range(n):
        if c > 0 and ((s_fisso is None and c % k_foto == 0) or c == s_fisso):
            t_f = time.perf_counter()
            coda.append((c, {'registri': dict(s_stato['registri']),
                             'memorie': {x: list(v) for x, v in s_stato['memorie'].items()}}))
            tempi_foto.append(time.perf_counter() - t_f)
        ing = banco.ingressi(c)
        m.scrivi_ingressi(ing)
        s_stato = m.vcycle()
        banco.osserva(c, s_stato['uscite'])
        anello.append((c, dict(ing), dict(s_stato['uscite'])))
    misure['tempo_foto_s'] = max(tempi_foto) if tempi_foto else None   # None: solo la fotografia iniziale
    validi = [x for x in coda if x[0] <= n - w]
    if not validi:
        raise ErroreDebug(f'nessuna fotografia con s <= N - W nella coda {[x[0] for x in coda]}')
    s_atteso = validi[-1][0]
    scelta = coda[-1] if guasto and guasto[0] == 'scelta' else validi[-1]
    s, foto = scelta
    if s > n - w:                                          # controllo della scelta (prova 6)
        raise ErroreDebug(f'fotografia scelta a s = {s} > N - W = {n - w}: meno di W cicli di onde')
    if guasto and guasto[0] == 'fotografia':               # stato di s - 1 dichiarato come s
        foto = _stato_a(pronto, programma, s - 1)
    voci = [x for x in anello if x[0] >= s]
    if guasto and guasto[0] == 'anello':
        voci = voci[1:]
    if not voci or voci[0][0] != s or len(voci) != n - s:
        raise ErroreDebug(f'anello degli ingressi senza i cicli [{s}, {n}): dal ciclo '
                          f'{voci[0][0] if voci else None}, {len(voci)} cicli')
    return s, foto, [x[1] for x in voci], [x[2] for x in voci], s_stato, s_atteso


def _stato_a(pronto, programma, c):
    """Stato che entra nel ciclo c (solo per il guasto 'fotografia')."""
    if c == 0:
        return stato_iniziale(pronto['fnx'])
    banco = pronto['banco']()
    m = A.veloce.Macchina(programma)
    st = None
    for j in range(c):
        ing = banco.ingressi(j)
        m.scrivi_ingressi(ing)
        st = m.vcycle()
        banco.osserva(j, st['uscite'])
    return {'registri': dict(st['registri']), 'memorie': {x: list(v) for x, v in st['memorie'].items()}}


# --------------------------------------------------------------------------------------------------- B2

def nomi_interno(pronto, larg_v):
    """{nome FNX-IR del registro interno: nome Verilator}; larg_v = {nome: larghezza} dalla VCD di Verilator.
    Errore se un nome manca, se la larghezza non torna o se due registri vanno sullo stesso nome."""
    f, mappa = pronto['fnx'], pronto['mappa']
    memnomi = {d['nome'] for d in f.mems.values()}
    out = {}
    for d in f.regs.values():
        if not d['interno']:
            continue
        nv = None
        for rx, porta, tab in REGOLE_INTERNO:
            g = rx.match(d['nome'])
            if g and g.group(1) in memnomi:
                base = mappa.mems[g.group(1)][0]
                if not base.endswith('_ext.Memory'):
                    raise ErroreDebug(f'interno {d["nome"]}: memoria Verilator {base} senza _ext.Memory')
                nv = base[:-len('Memory')] + porta + tab[g.group(2)] + '_d0'
                break
        if nv is None or nv not in larg_v:
            raise ErroreDebug(f'interno {d["nome"]}: nessun nome Verilator con la regola ({nv})')
        if larg_v[nv] != d['larghezza']:
            raise ErroreDebug(f'interno {d["nome"]}: larghezza FNX-IR {d["larghezza"]}, Verilator {larg_v[nv]}')
        out[d['nome']] = nv
    doppi = [v for v, c in collections.Counter(out.values()).items() if c > 1]
    if doppi:
        raise ErroreDebug(f'due registri interno sullo stesso nome Verilator: {doppi[:3]}')
    return out


def scrivi_stato_vpi(pronto, foto, file_stato, larg_v, guasto=None):
    """File di stato per vl_rigioca: registri (Mappa e interno) e voci delle memorie per nome VPI. Dà le voci scritte
    come {nome VPI o nome[indice]: valore}."""
    f, mappa = pronto['fnx'], pronto['mappa']
    interni = nomi_interno(pronto, larg_v)
    salta = guasto[1] if guasto and guasto[0] == 'salta' else None
    scritte = {}
    righe = []
    for d in f.regs.values():
        nv = interni[d['nome']] if d['interno'] else mappa.regs[d['nome']]
        v = foto['registri'][d['nome']]
        scritte[nv] = v
        if nv != salta:
            righe.append(f'R {nv} {v:x}')
    for d in f.mems.values():
        nv, indice = mappa.mems[d['nome']]
        a, b = pronto['intervallo'][nv]
        voci = foto['memorie'][d['nome']]
        rov = guasto and guasto[0] == 'rovescia' and guasto[1] == d['nome']
        for iv in range(a, b + 1):
            j = indice(iv)
            x = voci[len(voci) - 1 - j] if rov else voci[j]
            scritte[f'{nv}[{iv}]'] = voci[j]
            if f'{nv}[{iv}]' != salta:
                righe.append(f'M {nv} {iv} {x:x}')
    if salta is not None and salta not in scritte:
        raise ErroreDebug(f'guasto salta: {salta} non è fra le voci della fotografia')
    with open(file_stato, 'w') as fh:
        fh.write('\n'.join(righe) + '\n')
    return scritte


def costruisci_rigioco(pronto, lavoro):
    """Modello Verilator con VPI e traccia, x-assign 0 / x-initial 0 (il modello nuovo parte da 0)."""
    top = pronto['top']
    f = pronto['fnx']
    obj = os.path.join(lavoro, 'rigioco')
    os.makedirs(obj, exist_ok=True)
    clk = 'clk' if top == 'picorv32' else 'clock'
    for _i, nome, w in f.ingressi:
        if w > 64:
            raise ErroreDebug(f'ingresso {nome} di {w} bit: vl_rigioca porta al più 64 bit')
    metti = ' '.join(f't->{nome} = v[{j}];' for j, (_i, nome, _w) in enumerate(f.ingressi))
    with open(os.path.join(obj, 'vl_top.h'), 'w') as fh:
        fh.write(f'#include "V{top}.h"\n#define VTOP V{top}\n#define CLK {clk}\n'
                 f'#define METTI_INGRESSI(t, v) do {{ {metti} }} while (0)\n')
    A.esegui([A.VERILATOR, '--cc', '--exe', '--build', '-j', '4', '--vpi', '--public-flat-rw', '--trace',
              '--trace-max-array', '100000', '--trace-max-width', '0', '--trace-underscore', '--x-assign', '0',
              '--x-initial', '0', '--no-timing', '-Wno-fatal', '-Wno-lint', '-Wno-style', '--top-module', top,
              *[f'-D{d}' for d in pronto['definizioni']], '--Mdir', obj, os.path.join(QUI, 'vl_rigioca.cpp'),
              pronto['verilog'], '-o', 'vl_rigioca'])
    return os.path.join(obj, 'vl_rigioca')


def rigioca_verilator(pronto, binario, lavoro, foto, ingressi, s, n, larg_v, guasto=None, nome='rigioco'):
    stato = os.path.join(lavoro, f'{nome}.stato')
    scrivi_stato_vpi(pronto, foto, stato, larg_v, guasto)
    f = pronto['fnx']
    file_ing = os.path.join(lavoro, f'{nome}.ingressi')
    with open(file_ing, 'w') as fh:
        fh.write(f'{len(f.ingressi)}\n')
        for ing in ingressi:
            fh.write(' '.join(f'{ing[nm]:x}' for _i, nm, _w in f.ingressi) + '\n')
    vcd = os.path.join(lavoro, f'{nome}.vcd')
    A.esegui([binario, stato, file_ing, str(s), str(n), vcd])
    return vcd


def nomi_vcd(file_vcd):
    """{nome: larghezza} dalle definizioni di una VCD (nomi con la gerarchia degli scope)."""
    out, scope = {}, []
    with open(file_vcd) as fh:
        for riga in fh:
            t = riga.split()
            if not t:
                continue
            if t[0] == '$scope':
                scope.append(t[2])
            elif t[0] == '$upscope':
                scope.pop()
            elif t[0] == '$var':
                out['.'.join(scope + [t[4]])] = int(t[2])
            elif t[0] == '$enddefinitions':
                break
    return out


def confronta_tutti(rig, v0, v1, fnx_di, permessi):
    """B2: tutti i nomi, tutti i cicli. Nomi in una sola VCD: errore. Bit stretti (P1): differenze attese 0. Nomi mai
    stretti con nome FNX-IR: regole (a)/(b) di A; senza nome FNX-IR: si contano. Dà (numeri, errori)."""
    errori = []
    nomi = set(rig) | set(v0) | set(v1)
    soli = sorted(n for n in nomi if not (n in rig and n in v0 and n in v1))
    if soli:
        errori.append(f'copertura: {len(soli)} nomi non presenti in tutte e tre le VCD, {soli[:5]}')
    stretti = x_bit = diff = 0
    prima = None
    per_fnx, fili_mai = {}, []
    for nome in sorted(nomi - set(soli)):
        w = rig[nome][0]
        if not w == v0[nome][0] == v1[nome][0]:
            errori.append(f'larghezza di {nome}: {w}, {v0[nome][0]}, {v1[nome][0]}')
            continue
        tutto = (1 << w) - 1
        nb_nome, iniziale = 0, True
        for k, (o, a, b) in enumerate(zip(rig[nome][1], v0[nome][1], v1[nome][1])):
            if a is None or b is None or o is None:
                errori.append(f'{nome}: nessun valore al ciclo {k}')
                break
            msk = ~(a ^ b) & tutto
            nb = bin(msk).count('1')
            stretti += nb
            x_bit += w - nb
            nb_nome += nb
            if not (a == 0 and b == tutto):
                iniziale = False
            if (o ^ a) & msk:
                diff += 1
                if prima is None:
                    prima = f'{nome} al ciclo {k}: rigioco {o:#x}, Verilator {a:#x} / {b:#x}'
        if nome in fnx_di:
            acc = per_fnx.setdefault(fnx_di[nome], [0, True])
            acc[0] += nb_nome
            acc[1] = acc[1] and iniziale
        elif nb_nome == 0:
            fili_mai.append(nome)
    if diff:
        errori.append(f'{diff} valori diversi su bit stretti; il primo: {prima}')
    mai = sorted(n for n, (sb, _i) in per_fnx.items() if sb == 0)
    regola_a = [n for n in mai if n in permessi]
    regola_b = [n for n in mai if n not in permessi and per_fnx[n][1]]
    senza = [n for n in mai if n not in permessi and not per_fnx[n][1]]
    if senza:
        errori.append(f'{len(senza)} nomi FNX-IR mai stretti senza motivo: {senza[:5]}')
    numeri = {'nomi': len(nomi), 'bit_stretti': stretti, 'bit_x': x_bit, 'diff': diff, 'mai_a': regola_a,
              'mai_b': regola_b, 'fili_mai': fili_mai, 'fili_senza_fnx': sum(1 for x in nomi if x not in fnx_di)}
    return numeri, errori


# --------------------------------------------------------------------------------------------------- prova

def traccia(pronto, lavoro, n, s, quale):
    """Riferimento Verilator da 0 con la traccia aperta a s (vl_traccia.cpp di A); il modello si compila una volta
    sola per cartella di lavoro, poi si rilancia con altri s."""
    obj = os.path.join(lavoro, f'traccia{quale}')
    binario = os.path.join(obj, 'vl_traccia')
    sorgenti = [os.path.join(QUI, 'vl_traccia.cpp'), pronto['verilog']]
    if not os.path.exists(binario) or any(os.path.getmtime(x) > os.path.getmtime(binario) for x in sorgenti):
        return A.traccia_verilator(pronto, lavoro, n, n - s, quale) if s is not None else None
    vcd = os.path.join(lavoro, f'verilator{quale}.vcd')
    A.esegui([binario, str(n), str(n - s), vcd, str(quale)] + ([pronto['firmware']] if pronto['firmware'] else []))
    return vcd


def prova(chip, lavoro, n, w, k_foto, s_fisso=None, guasto=None, ctx=None):
    """Una prova B1 + B2; dà (righe, errori, contesto per rifare senza ricompilare)."""
    t0 = time.time()
    righe = []
    ctx = dict(ctx or {})
    if 'pronto' not in ctx:
        ctx['pronto'] = A.prepara(chip, lavoro)
        ctx['programma'], info = A.CV.compila_programma(ctx['pronto']['fnx'])
        righe.append(f'programma: k {info.get("k")}, VCPL {ctx["programma"].vcpl}')
    pronto, programma = ctx['pronto'], ctx['programma']
    s, foto, ingressi, uscite, finale, s_atteso = corsa_b1(pronto, programma, n, w, k_foto, s_fisso, guasto)
    righe.append(f'{chip}: N {n}, W {w}, K {k_foto}{", s fisso " + str(s_fisso) if s_fisso is not None else ""}; '
                 f'fotografia s {s} (attesa {s_atteso}), rigioco di {n - s} cicli'
                 f'{" (GUASTO " + str(guasto) + ")" if guasto else ""}')
    # B1: interprete da s, onde [s, N), confronto come A
    it = A.riparti(pronto['fnx'], foto)
    t_r = time.time()
    sig, valori, errori = A.rigioca(pronto, it, ingressi, uscite, finale, s)
    mis = pronto['misure_b1']
    righe.append(f'B1 misure: fotografia {mis["parole_stato"]} parole da 16 bit ({mis["parole_stato"] * 2} byte), '
                 + (f'copia di una fotografia al più {mis["tempo_foto_s"] * 1e3:.1f} ms (Python), '
                    if mis["tempo_foto_s"] is not None else 'copia non misurata (solo la fotografia iniziale), ')
                 + f'rigioco di {n - s} '
                 f'cicli nell\'interprete {time.time() - t_r:.1f} s (MISURATO, questa macchina)')
    vcd, fst = os.path.join(lavoro, 'b1.vcd'), os.path.join(lavoro, 'b1.fst')
    libfst = os.path.join(lavoro, 'libfst.so')
    sorgenti = [os.path.join(A.QUI, 'fst_scrivi.cpp'), os.path.join(A.QUI, 'lz4', 'lz4.h')]   # come debug_a.py
    if not os.path.exists(libfst) or any(os.path.getmtime(x) > os.path.getmtime(libfst) for x in sorgenti):
        libfst = A.libreria_fst(lavoro)
    A.scrivi_onde(vcd, fst, sig, valori, s, libfst)
    chiave = ('tracce', s, n)
    if chiave not in ctx:
        tr = [traccia(pronto, lavoro, n, s, q) for q in (0, 1)]
        for q in (0, 1):                                   # copia per questo s (il file si riscrive al prossimo s)
            nuovo = os.path.join(lavoro, f'verilator{q}-{s}-{n}.vcd')
            os.replace(tr[q], nuovo)
            tr[q] = nuovo
        ctx[chiave] = tr
    tr = ctx[chiave]
    voluti = {x[0] for x in sig}
    nostra = A.leggi_vcd(vcd, voluti, s, n - s)
    v0 = A.leggi_vcd(tr[0], voluti, s, n - s)
    v1 = A.leggi_vcd(tr[1], voluti, s, n - s)
    num1, err1 = A.confronta_onde(sig, nostra, v0, v1, pronto['permessi'])
    errori += err1
    righe.append(f'B1: segnali {num1["segnali"]}, bit-ciclo stretti {num1["bit_stretti"]}, valori diversi '
                 f'{num1["diff"]}, mai stretti (a) {len(num1["mai_a"])} (b) {len(num1["mai_b"])}; '
                 f'B1 {"passata" if not errori else "FERMATA: " + " | ".join(e[:150] for e in errori)}')
    # B2: Verilator dalla fotografia
    if 'binario' not in ctx:
        ctx['binario'] = costruisci_rigioco(pronto, lavoro)
    err2 = []
    try:
        rig = rigioca_verilator(pronto, ctx['binario'], lavoro, foto, ingressi, s, n, nomi_vcd(tr[0]), guasto)
    except ErroreDebug as e:
        err2.append(f'rigioco Verilator: {str(e)[:300]}')
        rig = None
    if rig:
        tutti = nomi_vcd(tr[0])
        sposta = 1 if guasto and guasto[0] == 'sposta' else 0
        r = A.leggi_vcd(rig, set(nomi_vcd(rig)), s, n - s, sposta)
        a0 = A.leggi_vcd(tr[0], set(tutti), s, n - s)
        a1 = A.leggi_vcd(tr[1], set(nomi_vcd(tr[1])), s, n - s)
        fnx_di = {x[0]: x[2] for x in sig}
        fnx_di.update({nv: nf for nf, nv in nomi_interno(pronto, tutti).items()})
        num2, e2 = confronta_tutti(r, a0, a1, fnx_di, pronto['permessi'])
        err2 += e2
        righe.append(f'B2: nomi {num2["nomi"]} ({num2["fili_senza_fnx"]} senza nome FNX-IR), bit-ciclo stretti '
                     f'{num2["bit_stretti"]} ({num2["bit_stretti"] / max(1, num2["bit_stretti"] + num2["bit_x"]) * 100:.2f}%), '
                     f'valori diversi {num2["diff"]}; mai stretti FNX-IR (a) {len(num2["mai_a"])} (b) '
                     f'{len(num2["mai_b"])}; fili senza nome FNX-IR mai stretti {len(num2["fili_mai"])} '
                     f'(contati, non fermano): {num2["fili_mai"]}')
    errori += err2
    righe.append(f'B2 {"passata" if not err2 else "FERMATA: " + " | ".join(e[:200] for e in err2)}; {time.time() - t0:.0f} s')
    righe.append('ESITO ' + ('tutti i controlli passati' if not errori else 'ERRORI: ' + ' | '.join(e[:200] for e in errori)))
    return righe, errori, ctx, foto


def main():
    a = argparse.ArgumentParser()
    a.add_argument('chip', choices=sorted(A.N_DI_SERIE))
    a.add_argument('--lavoro', required=True)
    a.add_argument('--n', type=int)
    a.add_argument('--w', type=int, default=A.W_DI_SERIE)
    a.add_argument('--k', type=int, default=4096)
    a.add_argument('--s', type=int, help='opzione di prova: fotografia solo al ciclo S')
    a.add_argument('--uscita')
    x = a.parse_args()
    n = x.n or A.N_DI_SERIE[x.chip]
    if x.w < 1 or n <= x.w:
        a.error(f'serve 1 <= W < N (N {n}, W {x.w})')
    lavoro = os.path.abspath(x.lavoro)
    os.makedirs(lavoro, exist_ok=True)
    righe, errori, _c, _f = prova(x.chip, lavoro, n, x.w, x.k, x.s)
    print('\n'.join(righe))
    if x.uscita:
        with open(x.uscita, 'a') as fh:
            fh.write('\n'.join(righe) + '\n\n')
    return 1 if errori else 0


if __name__ == '__main__':
    sys.exit(main())
