# Secondo modo di estrapola.py. Uso (da lab/rtl-fpga/mercato): awk -F';' -f ricontrollo/estrapola.awk dati/gruppi-per-azienda.csv
NR > 1 && $3 == "fuori" {
  tot++
  if ($11 == "D1") { d1++; next }
  n++
  if ($11 == "A" || $11 == "B") ab++
  if ($11 == "A") a++
  if ($11 == "C1") { c1++; if ($9 != "1" && $10 != "1") c1s++ }
}
END {
  printf "fuori dalla Cina: %d; con fonte %d; D1 %d\n", tot, n, d1
  printf "A+B: oggi %d su %d (%.1f%%); con D1 agli stessi tassi %.1f\n", ab, n, 100*ab/n, ab + d1*ab/n
  printf "A: oggi %d su %d (%.1f%%); con D1 agli stessi tassi %.1f\n", a, n, 100*a/n, a + d1*a/n
  printf "C1: oggi %d su %d (%.1f%%); con D1 agli stessi tassi %.1f\n", c1, n, 100*c1/n, c1 + d1*c1/n
  printf "C1 senza emulatore ne FPGA: oggi %d su %d (%.1f%%); con D1 agli stessi tassi %.1f\n", c1s, n, 100*c1s/n, c1s + d1*c1s/n
  printf "rapporto C1 / (A+B): %.2f; C1 senza emulatore / A: %.2f\n", c1/ab, c1s/a
  for (x = 0; x <= d1; x++) if (c1 / (ab + x) < 2) break
  for (x1 = 0; x1 <= d1; x1++) if (c1 < ab + x1) break
  printf "C1 / (A+B) sotto 2: serve 2x - y > %d (x = D1 con Verilator, y = D1 in C1); il minimo è x = %d (con y = 0); tasso di oggi fra le aziende con fonte %.1f%%\n", c1 - 2*ab, x, 100*ab/n
  printf "C1 sotto A+B: serve x - y > %d; il minimo è x = %d (con y = 0)\n", c1 - ab, x1
}
