"""Revisione 22: controlla il motivo dei nomi che restano sempre X in Verilator in una prova Rocket. Per ogni nome
dell'elenco segue le istanze nel .fir (anche quelle rese in linea da firtool, nome = istanza + "_" + resto) e dice se
nel suo modulo è un registro senza reset (`reg`) o una memoria. Un nome che è un `regreset`, ambiguo o non trovato
va guardato a mano: un registro con reset non deve restare sempre X.
Uso: python3 -I rocket/verifica_mai_stretti.py FILE.fir ELENCO.txt [TOP]   (uscita 1 se c'è un nome da guardare)
"""
import re
import sys
fir, elenco = sys.argv[1], sys.argv[2]
top = sys.argv[3] if len(sys.argv) > 3 else "FnxRocketTop"
moduli, cur = {}, None
for riga in open(fir):
    m = re.match(r"\s*(?:public )?(?:ext)?module (\w+)\s*:", riga)
    if m:
        cur = moduli.setdefault(m.group(1), {"inst": {}, "reg": set(), "regreset": set(), "mem": set()}); continue
    if cur is None: continue
    for chiave, rx in (("reg", r"\s*reg (\w+)\s*:"), ("regreset", r"\s*regreset (\w+)\s*:"), ("mem", r"\s*(?:c|s)?mem (\w+)\s*:")):
        m = re.match(rx, riga)
        if m: cur[chiave].add(m.group(1))
    m = re.match(r"\s*inst (\w+) of (\w+)", riga)
    if m: cur["inst"][m.group(1)] = m.group(2)
def cerca(nome, ins):
    return [x for x in ins if nome == x or nome.startswith(x + "_")]
tipi = {}
for n in [x.split("#", 1)[0].strip() for x in open(elenco)]:
    if not n:
        continue
    parti = n.split("/"); mod = top; ok = True
    coda = list(parti[:-1])
    u = parti[-1]
    while coda:
        p = coda.pop(0)
        if p in moduli[mod]["inst"]:
            mod = moduli[mod]["inst"][p]; continue
        # istanza resa in linea da firtool: nome = istanza + "_" + resto
        cand = [i for i in moduli[mod]["inst"] if p.startswith(i + "_")]
        if len(cand) != 1: ok = False; break
        mod = moduli[mod]["inst"][cand[0]]; coda.insert(0, p[len(cand[0]) + 1:])
    if ok and not coda:
        # anche l'ultimo pezzo può avere dentro istanze rese in linea
        while True:
            cand = [i for i in moduli[mod]["inst"] if u.startswith(i + "_")]
            if len(cand) != 1 or cerca(u, moduli[mod]["reg"] | moduli[mod]["regreset"] | moduli[mod]["mem"]): break
            mod = moduli[mod]["inst"][cand[0]]; u = u[len(cand[0]) + 1:]
    if not ok: k = "percorso non trovato"
    elif u in ("ram",) or cerca(u, moduli[mod]["mem"]) or mod.endswith("_ext") or not moduli[mod]: k = "memoria"
    else:
        # vale la dichiarazione più lunga che è un prefisso del nome (s2_probe_state prima di s2_probe)
        tutte = cerca(u, moduli[mod]["reg"] | moduli[mod]["regreset"])
        lunga = max(tutte, key=len) if tutte else None
        a = [lunga] if lunga in moduli[mod]["reg"] else []
        b = [lunga] if lunga in moduli[mod]["regreset"] else []
        k = "reg senza reset" if a and not b else "regreset" if b and not a else f"ambiguo {a} {b}" if a or b else "non trovato"
    tipi.setdefault(k, []).append(n + f" ({mod})")
for k, v in tipi.items():
    print(len(v), k, v[:8] if k not in ("memoria", "reg senza reset") else "")
sys.exit(1 if set(tipi) - {"memoria", "reg senza reset"} else 0)
