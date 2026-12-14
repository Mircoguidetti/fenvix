# Secondo modo: conti all'ora e per GB di memoria GPU invece che al minuto per fetta.
BEGIN {
  cambio = 1.0754; ore = 8760/12
  euro_mese = (999*24 + 999) / 24          # stesso costo, scritto in un altro modo
  dollari_ora_gpu = euro_mese * cambio / ore
  dollari_ora_gb = dollari_ora_gpu / 96      # 96 GB di memoria GPU
  printf "awk §1 GPU intera $/ora al 100%%: %.4f ; $/min fetta 24GB: %.5f\n", dollari_ora_gpu, dollari_ora_gb*24/60
  split("0.052 0.03022 0.06422 0.01324 0.00795 0.0037", p, " ")
  split("GitHubT4 SS5090 SSPRO6000 md_A10G md_L4 RunsOnT4", n, " ")
  for (i=1;i<=6;i++) printf "awk §2 %-10s pareggio %.1f%%\n", n[i], 100*(dollari_ora_gb*24)/(p[i]*60)
  printf "awk §2b PRO6000 intera a prezzo StarSling: %.1f%%\n", 100*dollari_ora_gpu/(0.06422*60)
  printf "awk §3 vLLM: %.0f e %.0f $/mese\n", 13e6*0.052, 13e6*0.0036
  printf "awk §4 Pydantic: %.2f e %.2f\n", 18200/3990, 1617654/1230264
  printf "awk §5 Blacksmith: %.0f\n", 5e7/1e4
  # §6 GEX45 (214 € al mese + 209 € di attivazione, 24 GB, 770 TOPS) contro la fetta da 24 GB di GEX63, all'ora e per GB
  gex45_ora_gb = ((214*24 + 209)/24) * cambio / ore / 24
  printf "awk §6 $/ora per GB: GEX45 %.5f ; fetta GEX63 %.5f ; rapporto %.2f\n", gex45_ora_gb, dollari_ora_gb, dollari_ora_gb/gex45_ora_gb
  printf "awk §6 $/ora per TOPS: GEX45 %.7f ; GEX63 intera %.7f\n", gex45_ora_gb*24/770, dollari_ora_gpu/3511
  printf "awk §7 GEX63 intera a prezzo machine.dev RTX 6000: %.1f%% ; GEX45 a prezzo A10G %.1f%% e L4 %.1f%%\n", 100*dollari_ora_gpu/(0.01614*60), 100*gex45_ora_gb*24/(0.01324*60), 100*gex45_ora_gb*24/(0.00795*60)
}
