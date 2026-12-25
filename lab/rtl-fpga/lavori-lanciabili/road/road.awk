#!/usr/bin/awk -f
# The account of road.py worked out a second time, on its own: times in microseconds instead of cycles, the loads from the cycles left over
# instead of from the parts. Reads only road_numbers.csv.  Usage: awk -f road.awk road_numbers.csv
function r2(x) { return sprintf("%.2f", x) }
function times(us) { return vus / us }                                  # Verilator's time per chip cycle over ours
function span(name, a, b,   i, s) {                                      # a, b: core cycles, best and worst
    s = "compute|" name "|" sprintf("%.0f|%.0f", a, b)
    for (i = 1; i <= 5; i++) s = s "|" r2(times(b / mhz[i])) "-" r2(times(a / mhz[i]))
    print s "|MHz needed " sprintf("%.0f-%.0f", a / budget, b / budget)
}
function period(waits, work, press) { return n["receive"] * press * (work * heavy + waits * (n["vcpl_331"] - n["load_331"])) }
function send(name, inside, trip, last, lat,   i, s, us) {
    s = "exchange|" name "|last send " sprintf("%.0f", last)
    for (i = 1; i <= 5; i++) { us = (last + lat + inside) / mhz[i] + trip * 0.004; s = s "|" r2(times(us)) }
    print s "|last send allowed at 250: " sprintf("%.0f", (budget - trip * 0.004) * 250 - inside - lat)
}
function left_for(f) { return (budget - n["transport_eight"] * 0.004) * f - 5 }
function big_of(x, y) { return x > y ? x : y }
function us_of(last, lat, inside, trip, f) { return (last + lat + inside) / f + trip * .004 }
function all(name, wl, wh, s1, s2, lat, fw_, base,   i, f, slow, fast, ts, ti) {
    slow = (base ? base : heavy * fw_ + wh * wait) * n["press_high"] * n["receive_worst"]
    fast = (base ? base : heavy * fw_ + wl * wait) * n["press_low"] * n["receive"]
    ts = s1 < n["send_tested"] ? n["send_tested"] : s1; ti = s1 < n["send_tested"] ? n["inside_tested"] : n["inside_low"]
    for (i = 1; i <= 5; i++) { f = mhz[i]
        printf "together|%s|%s MHz|worst %.2f|best as tried %.2f|best %.2f|older exchange %.2f-%.2f\n", name, f, \
            times(big_of(slow / f, us_of(s2, lat, n["inside_high"], n["transport_eight"], f))), times(big_of(fast / f, us_of(ts, lat, ti, n["transport_eight"], f))), \
            times(big_of(fast / f, us_of(s1, lat, n["inside_low"], n["transport_eight"], f))), times(big_of(slow / f, us_of(s2, lat, n["inside_high"], n["transport_old"], f))), \
            times(big_of(fast / f, us_of(s1, lat, n["inside_high"], n["transport_old"], f)))
    }
}
BEGIN { FS = ","; split("210 229.9 250 275 300", mhz, " ") }
FNR > 1 { n[$1] = $2 }
END {
    vus = 1000 / n["verilator_khz"]; budget = vus / n["goal"]
    s = "needed|" sprintf("%.1f", 1000 / budget) " kHz"
    for (i = 1; i <= 5; i++) s = s (i > 1 ? "|" : "|") mhz[i] " MHz: " sprintf("%.0f", budget * mhz[i])
    print s
    slow = n["vcpl_one_try"] / n["vcpl_six_tries"]
    total = n["early_period"] * slow * n["receive"]; free = n["vcpl_one_try"] * n["receive"]
    mean = n["instructions"] / (8 * n["cores"])
    c[1] = mean; c[2] = n["fullest_words"] - mean; c[3] = n["vcpl_one_try"] - n["fullest_words"]; c[4] = n["vcpl_one_try"] * (n["receive"] - 1); c[5] = total - free
    split("mean work of a core;fullest core over the mean;waiting for results;receiving;exchange not hidden", t, ";")
    for (i = 1; i <= 5; i++) printf "today|%s|%.0f|%.0f %%\n", t[i], c[i], c[i] / total * 100
    printf "today|total|%.0f|%.2fx at 250 MHz\n", total, times(total / 250)
    lo = 1 - (n["six_14"] - n["six_5"]) / (n["six_14"] - n["six_load"])
    w14 = n["real_14"] - n["real_words_14"]; hi = 1 - (w14 - n["real_5"] + n["real_words_5"]) / w14
    la = (n["vcpl_lane"] - n["load_lane"]) / (n["vcpl_331"] - n["load_331"])
    fw = 1 - (n["six_load"] - n["six_load_fused"]) / n["six_load"]
    printf "left of the waits|low %.3f|high %.3f|lane %.3f|fused work %.3f\n", lo, hi, la, fw
    heavy = n["load_331"] / n["cores"] * 331
    span("today, exchange free, one attempt", free, free)
    span("today, exchange free, six attempts", free / slow, free / slow)
    span("A lane, 315 cores", n["vcpl_lane"] * n["receive"], n["vcpl_lane"] * n["receive"])
    span("B wait 5", period(lo, 1, 1), period(hi, 1, 1))
    span("C wait 5, waits as with the lane", period(la, 1, 1), period(la, 1, 1))
    span("D B and richer instructions", period(lo, fw, 1), period(hi, fw, 1))
    span("E D, price of early sends", period(lo, fw, n["press_low"]), period(hi, fw, n["press_high"]))
    m = n["cores"] / n["most_cores"]
    span("F E with 354 cores", period(lo, fw * m, n["press_low"]), period(hi, fw * m, n["press_high"]))
    span("only richer instructions, 14 stages", period(1, fw, 1), period(1, fw, 1))
    s1 = n["last_send"] / n["real_send_14_best"] * n["real_send_5_best"]; s2 = n["last_send"] / n["real_send_14_worst"] * n["real_send_5_worst"]
    split("one-FPGA delays, inside as run;eight, inside as run;eight, inside at its limit", x, ";")
    for (i = 1; i <= 3; i++) {
        ins = i < 3 ? n["inside_low"] : n["inside_high"]; trip = i > 1 ? n["transport_eight"] : n["transport_one"]
        send(x[i], ins, trip, s1, 5); send(x[i], ins, trip, s2, 5); send(x[i], ins, trip, n["last_send"], 14)
    }
    wait = n["vcpl_331"] - n["load_331"]
    for (i = 2; i <= 3; i++) { f = mhz[i]; p = budget * f / n["receive"]
        printf "first test|%s MHz|cycle at most %.0f; with the richer instructions %.0f|last send at most %.0f, inside at its limit %.0f, older exchange %.0f\n", f, p, p + heavy - heavy * fw, \
            left_for(f) - n["inside_low"], left_for(f) - n["inside_high"], (budget - n["transport_old"] * 0.004) * f - 5 - n["inside_high"] }
    printf "first test|expected cycle with 5 stages|%.0f to %.0f\n", heavy + lo * wait, heavy + hi * wait
    printf "waits over the heaviest core|lr10 %.2f|small chip, eight FPGAs %.2f|small chip, one FPGA %.2f\n", n["vcpl_331"] / n["load_331"] - 1, n["real_14"] / n["real_words_14"] - 1, n["six_14"] / n["six_load"] - 1
    l7 = 1 - (n["six_14"] - n["six_7"]) / (n["six_14"] - n["six_load"]); h7 = (n["real_7"] - n["real_words_7"]) / w14
    k = n["last_send"]
    printf "left of the waits, 7 stages|low %.3f|high %.3f|last send %.0f-%.0f\n", l7, h7, k / n["real_send_14_best"] * n["real_send_7_best"], k / n["real_send_14_worst"] * n["real_send_7_worst"]
    m1 = k / n["send_plain_best"] * n["send_lane_best"]; m2 = k / n["send_plain_worst"] * n["send_lane_worst"]
    printf "last send with the lane|%.0f-%.0f\n", m1, m2
    all("14 stages, six attempts", 1, 1, k, k, 14, 1, n["vcpl_six_tries"])
    all("5 stages", lo, hi, s1, s2, 5, 1, 0)
    all("7 stages and richer instructions", l7, h7, k / n["real_send_14_best"] * n["real_send_7_best"], k / n["real_send_14_worst"] * n["real_send_7_worst"], 7, fw, 0)
    all("5 stages and richer instructions", lo, hi, s1, s2, 5, fw, 0)
    all("lane", 1, 1, m1, m2, 4, 1, n["vcpl_lane"])
    all("lane and richer instructions", 1, 1, m1, m2, 4, 1, n["vcpl_lane"] - (1 - fw) * n["load_lane"])
    printf "sends with the richer instructions|%.3f to %.3f of before\n", 1 - (n["send_plain"] - n["send_fused"]) / n["send_plain"], 1 - (n["send_plain_low"] - n["send_fused_low"]) / n["send_plain_low"]
    d = "deadline that brings the exchange to the goal at 250 MHz, 5 stages|"
    printf "%sworst|%.0f\n%solder exchange, worst|%.0f\n%solder exchange, best|%.0f\n", d, 250 * (us_of(s2, 5, n["inside_high"], n["transport_eight"], 250) - budget), \
        d, 250 * (us_of(s2, 5, n["inside_high"], n["transport_old"], 250) - budget), d, 250 * (us_of(s1, 5, n["inside_low"], n["transport_old"], 250) - budget)
    big = n["program"] / n["fullest_words"]
    printf "bigger|largest that fits by program|%.2f x lr10|with fused %.2f\n", big, big * n["six_load"] / n["six_load_fused"]
    for (j = 1; j <= 2; j++) for (i = 1; i <= 3; i++) {
        z = j == 1 ? 1.5 : big; f = i == 3 ? fw : 1; w = i == 1 ? 1 : la
        us = period(w, f * z, 1) / period(w, f, 1)
        printf "bigger|%.2f x lr10|%s|we slow %.2f|Verilator %.2f to %.2f|our ratio changes by %.2f to %.2f\n", z, substr("todayB    D    ", 5 * i - 4, i == 1 ? 5 : 1), us, exp(.61 * log(z)), z, exp(.61 * log(z)) / us, z / us
    }
}
