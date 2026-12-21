#!/bin/bash
# Prove G1-G4 della fase 3a (PIANO-3a.md §3) sulla piattaforma finta: misura.c contro cl_tst.sv di AWS non modificato.
# Uso: bash banco/prove.sh   Scrive la taratura in risultati/taratura.txt e il riassunto in risultati/prove.txt.
# Esce con 1 alla prima prova che non passa.
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
RIS=$QUI/../risultati; mkdir -p "$RIS"
P=$(bash "$QUI/costruisci.sh" /tmp/fnx-3a-prove) || { echo "costruzione fallita"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export FNX_GIRI_BARRIERA=2000
passate=0
ok()   { echo "PASSA: $1"; echo "PASSA: $1" >> "$T/log"; passate=$((passate+1)); }
male() { echo "NON PASSA: $1"; echo "--- uscita:"; tail -15 "$2"; exit 1; }
# campo di una riga FNX: campo FILE MISURA PUNTO CHIAVE
campo() { grep "^FNX|$2|$3|" "$1" | head -1 | tr '|' '\n' | sed -n "s/^$4=//p"; }
corri() { local out=$1; shift; env "$@" > "$out" 2>"$out.err"; echo $?; }

# G1+G2: tutte le misure, nessun errore
rc=$(corri "$T/base" "$P" --campioni 20)
[ "$rc" = 0 ] && grep -q "FNX|FINE_MISURA|errori=0" "$T/base" && [ "$(grep -c '^FNX|M[1-8]|' "$T/base")" -ge 27 ] \
  && ok "M1-M8 girano sulla finta senza errori ($(grep -c '^FNX|' "$T/base") righe)" || male "M1-M8 sulla finta" "$T/base"
[ "$(grep -c '^FNX|' "$T/base")" -le 40 ] && ok "uscita di misura in al più 40 righe" || male "più di 40 righe" "$T/base"

# G3: taratura. M1 = a(n) + LR; M2 - M1 = LW + b(n), uguali per ogni latenza
: > "$T/tar"
for LR in 1 200 1000; do
  rc=$(corri "$T/lr$LR" FNX_LR=$LR FNX_LW=200 "$P" --campioni 3 --solo M1); [ "$rc" = 0 ] || male "taratura LR=$LR" "$T/lr$LR"
done
for LW in 1 200 1000; do
  rc=$(corri "$T/lw$LW" FNX_LR=200 FNX_LW=$LW "$P" --campioni 3 --solo M1,M2); [ "$rc" = 0 ] || male "taratura LW=$LW" "$T/lw$LW"
done
{
  echo "# Taratura del generatore PCIM di AWS (cl_tst.sv c0671419) in Verilator 5.054, memoria host finta (banco/prove.sh)"
  echo "# M1 = a(n) + LR; M2 - M1 = LW + b(n); n = beat da 64 B; cicli di 4 ns. MISURATO sul modello, non sulla F2."
  echo "# Non contiene il registro AXI fra generatore e shell (axi_register_slice di cl_pcim_mstr.sv, IP Xilinx non disponibile)."
  echo "beat a(n) b(n)"
} > "$RIS/taratura.txt"
for n in 1 2 4 8 16 32 64; do
  a0=$(( $(campo "$T/lr1" M1 beat=$n p50) - 1 )); a2=$(( $(campo "$T/lr200" M1 beat=$n p50) - 200 )); a1=$(( $(campo "$T/lr1000" M1 beat=$n p50) - 1000 ))
  [ "$a0" = "$a2" ] && [ "$a2" = "$a1" ] || male "M1 beat=$n: a(n) cambia con LR ($a0 $a2 $a1)" "$T/lr1"
  b=""; for LW in 1 200 1000; do
    x=$(( $(campo "$T/lw$LW" M2 beat=$n p50) - $(campo "$T/lw$LW" M1 beat=$n p50) - LW ))
    [ -z "$b" ] && b=$x; [ "$b" = "$x" ] || male "M2 beat=$n: b(n) cambia con LW ($b $x)" "$T/lw$LW"
  done
  echo "$n $a0 $b" >> "$RIS/taratura.txt"
done
ok "taratura: a(n) e b(n) uguali per LR e LW = 1, 200, 1000 ($(awk 'NR>4{printf "%s:%s/%s ", $1,$2,$3}' "$RIS/taratura.txt"))"

# G4: guasti. Ognuno deve dare ERRORE (o AVVISO dove la misura si salta), mai un numero
prova_guasto() { # nome testo-atteso uscita-attesa env... -- argomenti
  local nome=$1 atteso=$2 rca=$3; shift 3
  local e=(); while [ "$1" != "--" ]; do e+=("$1"); shift; done; shift
  rc=$(corri "$T/g" "${e[@]}" "$P" "$@")
  [ "$rc" = "$rca" ] && grep -q "$atteso" "$T/g" && ok "guasto $nome: \"$atteso\"" || male "guasto $nome" "$T/g"
}
prova_guasto "bit cambiato in lettura"   "confronto dei dati fallito" 1 FNX_GUASTO=bit -- --campioni 5 --solo M1
prova_guasto "bus master spento"         "risposte con errore" 1 FNX_GUASTO=slverr -- --campioni 5 --solo M1
prova_guasto "scritture perse"           "FNX|ERRORE|" 1 FNX_GUASTO=perdi -- --campioni 5 --solo M2
prova_guasto "indirizzo fisico 0"        "indirizzo fisico del buffer non valido" 1 FNX_PA=0 -- --campioni 5
prova_guasto "memoria muta"              "tempo massimo" 1 FNX_GUASTO=muta -- --campioni 2 --solo M1
prova_guasto "giri fuori dal buffer"     "indirizzo fuori dal buffer" 1 FNX_GIRI_BANDA=1000 -- --solo M3
prova_guasto "HBM non pronta"            "M6: HBM non pronta" 0 FNX_GUASTO=hbm -- --campioni 5 --solo M6
prova_guasto "driver XDMA assente"       "driver XDMA assente" 0 FNX_SENZA_DMA=1 -- --solo M7
prova_guasto "HBM non pronta per M7"     "M7: HBM non pronta" 0 FNX_GUASTO=hbm -- --solo M7
prova_guasto "istruzione non riscritta"  "FNX|ERRORE|" 1 FNX_TOGLI=istruzione -- --campioni 10 --solo M2
# indirizzo fisico sbagliato ma non 0 (2 MiB più in là): la prova nel riscaldamento ferma tutte le misure PCIM
rc=$(corri "$T/pa" FNX_PA_SPOSTA=0x200000 "$P" --campioni 5 --solo M5,M1,M2,M3,M4,M6)
[ "$rc" = 1 ] && grep -q "misure PCIM (M1-M5) non fatte" "$T/pa" && ! grep -q "^FNX|M[1-5]|" "$T/pa" && grep -q "^FNX|M6|" "$T/pa" \
  && ok "guasto indirizzo fisico sbagliato (non 0): nessun numero di M1-M5, M6 sì" || male "indirizzo fisico sbagliato" "$T/pa"
# piano C1 (cl_sde): generatore a 0x1100, acceso con OCL 0x2000 bit 3 (cl_sde.sv r. 955, 1089-1113)
rc=$(corri "$T/sde" FNX_FINTA_SDE=1 "$P" --base 0x1100 --ocl 0x2000=0x8 --campioni 5 --solo M5,M1,M2,M3,M4)
[ "$rc" = 0 ] && grep -q "FNX|OCL|0x2000=0x8|riletto=0x8" "$T/sde" && grep -q "^FNX|M1|beat=64|" "$T/sde" && grep -q "^FNX|M4|" "$T/sde" \
  && ok "piano C1: con base 0x1100 e 0x2000 = 0x8 le misure girano" || male "piano C1" "$T/sde"
rc=$(corri "$T/sde0" FNX_FINTA_SDE=1 "$P" --base 0x1100 --campioni 2 --solo M1)
[ "$rc" = 1 ] && grep -q "misure PCIM (M1-M5) non fatte" "$T/sde0" && ok "piano C1 senza 0x2000 = 0x8: errore, nessun numero" || male "piano C1 senza accensione" "$T/sde0"
# senza guasti, i controlli non devono dare falsi errori anche con conferme lente
rc=$(corri "$T/lento" FNX_LR=200 FNX_LW=600 "$P" --campioni 20 --solo M4,M3,M2,M1)
[ "$rc" = 0 ] && ok "conferme più lente delle letture (LW 600, LR 200), dopo M4 e M3: nessun errore" || male "conferme lente" "$T/lento"
m2=$(campo "$T/lento" M2 beat=1 min)
[ "$m2" -ge 800 ] && ok "lettura in anticipo impedita: M2 beat=1 minimo $m2 cicli >= LW + LR = 800" || male "M2 minimo $m2 < 800" "$T/lento"
# senza le regole (a) e (b) la lettura parte prima della sua scrittura: o errore, o numero troppo basso
rc=$(corri "$T/senza" FNX_LR=200 FNX_LW=600 FNX_TOGLI=pulizia,conferme "$P" --campioni 20 --solo M4,M2)
m2s=$(campo "$T/senza" M2 beat=1 min); m2s=${m2s:-0}
{ grep -q "FNX|ERRORE|" "$T/senza" || [ "$m2s" -lt 800 ]; } \
  && ok "senza pulizia e attesa delle conferme il guasto si vede (errore o M2 minimo ${m2s} < 800): le regole servono" \
  || male "senza le regole M2 sembra giusto: la prova non prova niente" "$T/senza"
# 0x14 abbassato senza 0x0c = 2: in volo=1 dopo in volo=32 va più veloce del primo in volo=1
rc=$(corri "$T/azz" FNX_TOGLI=azzera FNX_GIRI_BANDA=500 "$P" --solo M3)   # 500 non è multiplo di 32: il contatore dei posti non torna a 0 da solo
c1=$(grep '^FNX|M3|in_volo=1|indirizzo=fisso' "$T/azz" | tr '|' '\n' | sed -n 's/^cicli=//p')
c2=$(grep '^FNX|M3|in_volo=1|indirizzo=cresce' "$T/azz" | tr '|' '\n' | sed -n 's/^cicli=//p')
[ -n "$c1" ] && [ -n "$c2" ] && [ "$c2" -lt "$c1" ] && ok "senza 0x0c = 2, in volo=1 dopo 32 viene falso ($c2 contro $c1 cicli): la regola serve" || male "0x0c" "$T/azz"
rc=$(corri "$T/con" FNX_GIRI_BANDA=500 "$P" --solo M3)
c1=$(grep '^FNX|M3|in_volo=1|indirizzo=fisso' "$T/con" | tr '|' '\n' | sed -n 's/^cicli=//p')
c2=$(grep '^FNX|M3|in_volo=1|indirizzo=cresce' "$T/con" | tr '|' '\n' | sed -n 's/^cicli=//p')
[ "$c1" = "$c2" ] && ok "con 0x0c = 2, in volo=1 uguale prima e dopo 32 ($c1 cicli)" || male "0x0c con regola ($c1 $c2)" "$T/con"

# senza la lettura da buttare quando cambiano le letture in volo, la prima lettura dopo ne ha due in volo
rc=$(corri "$T/but" FNX_TOGLI=buttare FNX_GIRI_BANDA=500 "$P" --solo M3)
c1=$(grep '^FNX|M3|in_volo=1|indirizzo=fisso' "$T/but" | tr '|' '\n' | sed -n 's/^cicli=//p')
c2=$(grep '^FNX|M3|in_volo=1|indirizzo=cresce' "$T/but" | tr '|' '\n' | sed -n 's/^cicli=//p')
[ -n "$c1" ] && [ -n "$c2" ] && [ "$c2" -lt "$c1" ] && ok "senza la lettura da buttare, in volo=1 dopo 32 viene falso ($c2 contro $c1 cicli): la regola serve" || male "lettura da buttare ($c1 $c2)" "$T/but"

# indirizzi delle bande: "fisso" sempre la base, "cresce" 512 pagine diverse, tutte nel buffer
FNX_TRACCIA=1 "$P" --solo M3 > "$T/tr" 2> "$T/tr.err"
PA=$((0x400000000)); FINE=$((PA + 2*1024*1024))
python3 - "$T/tr.err" $PA $FINE <<'EOF' && ok "indirizzi di M3: fisso = base, cresce = 512 pagine diverse, tutte nel buffer; letture in volo mai oltre quelle chieste" || male "indirizzi M3" "$T/tr.err"
import sys
righe = [l.split() for l in open(sys.argv[1]) if l.startswith("AR ") and l.split()[5] == "64"]   # solo le raffiche delle bande
pa, fine = int(sys.argv[2]), int(sys.argv[3])
ind = [int(x[3], 16) for x in righe]
assert len(ind) == 8 * 512, len(ind)                    # 4 in volo x 2 modi x 512 giri
assert all(pa <= i and i + 4096 <= fine for i in ind)
fisso, cresce = ind[:4 * 512], ind[4 * 512:]
assert set(fisso) == {pa}, set(fisso)
for k in range(4):
    g = cresce[k * 512:(k + 1) * 512]
    assert len(set(g)) == 512 and min(g) == pa and max(g) == pa + 511 * 4096
volo = [int(x[7]) for x in righe]                       # letture già in volo quando ne parte una
for k, lim in enumerate([1, 4, 16, 32] * 2):
    g = volo[k * 512:(k + 1) * 512]
    assert max(g) < lim, (k, lim, max(g))               # mai più delle letture in volo chieste
    assert lim == 1 or max(g) == lim - 1, (k, lim, max(g))   # e con più di 1 il generatore le usa tutte
EOF

echo "prove passate: $passate"
{ echo "# banco/prove.sh, $(date -u +%Y-%m-%dT%H:%MZ), Verilator 5.054, cl_tst.sv di AWS c0671419 non modificato"
  cat "$T/log"; echo "prove passate: $passate"; } > "$RIS/prove.txt"
