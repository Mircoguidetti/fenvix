"""Registri cambiati per blocco di 1000 cicli su Rocket (per vedere quando il programma finisce e il core va in wfi).
Uso: python -I attivita_rocket.py FIR ANNO"""
import sys, os, argparse
F1="/home/claude/agenti/lab/rtl-fpga/fase1"
for d in ("", "fnxir", "banco", "rocket"): sys.path.insert(0, os.path.join(F1, d))
from prova_divisore import circuito
import interprete
a = argparse.Namespace(circuito="rocket", fir=sys.argv[1], anno=sys.argv[2], cicli=12000, lavoro="/tmp/att", reset=20)
os.makedirs(a.lavoro, exist_ok=True)
f, nb = circuito(a)
banco = nb(); ref = interprete.Interprete(f, "generato")
blocchi = []; cont = 0
for c in range(12000):
    ref.imposta(banco.ingressi(c)); u = ref.valuta(); banco.osserva(c, u)
    _u, pr, _s = ref._ultimo
    cont += sum(1 for n, i in enumerate(f.regs) if pr[n] != ref.R[i])
    ref.fronte()
    if c % 1000 == 999: blocchi.append(cont); cont = 0
print("registri cambiati per blocco di 1000 cicli:", blocchi)
