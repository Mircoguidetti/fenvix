# Made by small-cl/aws/make_commands.py from core-v4-shell/aws/tetto.sh: not to be changed by hand.
# Sintesi di prova del core v4: l'unico posto dei tempi della corsa su m7i.4xlarge (minuti). Lo leggono lancia.sh, raccogli.sh,
# costo.py, costo.awk e sulla_macchina.sh (che lo scarica al commit, controllato con sha256). Formato fisso: NOME=numero, una riga ciascuno.
# Piano: docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §5. Rispetto a P10: niente simulazione (180 min), 60 min di rapporti invece di 35.
TETTO_MIN=1100
AVVIO_MIN=15
PRESTO_MIN=330
TIPICO_MIN=540
LIMITE_MIN=1055
FILE_MAX_MIN=5
KIT_MAX_MIN=30
CL_MAX_MIN=2
BUILD_MAX_MIN=960
RAPPORTI_MAX_MIN=60
AFI_MIN=60
