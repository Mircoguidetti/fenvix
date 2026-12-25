# Second way of cost.py: same prices, one item at a time, in cents of a dollar per minute.   awk -F= -f cost.awk limits.sh
/^[A-Z_]+=[0-9]+$/ { t[$1] = $2 }
END {
  cents = 198 / 60 + 300 * 8 / (730 * 60) + 0.5 / 60                          # machine, disk, address
  n = split("caso tipico|massimo", name, "|"); m[1] = t["TYPICAL_MIN"]; m[2] = t["CAP_MIN"] + t["START_MAX_MIN"]
  for (i = 1; i <= n; i++) printf "%s: %d min, %.2f euro con IVA (stima)\n", name[i], m[i], m[i] * cents / 108.55 * 1.22
}
