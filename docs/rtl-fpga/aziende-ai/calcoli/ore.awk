# Secondo modo per ore.py: somma delle ore minime e massime, uso: awk -f ore.awk ore.dati
{ a += $2; b += $3 } END { print "minimo", a, "massimo", b }
