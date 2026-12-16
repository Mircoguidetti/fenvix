"""L3, controllo (a): il .fnx con --mappa-istanze è uguale a quello senza, tranne i numeri nei nomi dei registri
interni delle memorie (`<memoria>_rw<riga MLIR>_...`, `_r<riga>_`, `_w<riga>_`: la riga cambia perché il passo aggiunge
righe). Questi numeri si rinumerano nell'ordine in cui compaiono, in tutti e due i file; poi il testo deve essere
uguale byte per byte. Riporta anche quanti registri interni sono stati rinumerati.
Uso: python3 -I uguale_mappa.py SENZA.fnx CON.fnx
"""
import re
import sys

NUMERO = re.compile(r'(?<=_)(?:r|rw|w)\d+(?=_)')


def normalizza(testo):
    nomi = {}

    def sost(m):
        return nomi.setdefault(m.group(0), f"N{len(nomi)}")
    righe = []
    for r in testo.split("\n"):
        p = r.split()
        if len(p) >= 3 and p[0] == "reg" and p[-1] == "interno":
            r = NUMERO.sub(sost, r)
        elif NUMERO.search(r) and any(x in r for x in nomi):
            raise SystemExit(f"nome rinumerato usato fuori dalla dichiarazione di un registro interno: {r[:120]}")
        righe.append(r)
    return "\n".join(righe), len(nomi)


def main(a, b):
    ta, tb = open(a).read(), open(b).read()
    na, ka = normalizza(ta)
    nb, kb = normalizza(tb)
    if na != nb:
        diverse = [i for i, (x, y) in enumerate(zip(na.split("\n"), nb.split("\n"))) if x != y]
        raise SystemExit(f"DIVERSI dopo la rinumerazione: {len(diverse)} righe, prima {diverse[:3]}")
    print(f"uguali: byte per byte {'sì' if ta == tb else 'no'}; dopo la rinumerazione dei registri interni sì "
          f"({ka} numeri rinumerati)")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
