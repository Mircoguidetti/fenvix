"""Test del risveglio dei moduli spenti (docs/rtl-fpga/idee-fable/PIANO-RISVEGLIO.md).

Un modulo di S si "sveglia" quando una sua porta messa a costante dal knock-out (porte di knockout.costanti_di, nate
dentro S) è diversa dalla costante presa dal carico A.

Uso: /home/claude/strumenti/venv/bin/python -I risveglio.py A.fnx A.ist.json B.fnx test3-knockout.json \
         test3-due-rocket.json ROM_DIR USCITA.json [--riprendi]
  --riprendi: riusa K_S e i carichi già scritti in USCITA.json (passi 1-4) e rifà solo S' e i conti.
  ROM_DIR = uscita di genera_risveglio.sh (ROM_DIR/Cn/rom.img); servono anche le ROM di A e B
  (strumenti/src-rocket/rom-prova64/rom.img e rom-prova64fpu/rom.img).
"""
import json
import os
import re
import struct
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import knockout as KO  # noqa: E402

ROM_A = '/home/claude/strumenti/src-rocket/rom-prova64/rom.img'
ROM_B = '/home/claude/strumenti/src-rocket/rom-prova64fpu/rom.img'
MMIO = 'mmio_mem/srams/mem'          # come fase1/prova_rocket.py MEMORIA_MMIO: parole da 64 bit
FINE = 0xC0FFEE01
CARICHI = ('C0', 'C1', 'C2', 'C3', 'C4', 'C5', 'C6', 'C7', 'C8')
TENUTO_FUORI = 'C8'
N_MAX = 600_000                      # limite di sicurezza: un carico che non finisce si scrive come tale
KS_PROVA = tuple(range(9, 17))       # k per la compilazione di S' (come due_rocket.py, k fino a 16)
C_PRUDENTE = 266


class ErroreRisveglio(Exception):
    pass


# ---------- ROM nel .fnx ----------

RIGA_COST = re.compile(r'^%(\d+) = const 64 #(\d+)$')


def parole(b):
    b = b + bytes(-len(b) % 8)
    return [struct.unpack('<Q', b[i:i + 8])[0] for i in range(0, len(b), 8)]


def trova_rom(testo, rom_a):
    """-> (numeri dei 512 valori della ROM, parola 0 per prima; byte del DTB). Cerca nel .fnx la serie di costanti a
    64 bit, con numeri consecutivi decrescenti, uguale alle parole intere del programma di A."""
    cost = {}
    for riga in testo.split('\n'):
        mm = RIGA_COST.match(riga)
        if mm:
            cost[int(mm.group(1))] = int(mm.group(2))
    w = parole(rom_a[:len(rom_a) // 8 * 8])
    trovati = [i for i, v in cost.items() if v == w[0] and all(cost.get(i - j) == w[j] for j in range(len(w)))]
    if len(trovati) != 1:
        raise ErroreRisveglio(f'ROM di A trovata {len(trovati)} volte nel .fnx')
    ids = [trovati[0] - j for j in range(512)]
    if any(i not in cost for i in ids):
        raise ErroreRisveglio('la ROM nel .fnx non ha 512 costanti consecutive')
    b = b''.join(struct.pack('<Q', cost[i]) for i in ids)
    dtb = b[len(rom_a):]
    if dtb[:4] != b'\xd0\x0d\xfe\xed':
        raise ErroreRisveglio('dopo il programma di A non c\'è il DTB')
    dimensione = struct.unpack('>I', dtb[4:8])[0]          # totalsize dell'intestazione FDT
    return ids, dtb[:dimensione]


def metti_rom(testo, ids, rom, dtb):
    contenuto = rom + dtb
    if len(contenuto) > 4096:
        raise ErroreRisveglio(f'ROM di {len(contenuto)} byte: oltre 4.096 la struttura del .fnx cambia')
    w = parole(contenuto + bytes(4096 - len(contenuto)))
    nuovo = dict(zip(ids, w))
    righe = []
    for riga in testo.split('\n'):
        mm = RIGA_COST.match(riga)
        if mm and int(mm.group(1)) in nuovo:
            riga = f'%{mm.group(1)} = const 64 #{nuovo[int(mm.group(1))]}'
        righe.append(riga)
    return '\n'.join(righe)


# ---------- porte a costante e corsa ----------

def porte_costanti(f, m, S, cost):
    """[(istanza di S, chiave della porta, valore FNX-IR, costante)] per le porte nate dentro S (come costanti_di)."""
    pp = KO.porte_per_istanza(m)
    out = []
    for p in sorted(S):
        for q, v in sorted(pp.get(p, {}).items()):
            ist = KO.istanza_valore(f, m, v)
            if ist is not None and KO.dentro(ist, p):
                out.append((p, f'{p}|{q}', v, cost[v]))
    return out


def corsa(f, porte, n_max, K, fine=True):
    """Interprete da 0. -> {'N': ciclo della fine o None, 'controllo', 'segno', 'ultimo_diverso': ultimo ciclo con una
    porta diversa dalla costante (None se mai), 'sveglie': {istanza: {'primo': primo ciclo >= K, 'cicli': quanti >= K}}}.
    Con fine=True si ferma al ciclo in cui la parola 0 dell'MMIO vale 0xC0FFEE01 (letta dopo il fronte)."""
    g = KO.fnx.leggi_testo(f.testo())
    usc = {}
    for j, (_p, ch, v, _c) in enumerate(porte):
        if v in g.nodi:
            usc[ch] = f'__porta{j}'
            g.uscita(usc[ch], v)
        elif v not in g.regs:
            raise ErroreRisveglio(f'porta {ch}: valore né operazione né registro')
    it = KO.interprete.Interprete(g, 'generato')
    mmio = [i for i, d in g.mems.items() if d['nome'] == MMIO] if fine else []
    if fine and len(mmio) != 1:
        raise ErroreRisveglio('memoria MMIO non trovata')
    sveglie, ultimo, N = {}, None, None
    for k in range(n_max + 1):
        it.imposta({'reset': KO.reset(k)})
        o = it.valuta()
        for p, ch, v, c in porte:
            val = o[usc[ch]] if ch in usc else it.R[v]
            if val != c:
                ultimo = k
                if k >= K:
                    s = sveglie.setdefault(p, {'primo': k, 'cicli': 0})
                    if s.get('ultimo_ciclo') != k:
                        s['cicli'] += 1
                        s['ultimo_ciclo'] = k
        it.fronte()
        if fine and it.M[mmio[0]][0] & 0xFFFFFFFF == FINE:
            N = k
            break
    for s in sveglie.values():
        s.pop('ultimo_ciclo', None)
    out = {'N': N, 'ultimo_diverso': ultimo, 'sveglie': sveglie}
    if fine:
        out['controllo'] = it.M[mmio[0]][0] >> 32
        out['segno'] = it.M[mmio[0]][1] & 0xFFFFFFFF
    return out


# ---------- valori attesi (rifatti in Python) ----------

M32 = 0xFFFFFFFF


def lavoro(n):
    """il lavoro di A (fase1/rocket/prova/main.c) con n elementi, a 32 bit."""
    x, a = 12345, []
    for _ in range(n):
        x = (x * 1103515245 + 12345) & M32
        a.append(x >> 7)
    a.sort()
    s = 0
    for i, v in enumerate(a):
        s = (s * 31 + (v ^ (v // (i + 1))) + v % 97) & M32
    cont = 7
    for v in a:
        cont = (cont + (v & 0xFF)) & M32
    return s ^ cont


def f32(v):
    return struct.unpack('<f', struct.pack('<f', v))[0]


def atteso(c):
    """-> (valore di controllo, segno) del carico c (casi/risveglio/main.c)."""
    s, segno = 0, 0
    if c == 'C1':
        d = f32(1.5) * f32(0.1)                 # esatto in double (24 + 24 bit)
        segno = struct.unpack('<I', struct.pack('<f', f32(d + 2.25)))[0]
    elif c == 'C2':
        segno = 1
    elif c == 'C3':
        segno = 0x330
    elif c == 'C4':
        segno = 0x40
    elif c == 'C5':
        segno = 0x50                            # lettura tornata senza eccezione (0x55 con eccezione)
    elif c == 'C7':
        x = 12345
        for _ in range(4400):
            x = (x * 1103515245 + 12345) & M32
            b = x >> 7
            s = (s * 31 + (b ^ (b % 97))) & M32
    elif c == 'C8':
        a = [(i * 2654435761) & M32 for i in range(3072)]
        b = [0] * 3072
        for blk in range(0, 3072, 64):
            for i in range(64):
                b[3072 - 64 - blk + i] = a[blk + i] ^ blk
        for i in range(0, 3072, 3):
            s = (s + b[i] + (a[i] >> 3)) & M32
    return s ^ lavoro(200 if c == 'C6' else 48), segno


# ---------- conto del guadagno ----------

def guadagno_ritorno(N, K_S, t, P, D, c_i, c_s):
    """(a): spenti da K_S, al risveglio t si torna all'intero dall'ultimo punto salvato e si resta interi."""
    if t is None:
        costo = K_S * c_i + (N - K_S) * c_s
    else:
        spreco = min(P, t - K_S) + D
        costo = K_S * c_i + (t - K_S) * c_s + spreco * c_i + (N - t) * c_i
    return N * c_i / costo


def guadagno_core(intero, spento, C=None):
    """migliore copie / (k × VCPL) di ognuno (M1), come due_rocket.py."""
    def v(tab):
        return max(((1 / (int(k) * x['vcpl'])) if C is None else (C // int(k)) / x['vcpl'])
                   for k, x in tab.items() if x['sta'])
    return v(spento) / v(intero)


def scrivi(out, percorso):
    json.dump(out, open(percorso, 'w'), indent=1, sort_keys=True)


def main():
    A, MA, B, J, D2, ROMS, OUT = sys.argv[1:8]
    riprendi = '--riprendi' in sys.argv[8:]
    t0 = time.time()
    testo_a = open(A).read()
    fA = KO.fnx.leggi_testo(testo_a)
    m = json.load(open(MA))
    r = json.load(open(J))
    d2 = json.load(open(D2))
    S = set(r['AB']['spente_alte'])
    NA, KA = r['A']['N'], r['A']['K']
    trA = KO.traccia(fA, m, NA, KA)
    cost, _ = KO.costanti_di(fA, m, S, trA)
    ingr, _ = KO.ingressi_di(fA, m, S)
    porte = porte_costanti(fA, m, S, cost)
    out = {'S': len(S), 'porte_a_costante': len(porte)}
    vecchio = json.load(open(OUT)) if riprendi else None
    # 1. ROM nel .fnx: la ROM di B messa nel .fnx di A deve dare esattamente B.fnx
    ids, dtb = trova_rom(testo_a, open(ROM_A, 'rb').read())
    if metti_rom(testo_a, ids, open(ROM_B, 'rb').read(), dtb) != open(B).read():
        raise ErroreRisveglio('ROM di B nel .fnx di A diverso da B.fnx: il metodo non vale')
    out['rom_nel_fnx'] = {'valori': [ids[-1], ids[0]], 'dtb_byte': len(dtb), 'controllo_con_B': 'uguale'}
    print('ROM nel .fnx: controllo con B uguale', flush=True)
    # 2. K_S da A e B
    fB = KO.fnx.leggi_testo(open(B).read())
    if vecchio is not None:
        out.update({k: vecchio[k] for k in ('K_S', 'A', 'B', 'carichi')})
        if set(out['carichi']) != set(CARICHI):
            raise ErroreRisveglio('--riprendi: mancano carichi in ' + OUT)
        testi = {c: metti_rom(testo_a, ids, open(os.path.join(ROMS, c, 'rom.img'), 'rb').read(), dtb)
                 for c in CARICHI}
        K_S, cA, cB = out['K_S'], out['A'], out['B']
        print(f'ripreso da {OUT}: K_S = {K_S}, carichi già misurati', flush=True)
    else:
        K_S, cA, cB, testi = passi_1_4(out, OUT, fA, fB, m, S, cost, ingr, porte, testo_a, ids, dtb, ROMS, t0)
    controlla_carichi(out)
    seguito(out, OUT, fA, fB, m, S, trA, testi, cA, cB, K_S, d2, t0)


def passi_1_4(out, OUT, fA, fB, m, S, cost, ingr, porte, testo_a, ids, dtb, ROMS, t0):
    cA, cB = corsa(fA, porte, N_MAX, 0), corsa(fB, porte, N_MAX, 0)
    K_S = max(cA['ultimo_diverso'] or 0, cB['ultimo_diverso'] or 0) + 1
    out['K_S'] = K_S
    out['A'] = {'N': cA['N'], 'ultimo_diverso': cA['ultimo_diverso']}
    out['B'] = {'N': cB['N'], 'ultimo_diverso': cB['ultimo_diverso']}
    for nome, f, N in (('A', fA, cA['N']), ('B', fB, cB['N'])):
        g, _ = KO.knockout(f, m, S, cost, ingr)
        out[nome]['primo_diverso_da_K_S'] = KO.confronta(f, g, N, K_S)[0]
        if out[nome]['primo_diverso_da_K_S'] is not None:
            raise ErroreRisveglio(f'{nome} non è uguale all\'originale da K_S = {K_S}')
    print(f'K_S = {K_S}; A e B uguali all\'originale da K_S; {time.time() - t0:.0f} s', flush=True)
    scrivi(out, OUT)
    # 3-4. i carichi
    out['carichi'] = {}
    testi = {}
    for c in CARICHI:
        t1 = time.time()
        testi[c] = metti_rom(testo_a, ids, open(os.path.join(ROMS, c, 'rom.img'), 'rb').read(), dtb)
        f = KO.fnx.leggi_testo(testi[c])
        x = corsa(f, porte, N_MAX, K_S)
        val, seg = atteso(c)
        x['controllo_atteso'], x['segno_atteso'] = val, seg
        x['valido'] = x['N'] is not None and x['controllo'] == val and x['segno'] == seg
        if x['valido']:
            g, _ = KO.knockout(f, m, S, cost, ingr)
            x['primo_diverso'], x['cosa_diverso'] = KO.confronta(f, g, x['N'], K_S)
            primo_sveglio = min((s['primo'] for s in x['sveglie'].values()), default=None)
            x['primo_sveglio'] = primo_sveglio
            # controllo incrociato: il knock-out può divergere solo dopo (o quando) qualcosa si sveglia
            x['incrocio_ok'] = (x['primo_diverso'] is None) or (primo_sveglio is not None and
                                                                 x['primo_diverso'] >= primo_sveglio)
        x['secondi'] = round(time.time() - t1)
        out['carichi'][c] = x
        print(c, json.dumps({k: x.get(k) for k in ('N', 'valido', 'controllo', 'segno', 'primo_diverso', 'incrocio_ok',
                                                   'sveglie', 'secondi')}), flush=True)
        scrivi(out, OUT)
    return K_S, cA, cB, testi


def controlla_carichi(out):
    """un carico non valido o con il controllo incrociato fallito ferma tutto: "non sveglia" vale solo per un carico
    che ha fatto la sua funzione e il cui knock-out non diverge senza un risveglio."""
    for c in CARICHI:
        x = out['carichi'][c]
        if not x['valido']:
            raise ErroreRisveglio(f'{c} non valido (fine {x["N"]}, controllo {x.get("controllo")}, segno '
                                  f'{x.get("segno")}): si sistema il carico prima di dare risultati')
        if not x['incrocio_ok']:
            raise ErroreRisveglio(f'{c}: il knock-out diverge al ciclo {x["primo_diverso"]} prima di ogni risveglio')


def seguito(out, OUT, fA, fB, m, S, trA, testi, cA, cB, K_S, d2, t0):
    # 5. S' senza le istanze svegliate da C0-C7; C8 tenuto fuori
    svegliate = sorted({p for c in CARICHI if c != TENUTO_FUORI for p in out['carichi'][c]['sveglie']})
    S1 = S - set(svegliate)
    out['S_primo'] = {'tolte': svegliate, 'istanze': len(S1)}
    cost1, _ = KO.costanti_di(fA, m, S1, trA)
    ingr1, _ = KO.ingressi_di(fA, m, S1)
    prove = {}
    for nome, f, N in [('A', fA, cA['N']), ('B', fB, cB['N'])] + [
            (c, KO.fnx.leggi_testo(testi[c]), out['carichi'][c]['N']) for c in CARICHI]:
        g, _ = KO.knockout(f, m, S1, cost1, ingr1)
        prove[nome] = KO.confronta(f, g, N, K_S)
        print('S\'', nome, prove[nome], flush=True)
    out['S_primo']['primo_diverso'] = {k: v[0] for k, v in prove.items()}
    sveglie_c8 = sorted(set(out['carichi'][TENUTO_FUORI]['sveglie']) & S1)
    out['S_primo']['tenuto_fuori_sveglia'] = sveglie_c8
    out['S_primo']['tenuto_fuori_regge'] = prove[TENUTO_FUORI][0] is None and not sveglie_c8
    if any(v[0] is not None for k, v in prove.items() if k != TENUTO_FUORI):
        raise ErroreRisveglio(f'S\' diverge su un carico da cui è costruito: {out["S_primo"]["primo_diverso"]}')
    scrivi(out, OUT)
    insiemi = [('S_primo', S1)]
    if not out['S_primo']['tenuto_fuori_regge']:
        # S'': tolto anche quello che sveglia C8; provvisorio, non più provato su un carico tenuto fuori
        S2 = S1 - set(sveglie_c8)
        c2, _ = KO.costanti_di(fA, m, S2, trA)
        i2, _ = KO.ingressi_di(fA, m, S2)
        g, _ = KO.knockout(KO.fnx.leggi_testo(testi[TENUTO_FUORI]), m, S2, c2, i2)
        out['S_secondo'] = {'tolte_in_piu': sveglie_c8, 'istanze': len(S2), 'provvisorio': True,
                            'primo_diverso_C8': KO.confronta(KO.fnx.leggi_testo(testi[TENUTO_FUORI]), g,
                                                             out['carichi'][TENUTO_FUORI]['N'], K_S)[0]}
        insiemi.append(('S_secondo', S2))
        scrivi(out, OUT)
    # compilazione (con e senza ingressi per l'host) a k = 9-16, intero dalla corsa di due_rocket.py
    import due_rocket
    intero = {k: x for k, x in d2['M1']['intero'].items() if int(k) <= 16}
    for chiave, Sx in insiemi:
        cx, _ = KO.costanti_di(fA, m, Sx, trA)
        ix, _ = KO.ingressi_di(fA, m, Sx)
        con, _ = KO.knockout(fA, m, Sx, cx, ix)
        senza, _ = KO.knockout(fA, m, Sx, cx)
        out[chiave]['compilato'] = {}
        for nome, g in (('con_ingressi', con), ('senza_ingressi', senza)):
            tab = {str(k): due_rocket.misura(g, k) for k in KS_PROVA}
            out[chiave]['compilato'][nome] = {
                'tabella': tab, 'guadagno_C_libero': guadagno_core(intero, tab),
                'guadagno_C_266': guadagno_core(intero, tab, C_PRUDENTE)}
            print(chiave, nome, out[chiave]['compilato'][nome]['guadagno_C_libero'],
                  out[chiave]['compilato'][nome]['guadagno_C_266'], flush=True)
            scrivi(out, OUT)
    # (a) ritorno all'intero, per carico, con S (c_i, c_s: k migliore con C = 266 di due_rocket.py)
    c_i = 14 * d2['M1']['intero']['14']['vcpl']
    c_s = 11 * d2['M1']['spento']['11']['vcpl']
    out['ritorno'] = {'c_i': c_i, 'c_s': c_s, 'carichi': {}}
    for c in CARICHI:
        x = out['carichi'][c]
        t = x['primo_sveglio']
        out['ritorno']['carichi'][c] = {
            'N': x['N'], 't': t, 't_su_N': None if t is None else t / x['N'],
            'guadagno': {f'P{P}_D{Dd}': guadagno_ritorno(x['N'], K_S, t, P, Dd, c_i, c_s)
                         for P in (1000, 10000) for Dd in (0, 1000)},
            'caso_peggiore_t_K_S': {f'P{P}_D{Dd}': guadagno_ritorno(x['N'], K_S, K_S, P, Dd, c_i, c_s)
                                    for P in (1000, 10000) for Dd in (0, 1000)}}
    out['secondi'] = round(time.time() - t0)
    scrivi(out, OUT)
    print('fine', out['secondi'], 's', flush=True)


if __name__ == '__main__':
    main()
