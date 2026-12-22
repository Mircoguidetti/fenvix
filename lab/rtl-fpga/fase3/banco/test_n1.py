"""Prove di N1, la porta dell'host sullo stato dei core (fase 3, P6; PROGETTO-fase3.md §3; CONTROLLO.md §N1).

1. lettura: tutto lo stato letto con la porta, a ogni Vcycle, uguale al modello (lo fa il banco con ogni_n1 = 1);
2. scrittura e rilettura di ogni spazio: registri delle due parti con il riporto, memoria, programma, tabella,
   lunghezza del programma, registri della macchina;
3. fotografia: letta con la porta, ripristinata in una macchina nuova, la corsa dopo è uguale (stato e traccia
   confrontati col modello a ogni Vcycle, e fotografie finali uguali);
4. un comando a motore in corsa non fa niente e accende il bit 0 degli errori; l'host lo spegne; i registri della
   macchina in corsa: letture giuste (stato, ciclo, VCPL), scritture (VCPL, errori) senza effetto e con il bit 0;
5. gli scontri nella rete accendono i bit 1-3 degli errori (solo RTL: programmi non validi);
6. un core senza memoria (O8);
7. `NOP #n` fino a 65.535 e buffer degli XSEND pieno (4.096 voci): campi e misure che i programmi a caso non
   raggiungono (le usano anche le prove dei guasti).
Uso: python test_n1.py
"""
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import genera  # noqa: E402
import rtl  # noqa: E402

A_VCPL, A_AVVIO, A_STATO, A_ERR, A_CICLO, A_NVC = (0x80000000 | i for i in range(6))


def ind(c, sp, off):
    return (c << 20) | (sp << 18) | off


def nuova(seme=5, NX=3, NY=2, L=6):
    g = genera.Generatore(seme, NX, NY, L, W=64)
    p = g.programma()
    return g, p, rtl.Macchina(p, ogni_n1=1)


def prova_lettura_ogni_vcycle():
    g, p, m = nuova()
    for _ in range(4):
        m.scrivi_ingressi(g.valori_ingressi())
        m.vcycle()
    assert m.letture_n1 == 4, m.letture_n1


def prova_scrivi_e_rileggi():
    g, p, m = nuova(6)
    rnd = random.Random(1)
    for c in range(p.NX * p.NY):
        for r in [0, 1, 1790, 1791, 1792, 1793, 2046, 2047] + rnd.sample(range(2048), 8):
            x = rnd.randrange(1 << 17)
            assert m.scrivi_host(0, ind(c, 0, r), x) == 0
            assert m.leggi_host(0, ind(c, 0, r)) == x, (c, r)
        for a in [0, 1, 63] + rnd.sample(range(64), 4):
            x = rnd.randrange(1 << 16)
            m.scrivi_host(0, ind(c, 1, a), x)
            assert m.leggi_host(0, ind(c, 1, a)) == x
        # indirizzo di memoria >= W (= 64): legge 0 e non scrive (nemmeno all'indirizzo 64 mod W = 0)
        m.scrivi_host(0, ind(c, 1, 0), 0x1234)
        m.scrivi_host(0, ind(c, 1, 64), 0x4321)
        assert m.leggi_host(0, ind(c, 1, 64)) == 0 and m.leggi_host(0, ind(c, 1, 0)) == 0x1234, c
        for a in [0, 4095, rnd.randrange(4096)]:
            x = rnd.randrange(1 << 64) | (1 << 63)       # anche il bit 63 (la porta dà un intero con segno)
            m.scrivi_host(0, ind(c, 2, a), x)
            assert m.leggi_host(0, ind(c, 2, a)) & ((1 << 64) - 1) == x, (c, a, hex(x))
        for j in [0, 31, rnd.randrange(32)]:
            x = rnd.randrange(1 << 16)
            m.scrivi_host(0, ind(c, 3, j), x)
            assert m.leggi_host(0, ind(c, 3, j)) == x
        m.scrivi_host(0, ind(c, 3, 32), 4096)
        assert m.leggi_host(0, ind(c, 3, 32)) == 4096
    # i registri della macchina
    m.scrivi_host(0, A_VCPL, 1234)
    assert m.leggi_host(0, A_VCPL) == 1234
    assert m.leggi_host(0, A_STATO) == 0
    assert m.leggi_host(0, A_NVC) == 0
    # un indirizzo di core che non c'è legge 0 e non scrive niente
    assert m.leggi_host(0, ind(p.NX * p.NY, 0, 5)) == 0


def prova_fotografia():
    rnd = random.Random(2)
    g, p, a = nuova(7)
    ingressi = []
    for _ in range(3):
        x = g.valori_ingressi()
        ingressi.append(x)
        a.scrivi_ingressi(x)
        a.vcycle()
    foto1 = a.foto()
    dopo = [{n: rnd.randrange(1 << w) for n, w in g.ingressi.items()} for _ in range(4)]
    for x in dopo:
        a.scrivi_ingressi(x)
        a.vcycle()
    foto2 = a.foto()
    b = rtl.Macchina(p, ogni_n1=1)
    assert b.foto() != foto1
    b.ripristina(foto1)
    assert b.foto() == foto1
    for x in dopo:
        b.scrivi_ingressi(x)
        b.vcycle()
    assert b.foto() == foto2
    assert foto1 != foto2


def prova_comando_in_corsa():
    for quando in (1, 3, 10):                 # in preparazione (NPREP = 4) e in corsa
        g, p, m = nuova(8)
        r = ind(0, 0, 1730)                   # registro dell'host, mai scritto dal programma
        m.scrivi_host(0, r, 0x111)
        x, y, e = m.comando_in_corsa(0, r, 0x222, quando)
        assert y == 0x111, f'quando {quando}: la scrittura a motore in corsa ha cambiato il registro ({y:#x})'
        assert e & 1, f'quando {quando}: errore non acceso ({e})'
        assert e == 1, f'quando {quando}: altri errori accesi ({e})'
        m.scrivi_host(0, A_ERR, 1)
        assert m.leggi_host(0, A_ERR) == 0
        # una lettura dei registri della macchina in corsa è permessa e non accende l'errore
    g, p, m = nuova(9)
    m.scrivi_host(0, A_AVVIO, 1)
    while m.leggi_host(0, A_STATO) != 0:
        pass
    assert m.leggi_host(0, A_ERR) == 0
    assert m.leggi_host(0, A_NVC) == 1


def prova_errori_della_rete():
    """bit 1-3 del registro degli errori (CL-bozza §errori): due messaggi sullo stesso collegamento x, sullo stesso
    collegamento y, due arrivi nello stesso core nello stesso ciclo. Programmi che il compilatore non deve dare (ISA
    §4): il modello li rifiuterebbe, quindi qui corre solo l'RTL, con la porta dell'host. Il bit 4 (coda del
    programma vuota) non si accende con nessun programma: lo accende solo un guasto (test_guasti_rtl.py,
    "coda del programma corta")."""
    T = _test_modello()
    L = 6
    casi = {
        # 3 x 1: il SEND di 0 verso 2 passa dal nodo 1 al ciclo L + 1, quando 1 manda il suo verso 2 (collegamento x)
        'collegamento x': (3, 1, 0b0010),
        # 1 x 3: lo stesso sui collegamenti y
        'collegamento y': (1, 3, 0b0100),
        # 2 x 1: il SEND di 0 verso 1 arriva al ciclo L + 1, quando 1 manda un SEND a sé stesso (due arrivi)
        'due arrivi': (2, 1, 0b1000),
    }
    for nome, (NX, NY, atteso) in casi.items():
        dst = 2 if NX * NY == 3 else 1
        core = {(0, 0): {'prog': [('SEND', dict(rd=1792, a=1, core=dst))], 'init': [(1, 0x11)]},
                (0, 1): {'prog': [('NOP', dict(n=1)), ('SEND', dict(rd=1793, a=1, core=dst))], 'init': [(1, 0x22)]}}
        if dst == 2:
            core[(0, 2)] = {'prog': []}
        p = T.programma(core, L=L, NX=NX, NY=NY, W=64)
        m = rtl.Macchina(p)
        assert m.leggi_host(0, A_ERR) == 0
        m.scrivi_host(0, A_AVVIO, 1)
        while m.leggi_host(0, A_STATO) != 0:
            pass
        e = m.leggi_host(0, A_ERR)
        assert e == atteso, f'{nome}: errori {e:#06b}, attesi {atteso:#06b}'
        m.scrivi_host(0, A_ERR, atteso)
        assert m.leggi_host(0, A_ERR) == 0, nome
        # lo stesso programma senza scontro (il secondo SEND un ciclo dopo) è valido: modello e RTL uguali, errori 0
        core[(0, 1)]['prog'][0] = ('NOP', dict(n=2))
        m = rtl.Macchina(T.programma(core, L=L, NX=NX, NY=NY, W=64))
        m.vcycle()
        assert m.leggi_host(0, A_ERR) == 0, f'{nome}: errori senza scontro'


def prova_nop_lunghi():
    """`NOP #n` su tutti i 16 bit del campo (ISA §7): n = 300, 511, 512, 4.095, 4.096, 32.768, 65.535, con un SET
    dopo ognuno; il ciclo di ogni SET (nella traccia) dice se il core ha aspettato n cicli giusti."""
    T = _test_modello()
    prog = []
    for i, n in enumerate((300, 511, 512, 4095, 4096, 32768, 65535)):
        prog += [('NOP', dict(n=n)), ('SET', dict(rd=i + 1, v=n))]
    p = T.programma({(0, 0): {'prog': prog}}, L=6, W=64)
    m = rtl.Macchina(p)
    m.vcycle()
    assert m.V[(0, 0)][7] == 65535


def prova_buffer_xsend_pieno():
    """buffer degli XSEND pieno: 4.096 XSEND in un Vcycle (un programma ha al più P = 4.096 parole, quindi il
    buffer di 4.096 voci non si può riempire di più), caselle 0-4.095, tre consegnate a registri dell'host."""
    T = _test_modello()
    prog = [('XSEND', dict(a=1, slot=s)) for s in range(4096)]
    dest = {0: [[0, 0, 1716]], 2047: [[0, 0, 1717]], 4095: [[0, 0, 2040]]}
    scambi = [{'fpga': 0, 'casella': s, 'destinazioni': dest.get(s, [])} for s in range(4096)]
    p = T.programma({(0, 0): {'prog': prog, 'init': [(1, 0x1234)]}}, L=6, W=64, scambi=scambi)
    m = rtl.Macchina(p)
    for _ in range(2):
        m.vcycle()
    assert m.V[(0, 0)][1716] == m.V[(0, 0)][1717] == m.V[(0, 0)][2040] == 0x1234
    assert m.leggi_host(0, ind(0, 3, 33)) == 4096


def _test_modello():
    os.environ['FNX_ISA'] = '2'
    sys.path.insert(0, os.path.join(os.path.dirname(QUI), 'modello', 'test'))
    import test_modello as T
    return T


def prova_registri_della_macchina_in_corsa():
    """CL-bozza, regola 1, sui registri della macchina: a motore in corsa una lettura vale (stato, ciclo, VCPL), una
    scrittura (VCPL, errori) non fa niente e accende il bit 0; una sola lettura di un core in corsa accende il bit 0."""
    T = _test_modello()
    g, p, m = nuova(10)
    V = p.vcpl
    # stato: 1 in preparazione, 2 in corsa, 0 dopo; ciclo: cresce di uno per ciclo, VCPL - 1 a motore fermo dopo
    x, y, e = m.comando_in_corsa(0, A_STATO, 0, 1, solo_lettura=True)
    assert (x, y, e) == (1, 0, 0), ('stato in preparazione', x, y, e)
    x, y, e = m.comando_in_corsa(0, A_STATO, 0, 8, solo_lettura=True)
    assert (x, y, e) == (2, 0, 0), ('stato in corsa', x, y, e)
    # la lettura parte `q` cicli dopo il ciclo dell'avvio: la corsa è partita da q - NPREP cicli (NPREP = 4)
    letti = [m.comando_in_corsa(0, A_CICLO, 0, q, solo_lettura=True) for q in (6, 9, 20)]
    assert [c for c, _d, _e in letti] == [2, 5, 16], ('ciclo in corsa', letti)
    assert all(d == V - 1 and e == 0 for _c, d, e in letti), ('ciclo dopo', letti, V)
    # VCPL scritto in corsa: niente, bit 0 acceso; letto in corsa: il valore vero
    x, y, e = m.comando_in_corsa(0, A_VCPL, V + 7, 8)
    assert (x, y, e) == (V, V, 1), ('VCPL in corsa', x, y, e, V)
    m.scrivi_host(0, A_ERR, 1)
    # una lettura di un core in corsa: bit 0 acceso
    x, y, e = m.comando_in_corsa(0, ind(0, 0, 1730), 0, 8, solo_lettura=True)
    assert e == 1, ('lettura di un core in corsa', e)
    m.scrivi_host(0, A_ERR, 1)
    # errori scritti in corsa: non si spengono. Programma con uno scontro sul collegamento x (bit 1, al ciclo L + 1 della
    # corsa), poi in corsa l'host prova a spegnere il bit 1: alla fine bit 1 e bit 0 accesi
    core = {(0, 0): {'prog': [('SEND', dict(rd=1792, a=1, core=2))], 'init': [(1, 0x11)]},
            (0, 1): {'prog': [('NOP', dict(n=1)), ('SEND', dict(rd=1793, a=1, core=2))], 'init': [(1, 0x22)]},
            (0, 2): {'prog': []}}
    p = T.programma(core, L=6, NX=3, NY=1, W=64, vcpl=40)
    m = rtl.Macchina(p)
    x, y, e = m.comando_in_corsa(0, A_ERR, 0b11111, 30)
    assert e == 0b00011, (f'errori dopo lo spegnimento in corsa: {e:#07b}, attesi 0b00011')
    m.scrivi_host(0, A_ERR, 0b11111)
    assert m.leggi_host(0, A_ERR) == 0


def prova_porta_della_macchina():
    """le altre righe di CL-bozza sulla porta della macchina: in preparazione (stato 1) vale come in corsa (scritture
    senza effetto e con il bit 0, lettura di un core con il bit 0); `avvio` scritto in corsa; errori e Vcycle fatti
    letti in corsa; la scrittura degli errori spegne solo i bit scritti a 1; un Vcycle con VCPL 0 conta; il buffer
    degli XSEND si legge in ordine di emissione. Poi le scritture a motore non fermo senza effetto (durata, conto,
    valori), il ciclo fuori dalla corsa, i posti senza scrittura, i registri 6-15, `avvio` con qualsiasi valore."""
    T = _test_modello()
    # macchina con uno scontro sul collegamento x: dopo un Vcycle del solo RTL il bit 1 degli errori è acceso
    core = {(0, 0): {'prog': [('SEND', dict(rd=1792, a=1, core=2))], 'init': [(1, 0x11)]},
            (0, 1): {'prog': [('NOP', dict(n=1)), ('SEND', dict(rd=1793, a=1, core=2))], 'init': [(1, 0x22)]},
            (0, 2): {'prog': []}}
    m = rtl.Macchina(T.programma(core, L=6, NX=3, NY=1, W=64, vcpl=40))
    m.scrivi_host(0, A_AVVIO, 1)
    while m.leggi_host(0, A_STATO) != 0:
        pass
    assert m.leggi_host(0, A_ERR) == 0b00010
    for c in range(3):                                  # da qui programmi vuoti: nessuno scontro nuovo
        m.scrivi_host(0, ind(c, 3, 32), 0)
    # in preparazione (1 ciclo dopo l'avvio): spegnere gli errori non fa niente e accende il bit 0
    x, y, e = m.comando_in_corsa(0, A_ERR, 0b11111, 1)
    assert e == 0b00011, f'errori spenti in preparazione: {e:#07b}, attesi 0b00011'
    assert x == 0b00011, f'errori letti in preparazione: {x:#07b}, attesi 0b00011'
    # errori letti in corsa: il valore vero, senza accendere niente
    x, y, e = m.comando_in_corsa(0, A_ERR, 0, 8, solo_lettura=True)
    assert (x, e) == (0b00011, 0b00011), ('errori letti in corsa', x, e)
    # spegnimento a motore fermo: solo i bit scritti a 1
    m.scrivi_host(0, A_ERR, 0b00001)
    assert m.leggi_host(0, A_ERR) == 0b00010
    m.scrivi_host(0, A_ERR, 0b00010)
    assert m.leggi_host(0, A_ERR) == 0
    # VCPL scritto in preparazione: niente, bit 0
    V = m.leggi_host(0, A_VCPL)
    x, y, e = m.comando_in_corsa(0, A_VCPL, V + 9, 1)
    assert (x, y, e) == (V, V, 1), ('VCPL in preparazione', x, y, e, V)
    m.scrivi_host(0, A_ERR, 1)
    # lettura di un core in preparazione: bit 0
    x, y, e = m.comando_in_corsa(0, ind(0, 0, 1730), 0, 1, solo_lettura=True)
    assert e == 1, ('lettura di un core in preparazione', e)
    m.scrivi_host(0, A_ERR, 1)
    # in preparazione: Vcycle fatti e ciclo letti giusti (il ciclo è ancora l'ultimo del Vcycle prima, VCPL - 1);
    # `avvio` scritto in preparazione: niente, bit 0
    n0 = m.leggi_host(0, A_NVC)
    x, y, e = m.comando_in_corsa(0, A_NVC, 0, 1, solo_lettura=True)
    assert (x, y, e) == (n0, n0 + 1, 0), ('Vcycle fatti in preparazione', x, y, e, n0)
    x, y, e = m.comando_in_corsa(0, A_CICLO, 0, 1, solo_lettura=True)
    assert (x, y, e) == (V - 1, V - 1, 0), ('ciclo in preparazione', x, y, e, V)
    x, y, e = m.comando_in_corsa(0, A_AVVIO, 1, 1)
    assert e == 1 and m.leggi_host(0, A_NVC) == n0 + 3, ('avvio scritto in preparazione', e)  # 3 Vcycle, non 4
    m.scrivi_host(0, A_ERR, 1)
    # scritture a motore non fermo nei posti senza scrittura (stato, ciclo, Vcycle fatti, 6-15) e in `avvio`: bit 0 e
    # nessun effetto. Nessun effetto vuol dire: il Vcycle dura gli stessi cicli di uno con una sola lettura (i cicli
    # dei comandi stanno dentro il Vcycle), conta uno, e il registro letto subito dopo ha il suo valore giusto
    def durata(a, d, q, solo=False):
        c0 = m.cicli_rtl
        x, y, e = m.comando_in_corsa(0, a, d, q, solo_lettura=solo)
        return x, y, e, m.cicli_rtl - c0
    base = durata(A_STATO, 0, 8, solo=True)[3]
    QUALSIASI = object()          # una lettura di un core a motore non fermo non ha un valore nel contratto
    casi = [(A_STATO, 8, 2), (A_STATO, 1, 1), (A_CICLO, 8, 8 + 1 - 4), (A_CICLO, 1, V - 1), (A_NVC, 8, None),
            (A_NVC, 1, None), (A_AVVIO, 8, 0), (A_AVVIO, 1, 0), (A_VCPL, 8, V), (A_VCPL, 1, V), (A_ERR, 8, 1),
            (ind(0, 0, 1730), 8, QUALSIASI), (ind(1, 2, 5), 1, QUALSIASI)]
    casi += [(0x80000000 | r, 8, 0) for r in range(6, 16)] + [(0x8000000F, 1, 0)]
    for a, q, giusto in casi:
        n0 = m.leggi_host(0, A_NVC)
        vecchio = m.leggi_host(0, a) if not a & 0x80000000 else None     # posto di un core: letto a motore fermo
        x, y, e, dl = durata(a, 7, q)
        assert vecchio is None or y == vecchio, ('scrittura a motore non fermo in un core: valore dopo', hex(a), q, y)
        assert e == 1, ('scrittura a motore non fermo: errore', hex(a), q, e)
        assert dl == base, ('scrittura a motore non fermo: durata', hex(a), q, dl, base)
        assert m.leggi_host(0, A_NVC) == n0 + 1, ('scrittura a motore non fermo: Vcycle fatti', hex(a), q)
        assert giusto is QUALSIASI or x == (n0 if giusto is None else giusto), ('scrittura a motore non fermo: valore',
                                                                               hex(a), q, x)
        m.scrivi_host(0, A_ERR, 1)
    # a motore fermo: niente, senza errore
    regm = [A_VCPL, A_STATO, A_CICLO, A_ERR, A_NVC] + [0x80000000 | r for r in range(6, 16)]
    prima = [m.leggi_host(0, a) for a in regm]
    assert prima[5:] == [0] * 10, ('registri 6-15 della macchina', prima)
    for a in [A_STATO, A_CICLO, A_NVC] + [0x80000000 | r for r in range(6, 16)]:
        m.scrivi_host(0, a, 123)
    assert [m.leggi_host(0, a) for a in regm] == prima, 'scrittura a motore fermo in un posto senza scrittura'
    # Vcycle fatti letti in corsa: quelli di prima; `avvio` scritto in corsa: niente (un Vcycle solo), bit 0
    n0 = m.leggi_host(0, A_NVC)
    x, y, e = m.comando_in_corsa(0, A_NVC, 0, 8, solo_lettura=True)
    assert (x, y, e) == (n0, n0 + 1, 0), ('Vcycle fatti in corsa', x, y, e, n0)
    x, y, e = m.comando_in_corsa(0, A_AVVIO, 1, 8)
    assert e == 1, ('avvio scritto in corsa', e)
    assert m.leggi_host(0, A_STATO) == 0 and m.leggi_host(0, A_NVC) == n0 + 2
    m.scrivi_host(0, A_ERR, 1)
    # un Vcycle con VCPL 0: solo la preparazione, e conta
    m.scrivi_host(0, A_VCPL, 0)
    m.scrivi_host(0, A_AVVIO, 1)
    while m.leggi_host(0, A_STATO) != 0:
        pass
    assert m.leggi_host(0, A_NVC) == n0 + 3 and m.leggi_host(0, A_ERR) == 0
    assert m.leggi_host(0, A_CICLO) == 0, 'ciclo dopo un Vcycle con VCPL 0'
    x, y, e = m.comando_in_corsa(0, A_CICLO, 0, 1, solo_lettura=True)
    assert (x, y, e) == (0, 0, 0), ('ciclo in preparazione dopo un Vcycle con VCPL 0', x, y, e)
    # dopo il reset (macchina nuova, caricata ma senza Vcycle): ciclo 0
    assert rtl.Macchina(nuova(12)[1]).leggi_host(0, A_CICLO) == 0, 'ciclo dopo il reset'
    # buffer degli XSEND in ordine di emissione (caselle non in ordine)
    prog = [('XSEND', dict(a=1, slot=5)), ('XSEND', dict(a=2, slot=2)), ('XSEND', dict(a=3, slot=9))]
    scambi = [{'fpga': 0, 'casella': s, 'destinazioni': []} for s in (2, 5, 9)]
    m = rtl.Macchina(T.programma({(0, 0): {'prog': prog, 'init': [(1, 0x111), (2, 0x222), (3, 0x333)]}}, L=6, W=64,
                                 scambi=scambi))
    m.vcycle()
    assert m.leggi_host(0, ind(0, 3, 33)) == 3
    letti = [m.leggi_host(0, ind(0, 3, 4096 + i)) for i in range(3)]
    assert letti == [(5 << 16) | 0x111, (2 << 16) | 0x222, (9 << 16) | 0x333], [hex(v) for v in letti]
    # numero e voci del buffer non si scrivono con la porta: una scrittura non fa niente (nemmeno altrove: lunghezza e
    # tabella restano), senza errore
    for j in range(32):
        m.scrivi_host(0, ind(0, 3, j), 0x1000 + j)
    voci = [4096 + i for i in (0, 1, 2, 4095)]
    prima = [m.leggi_host(0, ind(0, 3, a)) for a in voci]
    assert prima[:3] == letti, ('buffer degli XSEND dopo le scritture della tabella', [hex(v) for v in prima])
    for a in [33] + voci:
        m.scrivi_host(0, ind(0, 3, a), 0x5A5A)
    assert m.leggi_host(0, ind(0, 3, 33)) == 3 and [m.leggi_host(0, ind(0, 3, a)) for a in voci] == prima
    assert m.leggi_host(0, ind(0, 3, 32)) == 3, 'lunghezza cambiata'
    assert [m.leggi_host(0, ind(0, 3, j)) for j in range(32)] == [0x1000 + j for j in range(32)], 'tabella cambiata'
    assert m.leggi_host(0, A_ERR) == 0
    # `avvio` a motore fermo: qualsiasi valore scritto fa partire un Vcycle; letto dà 0
    for d in (0, 2, 0xFFFF, 1):
        n0 = m.leggi_host(0, A_NVC)
        m.scrivi_host(0, A_AVVIO, d)
        while m.leggi_host(0, A_STATO) != 0:
            pass
        assert m.leggi_host(0, A_NVC) == n0 + 1, ('avvio con il valore', d)
        assert m.leggi_host(0, A_AVVIO) == 0, ('avvio letto a motore fermo', d)


def prova_core_senza_memoria():
    """O8: un core costruito senza memoria non può avere LLD/LST (il banco rifiuta il programma); senza LLD/LST gira."""
    T = _test_modello()
    core = {(0, 0): {'prog': [('LST', dict(a=0, base=3, b=1, c=1)), ('NOP', dict(n=6)), ('LLD', dict(rd=2, a=0, base=3))],
                     'init': [(1, 0x55)]},
            (0, 1): {'prog': [('ADD', dict(rd=1, a=2, b=3))], 'init': [(2, 1), (3, 2)]}}
    p = T.programma(core, L=6, NX=2, W=64)
    m = rtl.Macchina(p, senza_mem=(1,))
    for _ in range(2):
        m.vcycle()
    assert m.V[(0, 0)][2] == 0x55 and m.V[(0, 1)][1] == 3
    try:
        rtl.Macchina(p, senza_mem=(0,))
    except rtl.DifferenzaRTL as e:
        assert 'senza memoria' in str(e), e
    else:
        raise AssertionError('LLD/LST su un core senza memoria non rifiutato')
    # con la porta dell'host: la memoria di un core senza memoria legge 0 e una scrittura non resta
    m.scrivi_host(0, ind(1, 1, 3), 0x55)
    assert m.leggi_host(0, ind(1, 1, 3)) == 0
    assert m.leggi_host(0, ind(0, 1, 3)) == 0x55     # il core con la memoria: la LST ha scritto 0x55 all'indirizzo 3


def main():
    n = 0
    for nome, f in list(globals().items()):
        if nome.startswith('prova_'):
            f()
            n += 1
    print(f'test_n1: {n} prove passate')


if __name__ == '__main__':
    main()
