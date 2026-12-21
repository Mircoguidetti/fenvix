"""G0: PicoRV32 nel motore, usato da fuori (nessun file del motore o del compilatore cambiato).

Fa: firmware della fase 1 (anche in esadecimale per il $readmemh del banco UVM), picorv32.v -> FNX-IR -> programma
del motore (stessa strada di fase2/modello/prova_pico_cpp.py con F = 1) -> file `.fnxm` (fase2/modello/esporta.py),
e la mappa delle porte per il guscio a mano (`mappa_pico.h`).

Mappa: per ogni ingresso i posti (core, registro) di ogni parola da 16 bit, come veloce.Macchina.scrivi_ingressi;
per ogni uscita del banco i posti padrone del registro con lo stesso nome (in PicoRV32 mem_valid, mem_instr,
mem_addr, mem_wdata, mem_wstrb e trap sono `output reg`): dopo il Vcycle il padrone ha il valore DOPO il fronte,
che è quello che il chip mostra sulla porta dopo il fronte. Vale solo per uscite che sono registri (scorciatoia di
G0; il caso generale è G3 del piano).

Uso: venv/bin/python -I prepara_pico.py CARTELLA_LAVORO
"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..', '..')
sys.path[:0] = [os.path.join(RTL, 'fase2', d) for d in ('modello', 'compilatore', 'motore')] + \
               [os.path.join(RTL, 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import converti  # noqa: E402
import esporta  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402

STRUMENTI = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
PICO = os.path.join(STRUMENTI, 'src-picorv32', 'picorv32.v')
INGRESSI = ['resetn', 'mem_ready', 'mem_rdata', 'pcpi_wr', 'pcpi_rd', 'pcpi_wait', 'pcpi_ready', 'irq']
USCITE = ['mem_valid', 'mem_instr', 'mem_addr', 'mem_wdata', 'mem_wstrb', 'trap']


def mappa(fnx_testo_verilog, lav, nome, ingressi, uscite, file_h):
    """FNX-IR -> programma del motore -> `nome.fnxm` e la mappa delle porte `file_h` (vedi sopra)."""
    testo, _info = fnx_testo_verilog
    fnx, _r = converti.converti_testo(testo, 'verilog')
    open(os.path.join(lav, f'{nome}.fnx'), 'w').write(fnx.testo())
    tab = ISA.leggi_tabella()
    doc, prog, info = compila.compila(compila_fpga.prepara(fnx), k=None, L=14, tab=tab)
    base = os.path.join(lav, f'chip-{nome}')
    modello_rif.scrivi_file(base, doc, prog, tab)
    p = modello_rif.Programma.da_file(base, tab)
    open(os.path.join(lav, f'{nome}.fnxm'), 'w').write(esporta.testo(p))
    indice = {fc: i for i, fc in enumerate(p.core)}
    righe = [f'// generato da prepara_pico.py: k = {info["k"]}, VCPL {info["vcpl"]}, core {len(p.core)}',
             'struct Posto { int core, r; };']
    if sorted(p.ingressi) != sorted(ingressi):
        raise SystemExit(f'ingressi diversi da quelli attesi: {sorted(p.ingressi)}')
    for n in ingressi:
        d = p.ingressi[n]
        for j, posti in enumerate(d['parole']):
            xs = ', '.join(f'{{{indice[(f, c)]}, {r}}}' for f, c, r in posti)
            righe.append(f'static const Posto IN_{n}_{j}[] = {{{xs}}};')
        righe.append(f'// {n}: {d["w"]} bit, {len(d["parole"])} parole')
    for n in uscite:
        if n not in p.registri:
            raise SystemExit(f'{n}: non è un registro con quel nome nel programma')
        d = p.registri[n]
        xs = ', '.join(f'{{{indice[(f, c)]}, {r}}}' for f, c, r in d['padrone'])
        righe.append(f'static const Posto OUT_{n}[] = {{{xs}}};  // {d["w"]} bit')
    open(os.path.join(lav, file_h), 'w').write('\n'.join(righe) + '\n')
    return info, p


def main():
    lav = sys.argv[1]
    os.makedirs(lav, exist_ok=True)
    subprocess.run(['bash', os.path.join(RTL, 'fase1', 'banco', 'firmware', 'compila.sh'), os.path.join(lav, 'fw')],
                   check=True, capture_output=True)
    fw = open(os.path.join(lav, 'fw', 'firmware.bin'), 'rb').read()
    fw += b'\0' * (-len(fw) % 4)
    with open(os.path.join(lav, 'firmware.hex'), 'w') as f:
        for i in range(0, len(fw), 4):
            f.write(f'{int.from_bytes(fw[i:i + 4], "little"):08x}\n')
    info, p = mappa(converti.mlir_da_verilog([PICO], 'picorv32'), lav, 'pico', INGRESSI, USCITE, 'mappa_pico.h')
    print(f'k = {info["k"]}, VCPL {info["vcpl"]}, core {len(p.core)}, firmware {len(fw)} byte; scritti in {lav}')


if __name__ == '__main__':
    main()
