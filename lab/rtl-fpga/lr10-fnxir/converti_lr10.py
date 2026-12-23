"""lr10-fnxir: luce-giro4/rocket/converti_leggero.py usato da fuori, con UNA differenza nei passi di circt-opt.

converti_leggero.py aggiunge in fondo `--hw-convert-bitcasts --hw-aggregate-to-comb` per le tabelle costanti del Verilog
di firtool. Ma `--hw-aggregate-to-comb` scioglie anche gli array che sono STATO: una memoria con 2 o più letture (o 2
scritture) circt-verilog la lascia come registro-array (`seq.firreg : !hw.array<31xi64>`), che il convertitore v0 legge
come memoria; dopo quel passo diventa un registro solo da 1.984 bit con un mux gigante (MISURATO, prova_memorie.sh: 11
operazioni e 1 memoria senza il passo, 202 operazioni e 0 memorie con il passo). Qui si tiene solo il primo passo.

Seconda differenza, solo di esecuzione: tutto gira in un thread con la pila grande e il limite di ricorsione alto, con
python3.11. L'albero di Verilator del 10x10 è più profondo di 10.000 livelli e il lettore JSON di Python 3.13 ha un limite
fisso lì (RecursionError, MISURATO); in 3.11 il limite è quello di sys.setrecursionlimit.

Uso: FERMO=/tmp/fermo python3.11 -I converti_lr10.py verilog --top NOME file... -o uscita.fnx
"""
import os
import sys
import threading

FERMO = os.environ.get('FERMO', '/tmp/fermo')
ROCKET = os.path.join(FERMO, 'lab', 'rtl-fpga', 'luce-giro4', 'rocket')
sys.path.insert(0, ROCKET)
import converti_leggero  # noqa: E402

converti = converti_leggero.converti
assert converti.PASSI_CIRCT_OPT[-3:] == ['--hw-aggregate-to-comb', '--canonicalize', '--cse']
PASSI = os.environ.get('LR10_PASSI', '--canonicalize --cse').split()
converti.PASSI_CIRCT_OPT = converti.PASSI_CIRCT_OPT[:-3] + PASSI

if __name__ == '__main__':
    os.chdir(converti_leggero.FNXIR)
    esito = []
    sys.setrecursionlimit(2_000_000)
    threading.stack_size(1 << 30)
    t = threading.Thread(target=lambda: esito.append(converti.main(sys.argv[1:])))
    t.start()
    t.join()
    sys.exit(esito[0] if esito else 1)
