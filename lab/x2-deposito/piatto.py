#!/usr/bin/env python3
"""Solo conversione formato (nessun calcolo): CSV Leeds -> 'sito;inizio_ore;fine_ore;kWh' per il controllo in awk."""
import csv, sys, datetime as dt
r = list(csv.reader(open(sys.argv[1], encoding='utf-8-sig')))
for x in r[1:]:
    try:
        a = dt.datetime.strptime(x[1] + ' ' + x[2], '%d/%m/%Y %H:%M:%S').replace(tzinfo=dt.timezone.utc)
        b = dt.datetime.strptime(x[3] + ' ' + x[4], '%d/%m/%Y %H:%M:%S').replace(tzinfo=dt.timezone.utc)
        print(f"{x[10].split(',')[0].strip()};{a.timestamp()/3600:.4f};{b.timestamp()/3600:.4f};{x[9]}")
    except (ValueError, IndexError):
        pass
