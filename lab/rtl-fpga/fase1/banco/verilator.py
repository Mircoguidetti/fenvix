"""Lato Verilator del banco (decisione O1): compila il Verilog con Verilator non modificato e lo guida con la stessa
interfaccia dell'interprete FNX-IR: imposta(ingressi), valuta() -> uscite, fronte(), stato().

Opzioni di Verilator fissate dal progetto (S6, F2): --vpi --public-flat-rw --x-initial 0 --x-assign 0; per la
decisione P1 si compila anche una seconda copia con --x-assign 1 --x-initial unique, lanciata con tutti i valori
iniziali a 1 (bit che dipendono da X o dal valore iniziale non definito).
"""
import ctypes
import os
import re
import subprocess


class ErroreVerilator(Exception):
    pass


QUI = os.path.dirname(os.path.abspath(__file__))


def _verilator():
    base = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
    return os.path.join(base, "inst", "bin", "verilator")


def _porte_inc(ingressi, uscite, clock):
    """Codice C++ che legge e scrive le porte del modello (ingressi: [(nome, w)], uscite: [(nome, w)])."""
    r = ["extern \"C\" int vl_metti_porta(int k, const uint32_t* p) {", "  switch (k) {"]
    for k, (nome, w) in enumerate([(clock, 1)] + list(ingressi)):
        if w <= 32:
            r.append(f"  case {k}: g_top->{nome} = p[0]; return 0;")
        elif w <= 64:
            r.append(f"  case {k}: g_top->{nome} = ((uint64_t)p[1] << 32) | p[0]; return 0;")
        else:
            r.append(f"  case {k}: for (int i = 0; i < {(w + 31) // 32}; ++i) g_top->{nome}[i] = p[i]; return 0;")
    r += ["  }", "  return -1;", "}", "extern \"C\" int vl_prendi_porta(int k, uint32_t* p) {", "  switch (k) {"]
    for k, (nome, w) in enumerate(uscite):
        if w <= 32:
            r.append(f"  case {k}: p[0] = g_top->{nome}; return 0;")
        elif w <= 64:
            r.append(f"  case {k}: p[0] = (uint32_t)g_top->{nome}; p[1] = (uint32_t)(g_top->{nome} >> 32); return 0;")
        else:
            r.append(f"  case {k}: for (int i = 0; i < {(w + 31) // 32}; ++i) p[i] = g_top->{nome}[i]; return 0;")
    r += ["  }", "  return -1;", "}"]
    return "\n".join(r) + "\n"


_PORTA = re.compile(r"\bVL_(IN|OUT|INOUT)(?:8|16|64|W)?\(&(\w+),(\d+),(\d+)")


def controlla_porte(intestazione, ingressi, uscite, clock):
    """Revisione 22 (H5 sulle porte): le porte del modello di Verilator (V<top>.h) devono essere esattamente il clock,
    gli ingressi e le uscite di FNX-IR, con le stesse larghezze; altrimenti un'uscita più stretta o mancante in
    FNX-IR non verrebbe mai confrontata."""
    with open(intestazione) as f:
        trovate = {(m.group(1), m.group(2), int(m.group(3)) - int(m.group(4)) + 1) for m in _PORTA.finditer(f.read())}
    attese = {("IN", clock, 1)} | {("IN", n, w) for n, w in ingressi} | {("OUT", n, w) for n, w in uscite}
    if trovate != attese:
        raise ErroreVerilator(f"porte diverse fra Verilator e FNX-IR (H5): solo in Verilator {sorted(trovate - attese)}, "
                              f"solo in FNX-IR {sorted(attese - trovate)}")


def compila(file_v, top, cartella, ingressi, uscite, clock, definizioni=(), x_assign="0", x_initial="0"):
    """Compila il modello e la libreria vlib.cpp in cartella/libvl.so. Ritorna il percorso della libreria."""
    if clock is None:
        raise ErroreVerilator("FNX-IR senza clock (solo combinatorio): il banco vuole un clock (contratto §2)")
    os.makedirs(cartella, exist_ok=True)
    obj = os.path.join(cartella, "obj")
    # stesse cartelle di inclusione del convertitore (converti._argomenti_circt_verilog)
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    cmd = [_verilator(), "--cc", "--build", "-j", "4", "--vpi", "--public-flat-rw", "--x-initial", x_initial,
           "--x-assign", x_assign, "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", "--top-module", top,
           "-CFLAGS", "-fPIC -O1 -fno-gnu-unique", "--Mdir", obj, *[f"-I{c}" for c in cartelle], *[f"-D{d}" for d in definizioni], *file_v]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise ErroreVerilator(r.stderr[-3000:])
    radice = subprocess.run([_verilator(), "--getenv", "VERILATOR_ROOT"], capture_output=True,
                            text=True).stdout.strip()
    classe = f"V{top}"
    controlla_porte(os.path.join(obj, classe + ".h"), ingressi, uscite, clock)
    libs = [os.path.join(obj, f"lib{classe}.a"), os.path.join(obj, "libverilated.a")]
    so = os.path.join(cartella, "libvl.so")
    with open(os.path.join(cartella, "porte.inc"), "w") as f:
        f.write(_porte_inc(ingressi, uscite, clock))
    # -fno-gnu-unique e -Bsymbolic: due modelli caricati insieme (decisione P1) non devono condividere variabili
    # globali del runtime di Verilator (verificato: senza, il secondo modello cambiava lo stato del primo)
    cmd = ["g++", "-shared", "-fPIC", "-O1", "-std=c++17", "-fno-gnu-unique", "-Wl,-Bsymbolic", f"-DVTOP_H=\"{classe}.h\"", f"-DVTOP={classe}",
           f"-I{cartella}", f"-I{obj}", f"-I{radice}/include", f"-I{radice}/include/vltstd", os.path.join(QUI, "vlib.cpp"),
           "-Wl,--whole-archive", *libs, "-Wl,--no-whole-archive", "-pthread", "-o", so]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0:
        raise ErroreVerilator(r.stderr[-3000:])
    return so


class ModelloVerilator:
    def __init__(self, so, top, ingressi, uscite, clock, rand_reset=0):
        """ingressi/uscite: elenchi di (nome, larghezza) delle porte del modulo; clock: nome della porta del clock."""
        self.lib = ctypes.CDLL(so, mode=ctypes.RTLD_LOCAL)
        self.lib.vl_leggi.restype = ctypes.c_char_p
        self.lib.vl_stato.restype = ctypes.c_char_p
        self.lib.vl_leggi.argtypes = [ctypes.c_char_p]
        self.lib.vl_crea(rand_reset)
        self.top = top
        self.pre = f"TOP.{top}."
        self.ingressi = list(ingressi)
        self.indice_ingresso = {nome: k + 1 for k, (nome, _w) in enumerate(self.ingressi)}  # 0 è il clock
        self.uscite = list(uscite)
        self.clock = clock
        self._metti(0, 0, 1)
        self.lib.vl_valuta()

    def _metti(self, k, v, w):
        n = (w + 31) // 32
        buf = (ctypes.c_uint32 * n)(*[(v >> (32 * i)) & 0xFFFFFFFF for i in range(n)])
        if self.lib.vl_metti_porta(k, buf) != 0:
            raise ErroreVerilator(f"porta {k} non trovata")

    def imposta(self, ingressi):
        for nome, v in ingressi.items():
            if nome == self.clock:
                continue
            k = self.indice_ingresso[nome]
            self._metti(k, v, self.ingressi[k - 1][1])

    def valuta(self):
        self._metti(0, 0, 1)
        self.lib.vl_valuta()
        out = {}
        for k, (nome, w) in enumerate(self.uscite):
            n = (w + 31) // 32
            buf = (ctypes.c_uint32 * n)()
            self.lib.vl_prendi_porta(k, buf)
            out[nome] = sum(buf[i] << (32 * i) for i in range(n)) & ((1 << w) - 1)
        return out

    def fronte(self):
        self._metti(0, 1, 1)
        self.lib.vl_valuta()
        self._metti(0, 0, 1)
        self.lib.vl_valuta()

    def stato_grezzo(self):
        """{nome_completo: valore} per i registri e {nome_completo: (sinistra, destra, {indice Verilog: parola})} per le memorie."""
        regs, mems = {}, {}
        # cifre esadecimali date da VPI per nome (memorie: tutte le parole): dicono la larghezza in Verilator a meno
        # di 3 bit, per il controllo delle larghezze nel banco (Mappa)
        self.cifre = {}
        for riga in self.lib.vl_stato().decode().split("\n"):
            if not riga:
                continue
            p = riga.split(" ")
            if p[0] == "R":
                regs[p[1]] = int(p[2], 16)
                self.cifre[p[1]] = {len(p[2])}
            elif p[0] == "M":
                parole = {}
                cifre = set()
                for x in p[4:]:
                    k, v = x.split(":")
                    parole[int(k)] = int(v, 16)
                    cifre.add(len(v))
                mems[p[1]] = (int(p[2]), int(p[3]), parole)
                self.cifre[p[1]] = cifre
        return regs, mems

    def chiudi(self):
        self.lib.vl_chiudi()
