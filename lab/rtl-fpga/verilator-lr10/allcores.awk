# Second way of allcores.py: same lines, written from scratch. Usage: awk -v reference=KHZ -f allcores.awk allcores.txt
BEGIN { FS = "|"; top = reference + 0 }
$1 == "PLAN" { np++; plan[np] = $2 "-" $3 "-" $4 }
$1 == "PAIR" { n++; key[n] = $3 "-" $4 "-" $5; pair[n] = $2; prog[n] = $6; khz[n] = $7 + 0; if ($9 == "wrong") bad[key[n]] = 1; fine[n] = ($9 == "ok") }
function put(x,    j) { for (j = m; j >= 1 && v[j] > x; j--) v[j + 1] = v[j]; v[j + 1] = x; m++ }   # v[1..m] stays in order
function mid() { return (m % 2) ? v[(m + 1) / 2] : (v[m / 2] + v[m / 2 + 1]) / 2 }
function speed(k, x,    i) { m = 0; for (i = 1; i <= n; i++) if (key[i] == k && prog[i] == x && fine[i]) put(khz[i])
  if (m >= 3 && mid() > top) top = mid()
  return m ? sprintf("%.4f kHz", mid()) : "none" }
function lose(k) { miss = miss (miss == "" ? "" : " ") k }
END {
  if (!np) lose("everything")
  for (c = 1; c <= np; c++) {
    k = plan[c]
    if (k in bad) { print "CHECK|" k "|a run gave a wrong result: nothing of this build counts here, and if the number above is of this build it must be checked too"; lose(k); continue }
    one = speed(k, "A"); all = speed(k, "B"); print "SPEED|" k "|one core works " one "|all cores work " all
    m = 0; list = ""
    for (i = 1; i <= n; i++) if (key[i] == k && prog[i] == "A" && fine[i]) for (j = 1; j <= n; j++)
      if (key[j] == k && prog[j] == "B" && fine[j] && pair[j] == pair[i]) { r = khz[j] / khz[i]; list = list (list == "" ? "" : " ") sprintf("%.3f", r); put(r) }
    if (m) {
      far = mid() - 1; if (far < 0) far = -far
      if (m < 5) says = "NO ANSWER: " m " whole pairs of 5"
      else if (v[1] >= 0.97 && v[m] <= 1.03) says = "SAME"
      else if ((v[1] > 1 || v[m] < 1) && far > v[m] - v[1]) says = "CHANGES"
      else says = "NOT DECIDED: the runs are too far apart"
      printf "RATIO|%s|%s|median %+.1f%%|%s\n", k, list, 100 * (mid() - 1), says }
    if (m < 5) lose(k) }
  printf "REFERENCE|%.4f kHz|the highest of the reference above and of the medians of both programs here|5.5x = %.2f kHz\n", top, 5.5 * top
  print miss == "" ? "MISSING|nothing" : "MISSING|" miss }
