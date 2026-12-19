# Prova licenza Vivado: frequenza dai numeri di Vivado (risultati/righe-fnx.txt). Cosa si conta: periodo minimo =
# max(T - WNS, T - WPWS) con T = 1,6 ns (prova.tcl); frequenza = 1000 / periodo minimo (MHz). WNS = margine di setup,
# WPWS = margine di larghezza d'impulso (per la 2d la riga impulso mostra i BRAM). Più: LUT di logica = CLB LUTs - LUT as Memory.
import re, sys
T = 1.6
righe = open(sys.argv[1] if len(sys.argv) > 1 else 'risultati/righe-fnx.txt').read()
for top in ('involucro_diviso', 'involucro_m8'):
    m = re.search(rf'totali_tempi\|{top}\|WNS=(-?[\d.]+)\|WHS=(-?[\d.]+)\|WPWS=(-?[\d.]+)', righe)
    wns, whs, wpws = map(float, m.groups())
    p_setup, p_imp = T - wns, T - wpws
    lut = int(re.search(rf'util\|{top}\|\| CLB LUTs \| (\d+)', righe).group(1))
    lutram = int(re.search(rf'util\|{top}\|\| LUT as Memory \| (\d+)', righe).group(1))
    print(f"{top}: setup {p_setup:.3f} ns ({1000/p_setup:.1f} MHz), impulso {p_imp:.3f} ns ({1000/p_imp:.1f} MHz), "
          f"frequenza {1000/max(p_setup, p_imp):.1f} MHz (limite: {'setup' if p_setup > p_imp else 'impulso'}); "
          f"LUT di logica {lut - lutram}")
# costo della corsa vera (STIMATO): dall'accensione (prima di FNX|INIZIO 09:29:37, lancia.sh partito alle 09:28:39,
# nome della cartella) alla terminazione di raccogli.sh (entro le 10:21 UTC: la schermata delle 11:21 ora italiana
# mostra già 0 macchine): si contano per prudenza 54 min (tetto); stessi prezzi di costo.py.
ore = 54 / 60
usd = ore * (0.8064 + 300 * 0.08 / 730 + 0.005)
print(f"costo della corsa (STIMATO, 54 min): {usd:.4f} $ = {usd / 1.0855 * 1.22:.2f} EUR con IVA")
