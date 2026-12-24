# Second way of customer_cost.py: waiting counted minute by minute, speed found by scanning, bench in microseconds.
# awk -f customer_cost.awk customer_inputs.txt
/^[A-Z]/ { v[$1] = $2 }
function on(m,   t) { t = m % 10080; return t < 7200 && t % 1440 >= 540 && t % 1440 < 1020 }
function waited(s, len,   m, n) { for (m = s; m < s + int(len); m++) n += on(m); return (n + (len - int(len)) * on(s + int(len))) / 60 }
function cost(all, build, run, rate,   d, h, n, t) {
  for (d = 0; d < (all ? 5 : 1); d++) for (h = 9; h < (all ? 17 : 10); h++) { n++; t += waited(1440 * d + 60 * h, build / v["RUNS"] / 60 + 60 * run) }
  return build / v["RUNS"] / 3600 * v["CPU"] + run * rate + v["WAIT"] * v["ENG"] * t / n }
function setup() { core = v["CPU"] / v["CORES"]; T[1] = "Verilator"; T[2] = "paid, low license"; T[3] = "paid, high license"
  R[1] = v["CPU"]; L[1] = 0; B[1] = v["VER"]; R[2] = core; L[2] = v["LOW"]; B[2] = v["PAID"]; R[3] = core; L[3] = v["HIGH"]; B[3] = v["PAID"]
  P[8] = v["F2"] + v["PRICE"]; P[1] = v["F1"] + v["PRICE1"]; N[8] = "8 FPGAs"; N[1] = "1 FPGA" }
function old(all, h, t) { return cost(all, B[t], h, R[t] + L[t]) }
function new(all, h, t, b, s) { return cost(all, v["US"], h / s, P[b] + L[t]) }
function need(all, h, t, b, share,   o, step, s) { o = old(all, h, t) * share; s = 1
  for (step = 1; step > .00001; step /= 10) { while (new(all, h, t, b, s + step) > o) s += step } return s + step }
function mx(a, b) { return a > b ? a : b }
function show(b, h, s,   t, a, c, d, e) { for (t = 1; t < 4; t++) { a = old(0, h, t); c = new(0, h, t, b, s); d = old(1, h, t); e = new(1, h, t, b, s)
  printf "%s, %d h, %s, speed %s: at 9 %.0f -> %.0f $ (%.0f %%), average %.0f -> %.0f $ (%.0f %%)\n", N[b], h, T[t], s, a, c, 100 * (1 - c / a), d, e, 100 * (1 - e / d) } }
function one(s, build, run, rate) { return build / v["RUNS"] / 3600 * v["CPU"] + run * rate + v["WAIT"] * v["ENG"] * waited(s, build / v["RUNS"] / 60 + 60 * run) }
function choice(h, t, s,   d, k, a, b, o, n, u) { for (d = 0; d < 5; d++) for (k = 9; k < 17; k++) { a = one(1440 * d + 60 * k, B[t], h, R[t] + L[t])
  b = one(1440 * d + 60 * k, v["US"], h / s, P[8] + L[t]); o += a; if (b < a) { u++; n += b } else n += a }
  printf "8 FPGAs, %d h, %s, speed %s, used only when it costs less: %d launches of 40, average %.0f -> %.0f $ (%.0f %%)\n", h, T[t], s, u, o / 40, n / 40, 100 * (1 - n / o) }
function bench(k, b, t,   u) { u = v["TVER"] * b / (1 - b) / 4; return (u + v["TVER"]) / (u + v["TVER"] / k + t) }
function heavy(k, t,   b) { for (b = .9999; b > 0; b -= .0001) if (bench(k, b, t) >= 4) return 100 * b }
END { setup()
  split("2.45 4 5.5", S, " "); for (i = 1; i < 4; i++) show(8, 8, S[i]); for (i = 1; i < 4; i++) show(8, 4, S[i]); show(1, 4, "2.45"); show(1, 4, "4")
  for (h = 4; h < 9; h += 4) for (i = 1; i < 4; i++) for (t = 1; t < 4; t++) choice(h, t, S[i])
  n = split("8:2 8:4 8:5 8:6 8:7 8:8 8:10 8:24 1:4 1:8", C, " ")
  for (i = 1; i <= n; i++) { split(C[i], c, ":"); for (t = 1; t < 4; t++) { x = need(0, c[2], t, c[1], 2 / 3); y = need(1, c[2], t, c[1], 1)
    printf "need, %s, %d h, %s: a third less at 9 %.2f, even on average %.2f, rule %.2f\n", N[c[1]], c[2], T[t], x, y, mx(x, y) } }
  n = split("PRICE 11,PRICE 35,WAIT 0.1,WAIT 0.5,LICENSE 14,LICENSE 25,LICENSE 6.25,US 5400,ENG 42.34,RUNS 3", C, ",")
  for (i = 1; i <= n; i++) { split(C[i], c, " "); t = 1; keep = v[c[1]]; if (c[1] == "LICENSE") { t = 3; keep = v["HIGH"]; v["HIGH"] = c[2] } else v[c[1]] = c[2]
    setup(); printf "%s, 8 FPGAs, 8 h, %s: rule %.2f\n", C[i], T[t], mx(need(0, 8, t, 8, 2 / 3), need(1, 8, t, 8, 1))
    if (t == 3) v["HIGH"] = keep; else v[c[1]] = keep; setup() }
  for (t = 1; t < 4; t++) { o = cost(0, v["BLOCK"], 1 / 6, R[t] + L[t]); for (k = 1; cost(0, v["SMALL"], 1 / 6 / k, P[1] + L[t]) > o * 2 / 3; ) k += .001
    printf "small block, 1 FPGA, 10 minute test, %s: today %.2f $, at speed 2.45 %.2f $, at speed 4 %.2f $; a third less from %.2f\n", T[t], o, cost(0, v["SMALL"], 1 / 14.7, P[1] + L[t]), cost(0, v["SMALL"], 1 / 24, P[1] + L[t]), k }
  printf "waiting for the small block: today %.1f minutes, at speed 4 %.1f\n", 10 + v["BLOCK"] / 60, 2.5 + v["SMALL"] / 60
  for (t = 2; t < 4; t++) printf "8 h test at night, %s license: today %.1f $, at speed 4 %.1f $; 100 licenses on all year %.2f M$\n", t == 2 ? "low" : "high", 8 * (R[t] + L[t]), 2 * (P[8] + L[t]), .876 * (R[t] + L[t])
  printf "8 h test at night, Verilator: today %.1f $, at speed 4 %.1f $\n", 8 * R[1], 2 * P[8]
  split("5.5 7.8 10.5", K, " "); for (i = 1; i < 4; i++) printf "engine %s, packets 4 times: bench 20 %% gives %.2f-%.2f, 50 %% gives %.2f-%.2f; 4 is reached up to a bench of %.0f-%.0f %%\n", K[i], bench(K[i], .2, 2.5), bench(K[i], .2, 0), bench(K[i], .5, 2.5), bench(K[i], .5, 0), heavy(K[i], 2.5), heavy(K[i], 0)
  for (i = 0; i < 2; i++) for (r = 1; ; r += .001) { u = v["TVER"] / r; if ((u + v["TVER"]) / (u + v["TVER"] / 5.5 + 2.5 * i) >= 4) { X[i] = r; break } }
  printf "engine 5.5, bench 50 %%: 4 needs packets %.1f-%.1f times\n", X[0], X[1]
  v["F2"] = 19.80; setup(); printf "F2 in Frankfurt, 8 FPGAs, 8 h, Verilator: rule %.2f\n", mx(need(0, 8, 1, 8, 2 / 3), need(1, 8, 1, 8, 1))
  V[1] = 60.93; V[2] = 33.89; Q[1] = 3889; Q[2] = 1851; Y[1] = .2; Y[2] = .5
  for (q = 1; q < 3; q++) { printf "medium chip, %s: engine alone %.2f-%.2f, with a bench of ", q == 1 ? "without lane" : "with lane", 250000 / Q[q] / V[1], 250000 / Q[q] / V[2]
    for (i = 1; i < 3; i++) { lo = 99; hi = 0; for (r = 1; r < 3; r++) for (t = 0; t < 2; t++) { u = 1000 / V[r]; b = u * Y[i] / (1 - Y[i]) / 4; x = (b + u) / (b + Q[q] / 250 + 2.5 * t); if (x < lo) lo = x; if (x > hi) hi = x }
      printf "%d %% %.2f-%.2f%s", 100 * Y[i], lo, hi, i == 1 ? ", " : "\n" } } }
