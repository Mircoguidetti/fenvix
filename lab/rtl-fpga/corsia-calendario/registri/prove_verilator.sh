#!/usr/bin/env bash
# Prove di corsia.v con Verilator: le forme sintetizzate (8 posti con 4, 2 e 32 copie, Lf 2 e 4; un gruppo da 4) e le
# prove dei guasti. Scrive risultati/prove-verilator.txt.
cd "$(dirname "$0")"
PY=/home/claude/strumenti/venv/bin/python
{ for c in "--ncop 4 --lf 2" "--ncop 2 --lf 2" "--ncop 32 --lf 2" "--ncop 4 --lf 4" "--ncop 4 --lf 2 --posti 4"; do
    echo "## prova_corsia.py $c --semi 20 --cicli 200"; $PY prova_corsia.py $c --semi 20 --cicli 200; echo "uscita $?"; done
  echo "## guasti_corsia.py"; $PY guasti_corsia.py; echo "uscita $?"; } > risultati/prove-verilator.txt 2>&1
