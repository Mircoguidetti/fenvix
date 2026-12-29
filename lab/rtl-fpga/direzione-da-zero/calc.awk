# Second, independent version of calc.py: same inputs, written apart, one file at a time.
# Run: awk -F';' -f calc.awk inputs.txt chips.txt gone.txt censimento.csv aziende-tutte.csv gruppi-per-azienda.csv
function where(t) { return t <= top ? 1 : (t <= top * v["fpgas"] ? 2 : 3) }
function add(k) {
    n[k]++
    if ($(col["gruppo"]) != "D1") src[k]++
    if ($(col["emulatore"]) == 1 || $(col["fpga"]) == 1) hard[k]++
    if ($(col["uvm"]) == 1 || $(col["sim_comm"]) == 1) soft[k]++
    if ($(col["sim_comm"]) == 1) named[k]++
}
FNR == 1 { file++ }
/^#/ || /^$/ { next }
file == 1 { v[$1] = $2; next }
file == 2 {
    if (!top) {
        macs_low = v["fpga_gates"] * 1e6 / (v["tile_ops"] * v["gates_op_high"]) * v["tile_macs"]
        macs_high = v["fpga_gates"] * 1e6 / (v["tile_ops"] * v["gates_op_low"]) * v["tile_macs"]
        low = macs_low * 2 * v["chip_ghz"] / 1000; top = macs_high * 2 * v["chip_ghz"] / 1000
        scale = v["box_gates"] / v["fpga_gates"]
        known = v["proven_tiles"] * v["tile_macs"] * 2 * v["chip_ghz"] / 1000
        print "1. size"
        printf "one_fpga_tops=%.1f-%.1f proven=%.1f\n", low, top, known
        printf "eight_fpga_tops=%.0f-%.0f proven=%.0f\n", low * v["fpgas"], top * v["fpgas"], known * v["fpgas"]
        printf "box_tops=%.0f-%.0f\n", low * scale, top * scale
        logic = v["groq_transistors"] / v["gate_transistors"] - v["groq_sram_mib"] * 1048576 * 8 / 1e6 * v["bit_transistors"] / v["gate_transistors"]
        printf "groq_logic_gates_M=%.0f fpgas=%.0f\n", logic, logic / v["fpga_gates"]
        word[1] = "one"; word[2] = "eight"; word[3] = "more"
    }
    w = where($3)
    if (!($1 in least) || $3 + 0 < least[$1]) least[$1] = $3 + 0
    printf "%s,%s: %g TOPS -> %s; box=%s; one core %g\n", $1, $2, $3, word[w], ($3 <= top * scale ? "yes" : "no"), $3 / $4
    next
}
file == 3 { out[$1] = 1; next }
file == 4 { if (FNR == 1) { for (i = 1; i <= NF; i++) col[$i] = i; next } if ($(col["stato"]) ~ /^(acquisita|chiusa|licenza)/) out[$(col["azienda"])] = 1; next }
file == 5 { if (FNR == 1) { delete col; for (i = 1; i <= NF; i++) col[$i] = i; next } seg[$(col["azienda"])] = $(col["segmento"]); next }
file == 6 {
    if (FNR == 1) { delete col; for (i = 1; i <= NF; i++) col[$i] = i; next }
    name = $(col["azienda"])
    if ($(col["zona"]) != "fuori" || $(col["ia"]) != "s") next
    ai++
    if (name in out || seg[name] == "chip interno di big tech") next
    if (name ~ /^(Samsung|Toshiba|Arm|Synopsys|Cadence|Nvidia|AMD|Qualcomm|IBM|Intel \(Gaudi\/Habana\))$/) next
    add("independent")
    if (seg[name] == "edge/embedded" || seg[name] == "IP") add("small_chips")
}
END {
    split("high low proven", label, " "); edge[1] = top; edge[2] = low; edge[3] = known
    for (k = 1; k <= 3; k++) {
        p[1] = p[2] = p[3] = 0
        for (f in least) p[least[f] <= edge[k] ? 1 : (least[f] <= edge[k] * v["fpgas"] ? 2 : 3)]++
        printf "smallest chip, %s limit: one=%d eight=%d more=%d\n", label[k], p[1], p[2], p[3]
    }
    print "2. AI companies outside China, no large groups, none bought or closed"
    printf "ai=%d independent=%d small_chips=%d\n", ai, n["independent"], n["small_chips"]
    split("independent small_chips", g, " ")
    for (k = 1; k <= 2; k++) printf "%s: with_source=%d emulator_or_fpga=%d uvm_or_paid_simulator=%d paid_simulator_by_name=%d\n", g[k], src[g[k]], hard[g[k]], soft[g[k]], named[g[k]]
    print "3. money"
    printf "prototyping not_first_M=%.0f second_M=%.1f\n", v["proto_market"] - v["proto_market"] * v["proto_first"] / 100, v["proto_second"] / 100 * v["proto_market"]
    sim = v["sim_quarter"] + v["sim_quarter"] + v["sim_quarter"] + v["sim_quarter"]
    printf "simulation_year_M=%.0f not_first_two_M=%.0f-%.0f\n", sim, sim - sim * v["sim_two_high"] / 100, sim - sim * v["sim_two_low"] / 100
    year = v["hours"] * v["price"]; year -= year * v["aws_fee"]
    printf "one_machine_year=%.0f\n", year
    printf "if_all_small_rent_M=%.1f if_all_small_buy_the_box_M=%.1f\n", n["small_chips"] * year / 1e6, v["box_price"] * n["small_chips"] / 1e6
    printf "box_hours eight=%.0f one=%.0f\n", v["box_price"] / v["f2_eight"], v["box_price"] / v["f2_one"]
    print "4. days from zero"
    printf "first_version=%.0f-%.0f\n", v["days_low"] + v["host_low"] + v["cloud_low"], v["days_high"] + v["host_high"] + v["cloud_high"]
}
