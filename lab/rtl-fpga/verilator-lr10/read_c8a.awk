# Second way of read_c8a.py, written apart: same lines. Usage: see compare_c8a.sh. Files: measurement, synthesis_speed.txt, limits.sh, prices.txt
function add(k, x,    j) { for (j = ++n[k]; j > 1 && v[k, j - 1] > x; j--) v[k, j] = v[k, j - 1]; v[k, j] = x }
function med(k) { return n[k] % 2 ? v[k, (n[k] + 1) / 2] : (v[k, n[k] / 2] + v[k, n[k] / 2 + 1]) / 2 }
function top(k) { return v[k, n[k]] }
function peak(s) { sub(/.*max=/, "", s); add("peak", s + 0) }
BEGIN { FS = "|" }
FILENAME ~ /aws-c8a/ && $2 == "RUN" && $9 == "ok" { all++; add($3 $4 $5 $6, $7); add("any", $7); peak($10); if ($3 == "scan") { add("t" $5, $7); if (!s[$5]++) list[++m] = $5 }
  if ($4 == "guide-gcc") add("same", $7) }
FILENAME ~ /aws-c8a/ && $2 == "ALLCORES" && $3 == "PAIR" && $11 == "ok" { all++; add("pair" $8, $9); add("any", $9); peak($12); if ($8 == "A") add("same", $9) }
FILENAME ~ /synthesis_speed/ && $1 == "speed" && $2 == 324 { e++; longer[e] = $3; road[e] = $4; cyc[e] = $5 + 0 }
/^[A-Za-z0-9_.]+=/ { split($0, q, "="); set[q[1]] = q[2] }
END {
  printf "runs|%d all right\n", all
  number = med("finalguide-gcc64auto"); ref = number; g = med("selectguide64auto"); o = med("optionsguide-gcc64auto")
  split("pairA pairB optionspaper64auto optionsguide-gcc64auto optionsthread-pgo64auto optionsfull-pgo64auto", k, " ")
  for (i = 1; i <= 6; i++) if (med(k[i]) > ref) ref = med(k[i])
  printf "number|%.4f|reference %.4f|5.5x = %.2f kHz\n", number, ref, 5.5 * ref
  printf "same build and program|%d runs|%.4f to %.4f|%.1f%% apart\n", n["same"], v["same", 1], top("same"), 100 * top("same") / v["same", 1] - 100
  printf "fastest single run of the whole measurement|%.4f\n", top("any")
  printf "fastest 50,000 cycles of the whole measurement|%.4f|%+.1f%% over the reference\n", top("peak"), 100 * top("peak") / ref - 100
  for (i = 3; i <= 6; i++) { c = k[i]; sub(/^options/, "", c); sub(/64auto$/, "", c); printf "option|%s|median %.4f|best %.4f|%+.1f%% over guide\n", c, med(k[i]), top(k[i]), 100 * med(k[i]) / g - 100 }
  for (i = 2; i <= m; i++) for (j = i; j > 1 && list[j - 1] + 0 > list[j] + 0; j--) { x = list[j]; list[j] = list[j - 1]; list[j - 1] = x }
  for (i = 1; i <= m; i++) printf "threads|%d|%.4f|%.3f a thread\n", list[i], top("t" list[i]), top("t" list[i]) / list[i]
  for (t = 24; t <= 32; t += 4) {
    printf "step from %d|%d threads here, one run, against the paper (another processor, version, options)|x%.3f\n", t, t, top("t" t) / 9.27
    printf "step from %d|from %d to 64 threads|x%.3f\nstep from %d|selection runs against the scan|x%.3f\n", t, t, top("t64") / top("t" t), t, g / top("t64")
    printf "step from %d|g++ instead of clang|x%.3f\nstep from %d|last runs against the option runs|x%.3f\n", t, o / g, t, ref / o }
  printf "step|all together|x%.3f\n", ref / 9.27
  printf "options|guide (clang) against paper (g++ -Os), 64 threads|x%.3f|guide-gcc against paper x%.3f\n", g / med(k[3]), o / med(k[3])
  printf "against the other processor of the paper, 32 threads|x%.2f\n", top("t32") / 6.27
  a[1] = ref; a[2] = med("optionspaper64auto"); a[3] = top("t32"); a[4] = top("t28"); split("reference/options of the paper, 64 threads/32 threads/28 threads", who, "/")
  for (i = 1; i <= 4; i++) printf "goal|%s|%.4f kHz|5.5x = %.1f kHz|cycles allowed at 250 MHz %.0f\n", who[i], a[i], 5.5 * a[i], 250000 / 5.5 / a[i]
  split("210 229.9 250", f, " ")
  for (i = 1; i <= e; i++) {
    for (j = 1; j <= 3; j++) { us = cyc[i] / f[j]; printf "engine|%s|%s|%.1f MHz|%.1f kHz", longer[i], road[i], f[j], 1000 / us; for (x = 1; x <= 4; x++) printf "|%.2fx", 1000 / a[x] / us; print "" }
    printf "clock|%s|%s|%d cycles|%.0f MHz for 5.5x\n", longer[i], road[i], cyc[i], cyc[i] / (1000 / (5.5 * ref)) }
  cents = set["c8a.16xlarge"] * 100 / 60 + set["DISK_GB"] * 8 / 43800 + .5 / 60      # dollar cents a minute
  printf "cost|at least|56.0 min|%.2f EUR with VAT\ncost|at most|87.4 min|%.2f EUR with VAT\n", 56 * cents * 1.22 / 108.55, 87.4 * cents * 1.22 / 108.55 }
