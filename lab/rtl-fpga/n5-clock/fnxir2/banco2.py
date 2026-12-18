"""Banco a più clock con Verilator (T4, D9 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md).

Usa `banco/verilator.py` e `banco/confronto.py` della fase 1 da fuori, senza cambiarli:
- i clock oltre al primo passano a `compila()` come ingressi di 1 bit;
- `ModelloVerilator2` riscrive __init__, valuta e i fronti: primo `eval` con tutti i clock e gli ingressi a 0; a ogni
  tick base reale (anche non attivo) mette i livelli di tutti i clock e chiama `eval` (fronti dello stesso tick nello
  stesso `eval`); gli ingressi cambiano solo all'inizio di un tick attivo, in un `eval` a parte, prima dei fronti;
- il calendario dei livelli è scritto qui **a parte** da calendario.py (un errore di fase là si vede qui);
- `confronta2`: confronto **stretto con la copia 0** a ogni tick attivo (uscite prima dei fronti, registri e memorie
  dopo); la copia 1 (rand_reset 1) è solo informazione: nomi in cui è diversa dalla copia 0 dal secondo tick attivo.
"""
import ctypes
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
BANCO = os.path.join(QUI, "..", "..", "fase1", "banco")
sys.path.insert(0, BANCO)
sys.path.insert(0, QUI)
import verilator as V  # noqa: E402
import confronto as CF  # noqa: E402

Differenza = CF.Differenza


# ---------- calendario del banco (scritto a parte da calendario.py) ----------
def livello_banco(periodo, fase, t):
    """Mezzo periodo alto, mezzo basso, prima salita al tick `fase`; 0 prima. Valido per t >= -1 con fase < P/2:
    il numero di mezzi periodi passati dalla prima salita è pari quando il clock è alto."""
    mezzo = periodo // 2
    return 1 if (t - fase) // mezzo % 2 == 0 and t >= fase else 0


def fronti_banco(clock, t):
    r = set()
    for nome, (p, f) in clock.items():
        a, b = livello_banco(p, f, t - 1), livello_banco(p, f, t)
        if (a, b) == (0, 1):
            r.add(nome)
        elif (a, b) == (1, 0):
            r.add(nome + "~")
    return r


# ---------- Verilator ----------
def compila2(file_v, top, cartella, ingressi, uscite, clock, definizioni=(), x_assign="0", x_initial="0"):
    """clock: {nome: (P, F)} in ordine; il primo è il clock di compila(), gli altri ingressi di 1 bit in fondo."""
    nomi = list(clock)
    return V.compila(file_v, top, cartella, list(ingressi) + [(n, 1) for n in nomi[1:]], uscite, nomi[0],
                     definizioni, x_assign, x_initial)


def compila_senza_pfrw(file_v, top, cartella, ingressi, uscite, clock, definizioni=()):
    """Come compila2, ma senza --public-flat-rw (T5, D6): stessi passi di verilator.compila (copiati qui, il file
    della fase 1 non cambia). Senza l'opzione VPI non vede lo stato: si confrontano solo le uscite."""
    import subprocess
    nomi = list(clock)
    ingr = list(ingressi) + [(n, 1) for n in nomi[1:]]
    os.makedirs(cartella, exist_ok=True)
    obj = os.path.join(cartella, "obj")
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    cmd = [V._verilator(), "--cc", "--build", "-j", "4", "--vpi", "--x-initial", "0", "--x-assign", "0",
           "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", "--top-module", top,
           "-CFLAGS", "-fPIC -O1 -fno-gnu-unique", "--Mdir", obj, *[f"-I{c}" for c in cartelle],
           *[f"-D{d}" for d in definizioni], *file_v]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise V.ErroreVerilator(r.stderr[-3000:])
    radice = subprocess.run([V._verilator(), "--getenv", "VERILATOR_ROOT"], capture_output=True,
                            text=True).stdout.strip()
    classe = f"V{top}"
    V.controlla_porte(os.path.join(obj, classe + ".h"), ingr, uscite, nomi[0])
    libs = [os.path.join(obj, f"lib{classe}.a"), os.path.join(obj, "libverilated.a")]
    so = os.path.join(cartella, "libvl.so")
    with open(os.path.join(cartella, "porte.inc"), "w") as f:
        f.write(V._porte_inc(ingr, uscite, nomi[0]))
    cmd = ["g++", "-shared", "-fPIC", "-O1", "-std=c++17", "-fno-gnu-unique", "-Wl,-Bsymbolic",
           f"-DVTOP_H=\"{classe}.h\"", f"-DVTOP={classe}", f"-I{cartella}", f"-I{obj}", f"-I{radice}/include",
           f"-I{radice}/include/vltstd", os.path.join(V.QUI, "vlib.cpp"), "-Wl,--whole-archive", *libs,
           "-Wl,--no-whole-archive", "-pthread", "-o", so]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise V.ErroreVerilator(r.stderr[-3000:])
    return so


class ModelloVerilator2(V.ModelloVerilator):
    def __init__(self, so, top, ingressi, uscite, clock, rand_reset=0):
        # come ModelloVerilator.__init__ (verilator.py), ma con tutti i clock e gli ingressi a 0 prima del primo eval
        self.lib = ctypes.CDLL(so, mode=ctypes.RTLD_LOCAL)
        self.lib.vl_leggi.restype = ctypes.c_char_p
        self.lib.vl_stato.restype = ctypes.c_char_p
        self.lib.vl_leggi.argtypes = [ctypes.c_char_p]
        self.lib.vl_crea(rand_reset)
        self.top = top
        self.pre = f"TOP.{top}."
        self.clocks = dict(clock)
        nomi = list(self.clocks)
        self.clock = nomi[0]
        self.ingressi = list(ingressi) + [(n, 1) for n in nomi[1:]]
        self.indice_ingresso = {nome: k + 1 for k, (nome, _w) in enumerate(self.ingressi)}
        self.indice_clock = {nomi[0]: 0, **{n: self.indice_ingresso[n] for n in nomi[1:]}}
        self.uscite = list(uscite)
        for _n, k in self.indice_clock.items():
            self._metti(k, 0, 1)
        for nome, w in ingressi:
            self._metti(self.indice_ingresso[nome], 0, w)
        self.lib.vl_valuta()

    def imposta(self, ingressi):
        """Ingressi (non clock) e un eval a parte."""
        for nome, v in ingressi.items():
            if nome in self.clocks:
                raise V.ErroreVerilator(f"{nome} è un clock: lo mette il calendario del banco")
            k = self.indice_ingresso[nome]
            self._metti(k, v, self.ingressi[k - 1][1])
        self.lib.vl_valuta()

    def valuta(self):
        out = {}
        for k, (nome, w) in enumerate(self.uscite):
            n = (w + 31) // 32
            buf = (ctypes.c_uint32 * n)()
            self.lib.vl_prendi_porta(k, buf)
            out[nome] = sum(buf[i] << (32 * i) for i in range(n)) & ((1 << w) - 1)
        return out

    def livelli(self, t):
        """Livelli di tutti i clock al tick base t, un solo eval."""
        for nome, (p, f) in self.clocks.items():
            self._metti(self.indice_clock[nome], livello_banco(p, f, t), 1)
        self.lib.vl_valuta()

    def fronte(self):
        raise V.ErroreVerilator("ModelloVerilator2: usare livelli(t)")


# ---------- confronto ----------
def domini_usati(f):
    d = {x for x, _p in f.dom_reg.values()}
    for lst in f.dom_memw.values():
        d |= {x for x, _p in lst}
    return d - {"*"}


def confronta2(interp, vl0, vl1, f, top, banco, n_attivi, strada="verilog", registro=None, maschera_p1=False):
    """Interprete (Interprete2, o l'interprete v0 sul testo abbassato con `tick_reale` dato dal chiamante) contro la
    copia 0 di Verilator, stretto. Solleva Differenza alla prima differenza. Ritorna un dizionario di risultati.
    maschera_p1 (piano B di D9, per i design con bit che dipendono da X come PicoRV32): sui registri e sulle memorie
    **senza reset asincrono e non nel dominio di discesa** si confrontano solo i bit uguali nelle copie 0 e 1 (regola
    P1 della fase 1); tutto il resto e le uscite restano stretti. Limite: un errore su un bit che dipende da X non si
    vede, come nella fase 1."""
    regs_v, mems_v = vl0.stato_grezzo()
    mappa = CF.Mappa(f, top, regs_v, mems_v, strada, None, getattr(vl0, "cifre", None))
    if mappa.mancanti:
        raise Differenza(f"copertura dei nomi sotto il 100% (H5): mancano in Verilator {mappa.mancanti}")
    prof = {d["nome"]: d["profondita"] for d in f.mems.values()}
    usati = domini_usati(f)
    clock = dict(f.clocks)
    diversi_copia1 = set()
    mascherabili = set()
    if maschera_p1:
        mascherabili = {d["nome"] for i, d in f.regs.items()
                        if i not in f.areset and not f.dom_reg[i][0].endswith("~")}
        mascherabili |= {d["nome"] for m, d in f.mems.items()
                         if not any(x.endswith("~") for x, _p in f.dom_memw.get(m, []))}
    bit_liberi = 0
    t_banco = -1
    hash_finale = None
    visti = set()       # hash di stato diversi: dice se il chip si è mosso davvero (non fermo nel reset)
    for k in range(n_attivi):
        t = interp.tick_reale()
        # tick non attivi prima di t: solo livelli dei clock; il calendario del banco non deve vedere fronti usati
        for u in range(t_banco + 1, t):
            if fronti_banco(clock, u) & usati:
                raise Differenza(f"tick attivo {k}: il banco vede fronti usati al tick {u} "
                                 f"({sorted(fronti_banco(clock, u) & usati)}), l'interprete salta a {t}")
            for vl in (vl0, vl1):
                vl.livelli(u)
        if not fronti_banco(clock, t) & usati:
            raise Differenza(f"tick attivo {k}: l'interprete è al tick {t}, dove il banco non vede fronti usati")
        ingressi = banco.ingressi(k)
        interp.imposta(ingressi)
        vl0.imposta(ingressi)
        vl1.imposta(ingressi)
        oi, o0, o1 = interp.valuta(), vl0.valuta(), vl1.valuta()
        for n in oi:
            if oi[n] != o0[n]:
                raise Differenza(f"tick attivo {k} (tick base {t}): uscita {n} diversa: interprete {oi[n]:#x}, "
                                 f"verilator {o0[n]:#x}")
            if k >= 1 and o0[n] != o1[n]:
                diversi_copia1.add("uscita " + n)
        interp.fronte()
        vl0.livelli(t)
        vl1.livelli(t)
        t_banco = t
        si = interp.stato()
        s0 = mappa.da_verilator(*vl0.stato_grezzo(), prof)
        s1 = mappa.da_verilator(*vl1.stato_grezzo(), prof)
        for n, vi in si.items():
            if n in mascherabili:
                if isinstance(vi, list):
                    ms = [~(a ^ b) for a, b in zip(s0[n], s1[n])]
                    cattivi = [j for j, (x, y, m) in enumerate(zip(vi, s0[n], ms)) if (x ^ y) & m]
                    bit_liberi += sum(bin(a ^ b).count("1") for a, b in zip(s0[n], s1[n]))
                    if cattivi:
                        j = cattivi[0]
                        raise Differenza(f"tick attivo {k} (tick base {t}): memoria {n}[{j}] diversa su bit "
                                         f"stretti (P1): interprete {vi[j]:#x}, verilator {s0[n][j]:#x}")
                else:
                    m = ~(s0[n] ^ s1[n])
                    bit_liberi += bin(s0[n] ^ s1[n]).count("1")
                    if (vi ^ s0[n]) & m:
                        raise Differenza(f"tick attivo {k} (tick base {t}): registro {n} diverso su bit stretti "
                                         f"(P1): interprete {vi:#x}, verilator {s0[n]:#x} (copia 1 {s1[n]:#x})")
                continue
            if vi != s0[n]:
                if isinstance(vi, list):
                    j = next(j for j, (x, y) in enumerate(zip(vi, s0[n])) if x != y)
                    raise Differenza(f"tick attivo {k} (tick base {t}): memoria {n}[{j}] diversa: interprete "
                                     f"{vi[j]:#x}, verilator {s0[n][j]:#x}")
                raise Differenza(f"tick attivo {k} (tick base {t}): registro {n} diverso: interprete {vi:#x}, "
                                 f"verilator {s0[n]:#x}")
            if k >= 1 and s0[n] != s1[n]:
                diversi_copia1.add(n)
        maschere = {}
        for n, v in si.items():
            if n in mascherabili:
                maschere[n] = ([~(a ^ b) & ((1 << 4096) - 1) for a, b in zip(s0[n], s1[n])] if isinstance(v, list)
                               else ~(s0[n] ^ s1[n]) & ((1 << 4096) - 1))
            else:
                maschere[n] = [(1 << 4096) - 1] * len(v) if isinstance(v, list) else (1 << 4096) - 1
        hash_finale = CF.hash_stato(si, maschere)
        visti.add(hash_finale)
        if registro is not None:
            registro.write(f"{k} {t} {hash_finale}\n")
    return {"tick_attivi": n_attivi, "ultimo_tick_base": t_banco, "hash_finale": hash_finale, "stati_diversi": len(visti),
            "registri_confrontati": len(mappa.regs), "memorie_confrontate": len(mappa.mems),
            "solo_verilator": mappa.solo_verilator, "copia1_diversa": sorted(diversi_copia1),
            "maschera_p1": sorted(mascherabili), "bit_tick_liberi_p1": bit_liberi}


def confronta_uscite(interp, vl, f, banco, n_attivi):
    """Solo uscite, stretto, per il modello compilato senza --public-flat-rw (VPI non vede lo stato)."""
    usati = domini_usati(f)
    clock = dict(f.clocks)
    t_banco = -1
    for k in range(n_attivi):
        t = interp.tick_reale()
        for u in range(t_banco + 1, t):
            if fronti_banco(clock, u) & usati:
                raise Differenza(f"tick attivo {k}: il banco vede fronti usati al tick {u}, l'interprete salta a {t}")
            vl.livelli(u)
        if not fronti_banco(clock, t) & usati:
            raise Differenza(f"tick attivo {k}: l'interprete è al tick {t}, dove il banco non vede fronti usati")
        ingressi = banco.ingressi(k)
        interp.imposta(ingressi)
        vl.imposta(ingressi)
        oi, o0 = interp.valuta(), vl.valuta()
        for n in oi:
            if oi[n] != o0[n]:
                raise Differenza(f"tick attivo {k} (tick base {t}): uscita {n} diversa: interprete {oi[n]:#x}, "
                                 f"verilator senza --public-flat-rw {o0[n]:#x}")
        interp.fronte()
        vl.livelli(t)
        t_banco = t
    return {"tick_attivi": n_attivi, "ultimo_tick_base": t_banco}


class InterpreteV0Abbassato:
    """L'interprete v0 (non cambiato) sul testo abbassato, con il tick base reale preso dal calendario: terzo modo
    di D8. `attivi`, `h` da abbassa.abbassa()."""

    def __init__(self, interp_v0, attivi, h):
        self.i, self.attivi, self.h, self.k = interp_v0, attivi, h, 0

    def tick_reale(self):
        n = len(self.attivi)
        return (self.k // n) * self.h + self.attivi[self.k % n][0]

    def imposta(self, ingressi):
        self.i.imposta(ingressi)

    def valuta(self):
        return self.i.valuta()

    def fronte(self):
        self.i.fronte()
        self.k += 1

    def stato(self):
        return self.i.stato()


class BancoCasuale:
    """Ingressi a caso a ogni tick attivo; i reset (nomi in `reset`) cambiano di rado (probabilità p_reset)."""

    def __init__(self, ingressi, seme, reset=(), p_reset=0.05, iniziali=None):
        import random
        self.r = random.Random(seme)
        self.ingressi_w = list(ingressi)
        self.reset = set(reset)
        self.p = p_reset
        self.valori = {n: 0 for n, _w in self.ingressi_w}
        if iniziali:
            self.valori.update(iniziali)
        self.finito = False

    def ingressi(self, k):
        for n, w in self.ingressi_w:
            if n in self.reset:
                if k > 0 and self.r.random() < self.p:
                    self.valori[n] ^= 1
            elif k > 0 or n not in self.reset:
                self.valori[n] = self.r.getrandbits(w)
        return dict(self.valori)
