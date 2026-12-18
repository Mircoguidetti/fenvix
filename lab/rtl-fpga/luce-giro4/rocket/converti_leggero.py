"""Luce giro 4: `fase1/fnxir/converti.py` usato da fuori, con meno memoria. Nessun file della fase 1 cambia.

Il controllo Q2g di `converti.valori_iniziali_non_supportati` lancia circt-verilog con `--mlir-print-ir-before-all
--mlir-print-ir-module-scope` e tiene solo il PRIMO testo stampato (il pezzo fra il primo e il secondo
"// -----// IR Dump Before "). Su un Rocket intero quella stampa ripete l'intero chip prima di ogni passo e di ogni
modulo: il convertitore è arrivato a 13 GB ed è stato fermato (18/12/2026). Qui `_esegui` legge la stampa a pezzi e
ferma circt-verilog appena arriva il secondo segno: il pezzo che il controllo usa è lo stesso byte per byte; tutti gli
altri comandi passano invariati.

Seconda aggiunta: ai passi di circt-opt del convertitore (`converti.PASSI_CIRCT_OPT`) si aggiungono in fondo due passi
standard di CIRCT, `--hw-convert-bitcasts` e `--hw-aggregate-to-comb` (poi `--canonicalize --cse`): tolgono le tabelle
costanti indicizzate (`hw.bitcast` intero -> `hw.array` + `hw.array_get`) che il Verilog di firtool usa e che il
convertitore v0 non riconosce (S3). Sono passi di CIRCT così com'è: cambiano la forma, non la funzione.

Uso: python3 -I converti_leggero.py verilog --top NOME file... -o uscita.fnx  (stessi argomenti di converti.py)
"""
import os
import subprocess
import sys

FNXIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fase1', 'fnxir')
sys.path.insert(0, FNXIR)
import converti  # noqa: E402

SEGNO = "// -----// IR Dump Before "
_originale = converti._esegui


def _esegui(cmd, ingresso=None, con_stderr=False):
    if '--mlir-print-ir-before-all' not in cmd:
        return _originale(cmd, ingresso, con_stderr)
    assert ingresso is None and con_stderr
    env = dict(os.environ)
    lib = os.path.join(os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti"), "inst", "lib")
    env["LD_LIBRARY_PATH"] = lib + (":" + env["LD_LIBRARY_PATH"] if env.get("LD_LIBRARY_PATH") else "")
    p = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, env=env)
    buf = b''
    while True:
        pezzo = p.stderr.read(1 << 20)
        if not pezzo:
            break
        buf += pezzo
        primo = buf.find(SEGNO.encode())
        if primo >= 0 and buf.find(SEGNO.encode(), primo + 1) >= 0:
            p.kill()
            break
    p.wait()
    testo = buf.decode('utf-8', errors='strict')
    if testo.count(SEGNO) < 2 and p.returncode not in (0, None) and p.returncode > 0:
        raise converti.ErroreConversione(f"circt-verilog è fallito ({p.returncode}):\n{testo[-4000:]}")
    return '', testo


converti._esegui = _esegui
converti.PASSI_CIRCT_OPT = list(converti.PASSI_CIRCT_OPT) + [
    '--hw-convert-bitcasts', '--hw-aggregate-to-comb', '--canonicalize', '--cse']

if __name__ == '__main__':
    os.chdir(FNXIR)
    sys.exit(converti.main(sys.argv[1:]))
