# T1, secondo modo: stesso conto scritto per esteso, ogni caso prodotto per prodotto.
BEGIN {
  pi = (0.504 - 0.384) / 32; pa = (0.452 - 0.344) / 32
  pg = 0.0049225   # GKE Autopilot, T1030 r.187
  plo = (pa < pi) ? pa : pi; phi = pg
  printf "prezzo RAM $/GiB-ora: Azure Intel %.5f, Azure AMD %.5f, GKE Autopilot %.5f\n", pi, pa, pg
  # Mistral: GiB-ora annue = sandbox medie x GiB x 8760
  mlo = 3000 * 2 * 8760 * plo; mhi = 30000 * 4 * 8760 * phi
  printf "Mistral (RL): spesa RAM annua %.2f-%.2f M$\n", mlo/1e6, mhi/1e6
  printf "   a noi: %.0f-%.0f k$/anno\n", mlo*0.075/1e3, mhi*0.125/1e3
  # Lovable: progetti/anno x ore per progetto x GiB
  llo = 200000 * 365 * 0.25 * 2 * plo; lhi = 200000 * 365 * 1 * 4 * phi
  printf "Lovable: spesa RAM annua %.2f-%.2f M$\n", llo/1e6, lhi/1e6
  printf "   a noi: %.0f-%.0f k$/anno\n", llo*0.075/1e3, lhi*0.125/1e3
}
