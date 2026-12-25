"""Modello in memoria di FNX-IR v0, scrittura e lettura del testo. Contratto: docs/rtl-fpga/contratti/FNX-IR.md.

Testo (una riga per elemento; prima le dichiarazioni, poi le operazioni in ordine topologico, poi next/memw/out):
  fnxir 0
  modulo NOME
  clock NOME
  in %ID NOME LARGHEZZA
  reg %ID NOME LARGHEZZA INIZIALE [interno]
  mem %ID NOME LARGHEZZA PROFONDITA NOME_VERILOG
  image %MEM ... / words %MEM ...        (solo `fnxir 100`: il contenuto iniziale, righe di images.py)
  %ID = OP LARGHEZZA [argomenti %ID ...] [interi #N ...]
  next %REG %VALORE
  memw %MEM %ABILITAZIONE %INDIRIZZO %DATO
  out NOME %VALORE
"""
import copy
import re
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import images as _images  # noqa: E402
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
        self._mems = {}         # id -> dict(nome, larghezza, profondita, vnome, scritture); da fuori: `mems`
        self.images = {}        # id di una memoria -> images.Image (contenuto iniziale; chi non c'è parte a 0)
        self.nodi = {}          # id -> (op, larghezza, argomenti, interi)   (ordine di inserimento = topologico)
        self.uscite = []        # (nome, id)
        self._nomi_ingressi, self._nomi_stato, self._nomi_uscite = set(), set(), set()
        self.larghezze = {}     # id -> larghezza di ogni valore

    # ---------- contenuto iniziale delle memorie ----------
    @property
    def mems(self):
        """Le memorie, per chi non sa delle immagini: se ce n'è una ci si ferma, invece di partire da 0 in silenzio."""
        if self.images:
            raise ErroreFnx(f"{self.nome}: memorie con un contenuto iniziale (immagine), qui non gestito: "
                            f"{', '.join(self._mems[i]['nome'] for i in self.images)}")
        return self._mems

    @mems.setter
    def mems(self, nuove):
        if self.images:
            raise ErroreFnx(f"{self.nome}: memorie cambiate in un circuito con immagini")
        self._mems = nuove

    def take_images(self):
        """-> (lo stesso circuito senza contenuti, {nome della memoria: Image}). Il circuito divide i suoi dati con questo: si legge soltanto."""
        g = copy.copy(self)
        g.images = {}
        return g, {self._mems[i]["nome"]: x for i, x in self.images.items()}

    def with_images(self, images):
        """Lo stesso circuito (che non ne ha) con le immagini date per nome della memoria. Un nome che non c'è è un errore."""
        ids = {d["nome"]: i for i, d in self.mems.items()}
        for nome in images:
            if nome not in ids:
                raise ErroreFnx(f"immagine per {nome}: nel circuito non c'è una memoria con questo nome")
        g = copy.copy(self)
        g.images = {ids[n]: images[n].check(n, self._mems[ids[n]]["larghezza"], self._mems[ids[n]]["profondita"])
                    for n in sorted(images, key=lambda n: ids[n])}
        return g

    def load_image(self, nome, percorso, form=None, warn=_images.tell):
        """Lo stesso circuito con il file `percorso` al posto del contenuto della memoria `nome`."""
        g, images = self.take_images()
        if nome not in images:
            ce = nome in {d["nome"] for d in self._mems.values()}
            raise _images.ImageError(f"memoria {nome}: " + ("il circuito non dice che si può riempire da fuori" if ce else "non c'è nel circuito"))
        d = next(d for d in self._mems.values() if d["nome"] == nome)
        altre = [n for n, x in images.items() if n != nome and x.path is not None and x.path == images[nome].path]
        if altre:
            warn(f"{images[nome].path} riempie anche {', '.join(altre)}: lì il contenuto resta quello di prima")
        images[nome] = images[nome].replaced(nome, d["larghezza"], d["profondita"], percorso, form, warn)
        return g.with_images(images)

    def _nuovo(self):
        i = self.prossimo_id
        self.prossimo_id += 1
        return i

    def larghezza(self, i):
        return self.larghezze[i]

    def _nome_nuovo(self, nome, w, tipo):
        if not nome or any(c.isspace() for c in nome) or nome.startswith(("%", "#")):
            raise ErroreFnx(f"{tipo}: nome {nome!r} non valido")
        if w < 1:
            raise ErroreFnx(f"{tipo} {nome}: larghezza {w} < 1")
        # insiemi tenuti aggiornati: controllo O(1) a ogni nome (prima si ricostruivano, O(R^2), rapporto 16)
        nomi = self._nomi_ingressi if tipo == "ingresso" else self._nomi_uscite if tipo == "uscita" else \
            self._nomi_stato
        if nome in nomi:
            raise ErroreFnx(f"{tipo}: nome {nome} ripetuto")
        if tipo == "ingresso" and nome == self.clock:
            raise ErroreFnx(f"ingresso: {nome} è il nome del clock")
        nomi.add(nome)

    def ingresso(self, nome, w):
        self._nome_nuovo(nome, w, "ingresso")
        i = self._nuovo()
        self.ingressi.append((i, nome, w))
        self.larghezze[i] = w
        return i

    def registro(self, nome, w, init, interno=False):
        self._nome_nuovo(nome, w, "registro")
        i = self._nuovo()
        self.regs[i] = {"nome": nome, "larghezza": w, "init": init & ((1 << w) - 1), "next": None,
                        "interno": interno}
        self.larghezze[i] = w
        return i

    def memoria(self, nome, w, profondita, vnome):
        self._nome_nuovo(nome, w, "memoria")
        if profondita < 1:
            raise ErroreFnx(f"memoria {nome}: profondità {profondita} < 1")
        i = self._nuovo()
        self._mems[i] = {"nome": nome, "larghezza": w, "profondita": profondita, "vnome": vnome, "scritture": []}
        return i

    def op(self, nome, w, args, interi=()):
        if nome not in OPS:
            raise ErroreFnx(f"operazione {nome} non in ops.py")
        n_args = OPS[nome][0]
        if w < 1:
            raise ErroreFnx(f"{nome}: larghezza {w} < 1")
        if n_args < 0 and not args:
            raise ErroreFnx(f"{nome} senza argomenti")
        if n_args >= 0 and len(args) != n_args:
            raise ErroreFnx(f"{nome}: {len(args)} argomenti invece di {n_args}")
        if nome == "memr":
            if args[0] not in self._mems:
                raise ErroreFnx("memr senza memoria")
            if args[1] not in self.larghezze:
                raise ErroreFnx(f"memr: indirizzo %{args[1]} non definito prima")
            if w != self._mems[args[0]]["larghezza"]:
                raise ErroreFnx("memr con larghezza diversa dalla memoria")
        else:
            for a in args:
                if a not in self.larghezze:
                    raise ErroreFnx(f"{nome}: argomento %{a} non ancora definito (ordine topologico)")
        if any(x < 0 for x in interi):
            raise ErroreFnx(f"{nome}: intero negativo {interi}")
        self._controlla_larghezze(nome, w, args, interi)
        if nome == "const":
            interi = [interi[0] & ((1 << w) - 1)]
        i = self._nuovo()
        self.nodi[i] = (nome, w, list(args), list(interi))
        self.larghezze[i] = w
        return i

    def _controlla_larghezze(self, nome, w, args, interi):
        ws = [self.larghezze[a] for a in args if a in self.larghezze]
        if nome in ("shl", "shru", "shrs"):  # la quantità dello spostamento può avere qualsiasi larghezza
            if ws[0] != w:
                raise ErroreFnx(f"{nome}: larghezza {ws[0]} diversa dal risultato {w}")
        elif nome in ("and", "or", "xor", "add", "sub", "mul", "divu", "divs", "modu", "mods"):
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
        if indirizzo not in self.larghezze:
            raise ErroreFnx(f"memw: indirizzo %{indirizzo} non definito")
        if self.larghezze[en] != 1 or self.larghezze[dato] != self._mems[mem]["larghezza"]:
            raise ErroreFnx(f"memw su {self._mems[mem]['nome']}: larghezze sbagliate")
        self._mems[mem]["scritture"].append((en, indirizzo, dato))

    def uscita(self, nome, valore):
        self._nome_nuovo(nome, 1, "uscita")
        self.uscite.append((nome, valore))

    # ---------- testo ----------
    def testo(self):
        r = ["fnxir 100" if self.images else "fnxir 0", f"modulo {self.nome}"]
        if self.clock:
            r.append(f"clock {self.clock}")
        for i, nome, w in self.ingressi:
            r.append(f"in %{i} {nome} {w}")
        for i, d in self.regs.items():
            r.append(f"reg %{i} {d['nome']} {d['larghezza']} {d['init']}" + (" interno" if d["interno"] else ""))
        for i, d in self._mems.items():
            r.append(f"mem %{i} {d['nome']} {d['larghezza']} {d['profondita']} {d['vnome']}")
        for i, x in self.images.items():
            r += _images.lines(i, x.check(self._mems[i]["nome"], self._mems[i]["larghezza"], self._mems[i]["profondita"]))
        for i, (nome, w, args, interi) in self.nodi.items():
            r.append(f"%{i} = {nome} {w}" + "".join(f" %{a}" for a in args) + "".join(f" #{n}" for n in interi))
        for i, d in self.regs.items():
            if d["next"] is None:
                raise ErroreFnx(f"registro {d['nome']} senza valore futuro")
            r.append(f"next %{i} %{d['next']}")
        for i, d in self._mems.items():
            for en, ind, dato in d["scritture"]:
                r.append(f"memw %{i} %{en} %{ind} %{dato}")
        for nome, v in self.uscite:
            r.append(f"out {nome} %{v}")
        return "\n".join(r) + "\n"


def leggi_testo(testo, images=False):
    """Legge il testo FNX-IR v0 in modo stretto: ogni cosa fuori dal contratto è un ErroreFnx (mai accettata in
    silenzio). Contratto: docs/rtl-fpga/contratti/FNX-IR.md. La versione 100 (la 0 con immagini) solo a chi dice, con
    images=True, di saperle gestire."""
    f = Fnx()
    visti = set()

    def idv(t):
        if not re.fullmatch(r'%[0-9]+', t):
            raise ErroreFnx(f"atteso %ID, trovato {t}")
        return int(t[1:])

    def nuovo_id(t):
        i = idv(t)
        if i in visti:
            raise ErroreFnx(f"%{i} definito due volte")
        visti.add(i)
        return i

    def definito(i):
        if i not in f.larghezze:
            raise ErroreFnx(f"%{i} usato ma non definito prima")
        return i

    def intero(t):
        if not re.fullmatch(r'[0-9]+', t):  # solo cifre ASCII (isdigit accetta anche le altre)
            raise ErroreFnx(f"atteso un numero, trovato {t!r}")
        return int(t)

    def larghezza(t):
        w = intero(t)
        if w < 1:
            raise ErroreFnx(f"larghezza {w} < 1")
        return w

    def campi(p, n_min, n_max=None):
        if not n_min <= len(p) <= (n_max or n_min):
            raise ErroreFnx(f"numero di campi {len(p)} sbagliato")

    righe = [(n, r.split("//")[0].strip()) for n, r in enumerate(testo.split("\n"), 1)]
    righe = [(n, r) for n, r in righe if r]
    con_immagini = bool(righe) and righe[0][1].split() == ["fnxir", "100"]
    if con_immagini and not images:
        raise ErroreFnx("fnxir 100: memorie con un contenuto iniziale (immagine), qui non gestito")
    if not con_immagini and (not righe or righe[0][1].split() != ["fnxir", "0"]):
        raise ErroreFnx("la prima riga deve essere 'fnxir 0'")
    lettore = None
    # ordine delle sezioni (contratto §2): modulo, clock, dichiarazioni, operazioni, next, memw, out
    rango = {"modulo": 1, "clock": 2, "in": 3, "reg": 3, "mem": 3, "next": 5, "memw": 6, "out": 7}
    if con_immagini:
        rango.update(image=3.5, words=3.5)      # dopo le dichiarazioni, prima delle operazioni
    ultimo, visto_modulo = 0, False
    for n, riga in righe[1:]:
        p = riga.split()
        try:
            r_riga = rango.get(p[0], 4 if p[0].startswith("%") else 0)
            if r_riga and r_riga < ultimo:
                raise ErroreFnx(f"riga fuori ordine (contratto §2: modulo, clock, dichiarazioni, operazioni, next, "
                                f"memw, out)")
            if r_riga in (1, 2) and r_riga == ultimo:
                raise ErroreFnx(f"riga '{p[0]}' ripetuta")
            ultimo = max(ultimo, r_riga)
            if p[0] == "fnxir":
                raise ErroreFnx("intestazione 'fnxir' ripetuta")
            elif p[0] == "modulo":
                campi(p, 2)
                f.nome, visto_modulo = p[1], True
            elif p[0] == "clock":
                campi(p, 2)
                f.clock = p[1]
            elif p[0] == "in":
                campi(p, 4)
                i, w = nuovo_id(p[1]), larghezza(p[3])
                f._nome_nuovo(p[2], w, "ingresso")
                f.ingressi.append((i, p[2], w))
                f.larghezze[i] = w
            elif p[0] == "reg":
                campi(p, 5, 6)
                if len(p) == 6 and p[5] != "interno":
                    raise ErroreFnx(f"campo {p[5]!r} sconosciuto (atteso 'interno')")
                i, w, init = nuovo_id(p[1]), larghezza(p[3]), intero(p[4])
                f._nome_nuovo(p[2], w, "registro")
                if not 0 <= init < (1 << w):
                    raise ErroreFnx(f"valore iniziale {init} fuori da {w} bit")
                f.regs[i] = {"nome": p[2], "larghezza": w, "init": init, "next": None, "interno": len(p) == 6}
                f.larghezze[i] = w
            elif p[0] == "mem":
                campi(p, 6)
                i = nuovo_id(p[1])
                f._nome_nuovo(p[2], larghezza(p[3]), "memoria")
                f._mems[i] = {"nome": p[2], "larghezza": larghezza(p[3]), "profondita": larghezza(p[4]),
                             "vnome": p[5], "scritture": []}
            elif p[0] in ("image", "words") and con_immagini:
                if lettore is None:
                    lettore = _images.Reader({i: (d["nome"], d["larghezza"], d["profondita"]) for i, d in f._mems.items()})
                (lettore.image if p[0] == "image" else lettore.words)(p)
            elif p[0] == "next":
                campi(p, 3)
                r, v = idv(p[1]), definito(idv(p[2]))
                if r not in f.regs:
                    raise ErroreFnx(f"%{r} non è un registro")
                f.prossimo(r, v)
            elif p[0] == "memw":
                campi(p, 5)
                m = idv(p[1])
                if m not in f._mems:
                    raise ErroreFnx(f"%{m} non è una memoria")
                f.scrivi(m, definito(idv(p[2])), definito(idv(p[3])), definito(idv(p[4])))
            elif p[0] == "out":
                campi(p, 3)
                f.uscita(p[1], definito(idv(p[2])))
            elif p[0].startswith("%") and len(p) >= 4 and p[1] == "=":
                i = nuovo_id(p[0])
                resto = p[4:]
                args = [idv(x) for x in resto if x.startswith("%")]
                interi = [intero(x[1:]) for x in resto if x.startswith("#")]
                if len(args) + len(interi) != len(resto) or resto[:len(args)] != [f"%{a}" for a in args]:
                    raise ErroreFnx("prima gli argomenti %ID, poi gli interi #N, nient'altro")
                if p[2] in OPS and OPS[p[2]][1] != len(interi):
                    raise ErroreFnx(f"{p[2]}: {len(interi)} interi invece di {OPS[p[2]][1]}")
                f.prossimo_id = i
                f.op(p[2], larghezza(p[3]), args, interi)
            else:
                raise ErroreFnx("riga non riconosciuta")
        except (ErroreFnx, _images.ImageError, IndexError, ValueError, KeyError) as e:
            raise ErroreFnx(f"riga {n}: {riga!r}: {e}")
    if not visto_modulo:
        raise ErroreFnx("manca la riga 'modulo'")
    for d in f.regs.values():
        if d["next"] is None:
            raise ErroreFnx(f"registro {d['nome']} senza 'next'")
    if (f.regs or f._mems) and not f.clock:
        raise ErroreFnx("registri o memorie senza riga 'clock'")
    f.prossimo_id = max(visti) + 1 if visti else 0
    if con_immagini:
        if lettore is None:
            raise ErroreFnx("fnxir 100 senza immagini: si scrive fnxir 0")
        try:
            f.images = lettore.end()
        except _images.ImageError as e:
            raise ErroreFnx(str(e))
    return f
