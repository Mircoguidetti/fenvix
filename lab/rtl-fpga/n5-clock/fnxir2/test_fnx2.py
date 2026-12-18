"""Test di T1: calendario e testo FNX-IR v2 (andata e ritorno, lettore stretto). Uso: python3 test_fnx2.py"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import calendario as cal  # noqa: E402
import fnx2  # noqa: E402

FALLITI = []


def verifica(cond, cosa):
    if not cond:
        FALLITI.append(cosa)
        print("FALLITO:", cosa)


def errore(funzione, parola, cosa):
    try:
        funzione()
    except (fnx2.ErroreFnx2, cal.ErroreCalendario) as e:
        verifica(parola in str(e), f"{cosa}: messaggio senza {parola!r}: {e}")
        return
    verifica(False, f"{cosa}: nessun errore")


# ---------- calendario: controllato contro una simulazione a mano dei livelli ----------
def livelli_a_mano(p, f, n):
    # clock 0 prima del tick 0; dal tick f in poi alto per p/2 tick e basso per p/2 tick
    return [0 if t < f else (1 if (t - f) % p < p // 2 else 0) for t in range(n)]


for p, f in [(2, 0), (4, 1), (6, 2), (10, 4), (8, 0)]:
    a_mano = livelli_a_mano(p, f, 3 * p)
    verifica([cal.livello(p, f, t) for t in range(3 * p)] == a_mano, f"livello P={p} F={f}")
    verifica(cal.livello(p, f, -1) == 0, f"livello a t=-1 P={p} F={f}")

clk = {"a": (2, 0), "b": (6, 1)}
h, att = cal.tick_attivi(clk, {"a", "b", "b~"})
verifica(h == 6, "H = mcm(2,6) = 6")
# a sale ai tick 0,2,4; b sale al tick 1 (livello 0 a t=0, 1 a t=1), scende al tick 4
verifica(att == [(0, frozenset({"a"})), (1, frozenset({"b"})), (2, frozenset({"a"})),
                 (4, frozenset({"a", "b~"}))], f"tick attivi {att}")
h2, att2 = cal.tick_attivi(clk, {"b"})
verifica((h2, att2) == (6, [(1, frozenset({"b"}))]), f"solo b {att2}")
verifica([cal.tick_reale(att, h, k) for k in range(6)] == [0, 1, 2, 4, 6, 7], "tick_reale")
# periodicità dal tick 0: i fronti in [H, 2H) sono quelli di [0, H) spostati di H
for t in range(h):
    verifica(cal.fronti(clk, t) == cal.fronti(clk, t + h), f"periodico al tick {t}")
errore(lambda: cal.controlla_clock("x", 3, 0), "non pari", "periodo dispari")
errore(lambda: cal.controlla_clock("x", 4, 2), "fuori", "fase = P/2")
errore(lambda: cal.tick_attivi({"a": (2, 0)}, {"z"}), "senza clock", "dominio senza clock")


# ---------- modello v2 ----------
def modello():
    f = fnx2.Fnx2()
    f.nome = "prova"
    f.aggiungi_clock("clka", 2, 0)
    f.aggiungi_clock("clkb", 6, 1)
    x = f.ingresso("x", 8)
    rn = f.ingresso("rst_n", 1)
    g = f.ingresso("gate", 1)
    ra = f.registro("ra", 8, 3)
    rb = f.registro("rb", 8, 0)
    rp = f.registro("rp", 1, 1, interno=True)
    m = f.memoria("m", 8, 4, "m")
    r = f.op("xor", 1, [rn, f.op("const", 1, [], [1])])
    e = f.op("and", 1, [rn, rn])        # solo per avere un valore di 1 bit (la semantica non conta qui)
    v = f.op("const", 8, [], [5])
    s = f.op("add", 8, [x, ra])
    ind = f.op("extract", 2, [rb], [0])
    lt = f.op("memr", 8, [m, ind])
    f.prossimo(ra, s)
    f.prossimo(rb, lt)
    f.prossimo(rp, rn)
    f.metti_dominio(ra, "clka")
    f.metti_dominio(rb, "clkb~", g)
    f.metti_dominio(rp, "*")
    f.metti_areset(rb, r, v, e)
    f.scrivi_dominio(m, g, ind, x, "clka")
    f.scrivi_dominio(m, rp, ind, s, "clkb", g)
    f.uscita("y", rb)
    return f


t1 = modello().testo()
f2 = fnx2.leggi_testo(t1)
t2 = f2.testo()
verifica(t1 == t2, "andata e ritorno identica")
verifica(f2.clocks == {"clka": (2, 0), "clkb": (6, 1)}, "clock letti")
verifica(len(f2.dom_memw[next(iter(f2.mems))]) == 2, "domini delle memw letti")
verifica(f2.clock is None, "nessun clock v0 nel modello letto")
righe = t1.split("\n")
verifica(righe[0] == "fnxir 2" and righe[2].startswith("clock clka 2 0"), "intestazione v2")
verifica(f2.domini_usati() == {"clka", "clkb", "clkb~"}, "domini usati (senza *)")
verifica(f2.dom_reg[5] == ("*", None), "dominio * letto")
print(t1)


def cambia(vecchio, nuovo, testo=t1):
    assert vecchio in testo, vecchio
    return testo.replace(vecchio, nuovo, 1)


L = fnx2.leggi_testo
errore(lambda: L(cambia("fnxir 2", "fnxir 0")), "fnxir 2", "intestazione v0")
errore(lambda: L(cambia("clock clka 2 0\nclock clkb 6 1\n", "")), "clock", "senza clock")
errore(lambda: L(cambia("clock clkb 6 1", "clock clkb 6 3")), "fuori", "fase troppo grande")
errore(lambda: L(cambia("clock clkb 6 1", "clock clkb 5 1")), "non pari", "periodo dispari")
errore(lambda: L(cambia("clock clkb 6 1", "clock clka 6 1")), "ripetuto", "clock ripetuto")
errore(lambda: L(cambia("clock clkb 6 1", "clock x 6 1")), "ingresso", "clock con nome di ingresso")
errore(lambda: L(cambia("clock clkb 6 1", "clock fnx~clock 6 1")), "non valido", "clock con ~")
errore(lambda: L(cambia("dom %3 clka\n", "")), "senza dominio", "registro senza dom")
errore(lambda: L(cambia("dom %3 clka", "dom %3 clkz")), "senza clock", "dominio sconosciuto")
errore(lambda: L(cambia("dom %3 clka", "dom %3 clka %0")), "1 bit", "porta larga 8")
errore(lambda: L(cambia("dom %3 clka", "dom %3 clka\ndom %3 clka")), "due domini", "due dom")
errore(lambda: L(cambia("dom %3 clka", "dom %0 clka")), "non è un registro", "dom su ingresso")
errore(lambda: L(cambia("areset %4 %8 %10 %9", "areset %4 %8 %13 %9")), "costante", "V non costante")
errore(lambda: L(cambia("areset %4 %8 %10 %9", "areset %4 %0 %10 %9")), "largo", "R di 8 bit")
errore(lambda: L(cambia("areset %4 %8 %10 %9", "areset %4 %8 %10")), "atteso", "areset corto")
errore(lambda: L(cambia("memw %6 %2 %12 %0 clka", "memw %6 %2 %12 %0")), "DOMINIO", "memw senza dominio")
errore(lambda: L(cambia("memw %6 %2 %12 %0 clka", "memw %6 %2 %12 %0 clkq")), "senza clock", "memw dominio ignoto")
errore(lambda: L(cambia("out y %4", "out y %4\ndom %3 clka")), "fuori ordine", "dom dopo out")
errore(lambda: L(cambia("dom %3 clka", "areset %4 %8 %10 %9\ndom %3 clka").replace(
    "areset %4 %8 %10 %9\nmemw", "memw", 1)), "fuori ordine", "areset prima di dom")
errore(lambda: L(cambia("next %3 %11", "next %3 %99")), "riga", "next su valore non definito")
errore(lambda: L(cambia("clock clkb 6 1", "clock clkb 6 1\nclock clkc 4 0")), "mai usati", "clock non usato")
errore(lambda: L(cambia("dom %3 clka", "dom %3 clka extra x")), "atteso", "dom troppo lungo")
errore(lambda: L(cambia("dom %5 *", "dom %5 * %2")), "porta", "dominio * con porta")
errore(lambda: L(cambia("dom %3 clka", "dom %3 *~")), "senza clock", "dominio *~")
# il numero di riga dell'errore della parte v0 è quello del testo v2
n_next = righe.index("next %3 %11") + 1
try:
    L(cambia("next %3 %11", "next %3 %99"))
except fnx2.ErroreFnx2 as e:
    verifica(f"riga {n_next}:" in str(e), f"numero di riga v0 = riga v2 ({e})")

# modello in memoria: errori senza passare dal testo
f = fnx2.Fnx2()
f.aggiungi_clock("c", 2, 0)
errore(lambda: f.ingresso("c", 1), "clock", "ingresso con nome di clock")
errore(lambda: f.aggiungi_clock("c d", 2, 0), "non valido", "nome con spazio")
errore(lambda: fnx2.Fnx2().testo(), "nessun clock", "modello senza clock")

print("FALLITI:", len(FALLITI))
sys.exit(1 if FALLITI else 0)
