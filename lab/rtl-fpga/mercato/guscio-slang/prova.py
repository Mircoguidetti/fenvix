"""Controlla che file SystemVerilog non usino funzioni di sistema sconosciute allo standard (per esempio `$c` di
Verilator). slang le segnala solo come AVVISO 'unknown-sys-name', non come errore: il programma conta quegli avvisi,
stampa tutte le diagnostiche senza tagli ed esce con 1 se almeno un file ne ha (o ha errori), con 2 se non riceve
file.
Uso: /home/claude/venv-slang/bin/python -I prova.py file.sv ...   (pyslang==9.1.0)"""
import sys, pyslang
if len(sys.argv) < 2:
    print('uso: prova.py file.sv ...  (nessun file da controllare: uscita 2)', file=sys.stderr)
    sys.exit(2)
esito = 0
for f in sys.argv[1:]:
    t = pyslang.SyntaxTree.fromFile(f)
    c = pyslang.Compilation(); c.addSyntaxTree(t)
    d = c.getAllDiagnostics()
    err = sum(1 for x in d if x.isError())
    testo = pyslang.DiagnosticEngine.reportAll(c.sourceManager, d)
    sconosciute = testo.count('[-Wunknown-sys-name]')
    stato = 'NON STANDARD' if err or sconosciute else 'ok'
    if stato != 'ok':
        esito = 1
    print(f'{f}: errori {err}, funzioni di sistema sconosciute {sconosciute} -> {stato}')
    print(testo.rstrip())
print(f'uscita {esito}')
sys.exit(esito)
