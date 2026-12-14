# Secondo modo (awk) per idee A e B: si parte dal costo PER NODO e si moltiplica per i nodi,
# invece di partire dai GB totali della flotta come in Python.
function nodo(ram_gb, frazione, p_ram, p_nvme) { return ram_gb*frazione*p_ram - ram_gb*frazione*p_nvme }
BEGIN {
  # A: 20 nodi da 512 GB, frazione di DRAM tolta 1/6 (=1-1/1.2) o 1/2
  a_b = 20 * nodo(512, 1/6, 21.31, 1.0); a_a = 20 * nodo(512, 0.5, 43.75, 3.2)
  printf "A on-prem: %.0f - %.0f $ ; quota 30%%: %.0f - %.0f $\n", a_b, a_a, a_b*0.3, a_a*0.3
  # B: 10 host da 1024 GB, frazione 1/4 o 1/2
  b_b = 10 * nodo(1024, 0.25, 21.31, 1.0); b_a = 10 * nodo(1024, 0.5, 43.75, 3.2)
  printf "B on-prem: %.0f - %.0f $ ; quota 30%%: %.0f - %.0f $\n", b_b, b_a, b_b*0.3, b_a*0.3
  # WWT, controllo esterno: 2 TB DRAM = 80,000 $; 1 TB DRAM + 1 TB NVMe = 41,000 $ -> 39,000 $/host [W1043]
  printf "WWT per host (40 $/GB DRAM, 1 $/GB NVMe, 1 TB tolto): %.0f $\n", 1000*40 - 1000*1
}
