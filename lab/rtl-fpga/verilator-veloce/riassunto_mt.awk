# Secondo modo di riassunto_mt.py: migliore dei thread e noi/Verilator, scritto da capo.
BEGIN { noi["grande"] = 171000; noi["64"] = 73000 }
function chip(k,   a) { split(k, a, " "); return a[2] }
FNR == 1 { f = FILENAME }   # un file = una macchina, come riassunto_mt.py
/^# multithread / { c = f " " $3; sub(":$", "", c) }
/^thread / && /uguale/ {
  for (i = 1; i <= NF; i++) if ($i == "cicli/s") v = $(i - 1) + 0
  if (v > best[c]) { best[c] = v; q = $2 " " $3; sub(/:.*/, "", q); quale[c] = q }
}
END { for (c in best) printf "%s migliore %d cicli/s (%s) noi/Verilator (t_x 2 us) %.3g\n", c, best[c], quale[c], noi[chip(c)] / best[c] }
