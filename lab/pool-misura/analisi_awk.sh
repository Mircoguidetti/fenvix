#!/bin/sh
# Esegue analisi.awk sui CSV grezzi in ordine fisso (prima A, poi B).
export LC_ALL=C
cd "$(dirname "$0")"
awk -f analisi.awk $(ls risultati/A/fault_*.csv 2>/dev/null | sort) $(ls risultati/giro[234]/B_*/livelli.csv 2>/dev/null | sort)
