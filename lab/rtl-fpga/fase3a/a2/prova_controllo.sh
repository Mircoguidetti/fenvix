#!/bin/bash
# Prova di a2/controllo_verdetto.awk: sull'ingresso vero ridà risultati/a2-verdetto-controllo.txt; su 12 ingressi
# sbagliati si ferma con 2 senza stampare un verdetto; su 12 casi fatti apposta dà l'esito atteso, lo stesso di
# a2/verdetto.py, compresi 3 spareggi a parità esatta (a0 minimo di oggi (a) e (b) insieme; minimo di A2 uguale al
# massimo di oggi; massimo di A2 uguale al minimo di oggi). I mutanti dell'awk sono in a2/mutanti_controllo.sh.
QUI=$(cd "$(dirname "$0")" && pwd); I=$QUI/../risultati/a2-ingresso-verdetto.txt; T=$(mktemp -d); ok=1
awk -f $QUI/controllo_verdetto.awk $I | diff -q - $QUI/../risultati/a2-verdetto-controllo.txt > /dev/null || { echo "ERRATO: uscita diversa da quella salvata"; ok=0; }
sed 's/^A2 96 b s3/A2 96 b s4/' $I > $T/sconosciuto; head -22 $I > $T/manca
awk '!/^#/{$6=$6/1000;$7=$7/1000}1' $I > $T/micro; { cat $I; tail -1 $I; } > $T/doppia
sed 's/^oggi 80 a a0 6084/oggi 80 a a0 -5/' $I > $T/negativo
# riga doppia al posto di un'altra (22 righe in tutto), leggero > pesante, inf, nan, testo attaccato, riga vuota
grep -v '^A2 96 b s3' $I > $T/dop22; grep '^A2 96 b s2' $I >> $T/dop22
awk '$1 == "A2" && $2 == 80 && $4 == "a0" {t = $6; $6 = $7; $7 = t} 1' $I > $T/rovescio
sed 's/^\(oggi 80 a a0 6084\) [^ ]*/\1 inf/' $I > $T/inf; sed 's/^\(oggi 80 a a0 6084 [^ ]*\) [^ ]*/\1 nan/' $I > $T/nan
sed 's/^\(oggi 80 a a0 6084 [^ ]*\)/\1xyz/' $I > $T/testo; { cat $I; echo; } > $T/vuota
sed 's/^oggi 80 a a0 6084/oggi 80 a a0 0/' $I > $T/zero
for f in sconosciuto manca micro doppia negativo dop22 rovescio inf nan testo vuota zero; do
  cmp -s $I $T/$f && { echo "ERRATO: il caso $f non cambia l'ingresso"; ok=0; }
  awk -f $QUI/controllo_verdetto.awk $T/$f > $T/o.txt; [ $? = 2 ] || { echo "ERRATO: $f non si ferma con 2"; ok=0; }
  grep -q '^CONTROLLO' $T/o.txt && { echo "ERRATO: $f stampa un verdetto dopo il FERMO"; ok=0; }
done
# la regola su casi fatti apposta (dall'ingresso vero):
# (1) A2 uguale a oggi riga per riga (A2 (a) aX = oggi (a) aX; A2 (b) s1 = oggi a0, s2 = oggi s2, s3 = oggi s3) -> piano B
awk '!/^#/ && $1 == "oggi" {print; v = $5 " " $6 " " $7; if ($3 == "a") print "A2", $2, "a", $4, v
     if ($3 == "a" && $4 == "a0") print "A2", $2, "b", "s1", v; if ($3 == "b") print "A2", $2, "b", $4, v}' $I > $T/uguale
[ "$(grep -vc '^#' $T/uguale)" = 22 ] || { echo "ERRATO: il caso uguale non ha 22 righe"; ok=0; }
awk -f $QUI/controllo_verdetto.awk $T/uguale | grep -qx 'CONTROLLO: piano B' || { echo "ERRATO: A2 uguale a oggi non dà piano B"; ok=0; }
# (2) A2 meglio nel pesante ma peggio nel leggero -> piano B. Oggi: t_x 1000 e 20000 ns (pesante 0,63-0,78, leggero
# almeno 1,34); A2: t_x 15000 e 15000 ns (0,84-1,18 nei due casi): meglio nel pesante, peggio nel leggero, a ogni k
awk '!/^#/ && $1 == "oggi" {$6 = 1000; $7 = 20000} !/^#/ && $1 == "A2" {$6 = 15000; $7 = 15000} 1' $I > $T/leggero
awk -f $QUI/controllo_verdetto.awk $T/leggero | grep -c 'pesante .* meglio; leggero .* peggio' | grep -qx 4 || { echo "ERRATO: il caso leggero non è meglio/peggio nelle 4 righe"; ok=0; }
awk -f $QUI/controllo_verdetto.awk $T/leggero | grep -qx 'CONTROLLO: piano B' || { echo "ERRATO: leggero peggio non dà piano B"; ok=0; }
python3 -I $QUI/verdetto.py $T/leggero | grep -q 'VERDETTO: piano B' || { echo "ERRATO: verdetto.py non dà piano B sul caso leggero"; ok=0; }
python3 -I $QUI/verdetto.py $T/uguale | grep -q 'VERDETTO: piano B' || { echo "ERRATO: verdetto.py non dà piano B sul caso uguale"; ok=0; }
# (3)-(5) casi sintetici (t_x in ns; margine = 250 x (35,958 - t_x/1000) / VCPL), scritti da sintetici() qui sotto:
# (3) solo80: A2 passa a k 80 ma a k 96 è uguale a oggi -> piano B
# (4) leggugu: A2 (a) meglio nel pesante e uguale (non peggio) nel leggero, a ogni k -> A2 tiene
# (5) minmax: oggi (a) pesante 1,00-1,50, oggi (b) 1,10-1,20: la regola (minimo più alto) sceglie (b), e A2 (a)
#     1,30-1,40 è meglio di (b); scegliendo con il massimo si prenderebbe (a) e verrebbe uguale -> A2 tiene
python3 - "$T" <<'PY'
import sys
T = sys.argv[1]
C = 35.958
def v(m, tx):                       # VCPL che dà il margine m con t_x tx (ns)
    return round(250 * (C - tx / 1000) / m)
def scrivi(nome, righe):
    with open(f'{T}/{nome}', 'w') as f:
        f.write('# sintetico\n' + ''.join(' '.join(map(str, r)) + '\n' for r in righe))
def base(k, o, a2a, a2b, lo_o=10000, lo_a=10000):
    # o: margini (pesante) di oggi a0 a1 a2 s2 s3; a2a: A2 a0 a1 a2; a2b: A2 s1 s2 s3; t_x pesante 10000 ns
    lo = lo_o if isinstance(lo_o, tuple) else (lo_o,) * 5          # t_x leggero di oggi, riga per riga
    r = [('oggi', k, 'a', i, v(m, 10000), l, 10000) for i, m, l in zip(('a0', 'a1', 'a2'), o[:3], lo[:3])]
    r += [('oggi', k, 'b', i, v(m, 10000), l, 10000) for i, m, l in zip(('s2', 's3'), o[3:], lo[3:])]
    r += [('A2', k, 'a', i, v(m, 10000), lo_a, 10000) for i, m in zip(('a0', 'a1', 'a2'), a2a)]
    r += [('A2', k, 'b', i, v(m, 10000), lo_a, 10000) for i, m in zip(('s1', 's2', 's3'), a2b)]
    return r
o = (1.15, 1.10, 1.20, 1.12, 1.18)
scrivi('solo80', base(80, o, (1.4, 1.5, 1.45), (1.4, 1.5, 1.45)) + base(96, o, o[:3], (o[0],) + o[3:]))
scrivi('solo96', base(80, o, o[:3], (o[0],) + o[3:]) + base(96, o, (1.4, 1.5, 1.45), (1.4, 1.5, 1.45)))
# solob: A2 (a) uguale a oggi, A2 (b) meglio (1,40-1,50) -> A2 tiene (basta una divisione)
scrivi('solob', base(80, o, o[:3], (1.4, 1.5, 1.45)) + base(96, o, o[:3], (1.4, 1.5, 1.45)))
# sceltaleggero: pesante di oggi (a) 1,00-1,50, (b) 1,10-1,20: la regola (pesante) sceglie (b). Con t_x leggero
# 1000 ns nelle righe (a), il leggero di oggi (a) è 1,35-2,02 e quello di (b) 1,10-1,55: scegliendo con il leggero
# si prenderebbe (a), e A2 (a) (1,30-1,40, leggero = pesante) verrebbe uguale -> con la regola giusta A2 tiene
w = []
for k in (80, 96):
    w += base(k, (1.15, 1.00, 1.50, 1.10, 1.20), (1.30, 1.35, 1.40), (1.15, 1.10, 1.20),
              lo_o=(1000, 1000, 1000, 10000, 10000))
scrivi('sceltaleggero', w)
# a0leggero: a0 è il leggero più basso di oggi (b) (t_x leggero 1000 ns in s2 e s3, leggero di (b) 1,15-1,59; senza a0
# sarebbe 1,51-1,59). A2 (a) 1,30-1,40 (leggero = pesante) è meglio nel pesante e uguale nel leggero -> A2 tiene;
# togliendo a0 dal minimo leggero di (b) verrebbe peggio -> piano B
w = []
for k in (80, 96):
    w += base(k, (1.15, 1.00, 1.50, 1.12, 1.18), (1.30, 1.35, 1.40), (1.15, 1.12, 1.18),
              lo_o=(10000, 10000, 10000, 1000, 1000))
scrivi('a0leggero', w)
# Spareggi a parità esatta (stesse righe -> stessi margini al bit):
# pari_a0: a0 è il pesante più basso sia di oggi (a) (1,00 / 1,40 / 1,20) sia di oggi (b) (1,00 / 1,10 / 1,15): i
#   minimi sono uguali, vince il massimo più alto, quindi (a). A2 (a) e (b) 1,30-1,35 contro (a) (massimo 1,40):
#   uguale -> piano B. Togliendo a0 dal minimo di (b) si sceglierebbe (b) e A2 sarebbe meglio -> tiene
w = []
for k in (80, 96):
    w += base(k, (1.00, 1.40, 1.20, 1.10, 1.15), (1.30, 1.35, 1.32), (1.30, 1.35, 1.32))
scrivi('pari_a0', w)
# tocca: il minimo pesante di A2 (a) è la stessa riga del massimo di oggi (a0 = 1,20, VCPL e t_x uguali): "meglio"
#   vuole il minimo di A2 sopra il massimo di oggi, quindi è uguale; A2 (b) uguale a oggi -> piano B
# toccaleggero: tutte le righe con VCPL 5000; oggi t_x pesante 10000, A2 9000; t_x leggero 8000 in a0 e in tutte le
#   righe di A2, 5000 nelle altre di oggi. A2 pesante 1,35 contro oggi 1,30: meglio; leggero: il massimo di A2 (1,40)
#   è uguale al minimo di oggi (a0, 1,40): non è peggio -> A2 tiene
def riga(c, k, d, i, vcpl, lo, hi):
    return (c, k, d, i, vcpl, lo, hi)
w = []; z = []
for k in (80, 96):
    o = (1.20, 1.10, 1.15, 1.12, 1.18)
    w += base(k, o, (1.20, 1.40, 1.45), (1.20, 1.12, 1.18))
    for c, d, ids in (('oggi', 'a', ('a0', 'a1', 'a2')), ('oggi', 'b', ('s2', 's3')),
                      ('A2', 'a', ('a0', 'a1', 'a2')), ('A2', 'b', ('s1', 's2', 's3'))):
        for i in ids:
            if c == 'oggi':
                z.append(riga(c, k, d, i, 5000, 8000 if i == 'a0' else 5000, 10000))
            else:
                z.append(riga(c, k, d, i, 5000, 8000, 9000))
scrivi('tocca', w)
scrivi('toccaleggero', z)
# leggugu: oggi pesante 1,10-1,20 e t_x leggero 4808 ns, quindi leggero = pesante x 1,2 (1,32-1,44); A2 (a)
# pesante = leggero = 1,30-1,40: meglio nel pesante (contro 1,12-1,18 di oggi (b), quella scelta), uguale nel leggero
r = []
for k in (80, 96):
    r += base(k, (1.15, 1.10, 1.20, 1.12, 1.18), (1.30, 1.35, 1.40), (1.15, 1.12, 1.18), lo_o=4808, lo_a=10000)
scrivi('leggugu', r)
scrivi('minmax', base(80, (1.15, 1.00, 1.50, 1.10, 1.20), (1.30, 1.35, 1.40), (1.15, 1.10, 1.20))
       + base(96, (1.15, 1.00, 1.50, 1.10, 1.20), (1.30, 1.35, 1.40), (1.15, 1.10, 1.20)))
PY
for c in "solo80 piano B" "solo96 piano B" "solob A2 tiene" "leggugu A2 tiene" "minmax A2 tiene" "sceltaleggero A2 tiene" "a0leggero A2 tiene" "pari_a0 piano B" "tocca piano B" "toccaleggero A2 tiene"; do
  set -- $c; f=$1; shift; atteso="$*"
  awk -f $QUI/controllo_verdetto.awk $T/$f | grep -qx "CONTROLLO: $atteso" || { echo "ERRATO: $f non dà '$atteso' (awk)"; ok=0; }
  python3 -I $QUI/verdetto.py $T/$f | grep -q "VERDETTO: $atteso" || { echo "ERRATO: $f non dà '$atteso' (verdetto.py)"; ok=0; }
done
awk -f $QUI/controllo_verdetto.awk $T/leggugu | grep -c 'pesante .* meglio; leggero .* uguale' | grep -qx 2 || { echo "ERRATO: leggugu non è meglio/uguale per A2 (a)"; ok=0; }
awk -f $QUI/controllo_verdetto.awk $T/minmax | grep -c '^k [0-9]*: oggi (b)' | grep -qx 2 || { echo "ERRATO: minmax non sceglie oggi (b)"; ok=0; }
rm -rf $T
[ $ok = 1 ] && echo "PROVA CONTROLLO: OK" || { echo "PROVA CONTROLLO: FALLITA"; exit 1; }
