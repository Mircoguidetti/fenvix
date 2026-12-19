#!/usr/bin/env python3
"""Ricontrollo 19/12/2026: limite di un intervallo al 95% a due code (Clopper-Pearson: 2,5% per coda) per i campioni del ricontrollo.
Caso k = n: limite basso = 0,025^(1/n). Il campione D1 non dà un limite: 10 delle 11 aziende cercate sono
"nessun dato", non "Verilator no" (revisioni del giro 2).
Uso: python3 -I ricontrollo/intervalli.py   (secondo modo: la riga awk in fondo a questo file, nel commento)"""
print(f'C1 confermate 12 su 12: quota vera almeno {100 * 0.025 ** (1 / 12):.1f}%')
# awk 'BEGIN{printf "%.1f\n", 100*exp(log(0.025)/12)}'
