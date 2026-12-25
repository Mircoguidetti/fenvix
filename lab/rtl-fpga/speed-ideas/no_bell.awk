# Second way for no_bell.py, written apart. Usage: awk -F, -f no_bell.awk numbers.csv
NR > 1 { v[$1] = $2 }
END {
  b = v["clock_mhz"] * 1000 / v["goal"] / v["verilator_khz"]
  cut["one"] = v["read_one_line"]; cut["eight"] = v["slow_eight"] * v["read_one_line"] + v["other_socket"]
  printf "budget %.0f cycles; bell read: one FPGA %.0f, eight %.0f\n", b, cut["one"], cut["eight"]
  split("one eight", D, " "); split("inside_low inside_high", I, " ")
  for (d = 1; d <= 2; d++) for (i = 1; i <= 2; i++) {
    x = v["transport_" D[d]] + v[I[i]]
    printf "delays %s|%s|exchange today %.0f|without the bell %.0f|last send allowed today %.0f|without the bell %.0f\n", D[d], I[i], x, x - cut[D[d]], b - v["latency"] - x, b - v["latency"] - x + cut[D[d]]
  }
  base = v["last_send"] + v["latency"]; h = v["inside_high"] + v["transport_eight"]
  printf "last send %d|exchange today %d|exchange road %d\n", v["last_send"], h, base + h
  printf "last send %d|without the bell, saving of one FPGA %d|exchange road %d\n", v["last_send"], h - cut["one"], base + h - cut["one"]
  printf "last send %d|without the bell, saving for eight %.0f|exchange road %.0f\n", v["last_send"], h - cut["eight"], base + h - cut["eight"]
  printf "last send %d|older exchange without the bell, saving for eight %.0f|exchange road %.0f\n", v["last_send"], v["exchange_old"] - cut["eight"], base + v["exchange_old"] - cut["eight"]
}
