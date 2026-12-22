"""Prove della CL della fase 3 (P9, docs/rtl-fpga/fase3/P9-shell-F2-piano.md §4), tutte in Verilator.

1. Prove a caso: programmi di `genera.py` (anche i larghi, anche 2 FPGA) caricati con XDMA, corsi via OCL, scambi
   con fnxh_xsend: traccia ciclo per ciclo e stato uguali al modello a ogni Vcycle, e tutto lo stato letto con XDMA.
2. Prove dirette (`prova_*`): registri OCL, corsie e byte enable, finestra, AxSIZE e burst, lunghezze, avvio per le
   tre strade, arbitro, tempi della shell (8 µs dall'invio), BAR4, buffer degli XSEND pieno, reset, comandi a motore
   in corsa, mappa dei registri in un solo posto, funzioni copiate da banco.cpp uguali.

Uso: python test_cl.py [--caso N] [--seme S] [--solo NOME]   (--caso 0: solo le prove dirette)
"""
import argparse
import ctypes
import os
import re
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import genera  # noqa: E402
import rtl  # noqa: E402
import rtl_cl  # noqa: E402

FASE3 = os.path.dirname(QUI)
DOCS = os.path.normpath(os.path.join(FASE3, '..', '..', '..', 'docs', 'rtl-fpga'))
u32, u64 = ctypes.c_uint32, ctypes.c_uint64

# mappa (fnx_cl_mappa.h): letta dal file, così le prove usano gli stessi numeri dell'host
MAPPA = {}
for riga in open(os.path.join(FASE3, 'host', 'fnx_cl_mappa.h')):
    m_ = re.match(r'#define\s+(\w+)\s+(0x[0-9A-Fa-f]+|\d+)u?\b', riga)
    if m_:
        MAPPA[m_.group(1)] = int(m_.group(2), 0)
G = MAPPA
FNXH = dict(OK=0, EPIATTAFORMA=1, ETEMPO=2, EAVVIO=3, ECL=4, EMACCHINA=5, EID=6, EARGOMENTI=7)


def ind(c, sp, off):
    return (c << 20) | (sp << 18) | off


def A_MACCH(k):
    return 0x80000000 | k


def byte(a):
    return a << 3


def _T():
    os.environ['FNX_ISA'] = '2'
    sys.path.insert(0, os.path.join(FASE3, 'modello', 'test'))
    import test_modello as T
    return T


def macchina(vcpl=None, prog=None, W=64, seme=7):
    T = _T()
    prog = prog if prog is not None else [('ADD', dict(rd=5, a=1, b=1))]
    p = T.programma({(0, 0): {'prog': prog, 'init': [(1, 0x1234)]}}, L=6, W=W, vcpl=vcpl)
    return rtl_cl.Macchina(p, seme=seme)


class Porta:
    """accesso diretto dalla Python alla piattaforma (finta) e all'host di una Macchina della CL"""

    def __init__(self, m):
        self.m, self.so = m, m.so
        assert self.so.pf_scegli(0) == 0

    def w(self, off, v):
        assert self.so.pf_ocl_scrivi(off, v) == 0, self.so.br_finta_errore()

    def r(self, off):
        x = u32()
        assert self.so.pf_ocl_leggi(off, ctypes.byref(x)) == 0, self.so.br_finta_errore()
        return x.value

    # chiamate XDMA da al più 8 KB, come fa l'host; intero=True: una chiamata sola (prova dei tempi)
    def dma_w(self, off, dati, atteso=0, intero=False):
        dati = bytes(dati)
        passo = len(dati) if intero else 8192
        for i in range(0, len(dati), max(1, passo)):
            pezzo = dati[i:i + passo]
            b = (ctypes.c_uint8 * len(pezzo)).from_buffer_copy(pezzo)
            r = self.so.pf_dma(0, b, len(pezzo), off + i)
            assert r == atteso, (r, self.so.br_finta_errore())

    def dma_r(self, off, n, atteso=0, intero=False):
        passo = n if intero else 8192
        out = b''
        for i in range(0, n, max(1, passo)):
            k = min(passo, n - i)
            b = (ctypes.c_uint8 * k)()
            r = self.so.pf_dma(1, b, k, off + i)
            assert r == atteso, (r, self.so.br_finta_errore())
            out += bytes(b)
        return out

    def bar4_w(self, off, dati):
        b = (ctypes.c_uint8 * len(dati)).from_buffer_copy(bytes(dati))
        assert self.so.pf_bar4_scrivi(off, b, len(dati)) == 0, self.so.br_finta_errore()

    def bar4_r32(self, off):
        x = u32()
        assert self.so.pf_bar4_leggi32(off, ctypes.byref(x)) == 0, self.so.br_finta_errore()
        return x.value

    def hw(self, a, d):
        assert self.so.fnxh_scrivi(0, a, d) == 0

    def hr(self, a):
        x = u64()
        assert self.so.fnxh_leggi(0, a, ctypes.byref(x)) == 0
        return x.value

    def err_cl(self):
        return self.r(G['OCL_ERRORI'])

    def err_m(self):
        return self.r(G['OCL_MACCH'] + 4 * G['M_ERR'])

    def spegni(self):
        self.w(G['OCL_ERRORI'], 0xF)
        self.w(G['OCL_MACCH'] + 4 * G['M_ERR'], 0x1F)
        assert self.err_cl() == 0 and self.err_m() == 0

    def durante(self, ops):
        x = (u32 * (3 * len(ops)))(*[v for op in ops for v in op])
        self.so.br_durante(x, len(ops))

    def durante_ris(self):
        x = (u32 * 64)()
        n = self.so.br_durante_ris(x, 64)
        return list(x[:n])

    def nvc(self):
        return self.r(G['OCL_MACCH'] + 4 * G['M_NVC'])

    def stato(self):
        return self.r(G['OCL_MACCH'] + 4 * G['M_STATO'])

    def aspetta(self, n0, ns=10**8):
        return self.so.fnxh_aspetta(0, n0, ns)


def parole64(vals):
    return b''.join(int(v).to_bytes(8, 'little') for v in vals)


def da_parole(b):
    return [int.from_bytes(b[i:i + 8], 'little') for i in range(0, len(b), 8)]


# ---------------------------------------------------------------------------------------------- prove dirette
def prova_mappa():
    """gli offset dei registri OCL e i bit degli errori sono gli stessi in fnx_cl.sv, fnx_cl_mappa.h e CL.md"""
    sv = open(os.path.join(FASE3, 'rtl', 'fnx_cl.sv')).read()
    lp = {n: int(v, 16) for n, v in re.findall(r"(OCL_\w+) = 32'h([0-9A-Fa-f]+)", sv)}
    assert lp, 'localparam OCL_* non trovati'
    for n, v in lp.items():
        assert G[n] == v, (n, v, G.get(n))
    assert int(re.search(r"(?<!\w)ID = 32'h([0-9A-Fa-f_]+)", sv).group(1).replace('_', ''), 16) == G['CL_ID']
    assert int(re.search(r"(?<!\w)VERSIONE = 32'd(\d+)", sv).group(1)) == G['CL_VERSIONE']
    nomi = [n for n in G if n.startswith('OCL_')]
    assert sorted(nomi) == sorted(lp), (sorted(nomi), sorted(lp))
    # i bit degli errori: commento di fnx_cl.sv "0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst"
    assert (G['CLE_PARZIALE'], G['CLE_FUORI'], G['CLE_AVVIO'], G['CLE_BURST']) == (1, 2, 4, 8)
    assert '// 0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst' in sv
    cl = os.path.join(DOCS, 'contratti', 'CL.md')
    if os.path.exists(cl):
        t = open(cl).read()
        # ogni offset nella sua riga della tabella, con il nome giusto (B5 del giro 1: non solo l'offset)
        nome_in_riga = {'OCL_ID': 'identità', 'OCL_VERSIONE': 'versione della CL', 'OCL_ERRORI': 'errori della CL',
                        'OCL_PAROLE': 'parole scritte dal PCIS', 'OCL_IND_ADDR': 'indirizzo indiretto',
                        'OCL_IND_WLO': 'da scrivere, parte bassa', 'OCL_IND_WHI': 'da scrivere, parte alta',
                        'OCL_IND_CMD': 'comando', 'OCL_IND_RLO': 'dato letto, parte bassa',
                        'OCL_IND_RHI': 'dato letto, parte alta', 'OCL_MACCH': 'registro k della macchina'}
        assert sorted(nome_in_riga) == sorted(nomi), sorted(nomi)
        for n in nomi:
            off = G[n]
            righe = [r for r in t.split('\n') if re.match(rf'\|\s*`?0x{off:02X}\b', r)]
            assert len(righe) == 1, f'{n} = 0x{off:02X}: {len(righe)} righe nella tabella di CL.md'
            assert nome_in_riga[n] in righe[0], f'{n} = 0x{off:02X}: la riga di CL.md non dice "{nome_in_riga[n]}"'


def prova_copie_uguali():
    """confronta_traccia, reg e confronta_stato di banco_cl.cpp sono il testo di banco.cpp (scelta S2 del piano)"""
    def funzione(src, firma):
        i = src.index('    ' + firma)
        return src[i:src.index('\n    }\n', i)]
    a = open(os.path.join(QUI, 'banco.cpp')).read()
    b = open(os.path.join(QUI, 'banco_cl.cpp')).read()
    for f in ('void confronta_traccia()', 'uint32_t reg(const Viste', 'void confronta_stato(bool n1)'):
        assert funzione(a, f) == funzione(b, f), f'{f}: diversa da banco.cpp'


def prova_registri_ocl():
    m = macchina()
    P = Porta(m)
    assert P.r(G['OCL_ID']) == G['CL_ID'] and P.r(G['OCL_VERSIONE']) == G['CL_VERSIONE']
    assert P.err_cl() == 0
    # parole scritte dal PCIS nel caricamento: un core del programma su NX*NY = 1, programma + tabella e lunghezza
    # (33) + registri (2.048) + memoria (W)
    np_ = len(m.p.core[(0, 0)]['prog'])
    assert P.r(G['OCL_PAROLE']) == np_ + 33 + 2048 + m.p.W, (P.r(G['OCL_PAROLE']), np_)
    for off, v in ((G['OCL_IND_ADDR'], 0x1234_5678), (G['OCL_IND_WLO'], 0x9ABC_DEF0), (G['OCL_IND_WHI'], 0x0F0F_0F0F)):
        P.w(off, v)
        assert P.r(off) == v
    assert P.r(G['OCL_IND_CMD']) == 0
    # posti senza registro: leggono 0, una scrittura non fa niente
    vcpl = P.r(G['OCL_MACCH'])
    for off in (0x28, 0x2C, 0x3C, 0x80, 0x84, 0x100, 0x1000, 0x41, 0x42, 0x3FFFFFC, 0xFFFFFFFC):
        assert P.r(off) == 0, hex(off)
        P.w(off, 0xFFFFFFFF)
    assert P.r(G['OCL_IND_ADDR']) == 0x1234_5678 and P.r(G['OCL_IND_WLO']) == 0x9ABC_DEF0
    assert P.r(G['OCL_MACCH']) == vcpl and P.err_cl() == 0 and P.err_m() == 0
    # 0x40 + 4k = registro k della macchina, come l'accesso indiretto
    for k in range(16):
        assert P.r(G['OCL_MACCH'] + 4 * k) == P.hr(A_MACCH(k)) & 0xFFFFFFFF, k
    P.w(G['OCL_MACCH'], 77)
    assert P.hr(A_MACCH(0)) == 77
    P.hw(A_MACCH(0), vcpl)
    assert P.r(G['OCL_MACCH']) == vcpl
    # accesso indiretto: 64 bit nei due sensi (programma, tutti i 64 bit)
    a = ind(0, 2, 3000)
    P.hw(a, 0xFEDC_BA98_7654_3210)
    assert P.hr(a) == 0xFEDC_BA98_7654_3210
    assert (P.r(G['OCL_IND_RLO']), P.r(G['OCL_IND_RHI'])) == (0x7654_3210, 0xFEDC_BA98)


def prova_corsie():
    """byte enable: corsie intere scritte, a 0 saltate, parziali scartate con il bit 0; il contatore conta le scritte"""
    m = macchina()
    P = Porta(m)
    a = ind(0, 0, 1700)
    base = [0x100 + i for i in range(8)]
    for i, v in enumerate(base):
        P.hw(a + i, v)
    n0 = P.r(G['OCL_PAROLE'])
    # corsia 0 parziale (byte 4-7)
    P.bar4_w(byte(a) + 4, b'\x11\x22\x33\x44')
    assert P.err_cl() == G['CLE_PARZIALE']
    assert [P.hr(a + i) for i in range(8)] == base and P.r(G['OCL_PAROLE']) == n0
    P.spegni()
    # corsie 1 e 2 intere, le altre a 0
    P.bar4_w(byte(a + 1), parole64([0x1AAAA, 0x0BBBB]))
    assert P.err_cl() == 0 and P.r(G['OCL_PAROLE']) == n0 + 2
    assert [P.hr(a + i) for i in range(8)] == [base[0], 0x1AAAA, 0x0BBBB] + base[3:]
    # misto: byte 4-23 = corsia 0 parziale, 1 e 2 intere
    P.bar4_w(byte(a) + 4, b'\x99' * 4 + parole64([0x0CCCC, 0x1DDDD]))
    assert P.err_cl() == G['CLE_PARZIALE'] and P.r(G['OCL_PAROLE']) == n0 + 4
    assert [P.hr(a + i) for i in range(3)] == [base[0], 0x0CCCC, 0x1DDDD]
    P.spegni()
    # la CPU spezza BAR4 in pezzi da 4 byte: tutte le corsie parziali; fnxh_scrivi_bar4 torna errore (R8)
    m.so.br_finta_opzioni(3, 1)
    m.so.br_limite(2_000_000)                 # un'attesa senza fine diventa un errore della piattaforma
    d = (u64 * 8)(*[0x15555] * 8)
    r = m.so.fnxh_scrivi_bar4(0, a, d, 8, 200000)
    m.so.br_limite(0)
    m.so.br_finta_opzioni(3, 0)
    assert r == FNXH['ECL'], r                # la corsia scartata accende il bit 0: l'host lo vede durante l'attesa
    assert P.err_cl() & G['CLE_PARZIALE']
    assert [P.hr(a + i) for i in range(3)] == [base[0], 0x0CCCC, 0x1DDDD]
    P.spegni()
    # una scrittura postata che non arriva mai (persa nella shell): nessun errore, il contatore non sale; l'host esce
    # per tempo massimo (R8, regola 9) e non aspetta per sempre
    m.so.br_perdi_bar4(1)
    m.so.br_limite(2_000_000)
    t0 = m.so.br_cicli_f(0)
    r = m.so.fnxh_scrivi_bar4(0, a, d, 8, 200000)
    m.so.br_limite(0)
    m.so.br_perdi_bar4(0)
    assert r == FNXH['ETEMPO'], r
    assert 50000 <= m.so.br_cicli_f(0) - t0 < 60000, m.so.br_cicli_f(0) - t0   # 200 µs = 50.000 cicli
    assert P.err_cl() == 0
    # BAR4 a motore in corsa: la parola è contata in 0x0C ma la macchina la butta (regola 1): l'host torna EMACCHINA
    P.w(G['OCL_MACCH'], 3000)
    n0 = ctypes.c_uint32()
    assert m.so.fnxh_avvia(0, ctypes.byref(n0)) == 0
    r = m.so.fnxh_scrivi_bar4(0, a, (u64 * 1)(0x1EEEE), 1, 200000)
    assert r == FNXH['EMACCHINA'], r
    assert P.aspetta(n0.value) == FNXH['EMACCHINA']
    assert P.hr(a) == base[0]
    # a motore fermo con gli errori della macchina ancora accesi (da prima): EMACCHINA; spenti: OK (sono gli errori, non
    # lo stato, a decidere: B1 della review, giro 2)
    assert P.stato() == 0 and P.err_m() == 1
    assert m.so.fnxh_scrivi_bar4(0, a, (u64 * 1)(0x1EEEE), 1, 200000) == FNXH['EMACCHINA']
    assert P.hr(a) == 0x1EEEE
    P.spegni()
    assert m.so.fnxh_scrivi_bar4(0, a, (u64 * 1)(0x0DDDD), 1, 200000) == FNXH['OK']
    assert P.hr(a) == 0x0DDDD
    # un errore della CL acceso da prima (corsia parziale): le parole buone arrivano, ma l'host torna ECL (regola 9,
    # "guarda 0x08"; B1 del revisore esterno, giro 3)
    P.bar4_w(byte(a) + 4, b'\x01\x02\x03\x04')
    assert P.err_cl() == G['CLE_PARZIALE']
    assert m.so.fnxh_scrivi_bar4(0, a, (u64 * 8)(*[0x0CAFE] * 8), 8, 200000) == FNXH['ECL']
    assert [P.hr(a + i) for i in range(8)] == [0x0CAFE] * 8
    P.spegni()


def prova_carica():
    """fnxh_carica_core su un core già sporco: programma, lunghezza, tabella, registri {C, V} (anche C = 1) e
    memoria a 0, letti dopo con l'OCL e con XDMA"""
    import random
    r = random.Random(11)
    m = macchina(W=256)
    P = Porta(m)
    # sporco: memoria e registri
    P.dma_w(byte(ind(0, 1, 0)), parole64([0xBEEF] * 256))
    P.dma_w(byte(ind(0, 0, 0)), parole64([0x1FFFF] * 2048))
    prog = [r.getrandbits(64) for _ in range(77)]
    tab = [r.getrandbits(16) for _ in range(32)]
    reg = [r.getrandbits(17) for _ in range(2048)]
    e = m.so.fnxh_carica_core(0, 0, (u64 * 77)(*prog), 77, (ctypes.c_uint16 * 32)(*tab), (u32 * 2048)(*reg), 256)
    assert e == 0, e
    assert da_parole(P.dma_r(byte(ind(0, 2, 0)), 77 * 8)) == prog
    assert P.hr(ind(0, 3, 32)) == 77
    assert [P.hr(ind(0, 3, j)) for j in range(32)] == tab
    assert da_parole(P.dma_r(byte(ind(0, 0, 0)), 2048 * 8)) == reg
    assert da_parole(P.dma_r(byte(ind(0, 1, 0)), 256 * 8)) == [0] * 256
    assert P.err_cl() == 0


def prova_bar4():
    m = macchina()
    P = Porta(m)
    a = ind(0, 0, 1720)
    vals = [0x10000 + 37 * i for i in range(11)]
    n0 = P.r(G['OCL_PAROLE'])
    d = (u64 * len(vals))(*vals)
    assert m.so.fnxh_scrivi_bar4(0, a, d, len(vals), 10**7) == 0
    assert P.r(G['OCL_PAROLE']) == n0 + len(vals)
    assert [P.hr(a + i) for i in range(len(vals))] == vals
    # letture da 32 bit di BAR4: parte bassa e alta di una parola da 64 bit
    p = ind(0, 2, 3100)
    P.hw(p, 0x0123_4567_89AB_CDEF)
    assert P.bar4_r32(byte(p)) == 0x89AB_CDEF and P.bar4_r32(byte(p) + 4) == 0x0123_4567
    assert P.err_cl() == 0


def prova_finestra():
    m = macchina()
    P = Porta(m)
    a = ind(0, 0, 1700)
    P.hw(a, 0x12345)
    P.dma_w(byte(a) | (1 << 35), parole64([0x1FFFF] * 8))     # sopra i 32 GiB: niente, bit 1
    assert P.err_cl() == G['CLE_FUORI'] and P.hr(a) == 0x12345
    # errori: scrivendo si spengono solo i bit scritti a 1
    P.bar4_w(byte(a) + 4, b'\x01\x02\x03\x04')
    assert P.err_cl() == G['CLE_FUORI'] | G['CLE_PARZIALE']
    P.w(G['OCL_ERRORI'], G['CLE_PARZIALE'])
    assert P.err_cl() == G['CLE_FUORI']
    P.spegni()
    assert da_parole(P.dma_r(byte(a) | (1 << 40), 64)) == [0] * 8
    assert P.err_cl() == G['CLE_FUORI']
    P.spegni()
    assert da_parole(P.dma_r(byte(a), 8)) == [0x12345]
    # regola 7 (un DMA per spazio e per core): dopo il registro 2.047 gli indirizzi si ripetono (il core guarda solo i
    # bit bassi), quindi un DMA che passa la fine dello spazio scrive di nuovo dall'inizio
    P.hw(ind(0, 0, 0), 0x0AAAA)
    P.dma_w(byte(ind(0, 0, 2047)), parole64([0x07777, 0x1BBBB]))
    assert P.hr(ind(0, 0, 2047)) == 0x07777 and P.hr(ind(0, 0, 0)) == 0x1BBBB
    assert P.err_cl() == 0


def prova_burst_forzati():
    m = macchina()
    P = Porta(m)
    a = ind(0, 0, 1700)
    P.hw(a, 0x12345)
    for size, burst in ((5, 1), (3, 1), (6, 0), (6, 2)):
        m.so.br_forza(size, burst)
        P.dma_w(byte(a), parole64([0x1FFFF] * 8))
        assert P.err_cl() == G['CLE_BURST'] and P.hr(a) == 0x12345, (size, burst)
        P.spegni()
        m.so.br_forza(size, burst)
        assert da_parole(P.dma_r(byte(a), 64)) == [0] * 8, (size, burst)
        assert P.err_cl() == G['CLE_BURST']
        P.spegni()


def prova_lunghezze():
    """burst da 1 battuta (awlen 0) e da 64 (awlen 63, 4 KB); 1 MiB in chiamate da 8 KB con fnxh_*_blocco"""
    m = macchina()
    P = Porta(m)
    import random
    r = random.Random(5)
    a = ind(0, 2, 1024)                           # parole 1.024-1.535 del programma, fuori dalla sua lunghezza
    vals = [r.getrandbits(64) for _ in range(512)]
    P.dma_w(byte(a), parole64(vals))
    assert da_parole(P.dma_r(byte(a), 4096)) == vals
    assert P.hr(a + 7) == vals[7] and P.hr(a + 511) == vals[511]
    P.dma_w(byte(ind(0, 2, 2000)), parole64([0xAB]))
    assert P.hr(ind(0, 2, 2000)) == 0xAB and P.hr(ind(0, 2, 2001)) == 0
    # 3.000 parole con le funzioni dell'host (3 chiamate, l'ultima corta)
    v2 = [r.getrandbits(64) for _ in range(3000)]
    d = (u64 * 3000)(*v2)
    assert m.so.fnxh_scrivi_blocco(0, ind(0, 2, 1090), d, 3000) == 0
    e = (u64 * 3000)()
    assert m.so.fnxh_leggi_blocco(0, ind(0, 2, 1090), e, 3000) == 0
    assert list(e) == v2
    assert P.err_cl() == 0


def prova_tempi():
    """una chiamata XDMA da 8 KB sta negli 8 µs dall'invio; una da 16 KB no e la finta la segnala"""
    m = macchina()
    P = Porta(m)
    a = ind(0, 2, 0)
    t = (ctypes.c_long * 4)()
    m.so.br_finta(t)
    assert t[2] == 0 and t[1] <= 2000, tuple(t)
    for n in (8192,):
        P.dma_r(byte(a), n, intero=True)
        P.dma_w(byte(ind(0, 2, 1024)), bytes(n), intero=True)
    m.so.br_finta(t)
    assert t[2] == 0 and t[1] <= 2000, tuple(t)
    P.dma_r(byte(a), 16384, atteso=3, intero=True)
    assert '8 µs' in m.so.br_finta_errore().decode()
    m.so.br_finta_azzera()
    P.dma_w(byte(ind(0, 2, 1024)), bytes(16384), atteso=3, intero=True)
    m.so.br_finta_azzera()


def prova_avvio_pcis():
    m = macchina(vcpl=50)
    P = Porta(m)
    # nell'ultima corsia della sua transazione: un Vcycle, nessun errore
    n0 = P.nvc()
    P.dma_w(byte(A_MACCH(1)), parole64([1]))
    assert P.aspetta(n0) == FNXH['OK'] and P.nvc() == n0 + 1
    # a metà transazione (corsie 1, 2, 3: avvio, stato, errori): le corsie dopo trovano il motore non fermo (regola 1)
    n0 = P.nvc()
    P.dma_w(byte(A_MACCH(1)), parole64([1, 0, 0]))
    assert P.aspetta(n0) == FNXH['EMACCHINA'] and P.nvc() == n0 + 1
    assert P.err_m() == 1 and P.err_cl() == 0
    P.spegni()


def prova_avvio_ocl_durante_pcis():
    """avvio dall'OCL (0x44 e indiretto) con una scrittura PCIS non finita: rifiutato con il bit 2; fnxh_aspetta
    torna EAVVIO (R3); i dati della scrittura PCIS arrivano tutti. Il rifiuto vale solo per `avvio`: le scritture
    indirette nei core, le scritture dirette e indirette negli altri registri della macchina e le letture (anche di
    `avvio`) vanno"""
    m = macchina(vcpl=50)
    P = Porta(m)
    a = ind(0, 0, 1700)
    for ops in ([(0, 0x44, 1)], [(0, G['OCL_IND_ADDR'], A_MACCH(1)), (0, G['OCL_IND_CMD'], 1)]):
        n0 = P.nvc()
        P.durante(ops)
        vals = [0x10000 + i for i in range(24)]
        P.dma_w(byte(a), parole64(vals))
        assert P.err_cl() == G['CLE_AVVIO'], P.err_cl()
        assert P.nvc() == n0 and P.stato() == 0
        assert P.aspetta(n0, ns=100000) == FNXH['EAVVIO']
        assert [P.hr(a + i) for i in range(24)] == vals
        P.spegni()
    # il rifiuto vale solo per `avvio` (regola 10; B2 del revisore esterno, giro 3): durante una scrittura PCIS una
    # scrittura indiretta in un registro di un core con i bit bassi a 1 e una lettura indiretta di `avvio` vanno
    P.hw(ind(0, 2, 3333), 0x5555_6666)
    P.hr(ind(0, 2, 3333))                               # il dato letto (0x20) parte da 0x5555_6666
    n0 = P.nvc()
    P.durante([(0, G['OCL_IND_ADDR'], ind(0, 0, 1793)), (0, G['OCL_IND_WLO'], 0x1ABCD), (0, G['OCL_IND_WHI'], 0),
               (0, G['OCL_IND_CMD'], 1), (0, G['OCL_IND_ADDR'], A_MACCH(1)), (0, G['OCL_IND_CMD'], 0),
               (1, G['OCL_IND_RLO'], 0)])
    vals = [0x10000 + 5 * i for i in range(64)]       # 9 battute (il byte 13.600 non è allineato a 64): 7 operazioni
    P.dma_w(byte(a), parole64(vals))
    ris = P.durante_ris()
    assert len(ris) == 7 and ris[6] == 0, ris           # `avvio` si legge 0 (CL.md §1), non il dato di prima
    assert P.err_cl() == 0 and P.err_m() == 0 and P.nvc() == n0
    assert P.hr(ind(0, 0, 1793)) == 0x1ABCD and [P.hr(a + i) for i in range(64)] == vals
    # gli altri registri della macchina durante una scrittura PCIS (B1 dei due revisori, giro 4): VCPL scritto
    # dall'OCL diretto e indiretto, letto dopo ognuna; `avvio` letto diretto (0); errori (k = 3, bit 0 a 1) scritti
    M = G['OCL_MACCH']
    P.w(M, 50)
    P.durante([(0, M, 77), (1, M, 0), (0, G['OCL_IND_ADDR'], A_MACCH(0)), (0, G['OCL_IND_WLO'], 66),
               (0, G['OCL_IND_WHI'], 0), (0, G['OCL_IND_CMD'], 1), (1, M, 0), (1, M + 4, 0), (0, M + 12, 0)])
    vals = [0x0F000 + 3 * i for i in range(80)]        # 11 battute: 9 operazioni
    n0 = P.nvc()
    P.dma_w(byte(a), parole64(vals))
    ris = P.durante_ris()
    assert len(ris) == 9 and ris[1] == 77 and ris[6] == 66 and ris[7] == 0, ris
    assert P.err_cl() == 0 and P.err_m() == 0 and P.nvc() == n0 and P.r(M) == 66
    assert [P.hr(a + i) for i in range(80)] == vals
    P.w(M, 50)
    # a PCIS fermo lo stesso avvio va
    n0 = P.nvc()
    P.w(0x44, 1)
    assert P.aspetta(n0) == FNXH['OK']


def prova_arbitro():
    """OCL e PCIS insieme: comandi OCL fra le battute di una scrittura e di una lettura PCIS; tutti i dati giusti"""
    m = macchina()
    P = Porta(m)
    a = ind(0, 0, 1700)
    vals = [0x1000 + 3 * i for i in range(64)]
    ops = [(0, G['OCL_IND_ADDR'], ind(0, 0, 1790)), (0, G['OCL_IND_WLO'], 0x1ABCD), (0, G['OCL_IND_WHI'], 0),
           (0, G['OCL_IND_CMD'], 1), (0, G['OCL_IND_ADDR'], ind(0, 2, 3333)), (0, G['OCL_IND_CMD'], 0),
           (1, G['OCL_IND_RLO'], 0), (1, G['OCL_MACCH'], 0)]
    P.hw(ind(0, 2, 3333), 0x5555_6666)
    P.durante(ops)
    P.dma_w(byte(a), parole64(vals))
    ris = P.durante_ris()
    assert ris[6] == 0x5555_6666 and ris[7] == P.r(G['OCL_MACCH']), ris
    assert P.hr(ind(0, 0, 1790)) == 0x1ABCD
    assert [P.hr(a + i) for i in range(64)] == vals
    P.durante(ops[:4] + [(1, G['OCL_IND_RLO'], 0)] * 4)
    assert da_parole(P.dma_r(byte(a), 512)) == vals
    assert P.err_cl() == 0 and P.err_m() == 0


def prova_reset():
    """reset della CL a metà di una scrittura PCIS e a metà di un Vcycle: tutto torna come dopo l'accensione"""
    m = macchina(vcpl=500)
    P = Porta(m)
    a = ind(0, 0, 1700)
    P.w(G['OCL_IND_ADDR'], 99)
    P.durante([(2, 0, 0)])
    P.dma_w(byte(a), parole64([1] * 24), atteso=4)
    assert P.r(G['OCL_ID']) == G['CL_ID']
    for off in ('OCL_ERRORI', 'OCL_PAROLE', 'OCL_IND_ADDR', 'OCL_IND_WLO', 'OCL_IND_WHI', 'OCL_IND_RLO', 'OCL_IND_RHI'):
        assert P.r(G[off]) == 0, off
    assert P.stato() == 0 and P.nvc() == 0 and P.r(G['OCL_MACCH']) == 0
    P.hw(a, 0x7777)
    assert P.hr(a) == 0x7777
    P.dma_w(byte(a), parole64([0x1111, 0x2222]))
    assert da_parole(P.dma_r(byte(a), 16)) == [0x1111, 0x2222]
    # a metà di un Vcycle
    P.w(G['OCL_MACCH'], 500)
    n0 = ctypes.c_uint32()
    assert m.so.fnxh_avvia(0, ctypes.byref(n0)) == 0
    assert P.stato() in (1, 2)
    m.so.br_reset(m.b, 0, 2)
    assert P.stato() == 0 and P.nvc() == 0 and P.err_m() == 0 and P.err_cl() == 0


def prova_tempi_host():
    """tempo massimo di fnxh_aspetta (un Vcycle più lungo del tempo dato: ETEMPO) ed errori della CL dopo un Vcycle
    (fnxh_vcycle torna ECL)"""
    m = macchina(vcpl=4000)
    P = Porta(m)
    t0 = m.so.br_cicli_f(0)
    assert m.so.fnxh_vcycle(0, 2000) == FNXH['ETEMPO']        # 2 µs = 500 cicli, il Vcycle ne dura 4.000
    assert m.so.br_cicli_f(0) - t0 < 1500, m.so.br_cicli_f(0) - t0
    assert P.stato() in (1, 2)
    n0 = P.nvc()
    while P.stato() != 0:
        m.so.br_tick(m.b, 0, 100)
    assert P.nvc() == n0 + 1
    # un errore della CL acceso (corsia parziale): il Vcycle va, ma fnxh_vcycle lo dice
    a = ind(0, 0, 1700)
    P.bar4_w(byte(a) + 4, b'\x01\x02\x03\x04')
    assert P.err_cl() == G['CLE_PARZIALE']
    n0 = P.nvc()
    assert m.so.fnxh_vcycle(0, 10**8) == FNXH['ECL']
    assert P.nvc() == n0 + 1
    P.spegni()
    assert m.so.fnxh_vcycle(0, 10**8) == FNXH['OK']


def prova_canali():
    """i canali AXI del PCIS usati come può la shell (la finta normale manda una transazione alla volta): dato prima
    dell'indirizzo, AW e AR insieme (prima la scrittura), una seconda scrittura o lettura in attesa mentre la prima
    aspetta bready o rready per 300 cicli, `avvio` dall'OCL nello stesso ciclo di un AW o durante una scrittura"""
    m = macchina(vcpl=50)
    P = Porta(m)
    A, B = ind(0, 0, 1600), ind(0, 0, 1608)            # due righe da 64 byte (8 parole)
    ra, rb = byte(A) // 64, byte(B) // 64
    dati = (u64 * 16)()
    letti = (u64 * 16)()
    info = (ctypes.c_long * 2)()

    def canali(caso, d, va, vb):
        for i in range(8):
            dati[i], dati[8 + i] = va[i], vb[i]
        r = m.so.br_canali(caso, d, ra, rb, dati, letti, info)
        assert r == 0, (caso, d, m.so.br_finta_errore())
        return list(letti[:8]), list(letti[8:]), info[0], info[1]

    def vals(k):
        return [(0x10000 * (k & 1)) | (k * 64 + i) for i in range(8)]

    k = 0
    for d in (1, 6):                                    # 1. dato d cicli prima dell'indirizzo
        k += 1
        canali(1, d, vals(k), vals(0))
        assert [P.hr(A + i) for i in range(8)] == vals(k), (d, k)
    k += 1                                              # 2. AW e AR insieme: la lettura vede la scrittura
    la, _, _, _ = canali(2, 0, vals(k), vals(0))
    assert la == vals(k) and [P.hr(A + i) for i in range(8)] == vals(k)
    k += 2                                              # 3. due scritture, bready basso 300 cicli
    canali(3, 300, vals(k), vals(k + 1))
    assert [P.hr(A + i) for i in range(8)] == vals(k) and [P.hr(B + i) for i in range(8)] == vals(k + 1)
    la, lb, _, _ = canali(4, 300, vals(0), vals(0))     # 4. due letture, rready basso 300 cicli
    assert la == vals(k) and lb == vals(k + 1)
    assert P.err_cl() == 0 and P.err_m() == 0
    # 5. `avvio` dall'OCL al ciclo 0 (deciso al ciclo dopo: c + 1, c = info[1]) e AW al ciclo d: con l'AW preso
    # entro il ciclo della decisione l'avvio si rifiuta (bit 2) e la scrittura arriva tutta; dopo, l'avvio parte
    for caso in (5, 7):                                 # 7: lo stesso con l'avvio indiretto (0x1C)
        visti = set()
        for d in range(0, 5):
            k += 1
            n0 = P.nvc()
            if caso == 7:
                P.w(G['OCL_IND_ADDR'], A_MACCH(1))
            _, _, t_aw, c_ocl = canali(caso, d, vals(k), vals(0))
            while P.stato() != 0:
                m.so.br_tick(m.b, 0, 10)
            if t_aw <= c_ocl + 1:
                visti.add('rifiutato')
                assert P.err_cl() == G['CLE_AVVIO'] and P.nvc() == n0, (caso, d, t_aw, c_ocl, P.err_cl(), P.nvc() - n0)
                assert [P.hr(A + i) for i in range(8)] == vals(k) and P.err_m() == 0
            else:
                visti.add('partito')
                assert P.err_cl() == 0 and P.nvc() == n0 + 1, (caso, d, t_aw, c_ocl)
            P.spegni()
        assert visti == {'rifiutato', 'partito'}, (caso, visti)
    # 6. `avvio` dall'OCL mentre la scrittura aspetta il dato (P_WDATO), fa le corsie (P_WCORSIE) o aspetta bready
    # (P_BRESP): sempre rifiutato
    for caso in (6, 8):                                 # 8: lo stesso con l'avvio indiretto
        for d in (0, 5, 60):
            k += 1
            n0 = P.nvc()
            if caso == 8:
                P.w(G['OCL_IND_ADDR'], A_MACCH(1))
            canali(caso, d, vals(k), vals(0))
            assert P.err_cl() == G['CLE_AVVIO'] and P.nvc() == n0 and P.stato() == 0, (caso, d, P.err_cl())
            assert [P.hr(A + i) for i in range(8)] == vals(k)
            P.spegni()


def prova_in_corsa():
    """regola 1 via OCL e via PCIS: a motore in corsa una scrittura non fa niente e accende il bit 0"""
    for via in ('ocl', 'pcis'):
        m = macchina(vcpl=3000)
        P = Porta(m)
        a = ind(0, 0, 1730)
        P.hw(a, 0x111)
        n0 = ctypes.c_uint32()
        assert m.so.fnxh_avvia(0, ctypes.byref(n0)) == 0
        if via == 'ocl':
            P.hw(a, 0x222)
        else:
            P.dma_w(byte(a), parole64([0x222]))
        assert P.err_m() == 1
        assert P.aspetta(n0.value, ns=10**8) == FNXH['EMACCHINA']
        assert P.hr(a) == 0x111
        P.spegni()


def _xsend(n):
    T = _T()
    prog = [('XSEND', dict(a=1, slot=s)) for s in range(n)]
    scambi = [{'fpga': 0, 'casella': s, 'destinazioni': []} for s in range(n)]
    scambi[n - 1]['destinazioni'] = [[0, 0, 1716]]
    scambi[0]['destinazioni'] = [[0, 0, 1717]]
    if n > 1024:
        scambi[1024]['destinazioni'].append([0, 0, 2040])   # prima voce del secondo pezzo da 1.024
    p = T.programma({(0, 0): {'prog': prog, 'init': [(1, 0x1234)]}}, L=6, W=64, scambi=scambi)
    return rtl_cl.Macchina(p, seme=n, ogni_dma=1)


def prova_xsend_pieno():
    """fnxh_xsend con 4.096 e 1.025 voci: tutti i pezzi da 1.024 (H2 del giro 3 del piano)"""
    for n in (4096, 1025):
        m = _xsend(n)
        for _ in range(2):
            m.vcycle()
        assert m.V[(0, 0)][1716] == m.V[(0, 0)][1717] == 0x1234
        if n > 1024:
            assert m.V[(0, 0)][2040] == 0x1234
        voci = (u32 * 4096)()
        k = ctypes.c_size_t()
        assert m.so.fnxh_xsend(0, 0, voci, 4096, ctypes.byref(k)) == 0
        assert k.value == n and list(voci[:n]) == [(s << 16) | 0x1234 for s in range(n)]


PROVE = [prova_mappa, prova_copie_uguali, prova_registri_ocl, prova_corsie, prova_bar4, prova_finestra,
         prova_burst_forzati, prova_lunghezze, prova_carica, prova_tempi, prova_avvio_pcis, prova_avvio_ocl_durante_pcis,
         prova_arbitro, prova_reset, prova_in_corsa, prova_xsend_pieno, prova_tempi_host, prova_canali]

# prove a caso: NX, NY, F, W, VCPL (come test_caso.TORI, una parte; il core è già provato da test_caso.py)
TORI = [(2, 2, 1, 64, None), (3, 2, 1, 128, None), (2, 2, 2, 64, None), (1, 2, 2, 64, None), (4, 4, 1, 64, None),
        (2, 2, 1, 32768, None), (1, 1, 1, 32768, 4000)]


def caso(n, seme, vcycle=3):
    t0 = time.time()
    cicli_max = 0
    for i in range(n):
        NX, NY, F, W, V = TORI[i % len(TORI)]
        L = (6, 8, 14)[i % 3]
        s = seme * 100000 + i
        g = genera.Generatore(s, NX, NY, L, W=W, F=F, vcpl=V)
        p = g.programma()
        m = rtl_cl.Macchina(p, seme=s, ogni_n1=3, ogni_dma=1)
        for k in range(vcycle):
            m.scrivi_ingressi(g.valori_ingressi())
            try:
                m.vcycle()
            except rtl.DifferenzaRTL as e:
                print(f'caso {i} (NX {NX} NY {NY} F {F} W {W} L {L}, seme {s}) Vcycle {k}: DIFFERENZA: {e}', flush=True)
                return 1
        m.confronta_n1()
        f = m.finta()
        assert f[2] == 0 and f[3] == 0, f
        cicli_max = max(cicli_max, f[1])
    print(f'prove a caso: {n} programmi x {vcycle} Vcycle uguali al modello (traccia, stato, XDMA), tempo massimo '
          f'di una transazione dal suo invio {cicli_max} cicli (limite 2.000), {time.time() - t0:.0f} s', flush=True)
    return 0


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--caso', type=int, default=28)
    a.add_argument('--seme', type=int, default=1)
    a.add_argument('--solo')
    a = a.parse_args()
    t0 = time.time()
    fatte = 0
    for p in PROVE:
        if a.solo and a.solo not in p.__name__:
            continue
        x = time.time()
        p()
        fatte += 1
        print(f'{p.__name__}: passata ({time.time() - x:.1f} s)', flush=True)
    esito = 0
    if a.caso and not a.solo:
        esito = caso(a.caso, a.seme)
    print(f'test_cl: {fatte} prove dirette passate' + ('' if esito == 0 else ', prove a caso NON PASSATE') +
          f' ({time.time() - t0:.0f} s)')
    return esito


if __name__ == '__main__':
    sys.exit(main())
