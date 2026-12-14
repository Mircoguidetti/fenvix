# S3 (giro 4, rilievo G3-A1) - METODO 2, indipendente da S3_fluidmem_vm.py. Uso: awk -f S3_fluidmem_vm.awk < /dev/null
# Cosa si conta: tempo di un page fault remoto dentro la VM, dalle medie di FluidMem [R8001 r.402, r.434].
# Differenza dal metodo 1: nessuna formula inversa. Si SIMULANO 200.000 accessi (generatore pseudo-casuale fisso):
#   ognuno e' locale con probabilita' f (tempo L_loc) o remoto (tempo L_rem); si fa una SCANSIONE di L_rem a passi
#   di 0,01 us e si tiene il valore la cui media simulata e' piu' vicina alla media misurata.
# Ipotesi come nel metodo 1: f = 0,25 (0,30; 0), L_loc 0 o 10 us [R8001 r.452-454].
function rnd() { SEED = (SEED * 1103515245 + 12345) % 2147483648; return SEED / 2147483648 }
function simula(f, lloc,    i) { NLOC = 0; SEED = 42; for (i = 1; i <= NACC; i++) if (rnd() < f) NLOC++ }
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
  split("0.25 0.25 0.30 0.30", FF, " "); split("0 10 0 10", LL, " ")
  print "METODO 2 (simulazione + scansione). L_rem in us"
  printf "%-30s", "configurazione"
  for (c = 1; c <= 4; c++) printf "  f=%.2f,L=%4.1f", FF[c], LL[c]
  printf "\n"
  for (c = 1; c <= 4; c++) { simula(FF[c] + 0, LL[c] + 0); QL[c] = NLOC / NACC
    for (k = 1; k <= n; k++) RR[k, c] = trova(MD[k] + 0, LL[c] + 0) }
  for (k = 1; k <= n; k++) { printf "%-30s", NM[k]; for (c = 1; c <= 4; c++) printf "  %14.1f", RR[k, c]; printf "\n" }
  printf "(quota locale simulata: %.4f / %.4f / %.4f / %.4f)\n", QL[1], QL[2], QL[3], QL[4]
  print "Differenze nello stesso banco (colonna f=0,25 L=0 e f=0,30 L=0):"
  for (c = 1; c <= 3; c += 2)
    printf "  f=%.2f: X_tcp_kernel=%5.1f  X_ib=%4.1f  X_nvmeof=%5.1f  D_ssd=%6.1f\n", FF[c], RR[3,c]-RR[1,c], RR[2,c]-RR[1,c], RR[5,c]-RR[4,c], RR[6,c]-RR[4,c]
}
