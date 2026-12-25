# Second way of cost.py: cents per minute, item by item, then euro. Usage: awk -F= -f cost.awk limits.sh prices.txt
!/^#/ && NF == 2 { v[$1] = $2 }
END {
  n = split(v["TYPES"], m, ","); split("early typical ceiling", name, " ")
  min[1] = v["EARLY_MIN"]; min[2] = v["TYPICAL_MIN"] + v["ALLCORES_MIN"]; min[3] = v["CEILING_MIN"] + v["START_MIN"]
  for (i = 1; i <= n; i++) for (k = 1; k <= 3; k++) {
    machine = v[m[i]] * 100 / 60 * min[k]; disk = v["DISK_GB"] * 8 / 43800 * min[k]; address = 0.5 / 60 * min[k]
    cents = machine + disk + address
    printf "%s %s: %d min, %.2f $ = %.2f EUR with VAT\n", m[i], name[k], min[k], cents / 100, cents * 1.22 / 108.55 } }
