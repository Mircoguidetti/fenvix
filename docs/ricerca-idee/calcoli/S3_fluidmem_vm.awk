# S3 (giro 4, rilievo G3-A1; corretto nel giro 5, rilievi G4-B1, G4-M1, G4-B5) - METODO 2, indipendente da
# S3_fluidmem_vm.py. Uso: awk -f S3_fluidmem_vm.awk < /dev/null
# Cosa si conta: tempo di un page fault remoto dentro la VM, dalle medie di FluidMem [R8001 r.402, r.434].
# Differenza dal metodo 1: nessuna formula inversa. Si SIMULANO 200.000 accessi (generatore pseudo-casuale fisso):
#   ognuno e' locale con probabilita' f (tempo L_loc) o remoto (tempo L_rem); si fa una SCANSIONE di L_rem a passi
#   di 0,01 us e si tiene il valore la cui media simulata e' piu' vicina alla media misurata.
# Giro 5 (rilievo G4-B1): il vecchio generatore (SEED*1103515245+12345) mod 2^31 superava 2^53 in virgola mobile
#   e perdeva i bit bassi (quota locale 0,2581 invece di ~0,25). Ora: Park-Miller "minimal standard"
#   (moltiplicatore 16807, modulo 2^31 - 1) con il metodo di Schrage: tutti i prodotti restano sotto 2^31,
#   quindi esatti anche in virgola mobile.
# Ipotesi come nel metodo 1: f = 0,25 / 0,30, L_loc 0 o 10 us [R8001 r.452-454]. f = 0 (escluso dalla fonte,
#   rilievo G4-M1) e' calcolato solo per confronto con il giro 4. f_swap = 0,175 per lo swap (rilievo G4-B5:
#   circa 300 MB di sistema operativo nel GB di DRAM della VM [R8001 r.496-499]).
function rnd(   hi, lo, t) {
  hi = int(SEED / 127773); lo = SEED - hi * 127773
  t = 16807 * lo - 2836 * hi
  if (t <= 0) t += 2147483647
  SEED = t
  return SEED / 2147483647
}
function simula(f,    i) { NLOC = 0; SEED = 42; for (i = 1; i <= NACC; i++) if (rnd() < f) NLOC++ }
function trova(media, lloc,    lr, best, bd, m) {
  best = 0; bd = 1e9
  for (lr = 0; lr <= 300; lr += 0.01) {
    m = (NLOC * lloc + (NACC - NLOC) * lr) / NACC
    if ((m - media) ^ 2 < bd) { bd = (m - media) ^ 2; best = lr }
  }
  return best
}
BEGIN {
  NACC = 200000
  n = split("FluidMem_DRAM FluidMem_RAMCloud_IB FluidMem_Memcached_TCPkernel Swap_DRAM Swap_NVMeoF_RDMA Swap_SSD", NM, " ")
  split("24.84 24.87 65.79 26.34 41.73 106.56", MD, " ")
  nc = split("0 0.25 0.25 0.30 0.30 0.175 0.175", FF, " "); split("0 0 10 0 10 0 10", LL, " ")
  print "METODO 2 (simulazione + scansione, generatore Park-Miller/Schrage). L_rem in us"
  printf "%-30s", "configurazione"
  for (c = 1; c <= nc; c++) printf "  f=%.3f,L=%4.1f", FF[c], LL[c]
  printf "\n"
  for (c = 1; c <= nc; c++) { simula(FF[c] + 0); QL[c] = NLOC / NACC
    for (k = 1; k <= n; k++) RR[k, c] = trova(MD[k] + 0, LL[c] + 0) }
  for (k = 1; k <= n; k++) { printf "%-30s", NM[k]; for (c = 1; c <= nc; c++) printf "  %15.1f", RR[k, c]; printf "\n" }
  printf "(quota locale simulata:"; for (c = 1; c <= nc; c++) printf " %.4f", QL[c]; printf ")\n"
  print "Differenze nello stesso banco (L_loc = 0); f = 0 escluso dalla fonte, solo per confronto:"
  for (c = 1; c <= 4; c += (c == 1 ? 1 : 2))
    printf "  f=%.2f: X_tcp_kernel=%5.1f  X_ib=%4.1f  X_nvmeof=%5.1f  D_ssd=%6.1f\n", FF[c], RR[3,c]-RR[1,c], RR[2,c]-RR[1,c], RR[5,c]-RR[4,c], RR[6,c]-RR[4,c]
  print "Rilievo G4-B5: swap con f_swap = 0,175 contro FluidMem Memcached con f = 0,25-0,30:"
  printf "  Swap SSD: %.1f-%.1f   Swap NVMeoF: %.1f-%.1f   FluidMem Memcached: %.1f-%.1f us per fault remoto\n", RR[6,7], RR[6,6], RR[5,7], RR[5,6], RR[3,3], RR[3,4]
}
