"""Guasti messi apposta (T4, D9): il banco a più clock deve vederli tutti, e le corse giuste non devono fermarsi.

Chip: chip/due.v (2 clock, discesa, reset attivo alto e attivo basso, memoria fra domini). Due calendari: uno con il
primo tick attivo al tick 0 e uno con fasi >= 1 (primo tick attivo dopo il tick 0).
Uso: python3 -I test_guasti.py [cartella di lavoro]
"""
import copy
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402
import interprete2 as I2  # noqa: E402
import calendario as cal  # noqa: E402
import abbassa as AB  # noqa: E402
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
import interprete as I0  # noqa: E402

CHIP = os.path.join(QUI, "chip", "due.v")
RESET = ["rst", "rst_n"]
TICK = 300
RISULTATI = []


def esito(nome, atteso_differenza, funzione):
    try:
        funzione()
        visto = False
        msg = "0 differenze"
    except B2.Differenza as e:
        visto = True
        msg = str(e)[:150]
    ok = visto == atteso_differenza
    RISULTATI.append(ok)
    print(f"{'OK ' if ok else 'NO '} {nome}: {'DIFFERENZA ' if visto else ''}{msg}")


class PerdePrimoFronte(I2.Interprete2):
    def __init__(self, f):
        super().__init__(f)
        self.primo = True

    def fronte(self):
        if self.primo:
            self.primo = False
            self._v = None
            self._avanza()
            return
        super().fronte()


def reg_per_nome(f, nome):
    return next(i for i, d in f.regs.items() if d["nome"] == nome)


def senza_fronte_reset(f, nome="d"):
    """Reset attivo basso con lo schema di oggi (E = R): resetta subito, anche senza fronte."""
    g = copy.deepcopy(f)
    d = reg_per_nome(g, nome)
    r, v, e = g.areset[d]
    g.areset[d] = (r, v, r)
    # la lettura mux(E, V, q) torna mux(R, V, q)
    for i, (op, w, args, interi) in list(g.nodi.items()):
        if op == "mux" and args == [e, v, d]:
            g.nodi[i] = (op, w, [r, v, d], interi)
    return g


def rp_sbagliato(f, modo):
    g = copy.deepcopy(f)
    rp = reg_per_nome(g, "fnx_rp_rst_n")
    if modo == "iniziale0":
        g.regs[rp]["init"] = 0
    elif modo == "next_costante":
        uno = next(i for i, (op, w, a, n) in g.nodi.items() if op == "const" and w == 1 and n == [1])
        g.regs[rp]["next"] = uno
    elif modo == "dominio_clkb":
        g.dom_reg[rp] = ("clkb", None)
    return g


def calendario_spostato(clocks_veri):
    """livello() di calendario.py con la fase di clkb sbagliata di 1 (il banco ha il suo calendario)."""
    vero = cal.livello

    def finto(p, fa, t):
        if (p, fa) == clocks_veri["clkb"]:
            return vero(p, fa + 1, t)
        return vero(p, fa, t)
    return vero, finto


def abbassa_sbagliato(f):
    """abbassa con la prima abilitazione spostata di un tick attivo."""
    g, info = AB.abbassa(f)
    # cambia la prima costante confrontata con fnx_tick in un'abilitazione: tick s -> (s + 1) mod L
    tick = reg_per_nome(g, "fnx_tick")
    for i, (op, w, a, n) in list(g.nodi.items()):
        if op == "eq" and a[0] == tick:
            c = a[1]
            vecchio = g.nodi[c][3][0]
            g.nodi[c] = ("const", g.nodi[c][1], [], [(vecchio + 1) % info["tick_attivi"]])
            break
    return g, info


def una_serie(clock_testi, cartella):
    p = P.prepara([CHIP], "due", clock_testi, cartella)
    f = p["f2"]
    print(f"--- clock {f.clocks}: {p['info']['tick_attivi']} tick attivi in {p['info']['periodo_comune']}, primo "
          f"tick attivo {p['info']['attivi'][0][0]}")
    for seme in (1, 2):
        esito(f"giusto v2 seme {seme}", False, lambda: P.corsa(p, "v2", seme, TICK, RESET))
        esito(f"giusto v0 seme {seme}", False, lambda: P.corsa(p, "v0", seme, TICK, RESET))
    esito("fronte perso al primo tick attivo", True,
          lambda: P.corsa(p, "v2", 1, TICK, RESET, interp=PerdePrimoFronte(f)))
    esito("reset attivo basso senza fronte (E = R)", True,
          lambda: P.corsa(p, "v2", 1, TICK, RESET, interp=I2.Interprete2(senza_fronte_reset(f))))
    # Rp nel dominio di clkb (il registro d è di clka): si vede solo se il reset cambia più volte fra due fronti di
    # clkb: reset che cambiano spesso (p_reset 0,5). Nota: Rp nel dominio di clka (lo stesso di d) non è un guasto
    # visibile: q lascia V solo a un fronte di clka con R = 0, che aggiorna anche Rp (provato: 0 differenze)
    for modo in ("iniziale0", "next_costante", "dominio_clkb"):
        esito(f"Rp sbagliato ({modo})", True,
              lambda: P.corsa(p, "v2", 1, TICK, RESET, p_reset=0.5, interp=I2.Interprete2(rp_sbagliato(f, modo))))
    for seme in (1, 2):
        esito(f"giusto v2 seme {seme}, reset che cambiano spesso", False,
              lambda: P.corsa(p, "v2", seme, TICK, RESET, p_reset=0.5))
        esito(f"giusto v0 seme {seme}, reset che cambiano spesso", False,
              lambda: P.corsa(p, "v0", seme, TICK, RESET, p_reset=0.5))
    vero, finto = calendario_spostato(f.clocks)
    cal.livello = finto
    try:
        esito("fase sbagliata in calendario.py", True, lambda: P.corsa(p, "v2", 1, TICK, RESET))
    finally:
        cal.livello = vero
    g, info = abbassa_sbagliato(f)
    esito("abilitazione sbagliata in abbassa", True,
          lambda: P.corsa(p, "v0", 1, TICK, RESET, interp=B2.InterpreteV0Abbassato(
              I0.Interprete(g, "tabella"), info["attivi"], info["periodo_comune"])))


def serie_valore_iniziale(cartella):
    """Guasto di D9 (revisori del codice, giro 1: mancava): registro con valore iniziale e reset attivo basso
    (registro e di chip/tre.v: init 9, reset a 2 con `negedge rst_n`, discesa di clkc) con lo schema E = R."""
    p = P.prepara([os.path.join(QUI, "chip", "tre.v")], "tre", ["clka=2", "clkb=4@1", "clkc=6@2"], cartella)
    f = p["f2"]
    print(f"--- tre.v, clock {f.clocks}: registro e con valore iniziale e reset attivo basso")
    for seme in (1, 2, 3):
        esito(f"giusto v2 seme {seme}", False, lambda: P.corsa(p, "v2", seme, TICK, RESET))
        esito(f"registro e con valore iniziale, E = R, seme {seme}", True,
              lambda: P.corsa(p, "v2", seme, TICK, RESET, interp=I2.Interprete2(senza_fronte_reset(f, "e"))))


def main(argv):
    cartella = argv[0] if argv else tempfile.mkdtemp(prefix="n5guasti_")
    una_serie(["clka=2", "clkb=6@1"], os.path.join(cartella, "a"))
    una_serie(["clka=4@1", "clkb=10@2"], os.path.join(cartella, "b"))
    serie_valore_iniziale(os.path.join(cartella, "c"))
    print(f"risultati: {sum(RISULTATI)} su {len(RISULTATI)} come atteso")
    return 0 if all(RISULTATI) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
