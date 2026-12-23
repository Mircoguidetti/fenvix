"""G1-G2: dal chip al programma del motore e al file `.fnxm`, con il compilatore e il motore della fase 2 usati da fuori
(stessa strada di g0-u0/guscio/prepara_pico.py e di fase2/modello/prova_pico_cpp.py; nessun file loro cambiato).

prepara(fnx, cartella, nome, F=1) -> (p, percorso_fnxm, info): p = modello_rif.Programma.
fnx_da_verilog(file_v, top) -> Fnx v0 (convertitore della fase 1); fnx_e_rapporto: anche il rapporto del convertitore.
fnx_da_testo(testo) -> Fnx v0 (lettore stretto della fase 1). FNX-IR v2 (N5) non qui: G1 è per i chip con un clock
(genera.py).
"""
import os
import re
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..')
sys.path[:0] = [os.path.join(RTL, 'fase2', d) for d in ('modello', 'compilatore', 'motore')] + \
               [os.path.join(RTL, 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import converti  # noqa: E402
import esporta  # noqa: E402
import fnx as FNX  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402


# `(* full_case *)` e `(* parallel_case *)` sono indicazioni per la sintesi: i simulatori non le usano (Verilator le
# ignora: con un caso che non vale nessuna voce il registro tiene il valore di prima), circt-verilog sì (prende l'ultima
# voce). Il guscio deve fare come il chip nel simulatore: il convertitore riceve una copia del file senza quei due nomi
# (revisore esterno del giro 15, MEDIO: dietro un indirizzo fisso a 32 bit il confronto a ingressi a caso non arriva
# mai, e il guscio dava 22 dove il chip dà 00). Il resto del file resta uguale carattere per carattere (stesse righe e
# colonne); le copie stanno in una cartella con un collegamento a ogni altro file della cartella vera, per gli include.
PEZZI = re.compile(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*|\(\*(?!\))(.*?)\*\)', re.S)
SOLO_SINTESI = {'full_case', 'parallel_case'}


def _senza_attributi_case(t):
    """-> (testo senza full_case e parallel_case negli attributi, quanti tolti); stessa lunghezza e stesse righe."""
    tolti = 0

    def via(m):
        nonlocal tolti
        if m.group(1) is None:
            return m.group(0)
        voci = [v.strip() for v in m.group(1).split(',')]
        resto = [v for v in voci if re.split(r'\s*=', v)[0].strip() not in SOLO_SINTESI]
        if len(resto) == len(voci):
            return m.group(0)
        tolti += len(voci) - len(resto)
        nuovo = f'(* {", ".join(resto)} *)' if resto else ''
        vecchio = m.group(0)
        return nuovo + ''.join('\n' if c == '\n' else ' ' for c in vecchio[len(nuovo):])
    return PEZZI.sub(via, t), tolti


def _ancora_attributi(file_v, definizioni):
    """Attributi full_case o parallel_case che restano dopo il preprocessore (da un include o da una macro)."""
    verilator = os.path.join(os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti'), 'inst', 'bin', 'verilator')
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    r = subprocess.run([verilator, '-E', '-P', '-Wno-fatal', *[f'-I{c}' for c in cartelle],
                        *[f'-D{d}' for d in definizioni], *file_v], capture_output=True, text=True)
    if r.returncode:
        return []      # il preprocessore si ferma: si ferma anche il convertitore, con il suo messaggio
    return [m.group(0) for m in PEZZI.finditer(r.stdout) if m.group(1) is not None and
            _senza_attributi_case(m.group(0))[1]]


def fnx_e_rapporto(file_v, top, definizioni=()):
    """-> (Fnx v0, rapporto del convertitore {'scartate': {op: n}, 'avvisi': [testo]}). I file con `full_case` o
    `parallel_case` in un attributo vanno al convertitore come copie senza quei nomi (vedi SOLO_SINTESI); il rapporto
    ha in più 'senza_attributi_case': quanti tolti. Se senza quei nomi il convertitore si ferma (PicoRV32: un `case`
    di `mem_wordsize` a 2 bit con 3 voci in un `always @*`, che per il simulatore è un latch, che il FNX-IR non ha), si
    converte il file vero e il rapporto ha 'attributi_case_tenuti': (quanti, perché senza si ferma)."""
    file_v = list(file_v)
    with tempfile.TemporaryDirectory(prefix='fnx_senza_case_') as d:
        usati, tolti, copie = [], 0, {}
        for i, x in enumerate(file_v):
            t = open(x, errors='surrogateescape').read()
            nuovo, n = _senza_attributi_case(t)
            if not n:
                usati.append(x)
                continue
            tolti += n
            vera = os.path.dirname(os.path.abspath(x))
            cart = os.path.join(d, f'c{i}')
            os.makedirs(cart)
            for e in os.listdir(vera):
                if e != os.path.basename(x):
                    os.symlink(os.path.join(vera, e), os.path.join(cart, e))
            copia = os.path.join(cart, os.path.basename(x))
            with open(copia, 'w', errors='surrogateescape') as fh:
                fh.write(nuovo)
            usati.append(copia)
            copie[copia] = os.path.abspath(x)
        resto = _ancora_attributi(usati, definizioni) if copie else []
        if resto:
            raise converti.ErroreConversione(
                f'`full_case` o `parallel_case` in un attributo che viene da un include o da una macro ({resto[0][:80]}):'
                f' il simulatore li ignora, il convertitore no, e qui G1 non li sa togliere')
        tenuti = None
        try:
            testo, _info = converti.mlir_da_verilog(usati, top, definizioni)
            for c, v in copie.items():
                testo = testo.replace(c, v)
            f, rapporto = converti.converti_testo(testo, 'verilog')
        except converti.ErroreConversione as e:
            if not copie:
                raise
            m = str(e)
            for c, v in copie.items():     # i messaggi con il nome del file vero, non della copia
                m = m.replace(c, v)
            tenuti = (tolti, m[:300])
            testo, _info = converti.mlir_da_verilog(file_v, top, definizioni)
            f, rapporto = converti.converti_testo(testo, 'verilog')
            tolti = 0
    rapporto['senza_attributi_case'] = tolti
    if tenuti:
        rapporto['attributi_case_tenuti'] = tenuti
    return f, rapporto


def fnx_da_verilog(file_v, top, definizioni=()):
    return fnx_e_rapporto(file_v, top, definizioni)[0]


def fnx_da_testo(testo):
    return FNX.leggi_testo(testo)


def prepara(f, cartella, nome, F=1, k=None):
    """FNX-IR v0 -> programma del motore (F = 1: compila_fpga.prepara + compila.compila come prepara_pico.py; F > 1:
    compila_fpga.compila_fpga) -> `cartella/nome.fnxm`."""
    os.makedirs(cartella, exist_ok=True)
    tab = ISA.leggi_tabella()
    if F == 1:
        doc, prog, info = compila.compila(compila_fpga.prepara(f), k=k, L=14, tab=tab)
    else:
        doc, prog, info = compila_fpga.compila_fpga(f, F, k=k, L=14, tab=tab)
    base = os.path.join(cartella, f'chip-{nome}')
    modello_rif.scrivi_file(base, doc, prog, tab)
    p = modello_rif.Programma.da_file(base, tab)
    percorso = os.path.join(cartella, f'{nome}.fnxm')
    with open(percorso, 'w') as fh:
        fh.write(esporta.testo(p))
    with open(os.path.join(cartella, f'{nome}.fnx'), 'w') as fh:
        fh.write(f.testo())
    return p, percorso, info
