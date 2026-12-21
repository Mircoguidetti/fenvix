# Secondo modo di otto.py (scritto da capo, stessi ingressi): t_x con 8 FPGA dal viaggio misurato su 1 FPGA.
# Uso: awk -f conto/otto.awk risultati/taratura.txt righe.txt
# Conto in ns. Byte per ciclo dalla fase 2 (RIPORTATO): scrittore 7 x 5120 B; lettore fra 34865 x 2 / 8 B e 7 x 5120 B.
# k 1,0-1,5 e altro socket 0-404 ns (2 x 202 ns, Milan): STIMATO. Stampa solo le righe dei due t_x per il confronto.
FNR == NR && NF == 3 && $1 == "1" { b1 = $3; next }
FNR == NR { next }
{
  i = index($0, "FNX|"); if (i == 0) next
  n = split(substr($0, i), c, "|")
  for (j = 3; j <= n; j++) { split(c[j], kv, "="); v[kv[1]] = kv[2] }
  if (c[2] == "M1" && c[3] == "beat=1") m1 = v["p50"]
  if (c[2] == "M2" && c[3] == "beat=1") m2 = v["p50"]
  if (c[2] == "M3" && v["in_volo"] == "32" && v["indirizzo"] == "cresce") br = v["GB/s"]
  if (c[2] == "M4" && v["in_volo"] == "1") { if (bw == "" || v["GB/s"] + 0 < bw + 0) bw = v["GB/s"] }
  if (c[2] == "M5" && c[3] == "scheda_scrive_host_vede") m5 = v["p50"]
  if (c[2] == "M6" && c[3] == "bar4_scrivi4K_rileggi") t4k = v["p50"]
  if (c[2] == "M8") m8 = v["ns_per_barriera"]
  if (c[2] == "M7" && c[3] == "h2c") { x64 = v["64B_p50_ns"]; x64k = v["65536B_p50_ns"] }
  delete v
}
END {
  if (m1 == "" || m2 == "" || br == "" || bw == "" || b1 == "") { print "MANCA: M1, M2, M3, M4 o la taratura"; exit 2 }
  W = 35840; RLO = 34865 * 2 / 8; RHI = 35840
  lr = 4 * m1; lw = 4 * (m2 - m1 - b1)
  basso = (lw + W / bw) + lr + (lr + RLO / br)
  alto = 1.5 * ((lw + W / bw) + 2 * lr + (lr + RHI / br)) + 404
  printf "PCIM diretto: t_x(8) fra %.2f e %.2f µs\n", basso / 1000, alto / 1000
  if (m5 != "" && m8 != "") {
    if (t4k != "") { b = 4096 / t4k
      printf "con l'host (BAR4, %.2f GB/s): t_x(8) fra %.2f e %.2f µs\n", b, (m5 + W / bw + RLO / b + m8) / 1000, (m5 + W / bw + RHI / b + m8 + 404) / 1000 }
    if (x64k != "") { b = 65536 / x64k
      printf "con l'host (XDMA, %.2f GB/s): t_x(8) fra %.2f e %.2f µs\n", b, (m5 + W / bw + x64 + RLO / b + m8) / 1000, (m5 + W / bw + x64 + RHI / b + m8 + 404) / 1000 }
  }
}
