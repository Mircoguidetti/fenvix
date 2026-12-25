"""FNX-IR v2: modello in memoria, scrittura e lettura del testo (D2 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md).

Solo dentro convertitore e interprete: verso il compilatore esce sempre una v0 (abbassa.py). La v2 è la v0 più:
  fnxir 2
  clock NOME PERIODO FASE                 (una riga per clock, dopo `modulo`; calendario in calendario.py)
  ... dichiarazioni e operazioni come la v0 ...
  next %REG %DATO                         (dato "grezzo": per un registro con reset asincrono, senza il reset)
  dom %REG DOMINIO [%PORTA]               (ogni registro: dominio NOME, NOME~ o * = ogni tick attivo; %PORTA =
                                           abilitazione 1 bit della porta di clock con abilitazione, D12)
  areset %REG %R %V %E                    (reset asincrono: R livello attivo alto, V costante, E = il reset è
                                           arrivato con un fronte in questo tick; attivo alto da porta: E = R;
                                           attivo basso: E = R and not Rp, Rp registro interno di dominio *)
  memw %MEM %EN %IND %DATO DOMINIO [%PORTA]
  out NOME %VALORE
Semantica per tick attivo: tutto si calcola dai valori di inizio tick (le letture dei registri con reset asincrono
sono già scritte nelle operazioni come mux(E, V, q)); un registro con E = 1 prende V; altrimenti, se il suo dominio
ha un fronte (il dominio * ce l'ha a ogni tick attivo) e la porta (se c'è) vale 1, prende V se R = 1, altrimenti il
dato; altrimenti resta.
Le memw si applicano nell'ordine del testo, solo se il loro dominio ha un fronte (e la porta vale 1).
Il lettore riusa il lettore stretto della v0 (fnx.leggi_testo) per la parte uguale.
"""
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
import fnx as fnx0  # noqa: E402
from calendario import controlla_clock, ErroreCalendario  # noqa: E402

OGNI_TICK = "*"   # dominio dei registri che si aggiornano a ogni tick attivo (Rp del reset, D6)
_NOME_CLOCK = re.compile(r"[A-Za-z_][A-Za-z0-9_$.]*")
_DOMINIO = re.compile(r"[A-Za-z_][A-Za-z0-9_$.]*~?")


class ErroreFnx2(Exception):
    pass


class Fnx2(fnx0.Fnx):
    def __init__(self):
        super().__init__()
        self.clocks = {}        # nome -> (periodo, fase), in ordine
        self.areset = {}        # reg -> (R, V, E)
        self.dom_reg = {}       # reg -> (dominio, porta o None)
        self.dom_memw = {}      # mem -> [(dominio, porta o None)] parallela a mems[m]["scritture"]

    def aggiungi_clock(self, nome, periodo, fase):
        if nome in self.clocks:
            raise ErroreFnx2(f"clock {nome} ripetuto")
        if not isinstance(nome, str) or not _NOME_CLOCK.fullmatch(nome):
            raise ErroreFnx2(f"nome di clock {nome!r} non valido")
        try:
            controlla_clock(nome, periodo, fase)
        except ErroreCalendario as e:
            raise ErroreFnx2(str(e))
        if nome in {n for _i, n, _w in self.ingressi}:
            raise ErroreFnx2(f"clock {nome}: è anche il nome di un ingresso")
        self.clocks[nome] = (periodo, fase)

    def ingresso(self, nome, w):
        if nome in self.clocks:
            raise ErroreFnx2(f"ingresso: {nome} è il nome di un clock")
        return super().ingresso(nome, w)

    def metti_dominio(self, reg, dominio, porta=None):
        if reg not in self.regs:
            raise ErroreFnx2(f"%{reg} non è un registro")
        if reg in self.dom_reg:
            raise ErroreFnx2(f"registro {self.regs[reg]['nome']} con due domini")
        self._controlla_dominio(dominio, porta)
        self.dom_reg[reg] = (dominio, porta)

    def metti_areset(self, reg, r, v, e):
        if reg not in self.regs:
            raise ErroreFnx2(f"%{reg} non è un registro")
        if reg in self.areset:
            raise ErroreFnx2(f"registro {self.regs[reg]['nome']} con due reset asincroni")
        w = self.regs[reg]["larghezza"]
        for x, nome, lw in ((r, "R", 1), (e, "E", 1), (v, "V", w)):
            if x not in self.larghezze or self.larghezze[x] != lw:
                raise ErroreFnx2(f"areset di {self.regs[reg]['nome']}: {nome} %{x} assente o largo diverso da {lw}")
        if v not in self.nodi or self.nodi[v][0] != "const":
            raise ErroreFnx2(f"areset di {self.regs[reg]['nome']}: V deve essere una costante")
        self.areset[reg] = (r, v, e)

    def scrivi_dominio(self, mem, en, indirizzo, dato, dominio, porta=None):
        self._controlla_dominio(dominio, porta)
        self.scrivi(mem, en, indirizzo, dato)
        self.dom_memw.setdefault(mem, []).append((dominio, porta))

    def _controlla_dominio(self, dominio, porta):
        if dominio == OGNI_TICK:
            if porta is not None:
                raise ErroreFnx2("il dominio * (ogni tick attivo) non ha porta di clock")
            return
        if not _DOMINIO.fullmatch(dominio) or dominio.rstrip("~") not in self.clocks:
            raise ErroreFnx2(f"dominio {dominio!r} senza clock dichiarato")
        if porta is not None and (porta not in self.larghezze or self.larghezze[porta] != 1):
            raise ErroreFnx2(f"porta di clock %{porta} assente o non di 1 bit")

    def domini_usati(self):
        """Domini di clock usati (NOME e NOME~); il dominio * non conta: non crea tick attivi."""
        d = {x for x, _p in self.dom_reg.values()}
        for lst in self.dom_memw.values():
            d |= {x for x, _p in lst}
        return d - {OGNI_TICK}

    def controlla(self):
        """Ogni registro ha un dominio; ogni memw ha un dominio; ogni clock è usato."""
        senza = [d["nome"] for i, d in self.regs.items() if i not in self.dom_reg]
        if senza:
            raise ErroreFnx2(f"registri senza dominio: {senza[:5]}")
        for m, d in self._mems.items():
            if len(self.dom_memw.get(m, [])) != len(d["scritture"]):
                raise ErroreFnx2(f"memoria {d['nome']}: scritture senza dominio")
        if not self.clocks:
            raise ErroreFnx2("nessun clock")
        inutili = set(self.clocks) - {x.rstrip("~") for x in self.domini_usati()}
        if inutili and (self.regs or self._mems):
            raise ErroreFnx2(f"clock dichiarati e mai usati: {sorted(inutili)}")

    # ---------- testo ----------
    def testo(self):
        self.controlla()
        v0 = super().testo().split("\n")
        versione = {"fnxir 0": "fnxir 2", "fnxir 100": "fnxir 102"}[v0[0]]      # 102: la 2 con immagini, le cui righe stanno nel corpo
        assert v0[1].startswith("modulo ")
        righe = [versione, v0[1]] + [f"clock {n} {p} {f}" for n, (p, f) in self.clocks.items()]
        i = 2
        if i < len(v0) and v0[i].startswith("clock "):
            i += 1
        corpo = [r for r in v0[i:] if r and not r.startswith(("memw ", "out "))]
        righe += corpo
        for reg, (dom, porta) in self.dom_reg.items():
            righe.append(f"dom %{reg} {dom}" + (f" %{porta}" if porta is not None else ""))
        for reg, (r, v, e) in self.areset.items():
            righe.append(f"areset %{reg} %{r} %{v} %{e}")
        for m, d in self._mems.items():
            for (en, ind, dato), (dom, porta) in zip(d["scritture"], self.dom_memw.get(m, [])):
                righe.append(f"memw %{m} %{en} %{ind} %{dato} {dom}" + (f" %{porta}" if porta is not None else ""))
        for nome, v in self.uscite:
            righe.append(f"out {nome} %{v}")
        return "\n".join(righe) + "\n"


def leggi_testo(testo, images=False):
    """Lettore stretto della v2: le righe v2 si leggono qui, il resto con il lettore stretto della v0. La versione 102 (la 2 con
    immagini) solo a chi dice, con images=True, di saperle gestire."""
    righe = [(n, r.split("//")[0].strip()) for n, r in enumerate(testo.split("\n"), 1)]
    righe = [(n, r) for n, r in righe if r]
    con_immagini = bool(righe) and righe[0][1].split() == ["fnxir", "102"]
    if con_immagini and not images:
        raise ErroreFnx2("fnxir 102: memorie con un contenuto iniziale (immagine), qui non gestito")
    if not con_immagini and (not righe or righe[0][1].split() != ["fnxir", "2"]):
        raise ErroreFnx2("la prima riga deve essere 'fnxir 2'")
    clock, doms, aresets, memws = [], [], [], []
    # parte v0 con gli stessi numeri di riga del testo v2: le righe solo v2 diventano vuote, la prima riga clock
    # diventa un clock finto ("~" non sta nei nomi di clock v2, quindi non può scontrarsi con un nome vero)
    v0 = testo.split("\n")
    v0[righe[0][0] - 1] = "fnxir 100" if con_immagini else "fnxir 0"
    # ordine v2: modulo, clock, dichiarazioni, operazioni, next, dom, areset, memw, out
    rango = {"modulo": 1, "clock": 2, "in": 3, "reg": 3, "mem": 3, "next": 5, "dom": 6, "areset": 7, "memw": 8,
             "out": 9}
    if con_immagini:
        rango.update(image=3.5, words=3.5)
    ultimo = 0
    for n, r in righe[1:]:
        p = r.split()
        rr = rango.get(p[0], 4 if p[0].startswith("%") else 0)
        if rr == 0:
            raise ErroreFnx2(f"riga {n}: {r!r}: riga non riconosciuta")
        if rr < ultimo:
            raise ErroreFnx2(f"riga {n}: {r!r}: riga fuori ordine (v2: modulo, clock, dichiarazioni, operazioni, "
                             f"next, dom, areset, memw, out)")
        ultimo = rr
        if p[0] == "clock":
            if len(p) != 4 or not all(re.fullmatch(r"[0-9]+", x) for x in p[2:]):
                raise ErroreFnx2(f"riga {n}: {r!r}: atteso 'clock NOME PERIODO FASE'")
            v0[n - 1] = "clock fnx~clock" if not clock else ""
            clock.append((n, p[1], int(p[2]), int(p[3])))
        elif p[0] == "dom":
            doms.append((n, r, p))
            v0[n - 1] = ""
        elif p[0] == "areset":
            aresets.append((n, r, p))
            v0[n - 1] = ""
        elif p[0] == "memw":
            memws.append((n, r, p))
            v0[n - 1] = " ".join(p[:5])     # la parte v0 della riga: il lettore v0 controlla gli argomenti
    if not clock:
        raise ErroreFnx2("manca almeno una riga 'clock'")
    try:
        f0 = fnx0.leggi_testo("\n".join(v0), images=con_immagini)
    except fnx0.ErroreFnx as e:
        raise ErroreFnx2(f"parte v0: {e}")
    f = Fnx2()
    f.__dict__.update({k: v for k, v in f0.__dict__.items()})
    f.clock = None
    f.clocks, f.areset, f.dom_reg, f.dom_memw = {}, {}, {}, {}
    f._nomi_ingressi = {nm for _i, nm, _w in f.ingressi}
    for n, nome, p, fa in clock:
        try:
            f.aggiungi_clock(nome, p, fa)
        except ErroreFnx2 as e:
            raise ErroreFnx2(f"riga {n}: {e}")

    def idv(t, n):
        if not re.fullmatch(r"%[0-9]+", t):
            raise ErroreFnx2(f"riga {n}: atteso %ID, trovato {t}")
        return int(t[1:])

    for n, r, p in doms:
        if len(p) not in (3, 4):
            raise ErroreFnx2(f"riga {n}: {r!r}: atteso 'dom %REG DOMINIO [%PORTA]'")
        try:
            f.metti_dominio(idv(p[1], n), p[2], idv(p[3], n) if len(p) == 4 else None)
        except ErroreFnx2 as e:
            raise ErroreFnx2(f"riga {n}: {r!r}: {e}")
    for n, r, p in aresets:
        if len(p) != 5:
            raise ErroreFnx2(f"riga {n}: {r!r}: atteso 'areset %REG %R %V %E'")
        try:
            f.metti_areset(idv(p[1], n), idv(p[2], n), idv(p[3], n), idv(p[4], n))
        except ErroreFnx2 as e:
            raise ErroreFnx2(f"riga {n}: {r!r}: {e}")
    # le scritture sono già nel modello (lettore v0), nello stesso ordine: qui solo i domini
    for n, r, p in memws:
        if len(p) not in (6, 7):
            raise ErroreFnx2(f"riga {n}: {r!r}: atteso 'memw %MEM %EN %IND %DATO DOMINIO [%PORTA]'")
        m = idv(p[1], n)
        porta = idv(p[6], n) if len(p) == 7 else None
        try:
            f._controlla_dominio(p[5], porta)
        except ErroreFnx2 as e:
            raise ErroreFnx2(f"riga {n}: {r!r}: {e}")
        f.dom_memw.setdefault(m, []).append((p[5], porta))
    f.controlla()
    return f
