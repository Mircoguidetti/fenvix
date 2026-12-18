"""Forme accettate da converti2 contro Verilator (T5, D2 e D6): con --public-flat-rw (registri, memorie e uscite)
e senza (solo uscite, VPI non vede lo stato). Reset che partono a 0 (reset attivo basso già attivo senza fronte,
la regola del tick 0 di D6) e a 1; reset che cambiano di rado e spesso. Modi v2 (Interprete2) e v0 (abbassato).
Uso: python3 -I test_forme.py [cartella]
"""
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import prova2 as P  # noqa: E402
import banco2 as B2  # noqa: E402
import test_converti2 as TC  # noqa: E402
import test_guasti as TG  # noqa: E402
import interprete2 as I2  # noqa: E402

TICK = 400
RESET = ["rst", "rst_n"]


def main(argv):
    cartella = argv[0] if argv else tempfile.mkdtemp(prefix="n5forme_")
    corse = fermate = 0
    for nome, (corpo, clock, atteso) in TC.CASI.items():
        if atteso is not None:
            continue
        sotto = os.path.join(cartella, nome.replace(" ", "_").replace("+", "p"))
        os.makedirs(sotto, exist_ok=True)
        file_v = os.path.join(sotto, "t.v")
        with open(file_v, "w") as f:
            f.write(TC.INTESTA + "  " + corpo + "\nendmodule\n")
        p = P.prepara([file_v], "t", clock, sotto)
        P.prepara_senza_pfrw(p, [file_v], sotto)
        righe = []
        for seme in (1, 2):
            for p_reset in (0.05, 0.3):
                for iniziali in (None, {"rst_n": 1}):
                    for modo in ("v2", "v0"):
                        for senza in (False, True):
                            corse += 1
                            try:
                                if senza:
                                    P.corsa_senza_pfrw(p, modo, seme, TICK, RESET, p_reset, iniziali)
                                else:
                                    P.corsa(p, modo, seme, TICK, RESET, p_reset, iniziali=iniziali)
                            except B2.Differenza as e:
                                fermate += 1
                                righe.append(f"    seme {seme} p_reset {p_reset} iniziali {iniziali} modo {modo} "
                                             f"{'senza' if senza else 'con'} --public-flat-rw: DIFFERENZA {e}")
        print(f"{nome}: clock {p['f2'].clocks}, {len(righe)} fermate su 32 corse")
        if p["f2"].areset and any(d["nome"].startswith("fnx_rp_") for d in p["f2"].regs.values()):
            # guasto messo apposta: reset attivo basso senza la regola del tick 0 (E = R); deve fermarsi anche
            # senza --public-flat-rw (solo uscite)
            g = TG.senza_fronte_reset(p["f2"], "r")
            for senza in (False, True):
                try:
                    if senza:
                        vl = B2.ModelloVerilator2(p["so_senza"], p["top"], p["ingressi"], p["uscite"],
                                                  p["clock_banco"], 0)
                        try:
                            B2.confronta_uscite(I2.Interprete2(g), vl, p["f2"],
                                                B2.BancoCasuale(p["ingressi"], 1, RESET, 0.05), TICK)
                        finally:
                            vl.chiudi()
                    else:
                        P.corsa(p, "v2", 1, TICK, RESET, interp=I2.Interprete2(g))
                    fermate += 1
                    print(f"    NO: guasto E = R non visto {'senza' if senza else 'con'} --public-flat-rw")
                except B2.Differenza as e:
                    print(f"    guasto E = R visto {'senza' if senza else 'con'} --public-flat-rw: {str(e)[:120]}")
        for r in righe:
            print(r)
    print(f"totale: {corse} corse da {TICK} tick attivi, {fermate} fermate")
    return 1 if fermate else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
