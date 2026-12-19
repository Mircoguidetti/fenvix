#!/usr/bin/env python3
"""Ricontrollo 19/12/2026: limiti al 95% (Clopper-Pearson, una coda al 2,5%) per i campioni del ricontrollo.
Caso k = n: limite basso = 0,025^(1/n); caso k = 0: limite alto = 1 - 0,025^(1/n).
Uso: python3 -I ricontrollo/intervalli.py   (secondo modo: la riga awk in fondo a questo file, nel commento)"""
print(f'C1 confermate 12 su 12: quota vera almeno {100 * 0.025 ** (1 / 12):.1f}%')
print(f'D1 cercate di nuovo 11 (campione-d1.csv), con Verilator 0: quota vera al massimo {100 * (1 - 0.025 ** (1 / 11)):.1f}%')
# awk 'BEGIN{printf "%.1f %.1f\n", 100*exp(log(0.025)/12), 100*(1-exp(log(0.025)/11))}'
