"""G1-G2: dal chip al programma del motore e al file `.fnxm`, con il compilatore e il motore della fase 2 usati da fuori
(stessa strada di g0-u0/guscio/prepara_pico.py e di fase2/modello/prova_pico_cpp.py; nessun file loro cambiato).

prepara(fnx, cartella, nome, F=1) -> (p, percorso_fnxm, info): p = modello_rif.Programma.
fnx_da_verilog(file_v, top) -> Fnx v0 (convertitore della fase 1); fnx_e_rapporto: anche il rapporto del convertitore.
fnx_da_testo(testo) -> Fnx v0 (lettore stretto della fase 1). FNX-IR v2 (N5) non qui: G1 è per i chip con un clock
(genera.py).
"""
import os
import sys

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


def fnx_e_rapporto(file_v, top, definizioni=()):
    """-> (Fnx v0, rapporto del convertitore {'scartate': {op: n}, 'avvisi': [testo]})."""
    testo, _info = converti.mlir_da_verilog(list(file_v), top, definizioni)
    return converti.converti_testo(testo, 'verilog')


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
