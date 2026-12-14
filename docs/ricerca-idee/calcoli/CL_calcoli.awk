# Secondo modo: conto per vCPU-ora invece che per slot-minuto
BEGIN {
  cambio=1.0820; vcpu=32; ore_mese=24*30
  costo_vcpu_ora = 259*cambio/(vcpu*ore_mese)
  printf "costo per vCPU-ora (canone mensile) = %.6f $\n", costo_vcpu_ora
  split("0.006 0.004 0.002", p, " "); split("GitHub Blacksmith Ubicloud", n, " ")
  for (i=1;i<=3;i++) { prezzo_vcpu_ora = p[i]/2*60
    printf "%-10s prezzo per vCPU-ora %.4f $  pareggio %.1f%%\n", n[i], prezzo_vcpu_ora, costo_vcpu_ora/prezzo_vcpu_ora*100 }
  costo_ora = 0.415*cambio/vcpu
  for (i=1;i<=3;i++) printf "%-10s a ore: pareggio %.1f%%\n", n[i], costo_ora/(p[i]/2*60)*100
  printf "Blacksmith $/cliente: %.0f (5000 clienti) %.0f (10000)\n", 50e6/5000, 50e6/10000
}
END { m = int(2500/32 + 0.5); printf "cliente da 2500 vCPU: %d macchine, %.0f $/mese (= %d x 259 EUR x 1.082)\n", m, m*259*1.082, m }
