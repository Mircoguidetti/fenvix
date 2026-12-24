# Second way of choose.py: same questions, same answers, written from scratch (one pass over the candidates, no sorting library).
# Usage: awk -v question=QUESTION -f choose.awk results.txt
BEGIN { FS = "|"; article = 9.27; steady = 0.9 }
$1 == "RUN" { n++; st[n] = $2; key[n] = $3 " " $4 " " $5; build[n] = $3 " " $4; khz[n] = $6 + 0; if ($8 == "wrong") bad[$3 " " $4] = 1; if ($8 == "late") slow[$3 " " $4 " " $5] = 1; good[n] = ($8 == "ok") }
$1 == "PLAN" { np++; plan[np] = $2 " " $3 " " $4 }
# median, minimum, maximum of the runs of one key in one stage; returns how many they are
function look(stage, k,    i, j, m, x, v) {
  m = 0
  for (i = 1; i <= n; i++) if (st[i] == stage && key[i] == k && !(build[i] in bad) && good[i] && (late_too || !(k in slow))) {
    x = khz[i]; for (j = m; j >= 1 && v[j] > x; j--) v[j + 1] = v[j]; v[j + 1] = x; m++ }
  if (m) { med = (m % 2) ? v[(m + 1) / 2] : (v[m / 2] + v[m / 2 + 1]) / 2; low = v[1]; high = v[m] }
  return m }
# adds the keys of a stage with enough runs to the candidates, in order of appearance; only = "" or one configuration
function add(stage, least, only,    i, seen, c) {
  for (i = 1; i <= n; i++) if (st[i] == stage && !(key[i] in seen)) {
    seen[key[i]] = 1; split(key[i], c, " ")
    if ((only == "" || c[1] == only) && look(stage, key[i]) >= least) { q++; cand[q] = key[i]; val[q] = med; conf[q] = c[1]; used[q] = 0 } } }
function best(rule,    i, b) {   # rule: "" all, "np" without profiles, or one configuration
  b = 0
  for (i = 1; i <= q; i++) if (!used[i] && (rule == "" || conf[i] == rule || (rule == "np" && conf[i] !~ /-pgo$/)) && (!b || val[i] > val[b])) b = i
  return b }
function add_select(    s, b, k, v, c) {   # only the winner of the selection becomes a candidate
  s = q; add("select", 3, ""); if (q == s) add("scan", 1, "")
  if (q == s) return
  b = 0; for (k = s + 1; k <= q; k++) if (!b || val[k] > val[b]) b = k
  k = cand[b]; v = val[b]; c = conf[b]; q = s + 1; cand[q] = k; val[q] = v; conf[q] = c; used[q] = 0 }
function show(b) { return b ? sprintf("%s %.4f", cand[b], val[b]) : "" }
function note(x) { miss = miss (miss == "" ? "" : " ") x }
function dash(x) { gsub(" ", "-", x); return x }
END {
  q = 0
  if (question == "top4") { add("scan", 1, ""); for (t = 1; t <= 4; t++) { b = best(""); if (!b) break; used[b] = 1; print show(b); some = 1 }; if (!some) print ""; exit }
  if (question == "winner-select") { add_select(); print show(best("")); exit }
  if (question == "winner-clang") { add_select(); add("options", 3, "thread-pgo"); print show(best("")); exit }
  if (question == "winner-all") { add_select(); add("options", 3, ""); print show(best("")); exit }
  if (question == "report") {
    add("final", 5, ""); b = best("")
    if (b) {
      m = look("final", cand[b]); split(cand[b], p, " ")
      printf "NUMBER|%.4f kHz|%s|%s|%s|median of %d new runs|min %.4f|max %.4f\n", med, p[1], p[2], p[3], m, low, high
    } else print "NUMBER|none|the five final runs are not complete: this run gives no number"
    top = article
    # a speed already reached counts here even if a later run of the same thing did not end in time
    late_too = 1; q = 0; add("select", 3, ""); add("options", 3, ""); add("final", 5, ""); late_too = 0
    for (t = 1; t <= q; t++) if (val[t] > top) top = val[t]
    printf "REFERENCE|%.4f kHz|the highest of the medians of this run and %.2f|5.5x = %.2f kHz\n", top, article, 5.5 * top
    q = 0; add_select(); add("options", 3, "")
    b = best("np"); print "NO_PROFILES|" (b ? show(b) : "none"); b = best("paper"); print "PAPER|" (b ? show(b) : "none")
    for (i = 1; i <= n; i++) if (!(build[i] in bad) && good[i]) {
      if (!(key[i] in hi)) { nk++; kind[nk] = key[i]; hi[key[i]] = lo[key[i]] = khz[i] }
      if (khz[i] > hi[key[i]]) hi[key[i]] = khz[i]; if (khz[i] < lo[key[i]]) lo[key[i]] = khz[i] }
    apart = ""; for (t = 1; t <= nk; t++) if (lo[kind[t]] < steady * hi[kind[t]]) apart = apart (apart == "" ? "" : ", ") sprintf("%s %.4f-%.4f", dash(kind[t]), lo[kind[t]], hi[kind[t]])
    print apart == "" ? "UNSTEADY|nothing" : "UNSTEADY|the number may be too low|" apart
    split("paper guide-gcc thread-pgo full-pgo", o, " "); miss = ""
    for (t = 1; t <= 4; t++) if (!best(o[t])) note(o[t])
    c = 0; for (i = 1; i <= n; i++) if (st[i] == "control" && !(build[i] in bad) && !(key[i] in slow)) c = 1
    if (!c) note("control")
    for (t = 1; t <= np; t++) if (!look("scan", plan[t])) note(dash(plan[t]))
    q = 0; add("scan", 1, ""); for (t = 1; t <= 4; t++) { b = best(""); if (!b) break; used[b] = 1; if (look("select", cand[b]) < 3) note(dash(cand[b]) "(select)") }
    print miss == "" ? "MISSING|nothing" : "MISSING|the number is \"at least\"|" miss; exit }
  exit 1 }
