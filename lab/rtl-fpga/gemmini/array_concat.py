"""Formato nostro, fra firtool e il convertitore: riscrive gli `hw.array_concat` dell'MLIR generico (che il
convertitore non conosce) in un solo `hw.array_create` con gli stessi elementi nello stesso ordine. Vale solo quando
ogni operando è un `hw.array_create` o un `hw.aggregate_constant` di bit (i1); altrimenti si ferma.
Il convertitore non si modifica: questa funzione gli si mette davanti da fuori (prova_gemmini.py).

In HW il primo operando di array_concat è la parte alta, e in array_create il primo operando è l'elemento più alto:
quindi gli operandi si mettono in fila nell'ordine in cui compaiono.
"""
import re

DEF = re.compile(r'^    (%[\w.$-]+) = "(hw\.array_create|hw\.aggregate_constant)"(.*)$', re.M)
CONCAT = re.compile(r'^    (%[\w.$-]+) = "hw\.array_concat"\(([^)]*)\) : \(([^)]*)\) -> (!hw\.array<(\d+)x(\w+)>)(.*)$',
                    re.M)


class ErroreConcat(Exception):
    pass


def _elementi(nome, defs, costanti):
    if nome not in defs:
        raise ErroreConcat(f"operando {nome} di array_concat non è array_create o aggregate_constant")
    tipo, resto = defs[nome]
    if tipo == "hw.array_create":
        m = re.match(r'\(([^)]*)\)', resto)
        return [x.strip() for x in m.group(1).split(",")]
    m = re.match(r'\(\) <\{fields = \[([^\]]*)\]\}> : \(\) -> !hw\.array<(\d+)xi1>', resto)
    if not m:
        raise ErroreConcat(f"aggregate_constant {nome} non di bit")
    out = []
    for f in m.group(1).split(","):
        f = f.strip()
        if f not in ("false", "true"):
            raise ErroreConcat(f"campo {f} in {nome}")
        out.append(costanti[f])
    return out


def riscrivi(testo):
    if "hw.array_concat" not in testo:
        return testo, 0
    defs = {m.group(1): (m.group(2), m.group(3)) for m in DEF.finditer(testo)}
    n = 0

    def uno(m):
        nonlocal n
        n += 1
        # costanti di bit proprie di questo array_concat, subito prima, con la sua stessa posizione (loc): così la
        # mappa delle istanze (--mappa-istanze) le mette nella stessa istanza
        costanti = {"false": f"%fnx_concat{n}_0", "true": f"%fnx_concat{n}_1"}
        ops = [x.strip() for x in m.group(2).split(",")]
        el = [e for o in ops for e in _elementi(o, defs, costanti)]
        if len(el) != int(m.group(5)):
            raise ErroreConcat(f"{m.group(1)}: {len(el)} elementi invece di {m.group(5)}")
        if m.group(6) != "i1" and any(e in costanti.values() for e in el):
            raise ErroreConcat(f"{m.group(1)}: costanti di bit in un array di {m.group(6)}")
        loc = re.search(r" (loc\([^)]*\))\s*$", m.group(7))
        coda = f" {loc.group(1)}" if loc else ""
        righe = [f'    {costanti["false"]} = "hw.constant"() <{{value = false}}> : () -> i1{coda}',
                 f'    {costanti["true"]} = "hw.constant"() <{{value = true}}> : () -> i1{coda}']
        tipi = ", ".join([m.group(6)] * len(el))
        righe.append(f'    {m.group(1)} = "hw.array_create"({", ".join(el)}) : ({tipi}) -> {m.group(4)}{m.group(7)}')
        return "\n".join(righe)

    nuovo = CONCAT.sub(uno, testo)
    if "hw.array_concat" in nuovo:
        raise ErroreConcat("resta un hw.array_concat di forma non attesa")
    return nuovo, n
