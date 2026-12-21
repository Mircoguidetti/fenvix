"""Chip `multi` con N copie di PicoRV32 nel motore, usato da fuori (nessun file del motore o del compilatore cambiato).

Stessa strada di guscio/prepara_pico.py (FNX-IR -> compila -> modello_rif -> `.fnxm`), sul file multi_N.v di
genera.py. Scrive nella cartella N: multi.fnx, multi.fnxm e mappa_multi.h con, per ogni copia i, i posti degli
ingressi resetn_i, mem_ready_i, mem_rdata_i (parole da 16 bit) e i posti padrone dei registri c<i>/<uscita> (in
PicoRV32 le 6 uscite sono `output reg`; nel chip `multi` le porte trap_i... sono quei registri della copia c<i>).
Uso: venv/bin/python -I prepara_multi.py N CARTELLA_N   (CARTELLA_N con multi_N.v già scritto da genera.py)
"""
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..', '..')
sys.path[:0] = [os.path.join(RTL, 'fase2', d) for d in ('modello', 'compilatore', 'motore')] + \
               [os.path.join(RTL, 'fase1', 'fnxir')]
sys.path.insert(0, QUI)
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import converti  # noqa: E402
import esporta  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
import multi  # noqa: E402

STRUMENTI = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
PICO = os.path.join(STRUMENTI, 'src-picorv32', 'picorv32.v')


def main():
    n, lav = int(sys.argv[1]), sys.argv[2]
    t0 = time.time()
    testo, _ = converti.mlir_da_verilog([os.path.join(lav, f'multi_{n}.v'), PICO], 'multi')
    fnx, _r = converti.converti_testo(testo, 'verilog')
    open(os.path.join(lav, 'multi.fnx'), 'w').write(fnx.testo())
    tab = ISA.leggi_tabella()
    doc, prog, info = compila.compila(compila_fpga.prepara(fnx), k=None, L=14, tab=tab)
    base = os.path.join(lav, 'chip-multi')
    modello_rif.scrivi_file(base, doc, prog, tab)
    p = modello_rif.Programma.da_file(base, tab)
    open(os.path.join(lav, 'multi.fnxm'), 'w').write(esporta.testo(p))
    indice = {fc: i for i, fc in enumerate(p.core)}
    attesi = sorted(f'{q}_{i}' for i in range(n) for q, _ in multi.INGRESSI)
    if sorted(p.ingressi) != attesi:
        raise SystemExit(f'ingressi diversi da quelli attesi: {sorted(p.ingressi)}')

    def posti(lista):
        return ', '.join(f'{{{indice[(f, c)]}, {r}}}' for f, c, r in lista)

    righe = [f'// generato da prepara_multi.py: {n} copie, k = {info["k"]}, VCPL {info["vcpl"]}, core {len(p.core)}',
             f'#define N_COPIE {n}', 'struct Posto { int core, r; };',
             'struct Lista { const Posto *p; int n; };']
    copie = []
    for i in range(n):
        ing, usc = [], []
        for q, w in multi.INGRESSI:
            d = p.ingressi[f'{q}_{i}']
            if d['w'] != w:
                raise SystemExit(f'{q}_{i}: {d["w"]} bit, attesi {w}')
            for j, lista in enumerate(d['parole']):
                righe.append(f'static const Posto IN{i}_{q}_{j}[] = {{{posti(lista)}}};')
                ing.append(f'{{IN{i}_{q}_{j}, {len(lista)}}}')
        for q, w in multi.USCITE:
            nome = f'c{i}/{q}'
            if nome not in p.registri:
                raise SystemExit(f'{nome}: non è un registro con quel nome nel programma')
            d = p.registri[nome]
            if d['w'] != w:
                raise SystemExit(f'{nome}: {d["w"]} bit, attesi {w}')
            righe.append(f'static const Posto OUT{i}_{q}[] = {{{posti(d["padrone"])}}};')
            usc.append(f'{{OUT{i}_{q}, {len(d["padrone"])}}}')
        copie.append('  {{' + ', '.join(ing) + '}, {' + ', '.join(usc) + '}}')
    # per copia: ingressi resetn, mem_ready, mem_rdata parola 0, mem_rdata parola 1; uscite nell'ordine di multi.USCITE
    righe += ['struct Copia { Lista in[4]; Lista out[6]; };', 'static const Copia COPIE[N_COPIE] = {',
              ',\n'.join(copie), '};']
    open(os.path.join(lav, 'mappa_multi.h'), 'w').write('\n'.join(righe) + '\n')
    print(f'{n} copie: k = {info["k"]}, VCPL {info["vcpl"]}, core {len(p.core)}, {time.time() - t0:.0f} s; in {lav}')


if __name__ == '__main__':
    main()
