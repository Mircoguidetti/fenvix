"""Quanto posto prende la CL con il core v4, stimato con Yosys (PIANO-sintesi-v4.md §6). Non è Vivado: serve solo a sapere se 8 x 8
core possono stare, e se una catena di logica è troppo lunga (tempi_yosys.py), prima di pagare la sintesi.

Ogni pezzo da solo, con le porte libere (niente viene tolto), poi la somma per 64 core. Il core di oggi si rifà con lo stesso
lettore (`read_slang`). Controllo per un'altra strada: la CL intera 2 x 2 contro la somma dei suoi pezzi 2 x 2.

Uso: python3 stima_yosys.py [--processi 3]      (scrive risultati/stima-yosys.txt; circa 12 minuti; rc 1 se qualcosa è oltre i limiti)
"""
import argparse
import multiprocessing
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, 'aws'))
import prova_rapporti  # noqa: E402
import tempi_yosys  # noqa: E402

RADICE = os.path.normpath(os.path.join(QUI, '..', '..', '..'))
YOSYS = os.environ.get('FNX_YOSYS', '/home/claude/strumenti/venv-yosys/bin/yowasp-yosys')
V4 = [x.strip() for x in open(os.path.join(QUI, 'sorgenti.txt')) if x.strip() and x[0] != '#']
OGGI = ['lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v', 'lab/rtl-fpga/fase3/rtl/fnx_core.sv']
VOCI = ('LUT', 'LUTRAM', 'SRL', 'FF', 'BRAM36', 'URAM', 'DSP')
LUT_CHIP, LUT_LIBERE, BRAM_LIBERE, URAM_LIBERE = 1303680, 1034432, 1644, 800     # libere con la shell: contate da Vivado il 24/12 (lavori-lanciabili/synthesis_numbers.csv)
SOGLIA = 0.90
LIVELLI_COPIA = 3                                           # logica prima del filo che va a tutti i core
# quanto può essere più lento del core di oggi, con ogni filo: quello che ha solo la v4 deve stare nel 95 % della regola; gli altri nel 10 %
TROPPO = {'solo_v4': 1 / 0.95, 'scambio': 1.10}
# etichetta: (file, modulo, parametri, volte nella CL 8 x 8, volte nella CL 2 x 2)
PEZZI = {
    'core v4': (V4, 'fnx4_core', '', 64, 4),
    'nodo': (V4, 'fnx_nodo', '-GNX=8', 64, 4),
    'passo 8 x 8': (V4, 'fnx4_passo', '-GDP=3 -GHMAX=14', 1, 0),
    'raccolta 8 x 8': (V4, 'fnx4_raccolta', '-GN=64 -GDT=2', 1, 0),
    'consegna 8 x 8': (V4, 'fnx4_consegna', '-GN=64 -GDT=2', 1, 0),
    'scambio': (V4, 'exchange_shell', '', 1, 0),            # sta nel top della CL, non in fnx_cl
    'passo 2 x 2': (V4, 'fnx4_passo', '-GDP=3 -GHMAX=2', 0, 1),
    'raccolta 2 x 2': (V4, 'fnx4_raccolta', '-GN=4 -GDT=2', 0, 1),
    'consegna 2 x 2': (V4, 'fnx4_consegna', '-GN=4 -GDT=2', 0, 1),
    'CL intera 2 x 2': (V4, 'fnx_cl', '-GNX=2 -GNY=2', 0, 0),
    'core di oggi': (OGGI, 'fnx_core', '', 0, 0),
}
# La stessa CL con altri numeri nel registro della versione: nessun percorso cambia davvero. Yosys però sceglie le LUT di tutta la CL insieme, e un cambio così sposta
# un percorso di un altro pezzo anche di un livello intero (24/12: da `u_passo.lv` a `u_passo.ia`, 11 livelli con un numero e 10 con un altro, 1,05 e 0,98 volte). Quindi una classe è
# troppo lenta solo se lo è in tutte: una catena lunga scritta nel codice c'è sempre (--prova-lenti). Con due CL sole il risultato dipenderebbe dal numero scelto
NUMERI = (3, 0, 5)
NEUTRO = lambda n: ('fnx4_cl.sv', "VERSIONE = 32'd1;", f"VERSIONE = 32'd{n};")
GEMELLE = {f'CL gemella {n} 2 x 2': n for n in NUMERI}
LENTA = ('fnx4_passo.sv', "wire        passa = esamina && (e_credito ? lib_credito : lib_attesa);\n",
         "wire        passa = esamina && (e_credito ? lib_credito : lib_attesa) && ((((32'(voce) * 32'(vcpl)) >> 7) * 32'(t)) & 32'hFFFF00) != 32'h123400;\n")
PEZZI.update((g, (*PEZZI['CL intera 2 x 2'], NEUTRO(n))) for g, n in GEMELLE.items())


def yosys(cart, comandi):
    r = subprocess.run([YOSYS, '-Q', '-T', '-p', comandi], cwd=cart, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'{comandi[:200]}\n{r.stdout[-1500:]}{r.stderr[-1500:]}')


# registri di fnx4_macchina.sv che non sono di un core solo: se ne compare un altro, `core_di` deve sapere dove sta
# (Yosys also gives this level the names of outputs of the central modules: j, stato, cr_v...)
# One index only, two for the per-row arrays: a second index on any other name is a per-core array
CORES = 4                                                   # in the 2 x 2 CL, the only one read whole
CENTRALI = re.compile(r'u_m\.u_m4\.(d_\w+|m_\w+|e_avvio|q_\w+|g_porta\.r_\w+|g_risposta\.(a_\w+|b_(?!riga)\w+)|n_\w+|rnd|err|corsa|maschera|fermi|ha_fermata|r_rst|parola|(u_passo\.)?vcpl'
                      r'|j|j_ap|j_ap_su|t|stato|fatti|atterra|partito_l)\[\d+\]'
                      r'|u_m\.u_m4\.(e_riga|g_risposta\.b_riga)(\[\d+\]){1,2}'
                      r'|(u_m\.m_rd|h_rd|u_m\.o_stato)\[\d+\]')
BESIDE = ('fnx4_raccolta.sv', 'fnx4_consegna.sv')              # their registers are never of a core, also the last ones, each for one core only: Yosys may give those the name of the
                                                            # core's own port (x_togli). How many cores a register of theirs reaches is counted, with 64 of them, in clock-250/paths.py.
                                                            # Not shown here: the reset of the machine (m_rst) goes straight to those last registers, two for each core, as it did before
CORE_FILES = ('fnx4_macchina.sv', 'fnx4_core.sv', 'fnx_nodo.sv', 'rf_diviso_rete256_lutram.v')
MACHINE_LEVEL = re.compile(r'u_m\.u_m4\.(?!u_|g_core\[)')     # by name too: Yosys gives register arrays the file of its own library


def core_di(chi):
    """il core (con il suo nodo e le sue copie dei segnali) in cui sta un registro della CL, o None. L'uscita di un nodo ha anche il nome
    dell'ingresso di quello accanto: vale il nodo da cui esce. Si ferma se il posto non è chiaro: un registro di core preso per centrale
    nasconderebbe un filo largo. (12 unnamed registers of the 2 x 2 CL do sit in a core: `larghi` counts them apart; put back in their core by hand,
    in review round 13, they changed nothing.)"""
    if chi[2] in BESIDE:
        return None
    nomi = (chi[0], *chi[1])
    n = {int(x) for nome in nomi for x in re.findall(r'(?:g_core\[|\be_core\[)(\d+)\]', nome)}
    n |= {CORES - 1 - int(x) // 64 for nome in nomi for x in re.findall(r'^u_m\.u_m4\.c_rd\[(\d+)\]$', nome)}     # r_rd of every core; core 0 is on top
    if len(n) > 1:
        n = {int(x) for nome in nomi for x in re.findall(r'g_core\[(\d+)\]\.u_nodo\.o[xy]_', nome)}
        assert len(n) == 1, f'in che core sta {chi}?'
    suspect = bool(chi[1]) and (chi[2] in CORE_FILES or bool(MACHINE_LEVEL.match(chi[1][0])))
    assert n or not suspect or CENTRALI.fullmatch(chi[1][0]), f'sta in un core? {chi}'
    return n.pop() if n else None


def e_copia(chi):
    return any(re.match(r'u_m\.u_m4\.g_core\[\d+\]\.(k_|g_porta\.r_)', x) for x in chi[1])


def sintetizza(cart, file, modulo, par, *cambi):
    """b.json e b.stat in `cart`; `cambi`: (file, testo, testo nuovo)"""
    for f in file:
        shutil.copy(os.path.join(RADICE, f), cart)
    for f, vero, falso in filter(None, cambi):
        testo = open(os.path.join(cart, f)).read()
        assert testo.count(vero) == 1, (f, vero, testo.count(vero))
        with open(os.path.join(cart, f), 'w') as g:
            g.write(testo.replace(vero, falso))
    # due processi: in uno solo, dopo read_slang, la sintesi a volte finisce prima di scrivere il conto
    yosys(cart, f'read_slang --threads 1 --top {modulo} {par} {" ".join(os.path.basename(f) for f in file if not f.endswith(".svh"))}; write_rtlil a.il')
    # `keep` sta sui fili: Yosys lo guarda sulle celle, e senza unirebbe le copie dei registri che Vivado tiene separate
    yosys(cart, f'read_rtlil a.il; select -set k t:$*ff* a:keep %ci1 %i; setattr -set keep 1 @k; synth_xilinx -flatten -family xcup -top {modulo}; tee -q -o b.stat stat; write_json b.json')


def larghi(cart, r):
    return tempi_yosys.larghi(r, core_di, e_copia, set(range(4)), tempi_yosys.ingressi(os.path.join(cart, 'b.json'), 'fnx_cl'))


# fili larghi messi apposta: (file, testo, testo nuovo), in che elenco deve uscire (0 andata, 1 ritorno, 4 ingressi) e come finisce il suo nome
APPOSTA = {
    'reset del top ai core': (('fnx4_per_cl.sv', '.clk(clk), .rst(m_rst), .h_req(v_req)', '.clk(clk), .rst(rst), .h_req(v_req)'), 4, 'rst_n'),
    'un registro della macchina in tutti i nodi': (('fnx4_macchina.sv', '.clk(clk), .attivo(k_attivo),', '.clk(clk), .attivo(k_attivo && !ha_fermata),'), 0, '.ha_fermata'),
    'un registro della macchina in tutti i core': (('fnx4_macchina.sv', '.rnd(k_rnd), .h_v', '.rnd(rnd), .h_v'), 0, '.rnd'),
    'errori di tutti i core in un registro': (('fnx4_macchina.sv', 'for (int y = 0; y < NY; y++) e_tutti |= e_riga[y];', 'for (int n = 0; n < N; n++) e_tutti |= e_core[n];'), 1, '.err'),
    'letture di tutti i core in un registro': (('fnx4_macchina.sv', 'for (int y = 0; y < NY; y++) somma |= b_riga[y];', 'for (int n = 0; n < N; n++) somma |= c_rd[n];'), 1, 'h_rd'),
}


def check_guard():
    """`core_di` must stop on a per-core register it does not know, whatever file Yosys gives it."""
    library = '/share/xilinx/ff_map.v'
    for name, file in (('u_m.u_m4.c_err[2][1]', library), ('u_m.u_m4.c_err[2][1]', 'fnx4_macchina.sv'), ('u_m.u_m4.d_err[2][1]', library),
                       ('u_m.u_m4.e_x[1][3]', library), ('u_m.z[1]', 'fnx4_core.sv')):
        try:
            core_di(('$x', (name,), file))
        except AssertionError:
            continue
        raise RuntimeError(f'core_di accepts the unknown register {name} from {file}')
    if [core_di(('$x', ('u_m.u_m4.g_core[3].u_core.x_togli[0]',), f)) for f in (BESIDE[0], 'fnx4_core.sv')] != [None, 3]:
        raise RuntimeError('core_di: a register of the collection is not of a core, whatever its name')
    for name, core in (('u_m.u_m4.c_rd[0]', 3), ('u_m.u_m4.c_rd[255]', 0), ('u_m.u_m4.c_rd[100]', 2), ('u_m.u_m4.g_core[2].k_rnd[0]', 2), ('u_m.u_m4.e_core[1][3]', 1),
                       ('u_m.u_m4.d_x[3]', None), ('u_m.u_m4.e_riga[1][3]', None)):
        if core_di(('$x', (name,), 'fnx4_macchina.sv')) != core:
            raise RuntimeError(f'core_di puts {name} in the wrong place')


def prova_larghi(nome):
    cambio, dove, atteso = APPOSTA[nome]
    cart = tempfile.mkdtemp(prefix='stima-yosys-')
    try:
        sintetizza(cart, V4, 'fnx_cl', '-GNX=2 -GNY=2 -GW=64 -GL=4', cambio)
        trovati = larghi(cart, tempi_yosys.rete(os.path.join(cart, 'b.json'), 'fnx_cl'))[dove]
    finally:
        shutil.rmtree(cart, ignore_errors=True)
    return nome, any(x.endswith(atteso) for x in trovati), trovati


def classi(r):
    """per ogni valore del filo, il percorso peggiore di ogni classe della regola nella CL intera"""
    p = prova_rapporti
    dove = tempi_yosys.pezzo_di(r, [(n.removeprefix(p.PREF), m, s) for n, m, s in p.registri() if n.startswith(p.PREF)], p.atteso, p.TABELLA)
    tempi = [tempi_yosys.peggiori(r, filo, dove, p.classe) for filo in tempi_yosys.FILI]
    ignoti = sum(x == 'altro' for x in dove.visti.values())
    assert ignoti < len(dove.visti) / 100, f'{ignoti} registri di {len(dove.visti)} senza pezzo: {[tempi_yosys.detto(k) for k, x in dove.visti.items() if x == "altro"][:12]}'
    return tempi


def sempre(cl, metro):
    """le classi oltre il loro limite in tutte le CL: quello che è lento in una sola lo ha scelto Yosys"""
    return [c for c in TROPPO if all(c in oltre(tempi, metro) for tempi in cl)]


def oltre(tempi, metro):
    """le classi oltre il loro limite, con almeno un valore del filo"""
    return [c for c, limite in TROPPO.items() if max(t[c][0] / m for t, m in zip(tempi, metro)) > limite]


def prova_lenta(cambio):
    """i percorsi peggiori della CL con quel cambio, o del core di oggi se è None"""
    cart = tempfile.mkdtemp(prefix='stima-yosys-')
    try:
        if cambio is None:
            sintetizza(cart, OGGI, 'fnx_core', '')
            r = tempi_yosys.rete(os.path.join(cart, 'b.json'), 'fnx_core')
            return [tempi_yosys.peggiori(r, filo)[''][0] for filo in tempi_yosys.FILI]
        sintetizza(cart, V4, 'fnx_cl', '-GNX=2 -GNY=2', *cambio)
        return classi(tempi_yosys.rete(os.path.join(cart, 'b.json'), 'fnx_cl'))
    finally:
        shutil.rmtree(cart, ignore_errors=True)


def conta(testo):
    """{voce: quante} da b.stat; si ferma se c'è una cella che non sa contare"""
    c = {b: int(a) for a, b in re.findall(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', testo, re.M)}
    som = lambda f: sum(n * f(k) for k, n in c.items())
    v = dict(LUT=som(lambda k: bool(re.fullmatch('LUT[1-6]', k))),
             LUTRAM=som(lambda k: {'RAM64M8': 8, 'RAM32M16': 8, 'RAM64M': 4, 'RAM32M': 4, 'RAM64X1D': 2, 'RAM128X1D': 4, 'RAM256X1D': 8, 'RAM32X1D': 2}.get(k, 0)),
             SRL=som(lambda k: k.startswith('SRL')), FF=som(lambda k: k.startswith('FD')),
             BRAM36=som(lambda k: {'RAMB36E2': 1, 'RAMB18E2': .5}.get(k, 0)), URAM=som(lambda k: k.startswith('URAM288')), DSP=som(lambda k: k.startswith('DSP')))
    conosciute = re.compile(r'LUT[1-6]|RAM(64M8|32M16|64M|32M|64X1D|128X1D|256X1D|32X1D)|SRL\w+|FD\w+|RAMB(36|18)E2|URAM288(_BASE)?|DSP\w+|BUFG|IBUF|OBUF|INV|CARRY[48]|MUXF[789]')
    strane = [k for k in c if not conosciute.fullmatch(k)]
    assert not strane and v['LUT'], (strane, c)
    return v


def pezzo(nome):
    t0, (file, modulo, par, _n8, _n2, *cambi) = time.time(), PEZZI[nome]
    cart = tempfile.mkdtemp(prefix='stima-yosys-')
    try:
        sintetizza(cart, file, modulo, par, *cambi)
        r = tempi_yosys.rete(os.path.join(cart, 'b.json'), modulo)
        tempi = [tempi_yosys.peggiori(r, filo).get('') for filo in tempi_yosys.FILI]
        if modulo == 'fnx_cl':                                  # la CL intera: il peggiore di ogni classe della regola
            tempi += classi(r)
            tempi.append(larghi(cart, r))
        v = conta(open(os.path.join(cart, 'b.stat')).read())
    finally:
        shutil.rmtree(cart, ignore_errors=True)
    return nome, v, tempi, time.time() - t0


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--processi', type=int, default=3)
    a.add_argument('--prova-larghi', action='store_true', help='mette dei fili larghi apposta: la ricerca deve trovarli')
    a.add_argument('--prova-lenti', action='store_true', help='allunga apposta un percorso: deve risultare troppo lento in tutte le CL')
    a = a.parse_args()
    check_guard()
    if a.prova_lenti:
        with multiprocessing.get_context('fork').Pool(a.processi) as pool:
            *cl, metro = pool.map(prova_lenta, ((LENTA,), *((LENTA, NEUTRO(n)) for n in NUMERI), None), chunksize=1)
        lente = sempre(cl, metro)
        print(f'{"trovato" if lente == ["solo_v4"] else "NON TROVATO"}: due moltiplicazioni in più nel passo: troppo lenti in tutte le CL {lente}; ' +
              '; '.join(' '.join(f'{x["solo_v4"][0] / m:.2f}' for x, m in zip(tempi, metro)) for tempi in cl))
        sys.exit(lente != ['solo_v4'])
    if a.prova_larghi:
        with multiprocessing.get_context('fork').Pool(a.processi) as pool:
            esiti = pool.map(prova_larghi, APPOSTA, chunksize=1)
        for nome, trovato, elenco in esiti:
            print(f'{"trovato" if trovato else "NON TROVATO"}: {nome} ({", ".join(elenco) or "niente"})')
        sys.exit(not all(x[1] for x in esiti))
    ordine = sorted(PEZZI, key=lambda n: (' 2 x 2' not in n or 'CL' not in n, '8 x 8' not in n))
    with multiprocessing.get_context('fork').Pool(a.processi) as pool:
        ris = {n: (v, s, t) for n, v, t, s in pool.imap_unordered(pezzo, ordine, chunksize=1)}
    righe = [f'# {subprocess.run([YOSYS, "-V"], capture_output=True, text=True).stdout.split(" (")[0]}, read_slang, synth_xilinx -flatten -family xcup. '
             'MISURATO con Yosys; per Vivado è una STIMA',
             f'{"pezzo":18s}' + ''.join(f'{v:>9s}' for v in VOCI) + '   nella CL 8 x 8']
    for n, p in PEZZI.items():
        righe.append(f'{n:18s}' + ''.join(f'{ris[n][0][v]:9g}' for v in VOCI) + f'   x {p[3]}')
        print(f'{n}: {ris[n][1]:.0f} s', flush=True)
    somma = lambda k: {v: sum(ris[n][0][v] * p[k] for n, p in PEZZI.items()) for v in VOCI}
    t8, t2, intera = somma(3), somma(4), ris['CL intera 2 x 2'][0]
    resto = {v: intera[v] - t2[v] for v in VOCI}                # ponte, registri della macchina, letture dell'host
    riga = lambda n, d: f'{n:18s}' + ''.join(f'{d[v]:9g}' for v in VOCI)
    righe += ['', riga('somma 8 x 8', t8) + '   senza ponte e registri della macchina', riga('somma 2 x 2', t2), riga('intera 2 x 2', intera),
              riga('differenza', resto) + '   ponte e registri della macchina, meno quello che Yosys semplifica fra un pezzo e l\'altro']
    lut = t8['LUT'] + t8['LUTRAM'] + t8['SRL'] + resto['LUT'] + resto['LUTRAM'] + resto['SRL']
    bram, oggi = t8['BRAM36'] + max(0, resto['BRAM36']), ris['core di oggi'][0]
    uram = t8['URAM'] + max(0, resto['URAM'])
    righe += ['', f'8 x 8: {lut:.0f} LUT in tutto ({100 * lut / LUT_CHIP:.1f} % del chip, {100 * lut / LUT_LIBERE:.1f} % di quelle libere)',
              f'8 x 8: {uram:g} URAM, {100 * uram / URAM_LIBERE:.1f} % delle {URAM_LIBERE} libere (soglia {100 * SOGLIA:.0f} %): {"ci sta" if uram <= SOGLIA * URAM_LIBERE else "SOPRA LA SOGLIA"}',
              f'8 x 8: {bram:g} BRAM36, {100 * bram / BRAM_LIBERE:.1f} % delle {BRAM_LIBERE} libere (soglia {100 * SOGLIA:.0f} %): {"ci sta" if bram <= SOGLIA * BRAM_LIBERE else "SOPRA LA SOGLIA"}',
              f'core di oggi, 64: {64 * (oggi["LUT"] + oggi["LUTRAM"] + oggi["SRL"])} LUT, {64 * oggi["BRAM36"]:g} BRAM36, senza nodi, ponte e macchina']
    fili = tempi_yosys.FILI
    metro = [x[0] for x in ris['core di oggi'][2]]
    volte = lambda t: ''.join(f'{x[0]:6.2f}{x[0] / m:6.2f}' for x, m in zip(t, metro))
    capo = ''.join(f'{f"ns({f:g})":>6s}{"volte":>6s}' for f in fili)
    lente = []

    def riga_tempi(nome, t, limite):
        lente.extend([nome] * (max(x[0] / m for x, m in zip(t, metro)) > limite))
        return f'{nome:18s}{volte(t)}{t[0][1]:9d}  {t[0][2]} -> {t[0][3]}'
    righe += ['', '# Percorso peggiore, STIMATO dalla rete di Yosys (tempi_yosys.py) con tre valori del filo a ogni salto (0,2 0,3 0,4 ns: quello vero lo',
              '# sa solo Vivado). "volte": rispetto al core di oggi con lo stesso filo. Livelli e percorso sono quelli con il primo filo.',
              f'# Limiti: {TROPPO["scambio"]:.2f} volte; {TROPPO["solo_v4"]:.2f} per quello che ha solo la v4. host e memoria non contano (piano §4).',
              f'{"pezzo da solo":18s}{capo}  livelli  da -> a']
    for n in PEZZI:
        righe.append(riga_tempi(n, ris[n][2][:3], 99 if 'CL' in n else TROPPO['scambio']) if ris[n][2][0] else
                     f'{n:18s}  tutti i percorsi entrano da un altro pezzo: vedi la CL intera')
    cl = {'CL 2 x 2': ris['CL intera 2 x 2'][2][3:6], **{g.removesuffix(' 2 x 2'): ris[g][2][3:6] for g in GEMELLE}}
    for nome, tempi in cl.items():
        righe += ['', f'{"classe, " + nome:18s}{capo}  livelli  da -> a']
        righe += [riga_tempi(c, [x[c] for x in tempi], 99) for c in ('solo_v4', 'scambio', 'oggi', 'memoria', 'host')]
    righe += ['# Le gemelle sono la stessa CL con un altro numero nel registro della versione: quello che cambia fra le tabelle lo sceglie Yosys, non il codice.',
              '# Una classe è troppo lenta se è oltre il suo limite in tutte.']
    righe += [f'oltre il limite: {c} in {len(dove)} CL su {len(cl)} ({", ".join(dove) or "nessuna"})' for c in TROPPO for dove in [[n for n, t in cl.items() if c in oltre(t, metro)]]]
    lente += sempre(cl.values(), metro)
    righe += [f'TROPPO LENTI: {", ".join(lente)}' if lente else 'niente oltre i limiti']
    andata, ritorno, lunga, senza, entra = ris['CL intera 2 x 2'][2][6]
    # la tabella dell'ALU e i contatori di un core si leggono con la stessa logica in tutti i core, sugli stessi indirizzi: Yosys ne fa una
    # copia sola, presa dal registro di un core. Nel codice ognuno usa il suo, e in Vivado `keep` sta sul segnale
    uniti = [x for x in andata if re.fullmatch(r'u_m\.u_m4\.g_core\[\d+\]\.g_porta\.r_addr', x)]
    andata = [x for x in andata if x not in uniti]
    male = bool(andata or ritorno or entra or lunga[0] > LIVELLI_COPIA)
    righe += ['', f'# Fili larghi: registri collegati a tutti i core, senza un altro registro in mezzo ({senza} registri senza nome non guardati)',
              f'da un registro a tutti i core: {", ".join(andata) or "nessuno"}', f'da tutti i core a un registro: {", ".join(ritorno) or "nessuno"}',
              f'da un ingresso della CL (il reset, la shell) a tutti i core o alle loro copie: {", ".join(entra) or "nessuno"}',
              f'da un registro alla copia di ogni core: {lunga[0]} livelli, da {lunga[1]} (al più {LIVELLI_COPIA})',
              f'letture uguali unite da Yosys fra i core, non nel codice: {", ".join(uniti) or "nessuna"}',
              'FILI LARGHI DA CORREGGERE' if male else 'nessun filo largo']
    os.makedirs(os.path.join(QUI, 'risultati'), exist_ok=True)
    with open(os.path.join(QUI, 'risultati', 'stima-yosys.txt'), 'w') as f:
        f.write('\n'.join(righe) + '\n')
    print('\n'.join(righe))
    sys.exit(bool(lente or male or bram > SOGLIA * BRAM_LIBERE or uram > SOGLIA * URAM_LIBERE))
