# W1 giro 2 - secondo modo per W1_risparmio_A_v2.py, cliente esempio (a) 10 TB: si CONTANO GLI OGGETTI COMPRATI
# (istanze, passi di RAM, dischi) prima e dopo, invece di moltiplicare GB x prezzo per GB.
# Cloud: 10.240 GiB = 320 istanze da 32 GiB. Con -50%: 320 istanze da 16 GiB. Con -17%: una parte delle istanze
#   passa da 32 a 16 GiB (320 x 1/6 x 2 = 107 istanze dimezzate).  Prezzi [W4012-W4015].
# Hosting: passi da 64 GB a 140 $/mese tolti, dischi NVMe DC 7,68 TB a 300 $/mese aggiunti (k=1..2) [W4016].
function ceil(x) { return (x == int(x)) ? x : int(x) + 1 }
BEGIN {
  n = 320
  # -50%: tutte le istanze dimezzate
  printf "cloud -50%%, NVMe gia' presente (r6id->m6id): %8.0f $/anno (OD)  %8.0f $/anno (3a)\n", n*(0.3024-0.2373)*8760, n*(0.131-0.103)*8760
  printf "cloud -50%%, NVMe da aggiungere (r6i->m6id):  %8.0f $/anno (OD)  %8.0f $/anno (3a)\n", n*(0.252-0.2373)*8760, n*(0.114-0.103)*8760
  m = n * (1/6) * 2
  printf "cloud -17%% (%.0f istanze dimezzate), NVMe presente: %8.0f $/anno (OD)  %8.0f (3a)\n", m, m*(0.3024-0.2373)*8760, m*(0.131-0.103)*8760
  # hosting Hetzner
  for (f = 1; f <= 2; f++) {
    frac = (f == 1) ? 1/6 : 0.5
    gb = 10240 * frac; passi = int(gb / 64)
    for (k = 1; k <= 2; k++) {
      dischi = ceil(gb * k / 7680)
      printf "hosting -%2.0f%%: %3d passi da 64 GB tolti, %d dischi 7,68 TB aggiunti (k=%d): %8.0f $/anno\n", frac*100, passi, dischi, k, (passi*140 - dischi*300)*12
    }
  }
}
