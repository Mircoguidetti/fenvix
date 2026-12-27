# Second implementation of calc.py, written from the text of the questions and not from its code.
# Usage: awk -f calc.awk inputs.txt ../obiettivo-uvm/vcs_public.csv ../mercato/dati/gruppi-per-azienda.csv > calc_awk.txt
BEGIN { FS = ";" }
FNR == 1 { file++ }
file == 1 && NF > 2 && $0 !~ /^#/ { v[$1] = $2; if ($1 ~ /^S_/) sp[++ns] = $1; if ($1 ~ /^W_/) wl[++nw] = $1 }
file == 2 && FNR > 1 {
    n++; h += $2; ms += $3; r[n] = ($3 / 1000 * 100e6) / ($2 * 60 * 60)
    if ($1 ~ /^chip_sw_/ || $1 ~ /^rom_e2e_/) sw++
}
file == 3 && FNR == 1 { for (i = 1; i <= NF; i++) col[$i] = i }
file == 3 && FNR > 1 && $col["zona"] == "fuori" && $col["ia"] == "s" {
    all++
    hw = $col["emulatore"] + $col["fpga"]; pd = $col["uvm"] + $col["sim_comm"]
    if ($col["gruppo"] == "D1") next                                          # D1 = no source read
    known++; if (hw) nhw++; if (pd) npd++; if (hw && pd) both++
}
END {
    print "1. seconds per workload"
    for (i = 1; i <= nw; i++) {
        line = substr(wl[i], 3)
        for (j = 1; j <= ns; j++) line = line sprintf(" %s=%.1f", substr(sp[j], 3), v[wl[i]] / v[sp[j]])
        print line
    }
    print "2. language model"
    split("high low", u, " "); split("S_ours8 S_emul", e, " ")
    for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) {
        rate = v["L_copies"] * v["L_macs"] * v["L_use_" u[i]] * v[e[j]]      # multiplications per real second
        t = v["L_params"] / rate
        printf "%s %s cycles_per_token=%.0f token_s=%.1f layer_s=%.2f prompt_min=%.1f million_days=%.0f\n", u[i], substr(e[j], 3), \
            t * v[e[j]], t, t / v["L_layers"], t * v["L_prompt"] / 60, t * v["L_million"] / 86400
    }
    printf "model_MB=%.0f layer_MB=%.0f engine_ceiling_all_cores_MB=%.0f\n", v["L_params"] / 1e6, v["L_params"] / 1e6 / v["L_layers"], (v["L_memory_MiB"] - v["L_program_MiB"]) * 1.048576
    print "3. software tests published for OpenTitan with VCS"
    for (i = 2; i <= n; i++) for (j = i; j > 1 && r[j] < r[j-1]; j--) { x = r[j]; r[j] = r[j-1]; r[j-1] = x }
    med = n % 2 ? r[(n + 1) / 2] : (r[n / 2] + r[n / 2 + 1]) / 2
    c = ms * 100000
    printf "tests=%d software=%d vcs_hours=%.1f cycles=%.0f median_cycles_per_s=%.0f\n", n, sw, h, c, med
    k[1] = 20000; k[2] = v["S_vot"]; k[3] = v["S_ours8"]
    for (i = 1; i <= 3; i++) printf "at=%.0f run_min=%.1f with_one_compilation_min=%.1f\n", k[i], c / k[i] / 60, c / k[i] / 60 + v["B_ours"] / 60
    print "4. companies designing AI chips outside China"
    printf "all=%d with_source=%d emulator_or_fpga=%d uvm_or_paid=%d both=%d\n", all, known, nhw, npd, both
    print "5. the other engine"
    per = v["C_vp1902_gates"] / v["C_vp1902_cells"]; g = v["C_vu47p_cells"] * per; a = g * v["C_shell_keep"]
    printf "gates_per_fpga_M=%.1f after_shell_M=%.1f fpgas_for_big_chip=%.0f\n", g / 1e6, a / 1e6, v["C_big_low"] / a
    printf "ours8_fpgas_for_big_chip=%.0f exchange_limit_kHz=%.0f-%.0f\n", v["C_big_low"] / (v["C_ours8_high"] * 1e6 / 8), v["X_clock"] / 1000 / v["X_high"], v["X_clock"] / 1000 / v["X_low"]
    for (i = 2; i >= 1; i--) { q = i == 2 ? "low" : "high"
        printf "%s days=%.0f syntheses_eur=%.0f f2_usd=%.0f\n", q, v["P_days_" q], v["P_syn_" q] * v["P_syn_eur_" q], v["P_f2_hours_" q] * v["P_f2_usd"] }
    print "6. money"
    m = v["M_price"] - v["M_aws"]; need = v["M_target"] / m
    printf "margin_per_hour=%.2f hours_for_target=%.0f machines_always_on=%.1f\n", m, need, need / 24 / 365
    print "7. saving on one waited test, 8 FPGAs, paid simulator"
    H[1] = 2.25; H[2] = 8; R[1] = 1; R[2] = 10; Z[1] = 5.5; Z[2] = 4; Z[3] = 2.8
    for (a1 = 1; a1 <= 2; a1++) for (a2 = 1; a2 <= 2; a2++) for (a3 = 1; a3 <= 3; a3++)
        printf "hours=%g runs=%d speed=%g at9=%.0f..%.0f day=%.0f..%.0f\n", H[a1], R[a2], Z[a3], \
            save(1, "low"), save(1, "high"), save(40, "low"), save(40, "high")
    print "8. same test, 1 FPGA, paid simulator"
    v["M_aws"] = v["M_aws1"]; big = v["M_price"]; v["M_price"] = v["M_price1"]; a1 = 1
    for (a2 = 1; a2 <= 2; a2++) for (a3 = 2; a3 <= 3; a3++)
        printf "hours=%g runs=%d speed=%g at9=%.0f..%.0f day=%.0f..%.0f\n", H[a1], R[a2], Z[a3], \
            save(1, "low"), save(1, "high"), save(40, "low"), save(40, "high")
    print "9. ten programs of 2.25 h launched together at 9, speed 5.5 on 8 FPGAs, dollars"
    a2 = 1; split("low high", q9, " ")
    for (i9 = 1; i9 <= 2; i9++) {
        l9 = v["T_lic_" q9[i9]]
        printf "license=%g one_license=%.0f ten_licenses=%.0f ours=%.0f\n", l9, bill(1, v["B_vcs"], 10 * H[1], v["T_core"] + l9), \
            bill(1, v["B_vcs"], H[1], 10 * (v["T_core"] + l9)), bill(1, v["B_ours"], 10 * H[1] / Z[1], 8 * v["M_aws1"] + big + l9)
    }
    print "10. engine 5.5, 8 h launched at 9 and all day, 8 FPGAs, against the paid simulator of today with its bench of today"
    v["M_aws"] = 8 * v["M_aws1"]; v["M_price"] = big; a1 = 2; a3 = 1
    for (i9 = 2; i9 <= 5; i9 += 3) for (l9 = 1; l9 <= 4; l9 += 3) {
        Z[1] = 55 / (5.5 * i9 / l9 + 10 - i9)
        printf "bench=%g lighter=%d speed=%.2f at9=%.0f..%.0f day=%.0f..%.0f\n", i9 / 10, l9, Z[1], \
            save(1, "low"), save(1, "high"), save(40, "low"), save(40, "high")
    }
    print "11. other checks"
    k9 = v["S_ours8"] / v["E_goal"]
    printf "other_engine_8_fpgas_M=%.0f emulator_cost_ratio=%.3f-%.2f\n", a * 8 / 1e6, v["E_low"] * k9, v["E_high"] * k9
}
# lost office hours counted by walking through the hours one by one, not with a closed formula
function lost(start, len,    t, end, sum, d, h, step) {
    end = start + len; sum = 0
    for (t = start; t < end - 1e-12; t += step) {
        step = int(t + 1e-9) + 1 - t; if (t + step > end) step = end - t
        d = int((t + 1e-9) / 24) % 7; h = int(t + 1e-9) % 24
        if (d < 5 && h >= 9 && h < 17) sum += step
    }
    return sum
}
function bill(n, build, run, rate,    i, sum, w) {
    w = build / 3600 / R[a2]
    for (i = 0; i < n; i++) sum += lost(int(i / 8) * 24 + 9 + i % 8, w + run)
    return w * v["T_machine"] + run * rate + sum / n * v["T_wait"] * v["T_eng"]
}
function save(n, lic,    l) {
    l = v["T_lic_" lic]
    return 100 - 100 * bill(n, v["B_ours"], H[a1] / Z[a3], v["M_aws"] + v["M_price"] + l) / bill(n, v["B_vcs"], H[a1], v["T_core"] + l)
}
