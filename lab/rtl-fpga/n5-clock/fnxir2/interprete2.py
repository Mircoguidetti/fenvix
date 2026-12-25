"""Interprete di FNX-IR v2 (T4, D8 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md): giudice semplice, non veloce.

Simula la v2 direttamente, senza abbassa.py: cammina sui tick base reali e si ferma su quelli con almeno un fronte di
un dominio usato (tick attivi). A ogni tick attivo: imposta(ingressi) -> valuta() dà le uscite dai valori di inizio
tick -> fronte() aggiorna i registri e le memorie dei domini con un fronte in quel tick (contratto FNX-IR-v2.md §1):
  registro con areset ed E = 1 -> V; altrimenti, se il dominio ha un fronte (il dominio * a ogni tick attivo) e la
  porta (se c'è) vale 1 -> V se R = 1, altrimenti next; altrimenti resta.
  memw: nell'ordine del testo, solo se il dominio ha un fronte e la porta vale 1; indice fuori: ignorata.
Le operazioni si calcolano con ops.OPS (unica semantica delle operazioni, come l'interprete v0).
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import calendario as cal  # noqa: E402
import fnx2  # noqa: E402
from fnx2 import fnx0  # noqa: E402,F401
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
from ops import OPS, maschera  # noqa: E402


class ErroreInterprete2(Exception):
    pass


class Interprete2:
    def __init__(self, f):
        f, contenuti = f.take_images()          # il contenuto iniziale delle memorie, per nome
        f.controlla()
        self.f = f
        self.usati = f.domini_usati()
        if not self.usati:
            raise ErroreInterprete2("nessun dominio di clock usato")
        self.ingr_nome = {nome: (i, w) for i, nome, w in f.ingressi}
        self.I = {i: 0 for i, _n, _w in f.ingressi}
        self.R = {i: d["init"] for i, d in f.regs.items()}
        self.M = {i: contenuti[d["nome"]].contents(d["profondita"]) if d["nome"] in contenuti else [0] * d["profondita"]
                  for i, d in f.mems.items()}
        self.t = -1
        self._avanza()          # primo tick attivo
        self._v = None

    def _avanza(self):
        """Porta self.t al prossimo tick base con un fronte usato (i fronti si guardano tick per tick)."""
        limite = self.t + 1 + 2 * max(p for p, _f in self.f.clocks.values())
        t = self.t + 1
        while not (cal.fronti(self.f.clocks, t) & self.usati):
            t += 1
            if t > limite:
                raise ErroreInterprete2("nessun fronte usato in due periodi del clock più lento")
        self.t = t

    def tick_reale(self):
        return self.t

    def imposta(self, ingressi):
        for nome, v in ingressi.items():
            if nome in self.f.clocks:
                continue
            if nome not in self.ingr_nome:
                raise ErroreInterprete2(f"ingresso {nome} sconosciuto")
            i, w = self.ingr_nome[nome]
            self.I[i] = v & maschera(w)
        self._v = None

    def _calcola(self):
        f = self.f
        v = dict(self.I)
        v.update(self.R)
        for i, (nome, w, args, interi) in f.nodi.items():
            if nome == "memr":
                mem = self.M[args[0]]
                ind = v[args[1]]
                v[i] = mem[ind] if ind < len(mem) else 0
            else:
                v[i] = OPS[nome][2](w, [f.larghezze[a] for a in args], [v[a] for a in args], interi)
        self._v = v
        return v

    def valuta(self):
        v = self._v if self._v is not None else self._calcola()
        return {nome: v[x] for nome, x in self.f.uscite}

    def fronte(self):
        f = self.f
        v = self._v if self._v is not None else self._calcola()
        fronti = (cal.fronti(f.clocks, self.t) & self.usati) | {fnx2.OGNI_TICK}

        def acceso(dom, porta):
            return dom in fronti and (porta is None or v[porta] == 1)

        nuovi = {}
        for i, d in f.regs.items():
            dom, porta = f.dom_reg[i]
            ar = f.areset.get(i)
            if ar is not None and v[ar[2]] == 1:
                nuovi[i] = v[ar[1]]
            elif acceso(dom, porta):
                nuovi[i] = v[ar[1]] if ar is not None and v[ar[0]] == 1 else v[d["next"]]
            else:
                nuovi[i] = self.R[i]
        scritture = []
        for m, d in f.mems.items():
            for (en, ind, dato), (dom, porta) in zip(d["scritture"], f.dom_memw.get(m, [])):
                if acceso(dom, porta) and v[en] == 1:
                    scritture.append((m, v[ind], v[dato]))
        self.R = nuovi
        for m, ind, dato in scritture:
            if ind < len(self.M[m]):
                self.M[m][ind] = dato
        self._v = None
        self._avanza()

    def stato(self):
        """Registri non interni per nome e memorie per nome (come l'interprete v0)."""
        s = {d["nome"]: self.R[i] for i, d in self.f.regs.items() if not d["interno"]}
        for i, d in self.f.mems.items():
            s[d["nome"]] = list(self.M[i])
        return s
