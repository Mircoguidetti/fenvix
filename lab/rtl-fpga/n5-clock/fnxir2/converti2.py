"""Convertitore a più clock: MLIR di CIRCT -> FNX-IR v2 (T2 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md, D1-D6).

Usa il convertitore v0 (lab/rtl-fpga/fase1/fnxir/converti.py) da fuori, senza cambiarlo: `Convertitore2` è una
sottoclasse che
- dà a ogni registro e a ogni scrittura di memoria il dominio del suo clock (NOME = salita, NOME~ = discesa);
- accetta più clock, se ognuno è dichiarato con `--clock NOME=PERIODO[@FASE]` (tick base, D4);
- accetta il reset asincrono attivo alto da porta (come la v0) e, dove la forma del sorgente è `negedge porta`, quello
  attivo basso (D6, schema con il registro Rp di dominio *);
- si ferma con un messaggio su tutto quello che D5 lascia fuori (clock generati, clock_mux, discesa o reset attivo
  basso non nella forma `negedge porta`, porte di clock con abilitazione per ora).
Senza `--clock` non si usa: il chip a un clock passa dal convertitore v0, che resta identico (D1, D4).

Uso:
  python3 -I converti2.py verilog --top NOME file.v [...] --clock clka=2 --clock clkb=6@1 -o uscita.fnx2
  python3 -I converti2.py firrtl file.fir --clock clock=2 [...] -o uscita.fnx2
"""
import os
import re
import sys
import threading

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
sys.path.insert(0, QUI)
import converti as C  # noqa: E402
import leggi_mlir as L  # noqa: E402
from fnx import ErroreFnx  # noqa: E402
import fnx2  # noqa: E402

ErroreConversione = C.ErroreConversione

# D12: la sola cella di porta di clock accettata (rocket-chip, src/main/resources/vsrc/EICG_wrapper.v)
ROCKET_COMMIT = "052ab7b5bfc43d21022399bdb3561874286a3eaa"
SHA256_EICG = "8532a50a212f146f10208717be24168a2de73a9754786da272d0dbfcd556c307"


def sha256_file(percorso):
    import hashlib
    with open(percorso, "rb") as g:
        return hashlib.sha256(g.read()).hexdigest()


def leggi_clock(testi):
    """['clka=2', 'clkb=6@1'] -> {'clka': (2, 0), 'clkb': (6, 1)} (ordine della riga di comando)."""
    dich = {}
    for t in testi:
        m = re.fullmatch(r"([A-Za-z_][A-Za-z0-9_$.]*)=([0-9]+)(?:@([0-9]+))?", t)
        if not m:
            raise ErroreConversione(f"--clock {t!r}: atteso NOME=PERIODO[@FASE] (interi, tick base)")
        nome, p, fa = m.group(1), int(m.group(2)), int(m.group(3) or 0)
        if nome in dich:
            raise ErroreConversione(f"--clock {nome} ripetuto")
        try:
            fnx2.controlla_clock(nome, p, fa)
        except fnx2.ErroreCalendario as e:
            raise ErroreConversione(str(e))
        dich[nome] = (p, fa)
    if not dich:
        raise ErroreConversione("nessun --clock: per un chip a un clock si usa il convertitore v0")
    return dich


class _Fnx2Conv(fnx2.Fnx2):
    """Fnx2 che, mentre il convertitore v0 lo riempie, segna il dominio di ogni registro e scrittura."""

    def __init__(self, conv):
        super().__init__()
        self.conv = conv
        self._nomi_reg, self._nomi_mem = set(), set()

    def registro(self, nome, w, init, interno=False):
        if nome in self._nomi_reg:
            # un registro scritto da più blocchi always (per esempio con clock diversi): circt-verilog fa più
            # seq.firreg con lo stesso nome; senza questo controllo la v0 si fermava con "nome ripetuto" (revisore
            # esterno del codice, giro 3)
            raise ErroreConversione(f"registro {nome}: scritto da più di un blocco always (per esempio con clock "
                                    f"diversi): non supportato (D5); scriverlo da un blocco solo")
        r = super().registro(nome, w, init, interno)
        self._nomi_reg.add(nome)    # insieme: il controllo resta lineare (78.173 registri in rocket a 64 core)
        d = self.conv._dom
        if d is None:
            raise ErroreConversione(f"registro {nome} creato senza dominio di clock (errore interno di converti2)")
        self.conv._dom_reg[r] = d
        return r

    def memoria(self, nome, w, profondita, vnome):
        base = self.conv._base
        if base is not None and base.nome == "seq.firreg" and nome in self._nomi_mem:
            # circt-verilog 1.165 divide una memoria scritta da più blocchi (con clock diversi, giro 1, o uguali,
            # giro 2 dei revisori del codice) in più seq.firreg con lo stesso nome: senza questo controllo la v0 si
            # fermava con "nome ripetuto", senza dire perché
            raise ErroreConversione(f"memoria {nome}: scritta da più di un blocco always (con clock diversi o "
                                    f"uguali: circt-verilog la divide in più registri-array con lo stesso nome): "
                                    f"non supportato (D5); scriverla da un blocco solo")
        m = super().memoria(nome, w, profondita, vnome)
        self._nomi_mem.add(nome)
        base = self.conv._base
        if base is not None and base.nome == "seq.firreg":     # memoria fatta da un registro-array: un dominio solo
            self.conv._dom_mem_stato[m] = self.conv._dom
        return m

    def scrivi(self, mem, en, indirizzo, dato):
        super().scrivi(mem, en, indirizzo, dato)
        d = self.conv._dom_mem_stato.get(mem, self.conv._dom)
        if d is None:
            raise ErroreConversione(f"scrittura di {self.mems[mem]['nome']} senza dominio (errore interno)")
        self.conv._dom_memw.setdefault(mem, []).append(d)

    def prossimo(self, reg, valore):
        att = self.conv._areset_attesa.get(reg)
        if att is not None:
            # la v0 scrive next = mux(R, V, d) appena creato: la v2 tiene d e mette il reset nella riga areset
            r, v, e = att
            nodo = self.nodi.get(valore)
            if nodo is None or nodo[0] != "mux" or nodo[2][:2] != [r, v] or valore != self.prossimo_id - 1:
                raise ErroreConversione(f"registro {self.regs[reg]['nome']}: forma del reset asincrono inattesa "
                                        f"(errore interno di converti2)")
            d = nodo[2][2]
            del self.nodi[valore]
            del self.larghezze[valore]
            super().prossimo(reg, d)
            self.areset[reg] = (r, v, e)
            return
        super().prossimo(reg, valore)


class Convertitore2(C.Convertitore):
    def __init__(self, ops_alto, strada, clock, forme_negedge=None, cella_clock_gate=None):
        """clock: {nome: (periodo, fase)} da --clock. forme_negedge: posizioni (file, riga, colonna) dei blocchi con
        `negedge porta` lette nell'albero di Verilator (T5); None = nessuna (discesa e reset attivo basso si
        fermano)."""
        self.dich = dict(clock)
        self.forme_negedge = forme_negedge
        self.cella_clock_gate = cella_clock_gate    # percorso del file della cella (D12), o None
        self._dom = None             # (dominio, porta) corrente, dall'ultimo _usa_clock; porta = SSA della
        # seq.clock_gate (la sua abilitazione si calcola alla fine, D12) o None
        self._dom_reg, self._dom_memw, self._dom_mem_stato = {}, {}, {}
        self._areset_attesa = {}     # registro -> (R, V, E), finché la v0 non scrive il suo next
        self._rp = {}                # porta del reset attivo basso -> (R, E)
        self._letture_basse = []     # (SSA del registro, E): letture da riscrivere come mux(E, V, q)
        super().__init__(ops_alto, strada, mappa=False)
        # il costruttore v0 ha messo nome e ingressi in un Fnx v0: si rifanno uguali (stessi id) in un Fnx2
        vecchio = self.fnx
        nuovo = _Fnx2Conv(self)
        nuovo.nome = vecchio.nome
        for i, nome, w in vecchio.ingressi:
            if nuovo.ingresso(nome, w) != i:
                raise ErroreConversione("id degli ingressi diversi (errore interno di converti2)")
        self.fnx = nuovo
        porte_clock = set(self.clock_ingressi.values())
        porte_dato = {nm for _i, nm, _w in nuovo.ingressi}
        nuovo._nomi_id = {nm: i for i, nm, _w in nuovo.ingressi}
        for nome in self.dich:
            if nome in porte_dato and not any(self.usi.get(ssa) for ssa in self.ssa_ingressi
                                              if self.valori[ssa] == nuovo._nomi_id[nome]):
                if any(op.nome.startswith("llhd.") for op in self.corpo):
                    # CIRCT ha lasciato un blocco come processo (llhd.process): la porta può essere usata lì dentro,
                    # dove la conversione non guarda (revisore esterno del codice, giro 1)
                    raise ErroreConversione(f"--clock {nome}: la porta non è usata fuori da un blocco che "
                                            f"circt-verilog non ha trasformato in registri (llhd.process): o il "
                                            f"blocco ha una forma non supportata (per esempio registri con e senza "
                                            f"reset nello stesso always), o la porta non è usata (togliere --clock)")
                raise ErroreConversione(f"--clock {nome}: la porta non è usata da niente; togliere --clock {nome} "
                                        f"(resta un ingresso di 1 bit senza effetto)")
            if nome in porte_dato:
                raise ErroreConversione(f"--clock {nome}: per CIRCT è un ingresso di dati, non di clock: è usato in "
                                        f"logica (clock negato con un filo, porta di clock fatta con logica, clock "
                                        f"letto come dato), o circt-verilog ha tradotto un blocco in una forma che "
                                        f"usa il clock come segnale (per esempio una variabile temporanea scritta "
                                        f"con `=` in un blocco con reset asincrono), o non è un clock: non "
                                        f"supportato (D5)")
            if nome not in porte_clock:
                raise ErroreConversione(f"--clock {nome}: non è un ingresso di clock del modulo "
                                        f"(clock: {sorted(porte_clock)})")

    # ---------- clock e domini ----------
    def _risali(self, ssa):
        op = self.defs.get(ssa)
        while op is not None and op.nome == "seq.to_clock":
            src = self.defs.get(op.operandi[0])
            if src is None or src.nome != "seq.from_clock":
                break
            ssa = src.operandi[0]
            op = self.defs.get(ssa)
        return ssa, op

    def _usa_clock(self, ssa, dove):
        ssa, op = self._risali(ssa)
        discesa = False
        if op is not None and op.nome == "seq.clock_inv":
            self._controlla_discesa(op, dove)
            self.usate.add(id(op))
            discesa = True
            ssa, op = self._risali(op.operandi[0])
        porta = None
        if op is not None and op.nome == "seq.clock_gate":
            if discesa:
                raise ErroreConversione(f"{dove}: discesa di una porta di clock con abilitazione: non supportata")
            self._controlla_cella(op, dove)
            self.usate.add(id(op))
            porta = op.risultati[0]
            ssa, op = self._risali(op.operandi[0])
            if op is not None and op.nome in ("seq.clock_inv", "seq.clock_gate", "seq.clock_mux"):
                raise ErroreConversione(f"{dove}: porta di clock con abilitazione su un clock che non è una porta "
                                        f"({op.nome}): non supportata (D12)")
        if op is not None and op.nome == "seq.clock_mux":
            raise ErroreConversione(f"{dove}: clock scelto con un mux (seq.clock_mux): non supportato (D5)")
        if ssa not in self.clock_ingressi:
            raise ErroreConversione(f"{dove}: il clock non è un ingresso del modulo (clock generato da registro o "
                                    f"logica: non supportato nella v1, D5; il risultato dipende da come è scritto "
                                    f"e dal simulatore, misura del passo 1)")
        nome = self.clock_ingressi[ssa]
        if nome not in self.dich:
            raise ErroreConversione(f"{dove}: clock {nome} non dichiarato: aggiungere --clock {nome}=PERIODO[@FASE] "
                                    f"(tick base; solo rapporti interi, D4)")
        self._dom = (nome + ("~" if discesa else ""), porta)

    def _negedge_attesi(self, op):
        """Quanti `negedge` deve avere la lista di sensibilità del registro: 1 per il clock in discesa, 1 per il
        reset attivo basso."""
        _ssa, c = self._risali(op.operandi[1])
        n = 1 if c is not None and c.nome == "seq.clock_inv" else 0
        if L.ha_parola(op.proprieta, "isAsync") and len(op.operandi) == 4 and op.operandi[2] not in self.ssa_ingressi:
            n += 1
        return n

    def _sorgente_negedge(self, op):
        """Vero se ogni blocco `always` che scrive il registro `op` (albero di Verilator, forme_negedge.py) ha
        tanti fronti quanti operandi di clock e reset, tutti `posedge`/`negedge` di una porta di ingresso, e tanti
        `negedge` quanti ne dice il MLIR (D2, D6). Una forma diversa, nessun blocco o la strada FIRRTL: falso.
        Dal giro 14 contano solo i blocchi della variabile con lo stesso nome del registro (nome del MLIR dopo il
        percorso dell'istanza `u/`, con il prefisso del blocco generate `g.`): con `line, `ifdef VERILATOR o macro
        due variabili diverse possono avere la stessa posizione (rilievo di gstack del giro 14). Dopo i revisori del
        piano C: blocchi di due moduli diversi con quel nome sulla stessa chiave fermano, e un design con `line
        ferma con un messaggio suo."""
        if self.forme_negedge is None or self.strada != "verilog":
            return False
        nome = (L.prop(op.proprieta, "name") or "").strip('"')
        linea = self.forme_negedge.get(("`line",))
        if linea:
            raise ErroreConversione(f"registro {nome}: discesa o reset attivo basso in un design con la direttiva "
                                    f"`line ({linea}): le posizioni del sorgente non si possono controllare (D2/D6); "
                                    f"togliere la direttiva")
        voci_chiave = [v if len(v) == 3 else (v[0], v[1], None)
                       for v in self.forme_negedge.get(_posizione(op.loc)) or []]
        proprio = nome.rsplit("/", 1)[-1]
        scelti = [(voci, mod) for n, voci, mod in voci_chiave
                  if nome and (n == proprio or (mod is None and n == re.split(r"[./]", nome)[-1]))]
        if not scelti or len({mod for _v, mod in scelti}) > 1:
            return False
        blocchi = [voci for voci, _m in scelti]
        n_fronti = 2 if L.ha_parola(op.proprieta, "isAsync") else 1
        n_neg = self._negedge_attesi(op)
        for voci in blocchi:
            if len(voci) != n_fronti or not all(ing and fr in ("POS", "NEG") for fr, ing in voci):
                return False
            if sum(1 for fr, _i in voci if fr == "NEG") != n_neg:
                return False
        return True

    def _controlla_discesa(self, op_inv, dove):
        base = self._pila[-1] if self._pila else self._base
        if self.strada != "verilog":
            raise ErroreConversione(f"{dove}: clock in discesa (seq.clock_inv) sulla strada {self.strada}: non "
                                    f"supportato (D2: firtool scrive ~clock, e Verilator con --public-flat-rw dà una "
                                    f"salita in più al primo eval)")
        if base is None or base.nome != "seq.firreg" or not self._sorgente_negedge(base):
            raise ErroreConversione(f"{dove}: clock in discesa non scritto come `negedge porta` nel sorgente, o "
                                    f"registro scritto da più di un blocco always (con fronti diversi): non "
                                    f"supportato (D2)")

    def _controlla_cella(self, op, dove):
        """D12: seq.clock_gate solo sulla strada FIRRTL e solo se la cella data a Verilator è byte per byte
        EICG_wrapper.v di rocket-chip al commit fissato."""
        if self.strada != "firrtl":
            raise ErroreConversione(f"{dove}: seq.clock_gate fuori dalla strada firrtl: non supportato (D12)")
        if self.cella_clock_gate is None:
            raise ErroreConversione(f"{dove}: porta di clock con abilitazione (seq.clock_gate): serve "
                                    f"--cella-clock-gate EICG_wrapper.v (rocket-chip {ROCKET_COMMIT[:7]}), lo "
                                    f"stesso file dato a Verilator (D12)")
        h = sha256_file(self.cella_clock_gate)
        if h != SHA256_EICG:
            raise ErroreConversione(f"{dove}: --cella-clock-gate {self.cella_clock_gate}: sha256 {h[:16]}... non è "
                                    f"EICG_wrapper.v di rocket-chip {ROCKET_COMMIT[:7]} (D12: solo la cella a latch "
                                    f"provata; con una porta AND o un flip-flop il risultato cambia)")

    def _porta_lettura(self, op):
        salvato = self._dom
        try:
            return super()._porta_lettura(op)
        finally:
            self._dom = salvato

    def _porta_lettura_scrittura(self, op):
        salvato = self._dom
        try:
            return super()._porta_lettura_scrittura(op)
        finally:
            self._dom = salvato

    # ---------- reset asincrono ----------
    def _controlla_reset_asincrono(self, op):
        nome = (L.prop(op.proprieta, "name") or "").strip('"') or f"alla riga MLIR {op.riga}"
        if len(op.operandi) != 4:
            raise ErroreConversione(f"registro {nome} con reset asincrono: forma con {len(op.operandi)} operandi "
                                    f"non prevista (S8c-bis)")
        if self._costante(op.operandi[3]) is None:
            raise ErroreConversione(f"registro {nome}: valore di reset asincrono non costante: non supportato "
                                    f"(S8c-bis)")
        r_ssa = op.operandi[2]
        if r_ssa in self.ssa_ingressi and self.fnx.larghezza(self.valori[r_ssa]) == 1:
            pass                                  # attivo alto da porta: come la v0, E = R
        else:
            porta = self._porta_negata(r_ssa)
            if porta is None:
                raise ErroreConversione(f"registro {nome}: reset asincrono non preso da una porta di 1 bit (logica o "
                                        f"registro sul reset): non supportato (D5)")
            if not self._sorgente_negedge(op):
                raise ErroreConversione(f"registro {nome}: reset attivo basso non scritto come `negedge porta` nel "
                                        f"sorgente: non supportato (D6; con `posedge` di un filo negato Verilator "
                                        f"risponde diverso secondo --public-flat-rw)")
            self._reset_basso(op, r_ssa, porta)
        self.usate.add(id(self.defs[op.operandi[3]]))

    def _porta_negata(self, ssa):
        """Se ssa = comb.xor(porta di 1 bit, 1) (in qualsiasi ordine), ritorna l'SSA della porta."""
        op = self.defs.get(ssa)
        if op is None or op.nome != "comb.xor" or len(op.operandi) != 2:
            return None
        a, b = op.operandi
        for p, k in ((a, b), (b, a)):
            if p in self.ssa_ingressi and self.fnx.larghezza(self.valori[p]) == 1 and self._costante(k) == 1:
                return p
        return None

    def _reset_basso(self, op, r_ssa, porta):
        """D6: R = xor(porta, 1); Rp registro interno di dominio * con next = R e iniziale 1; E = R and not Rp."""
        f = self.fnx
        r = self.val(r_ssa)     # sempre: la v0 legge self.valori[r_ssa] (dopo l'appiattimento ogni sotto-modulo ha
        # il suo comb.xor della stessa porta: R diversi con lo stesso valore, un solo Rp per porta)
        if porta not in self._rp:
            salvato, self._dom = self._dom, (fnx2.OGNI_TICK, None)
            try:
                rp = f.registro(f"fnx_rp_{self.clock_nome_porta(porta)}", 1, 1, interno=True)
            finally:
                self._dom = salvato
            f.prossimo(rp, r)
            uno = f.op("const", 1, [], [1])
            e = f.op("and", 1, [r, f.op("xor", 1, [rp, uno])])
            self._rp[porta] = (r, e)
        self._letture_basse.append((op.risultati[0], self._rp[porta][1]))

    def clock_nome_porta(self, ssa):
        return next(nm for i, nm, _w in self.fnx.ingressi if i == self.valori[ssa])

    def _stato(self):
        super()._stato()
        f = self.fnx
        bassi = {res: e for res, e in self._letture_basse}
        for res, (q, r, v) in self.reg_asincroni.items():
            e = bassi.get(res, r)
            self._areset_attesa[q] = (r, v, e)
            if res in bassi:
                # lettura: la v0 ha scritto mux(R, V, q); con il reset attivo basso è mux(E, V, q) (D6). E è stato
                # creato prima del mux (in _controlla_reset_asincrono), quindi l'ordine topologico resta giusto
                lettura = self.valori[res]
                nodo = f.nodi[lettura]
                if nodo[0] != "mux" or nodo[2] != [r, v, q] or not e < lettura:
                    raise ErroreConversione("forma della lettura del reset asincrono inattesa (errore interno)")
                f.nodi[lettura] = ("mux", nodo[1], [e, v, q], nodo[3])

    # ---------- tutto ----------
    def converti(self):
        f = super().converti()
        tutti = list(self._dom_reg.values()) + [x for l in self._dom_memw.values() for x in l]
        usati = {d.rstrip("~") for d, _p in tutti} - {fnx2.OGNI_TICK}
        # D12: abilitazione di ogni cella = en or test_en, calcolata qui (dopo tutto il resto: può leggere registri
        # creati dopo il registro della cella; le righe dom vengono dopo le operazioni)
        abil = {}
        for _d, porta in tutti:
            if porta is not None and porta not in abil:
                cella = self.defs[porta]
                en = self.val(cella.operandi[1])
                if len(cella.operandi) == 3:
                    en = f.op("or", 1, [en, self.val(cella.operandi[2])])
                elif len(cella.operandi) != 2:
                    raise ErroreConversione(f"seq.clock_gate con {len(cella.operandi)} operandi (D12)")
                abil[porta] = en
        for nome, (p, fa) in self.dich.items():
            if nome in usati:
                f.aggiungi_clock(nome, p, fa)
            else:
                self.rapporto["avvisi"].append(f"--clock {nome}: nessun registro o memoria lo usa (tolto)")
        try:
            for reg, (d, porta) in self._dom_reg.items():
                f.metti_dominio(reg, d, abil.get(porta))
            for m, lst in self._dom_memw.items():
                f.dom_memw[m] = [(d, abil.get(porta)) for d, porta in lst]
                for d, porta in lst:
                    f._controlla_dominio(d, abil.get(porta))
            f.controlla()
        except fnx2.ErroreFnx2 as e:
            raise ErroreConversione(str(e))
        if self._areset_attesa.keys() - f.areset.keys():
            raise ErroreConversione("registri con reset asincrono senza riga areset (errore interno)")
        return f


def _posizione(loc):
    """loc MLIR 'file':riga:colonna -> (nome del file, riga, colonna), o None."""
    m = re.search(r'"([^"]+)":(\d+):(\d+)', loc or "")
    return (os.path.basename(m.group(1)), int(m.group(2)), int(m.group(3))) if m else None


def _forme_negedge(file_v, top, definizioni):
    """Posizioni dei blocchi `negedge porta` (T5). Finché T5 non c'è: None (discesa e reset basso si fermano)."""
    try:
        import forme_negedge as FN
    except ImportError:
        return None
    return FN.forme_negedge(file_v, top, definizioni)


def converti2_testo(testo_mlir, strada, clock, forme_negedge=None, cella_clock_gate=None):
    risultato = {}

    def lavoro():
        try:
            c = Convertitore2(L.leggi(testo_mlir), strada, clock, forme_negedge, cella_clock_gate)
            risultato["fnx"] = c.converti()
            risultato["rapporto"] = c.rapporto
        except BaseException as e:  # passato al chiamante
            risultato["errore"] = e

    sys.setrecursionlimit(2_000_000)
    threading.stack_size(1 << 29)
    t = threading.Thread(target=lavoro)
    t.start()
    t.join()
    if "errore" in risultato:
        raise risultato["errore"]
    return risultato["fnx"], risultato["rapporto"]


def main(argv):
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("strada", choices=["verilog", "firrtl"])
    p.add_argument("file", nargs="+")
    p.add_argument("--top")
    p.add_argument("-D", action="append", default=[])
    p.add_argument("--clock", action="append", default=[], required=True, metavar="NOME=PERIODO[@FASE]")
    p.add_argument("-o", required=True)
    p.add_argument("--salva-mlir")
    p.add_argument("--annotazioni")
    p.add_argument("--cella-clock-gate", metavar="EICG_wrapper.v",
                   help="D12: cella delle porte di clock con abilitazione (solo quella di rocket-chip, sha256 fisso)")
    a = p.parse_args(argv)
    if a.strada == "verilog" and not a.top:
        p.error("la strada verilog vuole --top")
    if a.strada != "verilog" and len(a.file) != 1:
        p.error(f"la strada {a.strada} vuole un solo file")
    try:
        clock = leggi_clock(a.clock)
        forme = None
        if a.strada == "verilog":
            testo, info = C.mlir_da_verilog([os.path.abspath(x) for x in a.file], a.top, a.D)
            forme = _forme_negedge([os.path.abspath(x) for x in a.file], a.top, a.D)
        else:
            testo, info = C.mlir_da_firrtl(a.file[0], a.annotazioni)
        if a.salva_mlir:
            open(a.salva_mlir, "w").write(testo)
        fnx, rapporto = converti2_testo(testo, a.strada, clock, forme, a.cella_clock_gate)
    except (ErroreConversione, ErroreFnx, fnx2.ErroreFnx2) as e:
        print(f"ERRORE: {e}", file=sys.stderr)
        return 2
    with open(a.o, "w") as g:
        g.write(fnx.testo())
    print(f"{fnx.nome}: {len(fnx.nodi)} operazioni, {len(fnx.regs)} registri, {len(fnx.mems)} memorie, "
          f"{len(fnx.ingressi)} ingressi, {len(fnx.uscite)} uscite, clock {fnx.clocks}")
    for k, v in sorted(rapporto["scartate"].items()):
        print(f"  scartate: {k} x{v}")
    for m in rapporto["avvisi"]:
        print(f"  AVVISO: {m}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
