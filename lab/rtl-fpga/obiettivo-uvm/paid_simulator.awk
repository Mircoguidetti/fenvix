# Second way for paid_simulator.py: awk -F';' -f paid_simulator.awk ../mercato/dati/velocita-commerciale-verilator.csv
function row(name, low, high) { printf "%s: paid %.0f-%.0f kHz, ours %.2f-%.2f times\n", name, low * 44.199, high * 50.935, k / high / 50.935, k / low / 44.199 }
$1 == "GEM-DAC2025" && $2 == "Gemmini" { q = $5 / $7; if (!a || q < a) a = q; if (q > b) b = q }
END { k = 250000 / 3368; printf "ours %.1f kHz, %.2f-%.2f times Verilator\n", k, k / 50.935, k / 44.199; row("GEM on Gemmini", a, b); row("Snyder on SweRV", .23, .42) }
