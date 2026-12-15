"""Modello in memoria di FNX-IR v0, scrittura e lettura del testo. Contratto: docs/rtl-fpga/contratti/FNX-IR.md.

Testo (una riga per elemento; prima le dichiarazioni, poi le operazioni in ordine topologico, poi next/memw/out):
  fnxir 0
  modulo NOME
  clock NOME
  in %ID NOME LARGHEZZA
  reg %ID NOME LARGHEZZA INIZIALE [interno]
  mem %ID NOME LARGHEZZA PROFONDITA NOME_VERILOG
  %ID = OP LARGHEZZA [argomenti %ID ...] [interi #N ...]
  next %REG %VALORE
  memw %MEM %ABILITAZIONE %INDIRIZZO %DATO
  out NOME %VALORE
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ops import OPS  # noqa: E402


class ErroreFnx(Exception):
    pass


class Fnx:
    def __init__(self):
        self.nome = "?"
        self.clock = None
        self.prossimo_id = 0
        self.ingressi = []      # (id, nome, larghezza)
        self.regs = {}          # id -> dict(nome, larghezza, init, next, interno)
        self.mems = {}          # id -> dict(nome, larghezza, profondita, vnome, scritture)
        self.nodi = {}          # id -> (op, larghezza, argomenti, interi)   (ordine di inserimento = topologico)
        self.uscite = []        # (nome, id)
        self.larghezze = {}     # id -> larghezza di ogni valore

    def _nuovo(self):
        i = self.prossimo_id
        self.prossimo_id += 1
        return i

    def larghezza(self, i):
        return self.larghezze[i]

    def ingresso(self, nome, w):
        i = self._nuovo()
        self.ingressi.append((i, nome, w))
        self.larghezze[i] = w
        return i

    def registro(self, nome, w, init, interno=False):
        i = self._nuovo()
        self.regs[i] = {"nome": nome, "larghezza": w, "init": init & ((1 << w) - 1), "next": None,
                        "interno": interno}
        self.larghezze[i] = w
        return i

    def memoria(self, nome, w, profondita, vnome):
        i = self._nuovo()
        self.mems[i] = {"nome": nome, "larghezza": w, "profondita": profondita, "vnome": vnome, "scritture": []}
        return i

    def op(self, nome, w, args, interi=()):
        if nome not in OPS:
            raise ErroreFnx(f"operazione {nome} non in ops.py")
        n_args = OPS[nome][0]
        if n_args >= 0 and len(args) != n_args:
            raise ErroreFnx(f"{nome}: {len(args)} argomenti invece di {n_args}")
        if nome == "memr":
            if args[0] not in self.mems:
                raise ErroreFnx("memr senza memoria")
            if w != self.mems[args[0]]["larghezza"]:
                raise ErroreFnx("memr con larghezza diversa dalla memoria")
        else:
            for a in args:
                if a not in self.larghezze:
                    raise ErroreFnx(f"{nome}: argomento %{a} non ancora definito (ordine topologico)")
        self._controlla_larghezze(nome, w, args, interi)
        if nome == "const":
            interi = [interi[0] & ((1 << w) - 1)]
        i = self._nuovo()
        self.nodi[i] = (nome, w, list(args), list(interi))
        self.larghezze[i] = w
        return i

    def _controlla_larghezze(self, nome, w, args, interi):
        ws = [self.larghezze[a] for a in args if a in self.larghezze]
        if nome in ("and", "or", "xor", "add", "sub", "mul", "divu", "divs", "modu", "mods", "shl", "shru", "shrs"):
            if ws[0] != w or ws[1] != w:
                raise ErroreFnx(f"{nome}: larghezze {ws} diverse dal risultato {w}")
        elif nome in ("eq", "ne", "ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge"):
            if w != 1 or ws[0] != ws[1]:
                raise ErroreFnx(f"{nome}: larghezze {ws} -> {w}")
        elif nome == "mux":
            if ws[0] != 1 or ws[1] != w or ws[2] != w:
                raise ErroreFnx(f"mux: larghezze {ws} -> {w}")
        elif nome == "extract":
            if interi[0] + w > ws[0]:
                raise ErroreFnx(f"extract fuori dal valore: {interi[0]}+{w} > {ws[0]}")
        elif nome == "concat":
            if sum(ws) != w:
                raise ErroreFnx(f"concat: somma {sum(ws)} != {w}")
        elif nome == "repl":
            if w % ws[0]:
                raise ErroreFnx("repl: larghezza non multipla")

    def prossimo(self, reg, valore):
        if self.regs[reg]["next"] is not None:
            raise ErroreFnx(f"registro {self.regs[reg]['nome']} con due valori futuri")
        if self.larghezze[valore] != self.regs[reg]["larghezza"]:
            raise ErroreFnx(f"registro {self.regs[reg]['nome']}: larghezza del valore futuro diversa")
        self.regs[reg]["next"] = valore

    def scrivi(self, mem, en, indirizzo, dato):
        if self.larghezze[en] != 1 or self.larghezze[dato] != self.mems[mem]["larghezza"]:
            raise ErroreFnx(f"memw su {self.mems[mem]['nome']}: larghezze sbagliate")
        self.mems[mem]["scritture"].append((en, indirizzo, dato))

    def uscita(self, nome, valore):
        self.uscite.append((nome, valore))

    # ---------- testo ----------
    def testo(self):
        r = ["fnxir 0", f"modulo {self.nome}"]
        if self.clock:
            r.append(f"clock {self.clock}")
        for i, nome, w in self.ingressi:
            r.append(f"in %{i} {nome} {w}")
        for i, d in self.regs.items():
            r.append(f"reg %{i} {d['nome']} {d['larghezza']} {d['init']}" + (" interno" if d["interno"] else ""))
        for i, d in self.mems.items():
            r.append(f"mem %{i} {d['nome']} {d['larghezza']} {d['profondita']} {d['vnome']}")
        for i, (nome, w, args, interi) in self.nodi.items():
            r.append(f"%{i} = {nome} {w}" + "".join(f" %{a}" for a in args) + "".join(f" #{n}" for n in interi))
        for i, d in self.regs.items():
            if d["next"] is None:
                raise ErroreFnx(f"registro {d['nome']} senza valore futuro")
            r.append(f"next %{i} %{d['next']}")
        for i, d in self.mems.items():
            for en, ind, dato in d["scritture"]:
                r.append(f"memw %{i} %{en} %{ind} %{dato}")
        for nome, v in self.uscite:
            r.append(f"out {nome} %{v}")
        return "\n".join(r) + "\n"


def leggi_testo(testo):
    f = Fnx()
    massimo = -1

    def idv(t):
        if not t.startswith("%"):
            raise ErroreFnx(f"atteso %ID, trovato {t}")
        return int(t[1:])

    for n, riga in enumerate(testo.split("\n"), 1):
        riga = riga.split("//")[0].strip()
        if not riga:
            continue
        p = riga.split()
        try:
            if p[0] == "fnxir":
                if p[1] != "0":
                    raise ErroreFnx(f"versione FNX-IR {p[1]} non supportata")
            elif p[0] == "modulo":
                f.nome = p[1]
            elif p[0] == "clock":
                f.clock = p[1]
            elif p[0] == "in":
                i = idv(p[1])
                f.ingressi.append((i, p[2], int(p[3])))
                f.larghezze[i] = int(p[3])
            elif p[0] == "reg":
                i = idv(p[1])
                f.regs[i] = {"nome": p[2], "larghezza": int(p[3]), "init": int(p[4]), "next": None,
                             "interno": len(p) > 5 and p[5] == "interno"}
                f.larghezze[i] = int(p[3])
            elif p[0] == "mem":
                i = idv(p[1])
                f.mems[i] = {"nome": p[2], "larghezza": int(p[3]), "profondita": int(p[4]), "vnome": p[5],
                             "scritture": []}
            elif p[0] == "next":
                f.prossimo(idv(p[1]), idv(p[2]))
            elif p[0] == "memw":
                f.scrivi(idv(p[1]), idv(p[2]), idv(p[3]), idv(p[4]))
            elif p[0] == "out":
                f.uscita(p[1], idv(p[2]))
            elif p[0].startswith("%") and p[1] == "=":
                i = idv(p[0])
                args = [idv(x) for x in p[4:] if x.startswith("%")]
                interi = [int(x[1:]) for x in p[4:] if x.startswith("#")]
                f.prossimo_id = i
                j = f.op(p[2], int(p[3]), args, interi)
                assert j == i
            else:
                raise ErroreFnx(f"riga non riconosciuta")
            for x in p:
                if x.startswith("%"):
                    massimo = max(massimo, int(x[1:]))
        except (ErroreFnx, IndexError, ValueError) as e:
            raise ErroreFnx(f"riga {n}: {riga!r}: {e}")
    f.prossimo_id = massimo + 1
    return f
