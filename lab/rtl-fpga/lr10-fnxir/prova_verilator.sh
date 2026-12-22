#!/bin/bash
# lr10-fnxir: le corse di prova_verilator.py su una conversione (il 3x3): da spento, da zero e da uno stato a caso (5 semi),
# poi 8 guasti da uno stato a caso. Uso: prova_verilator.sh CARTELLA   (uscita salvata in risultati/prova-verilator-3x3.txt)
QUI=$(cd "$(dirname "$0")" && pwd); source /home/claude/strumenti/ambiente.sh
P="/usr/bin/python3 -I $QUI/prova_verilator.py $1"
$P --cicli 120; $P --da-zero --cicli 100
for s in 1 2 3 4 5; do $P --stato-a-caso --ogni 1 --reset 0 --cicli 60 --seme $s; done
$P --stato-a-caso --ogni 20 --reset 0 --cicli 100
for g in 100 777 5000 8805 12345 20000 30000 37303; do echo "guasto $g"; $P --stato-a-caso --ogni 1 --reset 0 --cicli 20 --guasto $g | cut -c1-260; done
