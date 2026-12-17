"""Prove del riparto dei registri (`registri.py`, docs/rtl-fpga/fase2/REGISTRI.md §3).

Ogni caso riparato: oggi (riparto spento) si ferma con `ErroreRegistri`; con il riparto si compila, il modello di
riferimento dà le stesse uscite e lo stesso stato dell'interprete della fase 1 per 50 cicli, nessun core supera 2.048
registri, i gruppi sono interi, le memorie non si spostano, `info['div']` è la divisione compilata (ricompilarla dà lo
stesso programma bit per bit) ed è diversa da quella di partenza.
Casi: (a) albero di OR su 2.500 ingressi + 3 catene, k 4, con e senza spostamento, e la scansione dei k;
(b) albero di OR in un core (divisione a mano); (c) 2.200 lettori singoli; (e) 2.200 registri con `next = r + r`
senza ingressi; gruppi (catene di riporto) e una memoria; (f) un core fra 1.985 e 2.048 registri: niente riparto,
programma uguale bit per bit; (g) ingressi letti ciascuno da due candidati: spostati tutti e due, anche in core
d'arrivo diversi; (i) k 16 con V = 1: il core d'arrivo a 2.048 - M - 2 prende un lettore (2 registri) e non chi scrive
il `next` (3, con il padrone della parola); (j) due alberi sugli stessi ingressi;
(h) (e) con k 2: giro senza spostamenti; `giri_max` 1; (k) margine: conto stimato finale fra 1.982 e 1.983 sul caso (c);
(l) lettori di ingressi condivisi; (m) chi scrive il `next` senza leggere la parola (stima dei core d'arrivo);
(o) parola di stato nel guadagno; (q) uscite lette da un altro nodo; (r) k 64, arrivo entro V salti;
(p) k 2, margine del core d'arrivo; in ogni caso riparato a mano: giri attesi, salti, margine d'arrivo, e nei casi di
lettori semplici conti stimati uguali al vero;
(n) memoria dal guadagno più alto; (d) F = 2 con `compila_fpga` (info['div'] della FPGA riparata controllata
direttamente); giri attesi anche nei casi dal punto di chiamata; bit per bit sui 300 circuiti a caso contro il commit
BASE (i chip della fase 1 contro BASE: `analisi/registri_base_fase1.py`, chiede CIRCT).

Uso (da compilatore/, venv con KaHyPar): /home/claude/strumenti/venv/bin/python test/test_registri.py
"""
import os
import pickle
import random
import shutil
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_legalizza as T  # noqa: E402  (mette compilatore/, motore/ e fase1/fnxir nel percorso)
import test_sposta as TS  # noqa: E402
import test_guasti_sposta as TG  # noqa: E402  (cartelle del repository)
import calendario as C  # noqa: E402
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import dividi as D  # noqa: E402
import dividi_fpga as DF  # noqa: E402
import registri as RG  # noqa: E402

BASE = 'cbcccf9'           # ultimo commit prima del riparto dei registri
COMP, RG_ = compila, RG    # i guasti (test_guasti_registri.py) cambiano invece una copia dei file sorgente
TETTO, M = 2048, RG.M_SERIE


def albero_or(f, xs, op='or'):
    xs = list(xs)
    while len(xs) > 1:
        ys = [f.op(op, 1, [xs[a], xs[a + 1]]) for a in range(0, len(xs) - 1, 2)]
        if len(xs) % 2:
            ys.append(xs[-1])
        xs = ys
    return xs[0]


def albero_catene(N=2500, catene=3, giri=800):
    """(a): un albero di OR su N ingressi e `catene` catene da 2 x giri operazioni (il quadro del Rocket: l'albero
    sta sotto il carico medio di un core, quindi KaHyPar lo tiene in un core)."""
    f = T.nuovo()
    xs = [f.ingresso(f'i{j}', 1) for j in range(N)]
    f.uscita('o', albero_or(f, xs))
    for c in range(catene):
        r = f.registro(f'r{c}', 16, 1)
        v = r
        for _ in range(giri):
            v = f.op('xor', 16, [f.op('add', 16, [v, r]), r])
        f.prossimo(r, v)
        f.uscita(f'u{c}', v)
    return f


def singoli(N=2200):
    """(c): N `xor` che leggono ciascuno un ingresso diverso e un registro, ognuno un'uscita."""
    f = T.nuovo()
    r = f.registro('r', 16, 3)
    f.prossimo(r, f.op('add', 16, [r, f.ingresso('q', 16)]))
    for j in range(N):
        f.uscita(f'o{j}', f.op('xor', 16, [f.ingresso(f'i{j}', 16), r]))
    return f


def coppie(N=450):
    """(g): N ingressi x_j letti ciascuno da due candidati, `and` e `or` con un ingresso proprio, ognuno un'uscita
    (guadagno 2,5; dopo lo spostamento di uno dei due, l'altro sale a 3 e si sposta subito dopo)."""
    f = T.nuovo()
    for j in range(N):
        x = f.ingresso(f'x{j}', 16)
        f.uscita(f'a{j}', f.op('and', 16, [x, f.ingresso(f'p{j}', 16)]))
        f.uscita(f'o{j}', f.op('or', 16, [x, f.ingresso(f'q{j}', 16)]))
    return f


def stato(N=2200):
    """(e): N registri separati da 16 bit con `next = r + r`, senza ingressi."""
    f = T.nuovo()
    for j in range(N):
        r = f.registro(f'r{j}', 16, j + 1)
        f.prossimo(r, f.op('add', 16, [r, r]))
    return f


def due_alberi(N=2100):
    """(j): un albero di OR e uno di AND sugli stessi N ingressi."""
    f = T.nuovo()
    xs = [f.ingresso(f'i{j}', 1) for j in range(N)]
    f.uscita('o', albero_or(f, xs))
    f.uscita('a', albero_or(f, xs, 'and'))
    return f


def gruppi(N=1100):
    """gruppi: albero di somme a 32 bit (catene di riporto, gruppi di più istruzioni) su N ingressi, e una memoria."""
    f = T.nuovo()
    xs = [f.ingresso(f'i{j}', 32) for j in range(N)]
    while len(xs) > 1:
        a, b = xs.pop(0), xs.pop(0)
        xs.append(f.op('add', 32, [a, b]))
    m = f.memoria('m', 32, 16, 'm')
    f.uscita('o', f.op('xor', 32, [xs[0], f.op('memr', 32, [m, f.ingresso('ra', 4)])]))
    f.scrivi(m, f.ingresso('we', 1), f.ingresso('wa', 4), f.ingresso('wd', 32))
    return f


def condivisi(N=2200, S=25):
    """(l): (c) e 300 `and` su coppie di 25 ingressi condivisi (ognuno letto da 24 `and`), ognuno un'uscita: il
    guadagno di un `and` è 2/24 + 1, quello di un lettore singolo 2; i singoli bastano, gli `and` restano."""
    f = singoli(N)
    ss = [f.ingresso(f's{a}', 16) for a in range(S)]
    for a in range(S):
        for b in range(a + 1, S):
            f.uscita(f'b{a}_{b}', f.op('and', 16, [ss[a], ss[b]]))
    return f


def scrive_stato(N=450):
    """(m): N registri con `next = i xor q` (chi scrive il `next` non legge la parola), ognuno letto da tre lettori
    (`and`, `or`, `add` con l'ingresso s) che sono uscite: si spostano solo gli `xor` (guadagno 2 contro 1 dei
    lettori), la parola resta letta nel core di partenza e il padrone va nel core d'arrivo."""
    f = T.nuovo()
    q, s = f.ingresso('q', 16), f.ingresso('s', 16)
    for j in range(N):
        r = f.registro(f'r{j}', 16, j + 1)
        f.prossimo(r, f.op('xor', 16, [f.ingresso(f'i{j}', 16), q]))
        for op in ('and', 'or', 'add'):
            f.uscita(f'{op}{j}', f.op(op, 16, [r, s]))
    return f


def stato_e_condivisi(N=2200, S=150):
    """(o): (e) e 2 x S `xor` che leggono un ingresso condiviso da due e la parola r0, ognuno un'uscita: guadagno
    di un `add` di (e) 2 (parola di stato + `next`), di uno `xor` 1,5; gli `add` bastano, gli `xor` restano."""
    f = stato(N)
    r0 = f.registro('rx', 16, 7)
    f.prossimo(r0, f.op('sub', 16, [r0, f.ingresso('qx', 16)]))
    for a in range(S):
        x = f.ingresso(f's{a}', 16)
        for b in range(2):
            f.uscita(f'x{a}_{b}', f.op('xor', 16, [x, r0] if b else [r0, x]))
    return f


def memoria_porte(N=2200, porte=40):
    """(n): (c) e una memoria con 40 porte di scrittura su ingressi propri: il gruppo della memoria ha il guadagno più
    alto del core, ma non si sposta."""
    f = singoli(N)
    m = f.memoria('m', 16, 16, 'm')
    for k in range(porte):
        f.scrivi(m, f.ingresso(f'we{k}', 1), f.ingresso(f'wa{k}', 4), f.ingresso(f'wd{k}', 16))
    f.uscita('mo', f.op('memr', 16, [m, f.ingresso('ra', 4)]))
    return f


def uscite_lette(N=1500):
    """(q): (c) in cui ogni uscita `x = i xor r` è letta anche da un `and` e da un `or` con l'ingresso s (altre due
    uscite): con due lettori x non è in un sottoalbero con loro, quindi lo `xor` è un candidato da solo."""
    f = T.nuovo()
    r = f.registro('r', 16, 3)
    f.prossimo(r, f.op('add', 16, [r, f.ingresso('q', 16)]))
    s = f.ingresso('s', 16)
    for j in range(N):
        x = f.op('xor', 16, [f.ingresso(f'i{j}', 16), r])
        f.uscita(f'o{j}', x)
        f.uscita(f'b{j}', f.op('and', 16, [x, s]))
        f.uscita(f'c{j}', f.op('or', 16, [x, s]))
    return f


def padrone_vicino(NW=10, NS=1009, K3=990, K12=991):
    """(i), k 16 con V = 1 (vicini del core 0: 3 e 12): nel core 0 NW `xor` che scrivono il `next` di r_j
    (ingresso proprio, padrone di r_j, letto solo dall'albero di `and` nel core 5, e `next`) e NS `sub` su un ingresso
    proprio; tutti leggono anche s3, l'ingresso condiviso dei riempitivi (`or`) del core 3, che è a 2.048 - M - 2
    registri; il core 12 (`add`) è a 2.048 - M. Nel core 3 un `sub` porta 2 registri nuovi, uno `xor` 3: lo `xor` non
    entra in nessun core; contando male la parola di stato (2) entrerebbe nel core 3. Il primo riempitivo di ogni core
    legge un ingresso suo, z{c}, al posto di quello condiviso (+1, per arrivare a un numero pari)."""
    f = T.nuovo()
    s3 = f.ingresso('s3', 16)
    rs = []
    for j in range(NW):
        r = f.registro(f'r{j}', 16, j + 1)
        f.prossimo(r, f.op('xor', 16, [f.ingresso(f'i{j}', 16), s3]))
        rs.append(r)
    while len(rs) > 1:
        ys = [f.op('and', 16, [rs[a], rs[a + 1]]) for a in range(0, len(rs) - 1, 2)]
        rs = ys + rs[len(rs) - len(rs) % 2:]
    f.uscita('t', rs[0])
    for j in range(NS):
        f.uscita(f'o{j}', f.op('sub', 16, [f.ingresso(f'b{j}', 16), s3]))
    for c, K, op in ((3, K3, 'or'), (12, K12, 'add')):
        s1, s2 = (s3 if c == 3 else f.ingresso(f's{c}', 16)), f.ingresso(f'z{c}', 16)
        for t in range(K):
            f.uscita(f'f{c}_{t}', f.op(op, 16, [f.ingresso(f'a{c}_{t}', 16), s2 if t == 0 else s1]))
    return f


def divisione_padrone_vicino(W):
    div = D.dividi(W, 16, compila.parole_per_core(W))
    dove = {'XOR': 0, 'SUB': 0, 'AND': 5, 'OR': 3, 'ADD': 12}
    return D.Divisione({i: dove[W.istr[i]['nome']] for i in div.core}, dict(div.mem_core), div.NX, div.NY, 16,
                       div.km1, div.secondi)


def tutto_in(W, k, c=0):
    """divisione a mano: tutte le istruzioni e le memorie nel core c (toro di KaHyPar per k)."""
    div = D.dividi(W, k, compila.parole_per_core(W))
    return D.Divisione({i: c for i in div.core}, {m: c for m in div.mem_core}, div.NX, div.NY, k, div.km1,
                       div.secondi)


def oggi_si_ferma(W, div):
    try:
        COMP._compila_divisione(W, div, 14, T.TAB, None)
    except C.ErroreRegistri as e:
        return str(e)
    raise AssertionError('oggi il caso non si ferma sui registri: la prova non farebbe partire il riparto')


def controlla(f, W, div0, risultato, div2, cicli=50, giri=None, esatta=False):
    """giri: valore atteso di info giri; esatta: caso di lettori semplici, dove il conto stimato del core di partenza
    a fine giro è uguale al vero e quello di ogni core d'arrivo è fra il vero e il vero + 2 (copie dei valori letti
    da tutti i lettori, come r e s, contate per eccesso)."""
    doc, prog, info = risultato
    rr = info['riparto_registri']
    if giri is not None:
        assert rr['giri'] == giri, ('giri', rr['giri'], giri)
    # REGISTRI.md §2 punto 4: arrivo entro V salti per giro, conto stimato dei core d'arrivo al più 2.048 - M
    salti = max((D.salti(div2.core[i], div0.core[i], div0.NX, div0.NY) for i in div2.core
                 if div2.core[i] != div0.core[i]), default=0)
    assert salti <= RG_.V_SERIE * rr['giri'], ('salti', salti)
    oltre = {g: {d: n for d, n in a.items() if n > TETTO - M} for g, a in rr['stima_arrivo'].items()}
    assert not any(oltre.values()), ('core d\'arrivo stimati oltre 2.048 - M', oltre)
    if rr['giri'] == 1:     # un giro: ogni istruzione spostata una volta sola (gruppi divisi fra due candidati)
        mosse = sum(1 for i in div2.core if div2.core[i] != div0.core[i])
        assert rr['istruzioni'] == mosse, ('istruzioni spostate', rr['istruzioni'], mosse)
    if esatta:
        vero = info['registri']
        for g in rr['stima_finale']:
            fonte = {c: (n, vero.get(c, 0)) for c, n in rr['stima_finale'][g].items() if n != vero.get(c, 0)}
            assert not fonte, ('conto stimato del core di partenza diverso dal vero (stima, vero)', fonte)
            arrivo = {d: (n, vero.get(d, 0)) for d, n in rr['stima_arrivo'][g].items()
                      if not 0 <= n - vero.get(d, 0) <= 2}
            assert not arrivo, ('conto stimato del core d\'arrivo lontano dal vero (stima, vero)', arrivo)
    assert rr['dopo'] <= TETTO and max(info['registri'].values()) <= TETTO, (rr['dopo'], info['registri'])
    assert rr['dopo'] == max(info['registri'].values()), ('info dopo sbagliata', rr['dopo'])
    assert rr['prima'] and all(n > TETTO for n in rr['prima'].values()), ('info prima sbagliata', rr['prima'])
    assert info['div'] is div2 and div2.core != div0.core, 'info["div"] non è la divisione riparata'
    assert div2.mem_core == div0.mem_core, 'una memoria si è spostata'
    g = D.Grafo(W)
    for ist in g.gruppi:
        assert len({div2.core[i] for i in ist}) == 1, 'gruppo spezzato'
    for _m, v in g.memoria_di.items():
        for i in g.gruppi[v]:
            assert div2.core[i] == div0.core[i], 'il gruppo di una memoria si è spostato'
    di_nuovo = COMP._compila_divisione(W, div2, 14, T.TAB, None)
    assert di_nuovo[0] == doc and di_nuovo[1] == prog, 'la divisione in info["div"] non dà il programma uscito'
    TS.gira(f, doc, prog, cicli=cicli)
    return rr


def ripara_a_mano(f, k, c=0):
    W = T.LEG.legalizza(f)
    div0 = tutto_in(W, k, c)
    msg = oggi_si_ferma(W, div0)
    div2, r = COMP._riparando(W, div0, 14, T.TAB, None, False)
    return W, div0, div2, r, msg


def prova_casi_a_mano():
    righe = []
    # (b) albero di OR in un core
    f = T.nuovo()
    f.uscita('o', albero_or(f, [f.ingresso(f'i{j}', 1) for j in range(2500)]))
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1)
    righe.append(f'(b) {msg} -> {rr["dopo"]}, giri {rr["giri"]}, candidati {rr["candidati"]}')
    # (c) lettori singoli e (k) margine
    f = singoli()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    assert TETTO - M - 2 <= rr['stima_finale'][1][0] < TETTO - M, rr['stima_finale']   # 2 per lettore
    righe.append(f'(c) {msg} -> {rr["dopo"]}, giri {rr["giri"]}; (k) conto stimato finale del core 0 al giro 1 '
                 f'{rr["stima_finale"][1][0]} (fra 2.048 - M - 2 e 2.048 - M - 1: ogni lettore toglie 2)')
    # (e) stato senza ingressi, k 4
    f = stato()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    vcpl0 = C.pianifica(W, div0, 14, None, solo_conto=True).vcpl
    rr = controlla(f, W, div0, r, div2, giri=1)
    righe.append(f'(e) {msg} -> {rr["dopo"]}, giri {rr["giri"]}, istruzioni spostate {rr["istruzioni"]} '
                 f'(servono 1.208: ogni spostamento ne toglie 2), VCPL {vcpl0} -> {r[2]["vcpl"]}')
    # (g) ingressi letti da due candidati: si spostano tutti e due, anche in core d'arrivo diversi (l'ingresso va in
    # tutti e due: lo controlla il modello di riferimento, e il conto esatto dei core d'arrivo)
    f = coppie()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    per_x = {}
    for i, d in enumerate(W.istr):
        per_x.setdefault(d['a'], []).append(i)
    assert all(len(ii) == 2 for ii in per_x.values()), 'coppie: ogni ingresso x_j letto da due istruzioni'
    mosse = [[div2.core[i] for i in ii if div2.core[i] != div0.core[i]] for ii in per_x.values()]
    tutte_e_due = [m for m in mosse if len(m) == 2]
    diversi = [m for m in tutte_e_due if m[0] != m[1]]
    sole = [m for m in mosse if len(m) == 1]
    assert diversi and len(sole) <= 1, ('coppie spostate intere, in core diversi, spezzate', len(tutte_e_due),
                                        len(diversi), len(sole))
    righe.append(f'(g) {msg} -> {rr["dopo"]}, giri {rr["giri"]}: coppie spostate tutte e due {len(tutte_e_due)} '
                 f'(in due core diversi {len(diversi)}), spezzate {len(sole)}')
    # (i) padrone del `next` contato nel core d'arrivo: il core 3 a 2.048 - M - 2 prende un `sub` (2 registri) e
    # non uno `xor` (3: ingresso, `next`, padrone della parola di stato), il core 12 è pieno; V = 1
    f = padrone_vicino()
    W = T.LEG.legalizza(f)
    div0 = divisione_padrone_vicino(W)
    usati0 = C.pianifica(W, div0, 14, None, solo_conto=True).registri_usati
    assert (usati0[0], usati0[3], usati0[12]) == (TETTO + 1, TETTO - M - 2, TETTO - M), dict(usati0)
    assert sorted(d for d in range(16) if 0 < D.salti(d, 0, div0.NX, div0.NY) <= 1) == [3, 12]
    msg = oggi_si_ferma(W, div0)
    div2, inf = RG_.ripara(W, div0, 14, V=1)
    r = COMP._compila_divisione(W, div2, 14, T.TAB, None)
    r[2]['riparto_registri'] = inf
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    mossi = sorted((W.istr[i]['nome'], div2.core[i]) for i in div2.core if div2.core[i] != div0.core[i])
    assert mossi == [('SUB', 3)] and r[2]['registri'][3] == TETTO - M, (mossi, r[2]['registri'])
    righe.append(f'(i) {msg} -> {rr["dopo"]}, giri 1: spostato un sub nel core 3 (a {TETTO - M}), nessuno xor')
    # (j) due alberi sugli stessi ingressi
    f = due_alberi()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1)
    righe.append(f'(j) {msg} -> {rr["dopo"]}, giri {rr["giri"]}, candidati {rr["candidati"]}')
    # gruppi e memoria
    f = gruppi()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1)
    g = D.Grafo(W)
    mossi = [ist for ist in g.gruppi if len(ist) > 1 and div2.core[ist[0]] != div0.core[ist[0]]]
    assert len(mossi) >= 1, 'nessun gruppo di più istruzioni spostato'
    righe.append(f'gruppi: {msg} -> {rr["dopo"]}, gruppi di più istruzioni spostati interi {len(mossi)}, memoria ferma')
    # (l) lettori di ingressi condivisi: restano nel core
    f = condivisi()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    mossi = [i for i, d in enumerate(W.istr) if d['nome'] == 'AND' and div2.core[i] != div0.core[i]]
    assert not mossi, f'{len(mossi)} lettori di ingressi condivisi spostati prima dei lettori singoli'
    righe.append(f'(l) {msg} -> {rr["dopo"]}, giri {rr["giri"]}, lettori condivisi spostati 0')
    # (m) chi scrive il `next` senza leggere la parola, k 8: il conto stimato dei core d'arrivo non è sotto il vero
    f = scrive_stato()
    W, div0, div2, r, msg = ripara_a_mano(f, 8)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    sotto = {d: (n, r[2]['registri'][d]) for d, n in rr['stima_arrivo'][1].items() if n < r[2]['registri'][d]}
    assert not sotto, f"core d'arrivo stimati sotto il vero (stima, vero): {sotto}"
    mossi = {W.istr[i]['nome'] for i in div2.core if div2.core[i] != div0.core[i]}
    assert mossi == {'XOR'}, mossi
    righe.append(f'(m) {msg} -> {rr["dopo"]}, giri 1, spostati solo gli xor ({rr["istruzioni"]}), '
                 f'core d\'arrivo {len(rr["stima_arrivo"][1])}, stima >= vero in tutti')
    # (o) parola di stato nel guadagno: si spostano gli `add` di (e), non gli `xor` sull'ingresso condiviso
    f = stato_e_condivisi()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1)
    mossi = [i for i, d in enumerate(W.istr) if d['nome'] == 'XOR' and div2.core[i] != div0.core[i]]
    assert not mossi, f'{len(mossi)} xor spostati prima degli add che scrivono il `next`'
    righe.append(f'(o) {msg} -> {rr["dopo"]}, giri {rr["giri"]}, xor spostati 0')
    # (n) memoria con il guadagno più alto: non si sposta (controlla)
    f = memoria_porte()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    righe.append(f'(n) {msg} -> {rr["dopo"]}, giri {rr["giri"]}, memoria ferma')
    # (q) uscite lette anche da un altro nodo del core: non contano come liberate finché quel nodo resta
    f = uscite_lette()
    W, div0, div2, r, msg = ripara_a_mano(f, 4)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    righe.append(f'(q) {msg} -> {rr["dopo"]}, giri 1, conti stimati uguali al vero')
    # (r) k 64, tutto nel core 36 (al centro del toro 8 x 8): arrivo entro V = 4 salti (il core 0 è a 8)
    f = singoli()
    W, div0, div2, r, msg = ripara_a_mano(f, 64, 36)
    assert (div0.NX, div0.NY) == (8, 8), (div0.NX, div0.NY)
    rr = controlla(f, W, div0, r, div2, giri=1, esatta=True)
    righe.append(f'(r) k 64, core 36: {msg} -> {rr["dopo"]}, giri 1, arrivi entro {RG.V_SERIE} salti')
    # (p) k 2, un solo core d'arrivo: si riempie fino a 2.048 - M e non oltre; il core di partenza resta fra
    # 2.048 - M e 2.048 (il riparto si ferma quando nessun core supera 2.048)
    f = singoli(2000)
    W, div0, div2, r, msg = ripara_a_mano(f, 2)
    rr = controlla(f, W, div0, r, div2, giri=1)
    assert rr['stima_arrivo'][1] == {1: TETTO - M}, rr['stima_arrivo']
    righe.append(f'(p) k 2: {msg} -> {rr["dopo"]}, giri 1, core d\'arrivo stimato {TETTO - M}')
    # (h) (e) con k 2: nessun arrivo possibile a un certo giro; giri_max 3
    f = stato()
    W = T.LEG.legalizza(f)
    div0 = tutto_in(W, 2)
    for giri_max, atteso in ((RG.GIRI_SERIE, f'giro {RG.GIRI_SERIE} senza spostamenti'), (1, 'dopo 1 giri')):
        try:
            RG_.ripara(W, div0, 14, giri_max=giri_max)
        except C.ErroreRegistri as e:
            assert atteso in str(e), str(e)
            righe.append(f'(h) giri_max {giri_max}: {e}')
        else:
            raise AssertionError(f'(h) giri_max {giri_max}: riparato, atteso "{atteso}"')
    # k = 1: nessun core dove spostare
    f = singoli()
    W = T.LEG.legalizza(f)
    try:
        COMP.compila(W, k=1, L=14, tab=T.TAB, lut=False, sposta=False)
    except C.ErroreRegistri as e:
        assert 'riparto' in str(e), str(e)
        righe.append(f'k 1: {e}')
    else:
        raise AssertionError('k 1 riparato')
    for x in righe:
        print('test_registri:', x)


def prova_punti_di_chiamata():
    f = albero_catene()
    W = T.LEG.legalizza(f)
    div0 = D.dividi(W, 4, compila.parole_per_core(W))
    msg = oggi_si_ferma(W, div0)
    vecchio = COMP.RIPARO_REGISTRI
    COMP.RIPARO_REGISTRI = False
    try:
        COMP.compila(W, k=4, L=14, tab=T.TAB, lut=False, sposta=False)
    except C.ErroreRegistri:
        pass
    else:
        raise AssertionError('(a) con il riparto spento si compila')
    finally:
        COMP.RIPARO_REGISTRI = vecchio
    for sp in (False, True):
        compilate, orig = [], COMP._compila_divisione       # REGISTRI.md §2 punto 6: nessuna compilazione rifatta

        def conta(W_, d, *a, **kw):
            compilate.append(tuple(sorted(d.core.items())))
            return orig(W_, d, *a, **kw)
        COMP._compila_divisione = conta
        try:
            r = COMP.compila(W, k=4, L=14, tab=T.TAB, lut=False, sposta=sp)
        finally:
            COMP._compila_divisione = orig
        assert len(compilate) == len(set(compilate)), f'{len(compilate) - len(set(compilate))} divisioni compilate due volte'
        assert max(len(p) for p in r[1].values()) <= compila.P_MAX
        div2 = r[2]['div']
        if sp:
            assert r[2]['sposta']['core_dividi'] != div0.core, 'lo spostamento non parte dalla divisione riparata'
            rip = COMP._riparando(W, div0, 14, T.TAB, None, False)[0]
            assert r[2]['sposta']['core_dividi'] == rip.core, 'lo spostamento non parte dalla divisione riparata'
            TS.gira(f, r[0], r[1], cicli=50)
            assert r[2].get('riparto_registri', {}).get('giri') == 1, r[2].get('riparto_registri')
        else:
            controlla(f, W, div0, r, div2, giri=1)
        print(f'test_registri: (a) k 4 sposta={sp}: {msg} -> {r[2]["riparto_registri"]["dopo"]} registri, VCPL '
              f'{r[2]["vcpl"]}, programmi al più {max(len(p) for p in r[1].values())} parole')
    # scansione dei k: un k riparato
    r = COMP.compila(W, L=14, tab=T.TAB, lut=False, sposta=False, k_max=16)
    print(f'test_registri: (a) scansione: k scelto {r[2]["k"]}, provati {r[2]["provati"]}, scartati {r[2]["scartati"]}')
    assert 4 in r[2]['provati'], 'il k 4 riparato non è fra i provati'
    assert r[2]['k'] == 4 and r[2].get('riparto_registri', {}).get('giri') == 1, (r[2]['k'], r[2].get('riparto_registri'))
    # scansione con lo spostamento tenuto sul k riparato (compila.py, ramo F = 1 della scansione): nessun caso piccolo
    # misurato ha lo spostamento che abbassa il VCPL dopo il riparto (provati albero_catene, due_alberi, gruppi,
    # singoli, albero di OR con k_max 2 e 4), quindi si forza: compila_spostando dà un VCPL più basso di 1
    orig = COMP.compila_spostando

    def piu_basso(*a, **kw):
        doc, prog, info = orig(*a, **kw)
        return doc, prog, dict(info, vcpl=info['vcpl'] - 1)
    COMP.compila_spostando = piu_basso
    try:
        r = COMP.compila(W, L=14, tab=T.TAB, lut=False, sposta=True, k_max=16)
    finally:
        COMP.compila_spostando = orig
    assert r[2]['k'] == 4 and r[2]['vcpl'] == r[2]['provati'][4] - 1, (r[2]['k'], r[2]['vcpl'])   # tenuto quello spostato
    rr_ = r[2].get('riparto_registri', {})
    assert rr_.get('giri') == 1 and rr_['dopo'] <= TETTO, rr_
    # k dato e spostamento tenuto (il ramo di `compila_spostando` con `primo`, quello di `sposta_piu_lente` con F > 1):
    # si forza `sposta` a tenere un passo, con un risultato che è una compilazione nuova (non `primo`)
    orig_sp = COMP.SP.sposta

    def tiene(W_, d, prova, **kw):
        d2, _ris, inf = orig_sp(W_, d, prova, **kw)
        return d2, prova(d), dict(inf, passi_tenuti=1)
    COMP.SP.sposta = tiene
    try:
        r = COMP.compila(W, k=4, L=14, tab=T.TAB, lut=False, sposta=True)
    finally:
        COMP.SP.sposta = orig_sp
    assert r[2]['sposta']['applicato'], r[2]['sposta']['applicato']
    rr_ = r[2].get('riparto_registri', {})
    assert rr_.get('giri') == 1 and rr_['dopo'] <= TETTO, rr_
    # (d) F = 2: l'albero e le catene nella FPGA 0 (che oggi si ferma sui registri), un registro piccolo nella FPGA 1;
    # la FPGA 0 è la più lenta, quindi `sposta_piu_lente` la ricompila con lo spostamento e controlla che la divisione
    # rifatta (riparata) sia quella della scansione
    f = albero_catene()
    rx = f.registro('rx', 16, 0)
    f.prossimo(rx, f.op('add', 16, [rx, f.ingresso('qx', 16)]))
    f.uscita('ux', rx)

    def div(g):
        fissa = {('r', r['nome']): int(r['nome'] == 'rx') for r in g.regs.values()}
        fissa.update({('o', j): int(n == 'ux') for j, (n, _v) in enumerate(g.uscite)})
        return DF.dividi_fpga(g, 2, fissa=fissa)
    chiamate, orig_c = [], COMP.compila

    def tiene_traccia(W_, **kw):                # ogni compilazione di una FPGA: W, argomenti, risultato
        r_ = orig_c(W_, **kw)
        chiamate.append((W_, kw, r_))
        return r_
    COMP.compila = tiene_traccia
    try:
        d, p, i = compila_fpga.compila_fpga(f, 2, k=4, divisione=div)
    finally:
        COMP.compila = orig_c
    assert 0 in i['riparto_registri'] and i['riparto_registri'][0]['dopo'] <= TETTO, i['riparto_registri']
    assert i['riparto_registri'][0]['giri'] == 1, i['riparto_registri']
    # controllo diretto di info['div'] della FPGA 0 nella scansione (sposta=False), non affidato a sposta_piu_lente:
    # ricompilata dà lo stesso programma, ed è diversa dalla divisione di KaHyPar
    riparate = [(W_, kw, r_) for W_, kw, r_ in chiamate if not kw.get('sposta') and 'riparto_registri' in r_[2]]
    assert len(riparate) == 1, len(riparate)
    W0, kw, r0 = riparate[0]
    if kw.get('lut', True):                     # compila fonde le LUT prima della divisione (deterministico)
        W0 = compila.LUT.fondi(W0)[0]
    assert r0[2]['div'].core != D.dividi(W0, 4, compila.parole_per_core(W0)).core, 'FPGA 0: div non riparata'
    di_nuovo = COMP._compila_divisione(W0, r0[2]['div'], kw['L'], kw['tab'], kw['esporta'])
    assert di_nuovo[0] == r0[0] and di_nuovo[1] == r0[1], "FPGA 0: info['div'] non dà il programma uscito"
    assert i['vcpl_fpga'][0] > i['vcpl_fpga'][1] and i['sposta'] and i['sposta'][0][0] == 0, i['sposta']
    TS.gira(f, d, p, cicli=30)
    print(f'test_registri: (d) F = 2, k 4: FPGA riparate {sorted(i["riparto_registri"])} '
          f'({i["riparto_registri"][0]["prima"]} -> {i["riparto_registri"][0]["dopo"]}), VCPL per FPGA '
          f'{i["vcpl_fpga"]}, spostamento della FPGA 0 controllato (divisione rifatta = riparata)')


def prova_vicino_al_tetto():
    """(f): un core fra 1.985 e 2.048 registri: il riparto non parte, programma uguale al compilatore di BASE."""
    for N in range(980, 1040, 4):
        f = singoli(N)
        W = T.LEG.legalizza(f)
        div0 = tutto_in(W, 4)
        try:
            r = COMP._compila_divisione(W, div0, 14, T.TAB, None)
        except C.ErroreRegistri:
            continue
        n = max(r[2]['registri'].values())
        if TETTO - M < n <= TETTO:
            div2, r2 = COMP._riparando(W, div0, 14, T.TAB, None, False)
            assert div2 is div0 and 'riparto_registri' not in r2[2] and r2[0] == r[0] and r2[1] == r[1]
            (b,) = compilati_di_base(0, [(W, div0)])            # e uguale al compilatore di BASE, bit per bit
            assert r2[0] == b[0] and r2[1] == b[1], f'(f): programma diverso dal compilatore di {BASE}'
            print(f'test_registri: (f) {N} lettori, core 0 a {n} registri: nessun riparto, programma uguale al '
                  f'commit {BASE}')
            return
    raise AssertionError('(f): nessun caso fra 1.985 e 2.048 registri')


_CASUALI = """
import pickle, random, sys
sys.path.insert(0, sys.argv[1])
import test_legalizza as T
import compila
r, fuori = random.Random(23), []
for i in range(int(sys.argv[2])):
    f = T.circuito_a_caso(r)
    k, L = [(2, 1), (4, 14), (8, 14), (2, 14), (4, 1), (8, 1)][i % 6]
    W = T.LEG.legalizza(f)
    for sp in (False, True):
        a = compila.compila(W, k=k, L=L, tab=T.TAB, lut=i % 2 == 1, sposta=sp)
        fuori.append((a[0], a[1]))
for W, div in pickle.load(open(sys.argv[4], 'rb')):     # divisioni date: compilate così come sono
    a = compila._compila_divisione(W, div, 14, T.TAB, None)
    fuori.append((a[0], a[1]))
pickle.dump(fuori, open(sys.argv[3], 'wb'))
"""


def compilati_di_base(n, date=()):
    """i programmi dei circuiti a caso, e poi delle coppie (W, divisione) `date`, compilati dall'intera cartella
    compilatore/ del commit BASE (calendario, sposta, dividi... compresi), in un processo a parte."""
    repo = os.environ.get('SPOSTA_REPO') or subprocess.run(['git', 'rev-parse', '--show-toplevel'], cwd=QUI,
                                                           capture_output=True, text=True, check=True).stdout.strip()
    radice = tempfile.mkdtemp(prefix='registri_base_')
    try:
        tar = subprocess.run(['git', 'archive', BASE, 'lab/rtl-fpga/fase2/compilatore'], cwd=repo,
                             capture_output=True, check=True).stdout
        subprocess.run(['tar', '-x', '-C', radice], input=tar, check=True)
        for cartella, dove in (('motore', TG.FASE2), ('fase1', TG.LAB)):
            base = os.path.join(radice, 'lab', 'rtl-fpga', 'fase2' if cartella == 'motore' else '')
            os.symlink(os.path.join(dove, cartella), os.path.join(base, cartella))
        test_base = os.path.join(radice, 'lab', 'rtl-fpga', 'fase2', 'compilatore', 'test')
        script, uscita = os.path.join(radice, 'casuali.py'), os.path.join(radice, 'casuali.pkl')
        entrata = os.path.join(radice, 'date.pkl')
        with open(script, 'w') as fh:
            fh.write(_CASUALI)
        with open(entrata, 'wb') as fh:
            pickle.dump(list(date), fh)
        subprocess.run([sys.executable, script, test_base, str(n), uscita, entrata], check=True,
                       cwd=os.path.dirname(test_base))
        with open(uscita, 'rb') as fh:
            return pickle.load(fh)
    finally:
        shutil.rmtree(radice)


def prova_casuali(n=300):
    vecchi = iter(compilati_di_base(n))         # tutto compilatore/ del commit BASE (prima del riparto)
    r = random.Random(23)
    for i in range(n):
        f = T.circuito_a_caso(r)
        k, L = [(2, 1), (4, 14), (8, 14), (2, 14), (4, 1), (8, 1)][i % 6]
        con_lut = i % 2 == 1
        W = T.LEG.legalizza(f)
        for sp in (False, True):
            a = COMP.compila(W, k=k, L=L, tab=T.TAB, lut=con_lut, sposta=sp)
            b = next(vecchi)
            assert a[0] == b[0] and a[1] == b[1], f'circuito {i} sposta={sp}: diverso dal compilatore di {BASE}'
            assert 'riparto_registri' not in a[2]
    print(f'test_registri: {n} circuiti a caso uguali bit per bit all\'intera cartella compilatore/ del commit {BASE}, '
          f'con e senza spostamento')


def main():
    prova_casi_a_mano()
    prova_vicino_al_tetto()
    prova_punti_di_chiamata()
    prova_casuali()
    print('test_registri: tutte le prove passate')


if __name__ == '__main__':
    main()
