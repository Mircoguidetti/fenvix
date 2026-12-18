#!/usr/bin/env python3
"""Somma dei giorni di lavoro delle aggiunte del controllo (righe con id che inizia per N), caso alto e basso.
Cosa si conta: giorni del piano (stessa unita di lavori.csv), STIMATI. Secondo modo: somma.awk."""
import csv, os
q = os.path.dirname(os.path.abspath(__file__))
def somma(f):
    return sum(float(r["giorni"]) for r in csv.DictReader(open(f)) if r["id"].startswith("N"))
print(f"aggiunte_g_basso,{somma(os.path.join(q,'minimo','lavori.csv')):.1f}")
print(f"aggiunte_g_alto,{somma(os.path.join(q,'lavori.csv')):.1f}")
