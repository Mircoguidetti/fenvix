# Second way of cost.py: same prices, each item in euro cents, by the minute.   awk -F= -f cost.awk limits.sh
/^[A-Z_]+=[0-9]+$/ { t[$1] = $2 }
END {
  n[1] = "20 ore di corsa"; m[1] = 1200
  n[2] = "corsa intera"; m[2] = t["PREP_MAX_MIN"] + t["RUN_MAX_MIN"] + t["SAVE_MAX_MIN"] + t["OFF_AFTER_MIN"] + 5
  n[3] = "tetto"; m[3] = t["START_MAX_MIN"] + t["CAP_MIN"]
  to_eur = 1.22 / 1.0855
  for (i = 1; i <= 3; i++) {
    machine = m[i] * 198 / 60; disk = m[i] * 300 * 8 / (730 * 60); address = m[i] * 0.5 / 60          # US cents
    printf "%s: %d min, %.4f $ = %.2f EUR con IVA\n", n[i], m[i], (machine + disk + address) / 100, (machine + disk + address) * to_eur / 100
  }
}
