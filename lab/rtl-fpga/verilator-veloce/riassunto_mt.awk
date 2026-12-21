# Secondo modo di riassunto_mt.py: migliore dei thread e noi/Verilator, scritto da capo.
BEGIN { noi["grande"] = 171000; noi["64"] = 73000 }
/^# multithread / { c = $3; sub(":", "", c) }
/^thread / && /uguale/ {
  for (i = 1; i <= NF; i++) if ($i == "cicli/s") v = $(i - 1) + 0
  if (v > best[c]) { best[c] = v; quale[c] = $2 " " ($3 == "fisso:" ? "fisso" : "") }
}
END { for (c in best) printf "%s migliore %d cicli/s (%s) noi/Verilator (t_x 2 us) %.3g\n", c, best[c], quale[c], noi[c] / best[c] }
