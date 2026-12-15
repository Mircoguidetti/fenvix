"""Esecuzione a pezzi di FNX-IR (S7, decisione D4 in docs/rtl-fpga/fase1/gstack/19-plan-eng-review-divisore.md).

Ogni pezzo tiene solo i suoi valori: i suoi registri, le sue memorie, gli ingressi (li dà l'host a tutti) e quello
che riceve dalla coda. Un ciclo: a ogni giro ogni pezzo calcola, nell'ordine del file (topologico), le sue
operazioni che hanno già tutti gli argomenti; poi i valori nuovi che servono ad altri pezzi passano dalla coda.
Al fronte i `next` e le scritture calcolati fuori dal pezzo padrone passano con un ultimo scambio, poi si
aggiornano registri e memorie (scritture nell'ordine del file, come l'interprete). Il valore nuovo di un registro
letto da operazioni di altri pezzi parte anche lui in quell'ultimo scambio (dal padrone ai pezzi che lo leggono):
così all'inizio del ciclo dopo ogni pezzo ha già i registri che legge (al primo ciclo li carica l'host). Un pezzo che non riceve un valore
che gli serve ferma l'esecuzione (ErroreAPezzi): nessun pezzo legge i valori di un altro senza la coda.

Stessa interfaccia del banco dell'interprete: imposta, valuta, fronte; in più i numeri D6 dell'ultimo ciclo.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ops import OPS, maschera  # noqa: E402


class ErroreAPezzi(Exception):
    pass


class APezzi:
    def __init__(self, fnx, divisione):
        f = self.f = fnx
        self.k = divisione.k
        self.pezzo = divisione.pezzo
        self.ingr_nome = {nome: (i, w) for i, nome, w in f.ingressi}
        self.ingressi = {i: 0 for i, _n, _w in f.ingressi}
        self.R = {i: d["init"] for i, d in f.regs.items()}
        self.M = {i: [0] * d["profondita"] for i, d in f.mems.items()}
        self.ordine = [[i for i in f.nodi if self.pezzo[i] == p] for p in range(self.k)]
        # pezzi che hanno bisogno di ogni valore: durante la valutazione e al fronte
        ingressi = set(self.ingressi)
        self.serve_valuta, self.serve_fronte = {}, {}
        for i, (nome, _w, args, _int) in f.nodi.items():
            for a in (args[1:] if nome == "memr" else args):
                if a not in ingressi and self.pezzo[a] != self.pezzo[i]:
                    self.serve_valuta.setdefault(a, set()).add(self.pezzo[i])
        # registri letti da altri pezzi: il valore nuovo parte al fronte (copie nei pezzi che li leggono)
        self.registri_fuori = {i: self.serve_valuta[i] for i in f.regs if i in self.serve_valuta}
        for i, d in f.regs.items():
            if d["next"] not in ingressi and self.pezzo[d["next"]] != self.pezzo[i]:
                self.serve_fronte.setdefault(d["next"], set()).add(self.pezzo[i])
        for mid, d in f.mems.items():
            for scr in d["scritture"]:
                for x in scr:
                    if x not in ingressi and self.pezzo[x] != self.pezzo[mid]:
                        self.serve_fronte.setdefault(x, set()).add(self.pezzo[mid])
        self.giri_statici = self._giri_statici()
        self._locali = None
        self.giri = self.valori_scambiati = self.bit_scambiati = 0

    def _giri_statici(self):
        """Cammino più lungo in attraversamenti fra pezzi (D5): i giri che la valutazione deve fare. Registri e
        ingressi valgono 0 (ogni pezzo li ha già a inizio ciclo)."""
        f, livello = self.f, {}
        for i, (nome, _w, args, _int) in f.nodi.items():
            liv = 0
            for a in (args[1:] if nome == "memr" else args):
                if a in livello:
                    liv = max(liv, livello[a] + (1 if self.pezzo[a] != self.pezzo[i] else 0))
            livello[i] = liv
        return 1 + max(livello.values()) if livello else 0

    # ---------- interfaccia del banco ----------
    def imposta(self, ingressi):
        for nome, v in ingressi.items():
            if nome == self.f.clock:
                continue
            if nome not in self.ingr_nome:
                raise ErroreAPezzi(f"ingresso {nome} sconosciuto")
            i, w = self.ingr_nome[nome]
            self.ingressi[i] = v & maschera(w)
        self._locali = None

    def valuta(self):
        f = self.f
        loc = [dict(self.ingressi) for _p in range(self.k)]
        for i, v in self.R.items():
            loc[self.pezzo[i]][i] = v
            for q in self.registri_fuori.get(i, ()):
                loc[q][i] = v  # copia arrivata al fronte precedente (contata lì) o caricata dall'host
        attesa = [list(o) for o in self.ordine]
        giri = scambiati = bit = 0
        while any(attesa):
            giri += 1
            nuovi = []
            for p in range(self.k):
                v, resto = loc[p], []
                for i in attesa[p]:
                    nome, w, args, interi = f.nodi[i]
                    argv = args[1:] if nome == "memr" else args
                    if all(a in v for a in argv):
                        if nome == "memr":
                            mem = self.M[args[0]]  # la memoria sta nello stesso pezzo (D1)
                            ind = v[args[1]]
                            v[i] = mem[ind] if ind < len(mem) else 0
                        else:
                            v[i] = OPS[nome][2](w, [f.larghezze[a] for a in args], [v[a] for a in args], interi)
                        if i in self.serve_valuta:
                            nuovi.append((p, i))
                    else:
                        resto.append(i)
                attesa[p] = resto
            if not nuovi and any(attesa):
                manca = next(i for p in range(self.k) for i in attesa[p])
                raise ErroreAPezzi(f"giro {giri}: il pezzo {self.pezzo[manca]} aspetta un valore che nessuno gli "
                                   f"manda (operazione %{manca})")
            for p, i in nuovi:  # scambio: la coda consegna dopo che tutti i pezzi hanno finito il giro
                for q in self.serve_valuta[i]:
                    loc[q][i] = loc[p][i]
                    scambiati += 1
                    bit += f.larghezze[i]
        self._locali = loc
        self.giri, self.valori_scambiati, self.bit_scambiati = giri, scambiati, bit
        return {nome: self._leggi(x) for nome, x in f.uscite}

    def _leggi(self, x):
        p = 0 if x in self.ingressi else self.pezzo[x]
        if x not in self._locali[p]:
            raise ErroreAPezzi(f"valore %{x} non calcolato nel suo pezzo {p}")
        return self._locali[p][x]

    def fronte(self):
        if self._locali is None:
            self.valuta()
        f, loc = self.f, self._locali
        # ultimo scambio: next e scritture verso il pezzo padrone (solo se non l'ha già ricevuto)
        for x, pezzi in self.serve_fronte.items():
            for q in pezzi:
                if x not in loc[q]:
                    loc[q][x] = self._leggi(x)
                    self.valori_scambiati += 1
                    self.bit_scambiati += f.larghezze[x]
        prossimi = {}
        for i, d in f.regs.items():
            v = loc[self.pezzo[i]]
            if d["next"] not in v:
                raise ErroreAPezzi(f"registro {d['nome']}: valore futuro non arrivato al suo pezzo")
            prossimi[i] = v[d["next"]]
        scritture = []
        for mid, d in f.mems.items():
            v = loc[self.pezzo[mid]]
            for en, ind, dato in d["scritture"]:
                if not all(x in v for x in (en, ind, dato)):
                    raise ErroreAPezzi(f"memoria {d['nome']}: scrittura non arrivata al suo pezzo")
                scritture.append((mid, v[en], v[ind], v[dato]))
        self.R.update(prossimi)
        for i, pezzi in self.registri_fuori.items():  # valori nuovi dei registri verso chi li legge
            self.valori_scambiati += len(pezzi)
            self.bit_scambiati += len(pezzi) * f.regs[i]["larghezza"]
        for mid, en, ind, dato in scritture:
            if en and ind < len(self.M[mid]):
                self.M[mid][ind] = dato
        self._locali = None
