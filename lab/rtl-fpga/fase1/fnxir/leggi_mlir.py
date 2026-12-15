"""Lettore della forma generica di MLIR (uscita di circt-opt --mlir-print-op-generic --mlir-print-debuginfo).

Legge solo la struttura: operazioni, risultati, operandi, proprietà/attributi (come testo), regioni, tipi, posizione.
Non interpreta il significato: lo fa converti.py. Sintassi generica di MLIR:
  [%r = | %r:N =] "dialetto.op"(%a, %b) [<{proprietà}>] [({regioni})] [{attributi}] : (tipi) -> tipi [loc(...)]
"""
import bisect
import re
from dataclasses import dataclass, field


@dataclass
class Op:
    nome: str
    risultati: list          # nomi SSA dei risultati, es. ["%5"] o ["%85#0", "%85#1"]
    operandi: list           # nomi SSA degli operandi
    proprieta: str           # testo dentro <{ }>
    attributi: str           # testo dentro { } dopo le regioni
    regioni: list            # lista di regioni; regione = lista di blocchi; blocco = (argomenti, lista di Op)
    tipi_in: list
    tipi_out: list
    loc: str = ""
    riga: int = 0


class ErroreLettura(Exception):
    pass


class Lettore:
    def __init__(self, testo):
        self.t = testo
        self.i = 0
        self.alias_loc = {}
        self._a_capo = [m.start() for m in re.finditer("\n", testo)]  # per riga() in tempo log n
        for m in re.finditer(r'^(#loc\d*) = loc\((.*)\)\s*$', testo, re.M):
            self.alias_loc[m.group(1)] = m.group(2)

    # ---- utilità di scansione ----
    def spazi(self):
        t, n = self.t, len(self.t)
        while self.i < n:
            c = t[self.i]
            if c in " \t\r\n":
                self.i += 1
            elif t.startswith("//", self.i):
                j = t.find("\n", self.i)
                self.i = n if j < 0 else j + 1
            else:
                break

    def vede(self, s):
        self.spazi()
        return self.t.startswith(s, self.i)

    def prendi(self, s):
        if not self.vede(s):
            raise ErroreLettura(f"atteso {s!r} alla posizione {self.riga()}: {self.t[self.i:self.i+60]!r}")
        self.i += len(s)

    def riga(self):
        return bisect.bisect_left(self._a_capo, self.i) + 1

    def bilanciato(self, apre, chiude):
        """Legge da 'apre' al suo 'chiude' corrispondente (rispettando stringhe e tutte le parentesi); ritorna il dentro."""
        self.prendi(apre)
        inizio = self.i
        pila = [chiude]
        coppie = {"(": ")", "[": "]", "{": "}", "<": ">"}
        t = self.t
        while pila:
            if self.i >= len(t):
                raise ErroreLettura("fine del file dentro parentesi")
            c = t[self.i]
            if c == '"':
                self.stringa_grezza()
                continue
            if c == "-" and t.startswith("->", self.i):
                self.i += 2
                continue
            if c in coppie:
                pila.append(coppie[c])
            elif c == pila[-1]:
                pila.pop()
            elif c in ")]}":
                raise ErroreLettura(f"parentesi {c!r} non attesa alla riga {self.riga()}")
            self.i += 1
        return t[inizio:self.i - 1]

    def stringa_grezza(self):
        t = self.t
        assert t[self.i] == '"'
        j = self.i + 1
        while t[j] != '"':
            j += 2 if t[j] == "\\" else 1
        s = t[self.i + 1:j]
        self.i = j + 1
        return s

    def nome_ssa(self):
        self.spazi()
        m = re.compile(r'%[\w$.\-]+(#\d+)?').match(self.t, self.i)
        if not m:
            raise ErroreLettura(f"atteso un valore alla riga {self.riga()}")
        self.i = m.end()
        return m.group(0)

    def elenco_tipi(self, testo):
        """Divide 'i1, !hw.array<4xi8>, i2' ai livelli più esterni."""
        out, liv, cur = [], 0, ""
        for c in testo:
            if c in "<([{":
                liv += 1
            elif c in ">)]}":
                liv -= 1
            if c == "," and liv == 0:
                out.append(cur.strip())
                cur = ""
            else:
                cur += c
        if cur.strip():
            out.append(cur.strip())
        return out

    # ---- struttura ----
    def modulo(self):
        """Legge tutto il file e ritorna la lista delle operazioni di primo livello."""
        ops = []
        self.spazi()
        while self.i < len(self.t):
            if self.vede("#"):  # alias di posizione: già letti nel costruttore
                j = self.t.find("\n", self.i)
                self.i = len(self.t) if j < 0 else j + 1
                self.spazi()
                continue
            ops.append(self.op())
            self.spazi()
        return ops

    def op(self):
        self.spazi()
        riga = self.riga()
        risultati = []
        if self.vede("%"):
            nome = self.nome_ssa()
            m = re.compile(r':(\d+)').match(self.t, self.i)
            if m:
                self.i = m.end()
                risultati = [f"{nome}#{k}" for k in range(int(m.group(1)))]
            else:
                risultati = [nome]
            self.prendi("=")
        self.spazi()
        if self.t[self.i] != '"':
            raise ErroreLettura(f"operazione non in forma generica alla riga {riga}")
        nome_op = self.stringa_grezza()
        operandi = []
        dentro = self.bilanciato("(", ")")
        for p in self.elenco_tipi(dentro):
            if p:
                operandi.append(p)
        if self.vede("["):  # successori (controllo di flusso): non attesi qui
            self.bilanciato("[", "]")
        proprieta = ""
        if self.vede("<{"):
            self.prendi("<")
            proprieta = self.bilanciato("{", "}")
            self.prendi(">")
        regioni = []
        if self.vede("("):
            self.prendi("(")
            while True:
                regioni.append(self.regione())
                if self.vede(","):
                    self.prendi(",")
                    continue
                break
            self.prendi(")")
        attributi = ""
        if self.vede("{"):
            attributi = self.bilanciato("{", "}")
        self.prendi(":")
        self.spazi()
        tin_txt = self.bilanciato("(", ")")
        self.prendi("->")
        self.spazi()
        if self.vede("("):
            tout = self.elenco_tipi(self.bilanciato("(", ")"))
        else:
            m = re.compile(r'[^\s]+').match(self.t, self.i)
            tout_txt = m.group(0)
            # un tipo con < > può contenere spazi: si legge bilanciato
            if "<" in tout_txt and tout_txt.count("<") != tout_txt.count(">"):
                j = self.i
                liv = 0
                while True:
                    c = self.t[j]
                    if c == "<":
                        liv += 1
                    elif c == ">":
                        liv -= 1
                        if liv == 0:
                            j += 1
                            break
                    j += 1
                tout_txt = self.t[self.i:j]
                self.i = j
            else:
                self.i = m.end()
            tout = [tout_txt]
        loc = ""
        if self.vede("loc("):
            self.prendi("loc")
            loc = self.bilanciato("(", ")")
            loc = self.alias_loc.get(loc, loc)
        return Op(nome_op, risultati, operandi, proprieta, attributi, regioni,
                  self.elenco_tipi(tin_txt), tout, loc, riga)

    def regione(self):
        self.prendi("{")
        blocchi = []
        args, ops = [], []
        while not self.vede("}"):
            if self.vede("^"):
                if ops or args:
                    blocchi.append((args, ops))
                m = re.compile(r'\^\w+').match(self.t, self.i)
                self.i = m.end()
                args = []
                if self.vede("("):
                    for a in self.elenco_tipi(self.bilanciato("(", ")")):
                        nome, tipo = a.split(":", 1)
                        args.append((nome.strip(), tipo.strip()))
                self.prendi(":")
                ops = []
            else:
                ops.append(self.op())
        self.prendi("}")
        blocchi.append((args, ops))
        return blocchi


def leggi(testo):
    return Lettore(testo).modulo()


def larghezza(tipo):
    """Larghezza in bit di un tipo intero 'iN'; None per gli altri."""
    m = re.fullmatch(r'i(\d+)', tipo.strip())
    return int(m.group(1)) if m else None


def tipo_array(tipo):
    """(numero di elementi, larghezza elemento) per '!hw.array<NxiW>', altrimenti None."""
    m = re.fullmatch(r'!hw\.array<(\d+)xi(\d+)>', tipo.strip())
    return (int(m.group(1)), int(m.group(2))) if m else None


def voci(testo):
    """Voci di primo livello di un dizionario di proprietà/attributi MLIR (il testo dentro le graffe):
    lista di (chiave, valore o None). Le virgole e gli '=' dentro stringhe e parentesi non contano."""
    out, liv, k, inizio = [], 0, 0, 0
    n = len(testo)
    while k <= n:
        c = testo[k] if k < n else ","
        if c == "-" and testo[k + 1:k + 2] == ">":  # freccia dei tipi funzione, non una parentesi
            k += 1
        elif c == '"':
            k += 1
            while k < n and testo[k] != '"':
                k += 2 if testo[k] == "\\" else 1
        elif c in "<([{":
            liv += 1
        elif c in ">)]}":
            liv -= 1
        elif c == "," and liv == 0:
            parte = testo[inizio:k].strip()
            if parte:
                m = re.match(r'("[^"]*"|[\w$.]+)\s*(=\s*(.*))?$', parte, re.S)
                if not m:
                    raise ValueError(f"voce di proprietà non riconosciuta: {parte[:80]!r}")
                out.append((m.group(1).strip('"'), m.group(3).strip() if m.group(2) else None))
            inizio = k + 1
        k += 1
    return out


def prop(testo, chiave):
    """Valore testuale di 'chiave = valore' al primo livello del dizionario (None se manca)."""
    for k, v in voci(testo):
        if k == chiave and v is not None:
            return v
    return None


def ha_parola(testo, chiave):
    """Vero se la proprietà unitaria 'chiave' (senza '=') è presente al primo livello, es. 'isAsync'."""
    return any(k == chiave and v is None for k, v in voci(testo))
