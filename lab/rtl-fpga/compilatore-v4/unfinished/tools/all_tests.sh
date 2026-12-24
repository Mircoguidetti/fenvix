# prove su 4 core: prima le corse a 4 processi in fila, le corte insieme
cd /home/claude/fenvix/lab/rtl-fpga/compilatore-v4; export PYTHONDONTWRITEBYTECODE=1
r() { f=$1; shift; /home/claude/strumenti/venv-v4/bin/python prove.py "$@" > risultati/prove-$f.txt 2>&1; echo "$f $? $(tail -1 risultati/prove-$f.txt)"; }
r mano mano & r comando comando & r divisione divisione --processi 2 & wait
r uguale uguale --quanti 1600 --processi 2 & r riparto riparto --quanti 1600 --processi 2 & wait
r caso caso --quanti 2400 --processi 4
r disco disco --quanti 2400 --processi 3 & r morti morti --chip $1 /tmp/lr/3x3/dt.fnx & wait
r guasti guasti
