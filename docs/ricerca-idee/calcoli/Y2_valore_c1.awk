# Y2 - valore del candidato 1, METODO 2 (awk). Uso:
#   awk -f Y2_valore_c1.awk Y2_ram_ferma.out Y2_ram_ferma_awk.out > Y2_valore_c1_awk.out
# Modo diverso dal Python: invece della formula chiusa p x C x K/(1-K), si simula un server alla volta:
# su ogni server da 512 GB limitato dalla RAM (90 su 100) si aggiungono VM da 4 GB finche' la RAM residente
# (VM x 4 x (1-K)) sta in 512 GB; i GB in piu' sono (VM - 128) x 4. Il conteggio a passi di 4 GB arrotonda per difetto.
# Prezzo: 5,99 euro/mese per 4 GB (tetto), a noi il 25%.
/parco \(pesato/ { for (i = 1; i <= NF; i++) if ($i == "usata") { v = $(i + 1); sub("%", "", v); v = v / 100;
                    if (L == "" || v < L) L = v } }
function piu(k,   vm) { vm = 128; while ((vm + 1) * 4 * (1 - k) <= 512) vm++; return (vm - 128) * 4 * 90 }
END {
  printf "Limite L (quota di parco non usata piu' bassa): %.1f%%\n", 100 * L
  split("0.048 0.064 0.07 0.19 0.20 0.32", K, " ")
  for (i = 1; i <= 6; i++) { k = K[i]; if (k > L) k = L
    g = piu(k); printf "  K = %4.1f%% -> %4.1f%%: %6d GB in piu', a noi %6.0f euro/anno\n", 100 * K[i], 100 * k, g, g * 5.99 * 3 * 0.25 }
  lo = piu(0.048); hi = piu(L < 0.32 ? L : 0.32)
  printf "INTERVALLO FINALE (passi da 4 GB): %d - %d GB, a noi %.0f - %.0f euro/anno per 100 server\n", lo, hi, lo * 5.99 * 3 * 0.25, hi * 5.99 * 3 * 0.25
}
