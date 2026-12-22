"""Fase 3a, G6 (docs/rtl-fpga/fase3a/PIANO-3a.md sez. 5): dal viaggio misurato su 1 FPGA al tempo di scambio t_x con
8 FPGA, con il suo intervallo. Cosa si conta: il tempo per ciclo RTL in cui ognuna delle 8 FPGA manda alle altre le sue
uscite e riceve le loro, nel modo PCIM diretto (le FPGA scrivono e leggono la memoria dell'host da sole) e nel modo
con l'host (l'host porta le uscite da una scheda all'altra).
Ingressi: le righe FNX della corsa (raccogli.sh) e la taratura del generatore (risultati/taratura.txt). Il secondo
modo è otto.awk (stessi ingressi, conto scritto da capo). Uso: python3 conto/otto.py righe.txt [taratura.txt]
Con --matrice FILE (un'uscita di a2/misura.py, A2 passo 5): byte dalla matrice 8 x 8 vera di quella compilazione
al posto dei numeri della fase 2, a blocchi da 64 B per coppia (scrittore più carico = la riga più pesante, lettore
più carico = la colonna più pesante, lettore medio = la media delle 8 colonne; `lo` usa il lettore medio, `hi` il più
carico), e margini con il VCPL di quella compilazione, con e senza spostamento; stampa anche la riga
`TX_NS lo hi` del modo PCIM diretto, che legge a2/righe.py. Con --vcpl-da ALTRO in più, i VCPL vengono da un'altra
uscita di misura.py (per lr10 con A2: byte di oggi con il VCPL di A2, il capo "A2 non toglie niente in lr10"). Uso: python3 conto/otto.py righe.txt [taratura.txt]
[--matrice FILE]. Esce con 2 se manca una misura che serve. La soglia di velocità usa numeri/soglia.py della fase 2 da fuori (import),
senza toccarlo."""
import math
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
CICLO_NS = 4.0                                    # clk_main_a0 a 250 MHz (misura/atg_registri.h)
# Byte per ciclo RTL (RIPORTATO, fase2/risultati/a2-contatori-k96.txt: 64 core su 8 FPGA, parole da 16 bit):
# la FPGA 3 manda 2.539-2.545 parole a ognuna delle altre 7 (in tutto 17.788 = più della metà delle 34.865, quindi è
# lo scrittore più carico); in blocchi da 64 B per destinazione ogni coppia sono 5.120 B.
W_MAX = 7 * 5120                                  # B, scrittore più carico (FPGA 3)
R_MIN = 34865 * 2 / 8                             # B, lettore più carico almeno la media (8,7 KB)
R_MAX = 7 * 5120                                  # B, al più 7 coppie da 2.545 parole (la coppia più carica)
K = (1.0, 1.5)                                    # STIMATO: rallentamento con 8 FPGA insieme sulla memoria dell'host
# STIMATO: costo dell'altro socket. F2 usa AMD EPYC Milan (RIPORTATO, blog AWS sul lancio di F2); il passaggio di una
# riga di cache fra i due socket di Milan costa 202 ns (RIPORTATO, AnandTech, recensione di Milan, pagina 4). Si
# conta da 0 (tutto sul socket di chi legge) a 2 passaggi (dato e bandierina dall'altro socket).
DELTA_S_NS = (0.0, 2 * 202.0)
# STIMATO, non misurato sulla F2: una barriera ad attesa attiva fra 8 thread al posto di pthread_barrier (M8, i thread
# dormono). Sulla macchina di sviluppo (Intel, 4 core) banco/barriera.c con 4 thread dà da 0,57 a 1,28 µs nelle corse
# note (risultati/barriera-sviluppo-21-12.txt e revisioni 08/09), pthread_barrier 25-32 µs. Si contano 1 µs (caso
# centrale) e 2 µs (caso alto, 8 thread invece di 4). Serve a mostrare quanto il modo con l'host dipende dalla barriera.
M8_ATTIVA_NS = (1000.0, 2000.0)


SCARTATE = []


def leggi_righe(nome):
    """Solo le righe delle chiamate di misura finite senza errori (fra FNX|INIZIO_MISURA e FNX|FINE_MISURA|errori=0):
    una chiamata con un errore si butta intera, anche i numeri stampati prima dell'errore. Se due chiamate buone danno
    la stessa misura, vale l'ultima (la stessa regola di otto.awk)."""
    m, blocco = {}, None
    for riga in open(nome, errors='replace'):
        i = riga.find('FNX|')
        if i < 0:
            continue
        p = riga[i:].strip().split('|')
        if len(p) < 3:
            continue
        if p[1] == 'INIZIO_MISURA':
            blocco = {}
            continue
        if p[1] == 'FINE_MISURA':
            if blocco is not None:
                if p[2] == 'errori=0':
                    m.update(blocco)
                else:
                    SCARTATE.append(p[2])
            blocco = None
            continue
        if blocco is None:
            continue
        kv = dict(x.split('=', 1) for x in p[2:] if '=' in x)
        blocco.setdefault(p[1], []).append((p[2], kv))
    return m


def p50(m, misura, punto, quale='p50'):
    for pt, kv in m.get(misura, []):
        if pt == punto and quale in kv:
            return float(kv[quale])
    return None


def serve(x, cosa):
    if x is None:
        print(f'MANCA: {cosa}')
        sys.exit(2)
    return x


def banda(m, misura, in_volo, indirizzo):
    for pt, kv in m.get(misura, []):
        if kv.get('in_volo') == str(in_volo) and kv.get('indirizzo') == indirizzo and 'GB/s' in kv:
            return float(kv['GB/s'])        # GB/s = byte per ns
    return None


def taratura(nome):
    t = {}
    for riga in open(nome):
        p = riga.split()
        if len(p) == 3 and p[0].isdigit():
            t[int(p[0])] = (int(p[1]), int(p[2]))
    return t


def m7_banda(m, verso):
    for pt, kv in m.get('M7', []):
        if pt == verso and '65536B_p50_ns' in kv:
            return 65536 / float(kv['65536B_p50_ns']), float(kv['64B_p50_ns'])
    return None


def matrice(nome):
    """(scrittore più carico, lettore più carico, lettore medio) in B a blocchi da 64 B per coppia, e i VCPL, da
    un'uscita di a2/misura.py (righe `coppie_da_<o> p0 ... p7`, parole da 16 bit)."""
    v, par = {}, {}
    try:
        righe_file = open(nome).read().splitlines()
    except (OSError, UnicodeDecodeError):
        print(f'MANCA: non si legge il file {nome}')
        sys.exit(2)
    for r in righe_file:
        x = r.split()
        if len(x) >= 2:
            if x[0] in v and (x[0].startswith('coppie_da_') or x[0] in ('vcpl', 'vcpl_senza_sposta')):
                print(f'MANCA: la riga {x[0]} c\'è due volte in {nome}')
                sys.exit(2)
            v[x[0]] = x[1:]
    for o in range(8):
        if f'coppie_da_{o}' not in v or len(v[f'coppie_da_{o}']) != 8:
            print(f'MANCA: coppie_da_{o} (8 numeri) in {nome}')
            sys.exit(2)
        for q, w in enumerate(v[f'coppie_da_{o}']):
            if not (w.isascii() and w.isdigit()):
                print(f'MANCA: coppie_da_{o} con un numero non valido ({w}) in {nome}')
                sys.exit(2)
            par[(o, q)] = 64 * math.ceil(int(w) * 2 / 64)
    righe = [sum(par[(o, q)] for q in range(8)) for o in range(8)]
    colonne = [sum(par[(o, q)] for o in range(8)) for q in range(8)]
    try:
        vcpl = {'con lo spostamento': int(v['vcpl'][0]), 'senza spostamento': int(v['vcpl_senza_sposta'][0])}
        if min(vcpl.values()) <= 0:
            raise ValueError
    except (KeyError, IndexError, ValueError):
        print(f'MANCA: vcpl e vcpl_senza_sposta (interi positivi) in {nome}')
        sys.exit(2)
    return max(righe), max(colonne), sum(colonne) / 8, vcpl


def main():
    global W_MAX, R_MIN, R_MAX
    vcpl_m, da_altro = None, False
    if '--matrice' in sys.argv:
        j = sys.argv.index('--matrice')
        if j + 1 >= len(sys.argv):
            print('MANCA: il file dopo --matrice')
            sys.exit(2)
        W_MAX, R_MAX, R_MIN, vcpl_m = matrice(sys.argv[j + 1])
        del sys.argv[j:j + 2]
    if '--vcpl-da' in sys.argv:                  # VCPL di un'altra compilazione (lr10: "A2 non toglie niente")
        j = sys.argv.index('--vcpl-da')
        if vcpl_m is None or j + 1 >= len(sys.argv):
            print('MANCA: --vcpl-da vuole --matrice e un file')
            sys.exit(2)
        vcpl_m = matrice(sys.argv[j + 1])[3]
        da_altro = os.path.basename(sys.argv[j + 1])
        del sys.argv[j:j + 2]
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(2)
    m = leggi_righe(sys.argv[1])
    if SCARTATE:
        print(f'Chiamate di misura buttate perché con errori: {len(SCARTATE)} ({", ".join(SCARTATE)})')
    tar = taratura(sys.argv[2] if len(sys.argv) > 2 else os.path.join(QUI, '..', 'risultati', 'taratura.txt'))
    m1 = serve(p50(m, 'M1', 'beat=1'), 'M1 beat=1')
    m2 = serve(p50(m, 'M2', 'beat=1'), 'M2 beat=1')
    a1, b1 = tar[1]
    l_r = m1 * CICLO_NS                              # prudente: con i 5 cicli del generatore
    l_w = (m2 - m1 - b1) * CICLO_NS
    if l_w < 0:
        print(f'AVVISO: M2 - M1 - b(1) = {l_w:.0f} ns, sotto zero (M2 non supera M1 + b(1)): L_w messo a 0')
        l_w = 0.0
    b_r = serve(banda(m, 'M3', 32, 'cresce'), 'M3 in_volo=32 indirizzo=cresce')
    b_w = serve(min(x for x in (banda(m, 'M4', 1, 'cresce'), banda(m, 'M4', 1, 'fisso'), 1e9) if x is not None), 'M4')
    if b_w >= 1e9:
        serve(None, 'M4 in_volo=1')
    print('Ingressi (MISURATO sulla corsa, p50): '
          f'M1 {m1:.0f} cicli, M2 {m2:.0f} cicli, b(1) {b1} cicli (taratura, MISURATO sul modello); '
          f'L_r {l_r:.0f} ns, L_w {l_w:.0f} ns, B_r {b_r:.2f} GB/s (M3, 32 in volo, indirizzi diversi), '
          f'B_w {b_w:.2f} GB/s (M4, il più lento dei due indirizzi)')
    print(f'Byte per ciclo ({"MISURATO, matrice vera" if vcpl_m else "RIPORTATO, fase 2"}): scrittore più carico '
          f'{W_MAX} B; lettore fra {R_MIN:.0f} (medio o media) e {R_MAX} B (più carico). k {K[0]}-{K[1]} e altro socket {DELTA_S_NS[0]:.0f}-{DELTA_S_NS[1]:.0f} ns: STIMATO')
    m2a = p50(m, 'M2_ALTRO', 'beat=1')
    if m2a is not None:
        print(f'Altro nodo NUMA (MISURATO): M2 col buffer sull\'altro nodo {m2a:.0f} cicli, {(m2a - m2) * CICLO_NS:.0f} ns '
              f'in più: da confrontare con i {DELTA_S_NS[1]:.0f} ns usati come caso alto')
    # modo PCIM diretto
    scrivi = l_w + W_MAX / b_w
    lo = (scrivi + 1 * l_r + l_r + R_MIN / b_r) * K[0] + DELTA_S_NS[0]
    hi = (scrivi + 2 * l_r + l_r + R_MAX / b_r) * K[1] + DELTA_S_NS[1]
    print(f'PCIM diretto: t_x(8) fra {lo / 1000:.2f} e {hi / 1000:.2f} µs (STIMATO dai numeri MISURATI) '
          f'[scrittura {scrivi:.0f} ns, attesa {l_r:.0f}-{2 * l_r:.0f} ns, lettura {l_r + R_MIN / b_r:.0f}-'
          f'{l_r + R_MAX / b_r:.0f} ns]')
    # caso pesante con le code (p99 di M1 e M2 al posto delle mediane): con 8 FPGA per ciclo conta la più lenta
    q1, q2 = p50(m, 'M1', 'beat=1', 'p99'), p50(m, 'M2', 'beat=1', 'p99')
    if q1 is not None and q2 is not None:
        qr, qw = q1 * CICLO_NS, max(0.0, (q2 - q1 - b1) * CICLO_NS)
        hq = (qw + W_MAX / b_w + 2 * qr + qr + R_MAX / b_r) * K[1] + DELTA_S_NS[1]
        print(f'PCIM diretto con i p99 di M1 e M2: caso pesante {hq / 1000:.2f} µs (STIMATO) [L_r {qr:.0f} ns, L_w {qw:.0f} ns]')
    risultati = [('PCIM diretto', lo, hi)]
    print(f'TX_NS {lo!r} {hi!r}')
    # modo con l'host: le uscite in memoria host (M5 + W/B_w), poi l'host le porta alle schede (BAR4 o XDMA), poi M8
    m5 = p50(m, 'M5', 'scheda_scrive_host_vede')
    m8 = None
    for pt, kv in m.get('M8', []):
        if 'ns_per_barriera' in kv:
            m8 = float(kv['ns_per_barriera'])
    t4k = p50(m, 'M6', 'bar4_scrivi4K_rileggi')
    if m5 is None or m8 is None:
        print('con l\'host: manca M5 o M8, non calcolato')
    else:
        su = m5 + W_MAX / b_w
        vie = []
        if t4k:
            vie.append(('BAR4', 4096 / t4k, 0.0))
        d = m7_banda(m, 'h2c')
        if d:
            vie.append(('XDMA', d[0], d[1]))
        if not vie:
            print('con l\'host: manca M6 4K e M7, non calcolato')
        for barr, nota in [(m8, '')] + [(x, f', barriera attiva {x / 1000:.0f} µs') for x in M8_ATTIVA_NS]:
            for nome, b, lat in vie:
                lo_h = su + lat + R_MIN / b + barr + DELTA_S_NS[0]
                hi_h = su + lat + R_MAX / b + barr + DELTA_S_NS[1]
                print(f'con l\'host ({nome}, {b:.2f} GB/s{nota}): t_x(8) fra {lo_h / 1000:.2f} e {hi_h / 1000:.2f} µs '
                      f'(STIMATO) [M5 {m5:.0f} ns, M8 {barr:.0f} ns' + (', non misurata' if nota else '') + ']')
                risultati.append((f'con l\'host {nome}' + nota, lo_h, hi_h))
    # soglia della fase 2, da fuori: margini con il t_x stimato al posto dei punti 2 e 10 µs
    sys.path.insert(0, os.path.join(QUI, '..', '..', 'fase2', 'numeri'))
    import soglia
    voci, chip, ops = soglia.leggi(os.path.join(QUI, '..', '..', 'fase2', 'numeri', 'dati.txt'))
    periodo = 1e6 / voci['obiettivo_hz']
    print(f'Soglia (fase 2, numeri/soglia.py da fuori): ciclo RTL {periodo:.2f} µs; budget di scambio del piano v3 '
          f'14,68 µs (STIMATO nel piano v3). Margine = clock x (ciclo - t_x) / VCPL; sopra 1 si arriva all\'obiettivo:')
    if vcpl_m:                                   # con --matrice: il VCPL di quella compilazione
        chi = f'byte di questa compilazione, VCPL di {da_altro}' if da_altro else 'questa compilazione'
        scelti = [{'nome': f'{chi}, {n}', 'vcpl': v} for n, v in vcpl_m.items()]
    else:
        scelti = [c for c in chip if c['nome'] in ('64core-F8-k80', '64core-F8-k96')]
    for c in scelti:
        for nome, lo_, hi_ in risultati:
            casi = []
            for f in (250, 375):
                a, b = (f * (periodo - t / 1000) / c['vcpl'] for t in (lo_, hi_))
                casi.append(f'{f} MHz {b:.2f}-{a:.2f}')
            print(f'  {c["nome"]} (VCPL {c["vcpl"]}), {nome}: ' + ', '.join(casi))
    # lr10 (rischio R5 del piano, sez. 7): il budget, l'obiettivo e i VCPL qui sopra sono di lr10 (VCPL del 64 core al
    # carico per core di lr10), ma i byte scambiati sono del 64 core. lr10 non ha FNX-IR: i suoi byte si stimano dal
    # 64 core in proporzione alla grandezza, cioè alle istruzioni x86 per ciclo (lr10_x86 RIPORTATO da Parendi, x86 del
    # 64 core MISURATO, dati.txt della fase 2). t_x è lineare nel fattore f dei byte: t = a + f x b.
    c64 = next((c for c in chip if c['nome'] == '64core-F8-k96'), None)
    if c64 is None or 'lr10_x86' not in voci:
        print('MANCA: lr10_x86 o la riga del 64 core in dati.txt')
        sys.exit(2)
    f = voci['lr10_x86'] / c64['x86']
    a_lo, b_lo = l_w + 2 * l_r, W_MAX / b_w + R_MIN / b_r
    a_hi, b_hi = K[1] * (l_w + 3 * l_r) + DELTA_S_NS[1], K[1] * (W_MAX / b_w + R_MAX / b_r)
    lo_l, hi_l = a_lo + f * b_lo, a_hi + f * b_hi
    print(f'lr10, byte del 64 core x {f:.2f} (R5, STIMATO): PCIM diretto t_x(8) fra {lo_l / 1000:.2f} e '
          f'{hi_l / 1000:.2f} µs')
    # caso pesante con il lettore più carico alla media (quello che la matrice 8 x 8 vera può togliere, R4)
    print(f'lr10 caso pesante con il lettore medio invece del massimo: '
          f'{(a_hi + f * K[1] * (W_MAX / b_w + R_MIN / b_r)) / 1000:.2f} µs (STIMATO)')
    # Seconda stima, meno prudente: nella fase 2 (docs/rtl-fpga/fase2/FRA-FPGA.md, F = 8, MISURATO) le parole
    # scambiate crescono meno delle operazioni: Rocket grande 32.565 operazioni e 3.291 parole, 64 core 1.470.854 e
    # 34.865 (REGISTRI.md). Esponente p = ln(parole) / ln(operazioni) fra i due; fattore di lr10 f ** p (STIMATO).
    p_rent = math.log(34865 / 3291) / math.log(1470854 / 32565)
    f2 = f ** p_rent
    print(f'lr10, byte del 64 core x {f2:.2f} (crescita della fase 2, esponente {p_rent:.2f}, STIMATO): PCIM diretto '
          f't_x(8) fra {(a_lo + f2 * b_lo) / 1000:.2f} e {(a_hi + f2 * b_hi) / 1000:.2f} µs')
    for c in scelti:
        casi, fmax = [], []
        for fr in (250, 375):
            a, b = (fr * (periodo - t / 1000) / c['vcpl'] for t in (lo_l, hi_l))
            casi.append(f'{fr} MHz {b:.2f}-{a:.2f}')
            tmax = (periodo - c['vcpl'] / fr) * 1000            # ns: t_x più alto che dà margine 1
            fmax.append(f'{fr} MHz {(tmax - a_lo) / b_lo:.2f} e {(tmax - a_hi) / b_hi:.2f}')
        print(f'lr10 {c["nome"]} (VCPL {c["vcpl"]}), PCIM diretto: ' + ', '.join(casi))
        print(f'lr10 {c["nome"]}, fattore massimo dei byte per margine 1 (caso leggero e pesante): ' + ', '.join(fmax))


if __name__ == '__main__':
    main()
