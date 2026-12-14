# V3 - stesso calcolo rifatto in modo indipendente con awk (righe di input = casi).
# Input: tipo;a;b;c   Output: risparmio e fee al 30%.
BEGIN { FS=";"; fee=0.30 }
$1=="PAY"   { r=$2+$3; printf "C pay: max evitabile %d EUR, fee %.0f\n", r, r*fee }
$1=="PAYMIN"{ printf "C pay: min evitabile %d EUR, fee %.0f\n", $2, $2*fee }
$1=="EUDR"  { m=$2*$3*$4; printf "B EUDR %s DDS x %s h x %s EUR = %.0f, fee %.0f\n", $2,$3,$4,m,m*fee }
$1=="CONAI" { p=$2*$3; r=p*$4; printf "D CONAI %s t x %s EUR/t, export %s: recup %.0f, fee %.0f\n", $2,$3,$4,r,r*fee }
