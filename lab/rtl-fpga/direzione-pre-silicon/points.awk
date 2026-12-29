# Second implementation of points.py. Usage: awk -f points.awk points_inputs.txt > points_awk.txt
BEGIN { FS = ";" }
!/^#/ && NF > 2 { v[$1] = $2 + 0 }
END {
    print "1. one ResNet50 image"
    printf "ours_min=%.1f ours_with_compilation_min=%.1f\n", v["resnet"] / (v["target"] * 60), v["resnet"] / (v["target"] * 60) + v["build"] / 60
    for (t = 4; t <= 8; t *= 2)
        printf "verilator_%d_tiles_h=%.1f-%.1f\n", t, v["resnet"] / (3600 * v["ver" t "_high"]), v["resnet"] / (3600 * v["ver" t "_low"])
    printf "best_verilator_min=%.0f\n", v["resnet"] / (60 * v["best"])
    printf "firesim_s=%.1f\n", v["resnet"] / v["firesim"]
    for (t = 4; t <= 8; t *= 2)
        printf "%d_tiles_million_gates=%.1f-%.1f\n", t, v["ops" t] * v["gates_op_low"] / 1000000, v["ops" t] * v["gates_op_high"] / 1000000
    printf "one_layer_s=%.2f-%.2f\n", v["layer_low"] / v["target"], v["layer_high"] / v["target"]
    print "2. external memory seen from the engine"
    ratio = (v["host_read_hz"] / v["host_read_cycles"]) / v["target"]          # reads per second over chip cycles per second
    printf "chip_cycle_us=%.1f read_us=%.2f reads_in_a_row_per_cycle=%.0f needed_MB_s=%.0f\n", 1000000 / v["target"], \
        1000000 * v["host_read_cycles"] / v["host_read_hz"], ratio, v["hbm_bytes_s"] * (v["target"] / v["chip_hz"]) / 1000000
    with = int(v["cores"] / v["one_in"])
    printf "memory_8_fpgas_MB=%.0f biggest_single_memory_MB=%.1f\n", with * 8 * v["core_memory"] / 1000000, with * v["core_memory"] / 1000000
    print "3. value of one month, million dollars"
    m = v["engineer_hour"] * v["hours_month"] / 1000000
    printf "team_small=%.2f\nteam_mid=%.2f\nburn=%.0f\n", m * v["team_small"], m * v["team_mid"], v["burn"]
    a = m / v["engineer_hour"] * v["average_hour"]
    printf "team_small_average_salary=%.2f\nteam_mid_average_salary=%.2f\n", a * v["team_small"], a * v["team_mid"]
    printf "months_over_price=%.0f-%.0f\n", m * v["team_small"] * 12000000 / (8760 * v["price"]), v["burn"] * 12000000 / (8760 * v["price"])
    print "4. what we would earn, one machine always on"
    r = 365 * 24 * v["price"] / 12; c = 365 * 24 * v["aws"] / 12
    printf "month_revenue=%.0f month_margin=%.0f campaign_revenue=%.0f campaign_margin=%.0f\n", r, r - c, r * v["months"], (r - c) * v["months"]
    print "5. minutes for the first three runs on one compilation"
    for (n = 1; n <= 3; n++) {
        ours += v["resnet"] / v["target"]; other += v["resnet"] / v["best"]
        printf "%d: ours=%.0f best_verilator_without_its_compilation=%.0f\n", n, (ours + v["build"]) / 60, other / 60
    }
}
