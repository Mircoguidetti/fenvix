# Second way of speed_synthesis.py, from times in microseconds and from memory bits instead of cycles and tiles.
# Reads synthesis_numbers.csv, then the log of the early sends. Prints: cores, case, times Verilator, clock needed; then BRAM tiles and most cores.
BEGIN { FS = ","; goal_us = 1e6 / (5.5 * 9270) }
FNR == NR { v[$1] = $2; next }
/^## /{ lr10 = ($0 ~ /^## lr10/) }
lr10 && /row cost 0\.0000, K 1:/ {
  match($0, /X [0-9]+/); x = substr($0, RSTART + 2, RLENGTH - 2)
  match($0, /-> [0-9.]+ \(/); early[x] = substr($0, RSTART + 3, RLENGTH - 5) }
function say(k, name, us_at_1mhz, f) {                      # us_at_1mhz = microseconds of one chip cycle at 1 MHz
  f = us_at_1mhz / goal_us
  printf "%d|%s|%s|%.2f|%.0f\n", k, longer, name, 5.5 * clock / f, f }
END {
  clock = 250; for (n in v) if (n ~ /^clock_/ && v[n] < clock) clock = v[n]
  k[1] = 324; k[2] = 266; k[3] = 256
  split("1.024 1.07", more, " ")                              # XRCV makes the program longer
  for (j = 1; j <= 2; j++) { longer = more[j]; g[1] = longer; g[2] = longer * 3164 / 2607; g[3] = g[2] * 266 / 256
   for (i = 1; i <= 3; i++) {
    say(k[i], "late one", 2789 * g[i] + 14 + 693 + 663)
    say(k[i], "late eight", 2789 * g[i] + 14 + 693 + 1226)
    e = early[1378] / 2556 * 2862 * g[i]; say(k[i], "early one", e)
    e = early[2288] / 2556 * 2862 * g[i]; say(k[i], "early eight", e)
    say(k[i], "limit", 2862 * g[i]) } }
  # block RAM from the bits: program 4096 x 64 or data 16384 x 16 = 262144 bits, in blocks of 36 Kb used as 4096 x 9 (the last bit in half a block)
  big = int(64 / 9) + .5; bank = 4; mailbox = .5; queue = .5
  common = (v["delivery_ramb18"] + v["collection_ramb18"]) / 2 + v["m_ramb36"] - 64 * v["core_ramb36"]
  form[1] = bank + big + mailbox + queue; form[2] = form[1]; form[3] = bank + mailbox + queue; form[4] = bank + mailbox
  for (j = 1; j <= 4; j++) {
    c = common + (j > 1) * 16.5
    for (i = 1; i <= 3; i++) printf "bram|%d|%d|%.1f\n", j, k[i], c + k[i] * form[j]
    printf "most|%d|%d\n", j, int((v["cl_bram_avail"] - c) / form[j]) }
}
