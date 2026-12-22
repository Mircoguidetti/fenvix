# Secondo modo di conta.py, scritto da capo. Uso: awk -f conta.awk FILE.fnx
function su(w) { return int((w + 15) / 16) }
$1 ~ /^%/ { o++; if ($3 == "const") k++; next }
$1 == "in" { i++; next }
$1 == "out" { u++; next }
$1 == "reg" { r++; b += $4; p += su($4); if ($4 < 16) s++; if ($4 == 1) z++; if (NF > 5) n++
  if (index($3, "tl2axi4/count")) c++
  if (match($3, /tile_prci_domain(_[0-9]+)?\//)) T[substr($3, RSTART, RLENGTH - 1)] = 1; next }
$1 == "mem" { m++; q = $5 * su($4); P += q; if ($5 < 64) { g++; G += q } if (q > M) { M = q; N = $3 } next }
END { for (t in T) nt++
  printf "operazioni %d (costanti %d); ingressi %d; uscite %d; core %d\n", o, k, i, u, nt
  printf "registri %d, bit %d, parole %d, stretti %d, da 1 bit %d, interni %d, contatori A2 %d\n", r, b, p, s, z, n, c
  printf "memorie %d, piccole %d, parole %d, parole piccole %d, più grande %s %d\n", m, g, P, G, N, M }
