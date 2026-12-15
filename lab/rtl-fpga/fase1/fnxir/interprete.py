"""Interprete di FNX-IR v0 (S5 e F10 del progetto): giudice semplice, non veloce.

Due modi con lo stesso risultato:
- "generato": traduce FNX-IR una volta in una funzione Python e la esegue a ogni ciclo (per i chip grandi);
- "tabella": passa le operazioni una alla volta con la tabella ops.OPS (controllo sui chip piccoli).

Ciclo (decisione O1, docs/rtl-fpga/fase1/gstack/10-plan-eng-review-banco.md):
  imposta(ingressi) -> valuta() dà le uscite O_k = f(S_k, I_k) -> fronte() porta lo stato a S_{k+1}.
Registri: si leggono a inizio ciclo, `next` scrive alla fine. Memorie: `memr` legge lo stato di inizio ciclo, le
`memw` si applicano alla fine nell'ordine del file (l'ultima vince). Indice fuori dalla memoria: lettura 0, scrittura
ignorata (H6: fuori supporto v0, il convertitore lo segnala).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ops import OPS, maschera  # noqa: E402
import ops as _ops  # noqa: E402


class ErroreInterprete(Exception):
    pass


class Interprete:
    def __init__(self, fnx, modo="generato"):
        self.f = fnx
        self.modo = modo
        self.ingr_nome = {nome: (i, w) for i, nome, w in fnx.ingressi}
        self.I = {i: 0 for i, _n, _w in fnx.ingressi}
        self.R = {i: d["init"] for i, d in fnx.regs.items()}
        self.M = {i: [0] * d["profondita"] for i, d in fnx.mems.items()}
        self._ultimo = None
        if modo == "generato":
            self._compila()
        elif modo != "tabella":
            raise ErroreInterprete(f"modo {modo}")

    # ---------- interfaccia del banco ----------
    def imposta(self, ingressi):
        for nome, v in ingressi.items():
            if nome == self.f.clock:
                continue
            if nome not in self.ingr_nome:
                raise ErroreInterprete(f"ingresso {nome} sconosciuto")
            i, w = self.ingr_nome[nome]
            self.I[i] = v & maschera(w)
        self._ultimo = None

    def valuta(self):
        if self.modo == "generato":
            self._ultimo = self._fn(self.I, self.R, self.M)
            uscite = self._ultimo[0]
        else:
            self._ultimo = self._valuta_tabella()
            uscite = self._ultimo[0]
        return {nome: uscite[k] for k, (nome, _v) in enumerate(self.f.uscite)}

    def fronte(self):
        if self._ultimo is None:
            self.valuta()
        _usc, prossimi, scritture = self._ultimo
        for k, i in enumerate(self.f.regs):
            self.R[i] = prossimi[k]
        for mid, en, ind, dato in scritture:
            if en and ind < len(self.M[mid]):
                self.M[mid][ind] = dato
        self._ultimo = None

    def stato(self):
        """Registri non interni per nome e memorie per nome (lista per indice FNX-IR)."""
        s = {d["nome"]: self.R[i] for i, d in self.f.regs.items() if not d["interno"]}
        for i, d in self.f.mems.items():
            s[d["nome"]] = list(self.M[i])
        return s

    # ---------- modo tabella ----------
    def _valuta_tabella(self):
        f = self.f
        v = dict(self.I)
        v.update(self.R)
        for i, (nome, w, args, interi) in f.nodi.items():
            if nome == "memr":
                mem = self.M[args[0]]
                ind = v[args[1]]
                v[i] = mem[ind] if ind < len(mem) else 0
            else:
                ws = [f.larghezze[a] for a in args]
                v[i] = OPS[nome][2](w, ws, [v[a] for a in args], interi)
        uscite = [v[x] for _n, x in f.uscite]
        prossimi = [v[d["next"]] for d in f.regs.values()]
        scritture = [(mid, v[en], v[ind], v[dato]) for mid, d in f.mems.items() for en, ind, dato in d["scritture"]]
        return uscite, prossimi, scritture

    # ---------- modo generato ----------
    def _espressione(self, i, nome, w, args, interi):
        f = self.f
        a = [f"v{x}" for x in args]
        m = maschera(w)
        semplici = {"and": "({0} & {1})", "or": "({0} | {1})", "xor": "({0} ^ {1})",
                    "add": "(({0} + {1}) & %d)" % m, "sub": "(({0} - {1}) & %d)" % m,
                    "mul": "(({0} * {1}) & %d)" % m,
                    "eq": "(1 if {0} == {1} else 0)", "ne": "(1 if {0} != {1} else 0)",
                    "ult": "(1 if {0} < {1} else 0)", "ule": "(1 if {0} <= {1} else 0)",
                    "ugt": "(1 if {0} > {1} else 0)", "uge": "(1 if {0} >= {1} else 0)",
                    "mux": "({1} if {0} else {2})",
                    "shl": "((({0} << {1}) & %d) if {1} < %d else 0)" % (m, w),
                    "shru": "(({0} >> {1}) if {1} < %d else 0)" % w}
        if nome in semplici:
            return semplici[nome].format(*a)
        if nome == "const":
            return str(interi[0] & m)
        if nome == "extract":
            return f"(({a[0]} >> {interi[0]}) & {m})"
        if nome == "concat":
            ws = [f.larghezze[x] for x in args]
            parti, spost = [], 0
            for x, wx in reversed(list(zip(a, ws))):
                parti.append(f"({x} << {spost})" if spost else x)
                spost += wx
            return "(" + " | ".join(parti) + ")"
        if nome == "memr":
            mid, ind = args
            prof = f.mems[mid]["profondita"]
            return f"(M{mid}[v{ind}] if v{ind} < {prof} else 0)"
        # operazioni con segno e divisioni: funzione della tabella (stesso codice del modo tabella)
        ws = [f.larghezze[x] for x in args]
        return f"_OP_{nome}({w}, {ws!r}, [{', '.join(a)}], {interi!r})"

    def _compila(self):
        f = self.f
        righe = ["def _valuta(I, R, M):"]
        for i, _n, _w in f.ingressi:
            righe.append(f"    v{i} = I[{i}]")
        for i in f.regs:
            righe.append(f"    v{i} = R[{i}]")
        for mid in f.mems:
            righe.append(f"    M{mid} = M[{mid}]")
        for i, (nome, w, args, interi) in f.nodi.items():
            righe.append(f"    v{i} = {self._espressione(i, nome, w, args, interi)}")
        righe.append("    return ([" + ", ".join(f"v{x}" for _n, x in f.uscite) + "], [" +
                     ", ".join(f"v{d['next']}" for d in f.regs.values()) + "], [" +
                     ", ".join(f"({mid}, v{en}, v{ind}, v{dato})" for mid, d in f.mems.items()
                               for en, ind, dato in d["scritture"]) + "])")
        sorgente = "\n".join(righe) + "\n"
        ambiente = {f"_OP_{k}": v[2] for k, v in OPS.items() if v[2] is not None}
        exec(compile(sorgente, f"<fnx {f.nome}>", "exec"), ambiente)
        self._fn = ambiente["_valuta"]
        self.sorgente = sorgente


def hash_stato(stato):
    """Hash dello stato di un ciclo: sha256 di 'nome=valore' ordinato per nome (memorie come lista)."""
    import hashlib
    h = hashlib.sha256()
    for k in sorted(stato):
        v = stato[k]
        h.update(f"{k}={','.join(map(str, v)) if isinstance(v, list) else v};".encode())
    return h.hexdigest()[:16]
