#!/bin/bash
# Rifà la misura da capo (circa 6 ore su 4 core, 0 €, 15 GB). Uso: tutto.sh ROCKET.fnx OGGI.pkl CARTELLA_QUOTA CARTELLA_LAVORO
#   Non rifà le corse di messa a punto (risultati/divisioni/p*, q*; pg-a0), scartato/, il controllo di prepara_corta.py contro prepara.py (--uguale-a),
#   le 13 prove RTL sulle divisioni di confronto e conto.awk (comandi in testa ai file),
#   pesi.py anche su pg-a0 e c2-a0 (qui solo a0, quello che serve), le prove con un altro X (prova_x.sh) e limite.py su oggi-a2 e su x-a0.
#   OGGI.pkl: la divisione di oggi fra le 8 FPGA; CARTELLA_QUOTA: quella di quota-scambio/tutto.sh, con a0, a1, a2 (programmi e div-<p>.pkl) e lista.so
set -eo pipefail
QUI=$(dirname "$(readlink -f "$0")"); FNX=$(readlink -f "$1"); OGGI=$(readlink -f "$2"); Q=$(readlink -f "$3"); D=$(readlink -m "$4"); PYVENV=${PYVENV:-/home/claude/strumenti/venv/bin/python}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"                            # Verilator, per l'RTL
export PYVENV PYTHONPATH=$(ls -d "$(dirname "$PYVENV")"/../lib/python3*/site-packages) QUOTA_LISTA="$Q/lista.so" URGENTI_LIB="$D"
mkdir -p "$D"; cd "$QUI"
[ -s "$D/grafo.pkl" ] || python3 grafo.py "$FNX" "$D/grafo.pkl"
for s in 1 2 3; do [ -s "$D/c$s.pkl" ] || python3 dividi_urgenti.py "$D/grafo.pkl" "$OGGI" $s "$D/c$s.pkl" --cieca > "$D/c$s.log"; done
grep -qs "^giro 1," "$D/n1.log" || python3 dividi_urgenti.py "$D/grafo.pkl" "$OGGI" 1 "$D/n1.pkl" --giri 1 > "$D/n1.log"
mkdir -p "$D/a0"; ln -sf "$OGGI" "$D/a0/divisione.pkl"; ln -sf "$Q"/a0/fpga?.pkl "$D/a0/"
[ -s "$D/pesi.pkl" ] || python3 pesi.py "$FNX" "$D/grafo.pkl" "$D/pesi.pkl" "$D/a0" > "$D/pesi.log"
s(){ [ -s "$D/$1.pkl" ] || python3 sposta_urgenti.py "$D/grafo.pkl" "$D/pesi.pkl" "$2" $3 "$D/$1.pkl" --parti $4 > "$D/$1.log"; }
s ra "$OGGI" 1 3; s rb "$D/c2.pkl" 2 3; s rc "$D/c2.pkl" 3 4                          # rc è quella con meno lavoro urgente nella più carica
for k in 0 1 2; do                                                                  # oggi: programmi e seme 1 vengono da quota-scambio
    mkdir -p "$D/oggi-a$k"; ln -sf "$Q"/a$k/fpga?.pkl "$D/oggi-a$k/"; echo 'istruzioni per FPGA: da quota-scambio' > "$D/oggi-a$k/prepara.txt"
    for p in 0 1 2 3 4 5 6 7; do ln -sf "$Q/a$k/div-$p.pkl" "$D/oggi-a$k/s1-$p.pkl"; done
    ./catena.sh "$FNX" a$k "$OGGI" "$D/oggi-a$k"; ./periodi.sh "$D/oggi-a$k" 2666 1700
    for d in rc c2; do
        ./catena.sh "$FNX" a$k "$D/$d.pkl" "$D/$d-a$k"
        ./periodi.sh "$D/$d-a$k" $(python3 scambio_x.py "$D/$d-a$k/prepara.txt" | sed 's/.* X \([0-9]*\) .*/\1/')
    done
done
for d in c1 c3; do ./catena.sh "$FNX" a0 "$D/$d.pkl" "$D/$d-a0"; ./periodi.sh "$D/$d-a0" $(python3 scambio_x.py "$D/$d-a0/prepara.txt" | sed 's/.* X \([0-9]*\) .*/\1/'); done
# controlla.py esce con 1 sia per errori nei tempi sia se il calendario non sta nei limiti: si va avanti solo nel secondo caso (confronto.py lo scarta)
fuori_limiti(){ grep -q "NON STA" "$1" && ! grep -q "errori {" "$1" && grep -q "in ritardo 0," "$1"; }
controlla(){ python3 ../quota-scambio/controlla.py "$1" "$1/$2.pkl" > "$1/$2-controllo.txt" || fuori_limiti "$1/$2-controllo.txt"; }
prova_rtl(){ python3 ../quota-scambio/rtl_quota.py "$1/$2.pkl" "$3" > "$1/$2-rtl.txt" || grep -q "^RTL:" "$1/$2-rtl.txt"; }    # esce con 1 se lo scambio vero è più lungo: vale il suo numero
for c in "$D"/{oggi,rc,c2}-a[012] "$D"/{c1,c3}-a0; do
    case $c in */oggi-*) xr="2666 2032 1700 982";; *) xr=$(python3 scambio_x.py "$c/prepara.txt" | sed 's/.* X \([0-9]*\) RTL \([0-9]*\) .*/\1 \2/' | xargs);; esac
    set -- $xr
    for q in s1 s2 s3 meglio; do
        controlla "$c" "$q-X$1"; controlla "$c" "$q-X$3"
        case $c in */rc-*) prova_rtl "$c" "$q-X$1" "$2"; prova_rtl "$c" "$q-X$3" "$4";; esac
    done
done
for k in 0 1 2; do for s in 1 2; do python3 ../quota-scambio/limite.py "$D/rc-a$k" "$D/rc-a$k/s$s-%.pkl" 1746 2717 > "$D/rc-a$k/limite-s$s.txt"; done; done
python3 confronto.py "$D" oggi rc c2 c1 c3 | tee "$D/confronto.txt"
python3 prove.py "$D"
