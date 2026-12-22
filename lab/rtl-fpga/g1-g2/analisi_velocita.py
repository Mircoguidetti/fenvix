"""G1: analisi di velocita.csv (misura_velocita.sh): differenza generato - mano per ripetizione (le due corse della
stessa ripetizione sono una accanto all'altra, quindi la deriva della macchina pesa poco). Due modi: media delle
differenze (= differenza delle medie) e mediana delle differenze, con il minimo e il massimo.
Uso: python3 -I analisi_velocita.py velocita.csv"""
import csv
import statistics
import sys

righe = list(csv.DictReader(open(sys.argv[1])))
if any(r['esito'] != 'OK' for r in righe):
    raise SystemExit('ci sono corse non OK')
t = {(r['variante'], r['ripetizione']): float(r['us_per_ciclo']) for r in righe}
rip = sorted({r['ripetizione'] for r in righe}, key=int)
d = [t[('generato', k)] - t[('mano', k)] for k in rip]
m = {v: statistics.mean(t[(v, k)] for k in rip) for v in ('mano', 'generato')}
print(f'{len(rip)} ripetizioni; media mano {m["mano"]:.2f} us/ciclo, generato {m["generato"]:.2f}')
print(f'generato - mano per ripetizione: media {statistics.mean(d):+.2f} us ({statistics.mean(d) / m["mano"]:+.1%}), '
      f'mediana {statistics.median(d):+.2f} us, min {min(d):+.2f}, max {max(d):+.2f}')
print(f'deriva della macchina: prima ripetizione {t[("mano", rip[0])]:.2f} us (mano), ultima {t[("mano", rip[-1])]:.2f} us')
