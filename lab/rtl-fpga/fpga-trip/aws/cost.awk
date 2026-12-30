# Second way of cost.py: same prices, one item at a time, in cents of a dollar per minute.   awk -F= -f cost.awk limits.sh
/^[A-Z_]+=[0-9]+$/ { t[$1] = $2 }
END {
  split("1 2 8", n, " "); name[1] = "tipico"; name[2] = "massimo"; m[1] = t["TYPICAL_MIN"]; m[2] = t["CAP_MIN"] + t["START_MAX_MIN"]
  for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++) {
    cents = n[i] * 198 / 60 + 300 * 8 / (730 * 60) + 0.5 / 60                 # machine, disk, address
    printf "%d FPGA, %s: %d min, %.2f euro con IVA (stima)\n", n[i], name[j], m[j], m[j] * cents / 108.55 * 1.22
  }
}
