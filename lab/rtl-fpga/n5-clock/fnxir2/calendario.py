"""Calendario dei clock di FNX-IR v2 (D11 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md).

Clock = (nome, periodo P pari >= 2, fase F con 0 <= F < P/2), in tick base.
Livello al tick t: 1 se (t - F) mod P < P/2, altrimenti 0. Prima del tick 0 ogni clock vale 0 (come le porte di
Verilator all'avvio); con F < P/2 la formula dà già 0 a t = -1, quindi il calendario è periodico dal tick 0.
Fronte di salita al tick t: livello(t-1) = 0 e livello(t) = 1 (dominio "NOME"); discesa: 1 -> 0 (dominio "NOME~").
Tick attivi: tick in cui c'è almeno un fronte usato. Il periodo comune H è il minimo comune multiplo dei periodi.
Questo modulo è usato da abbassa.py e dal convertitore; il banco Verilator ne ha uno suo, scritto a parte (D9).
"""
from math import gcd


class ErroreCalendario(Exception):
    pass


MAX_TICK_ATTIVI = 65536


def controlla_clock(nome, periodo, fase):
    if not isinstance(periodo, int) or not isinstance(fase, int):
        raise ErroreCalendario(f"clock {nome}: periodo e fase devono essere interi")
    if periodo < 2 or periodo % 2:
        raise ErroreCalendario(f"clock {nome}: periodo {periodo} non pari o minore di 2")
    if not 0 <= fase < periodo // 2:
        raise ErroreCalendario(f"clock {nome}: fase {fase} fuori da 0..{periodo // 2 - 1} (un clock che parte alto "
                               f"non è supportato: in Verilator darebbe una salita in più al primo eval, D11)")


def livello(periodo, fase, t):
    if t < 0:
        return 0
    return 1 if (t - fase) % periodo < periodo // 2 else 0


def fronti(clock, t):
    """Domini con un fronte al tick t: insieme di 'NOME' (salita) e 'NOME~' (discesa). clock: {nome: (P, F)}."""
    r = set()
    for nome, (p, f) in clock.items():
        a, b = livello(p, f, t - 1), livello(p, f, t)
        if a == 0 and b == 1:
            r.add(nome)
        elif a == 1 and b == 0:
            r.add(nome + "~")
    return r


def periodo_comune(clock):
    h = 1
    for p, _f in clock.values():
        h = h * p // gcd(h, p)
    return h


def tick_attivi(clock, domini_usati):
    """Tick t in [0, H) con almeno un fronte di un dominio usato, e per ognuno l'insieme dei domini usati con un
    fronte. Ritorna (H, [(t, frozenset(domini))])."""
    for nome, (p, f) in clock.items():
        controlla_clock(nome, p, f)
    base = {d.rstrip("~") for d in domini_usati}
    if base - set(clock):
        raise ErroreCalendario(f"domini senza clock dichiarato: {sorted(base - set(clock))}")
    h = periodo_comune(clock)
    if h > 64 * MAX_TICK_ATTIVI:
        raise ErroreCalendario(f"periodo comune {h} troppo grande")
    attivi = []
    for t in range(h):
        d = fronti(clock, t) & set(domini_usati)
        if d:
            attivi.append((t, frozenset(d)))
    if not attivi:
        raise ErroreCalendario("nessun fronte usato nel periodo comune")
    if len(attivi) > MAX_TICK_ATTIVI:
        raise ErroreCalendario(f"{len(attivi)} tick attivi nel periodo comune: più di {MAX_TICK_ATTIVI}")
    return h, attivi


def tick_reale(attivi, h, k):
    """Tick base reale del k-esimo tick attivo (k da 0)."""
    n = len(attivi)
    return (k // n) * h + attivi[k % n][0]
