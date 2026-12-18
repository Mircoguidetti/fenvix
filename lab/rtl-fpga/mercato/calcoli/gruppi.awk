# Secondo modo del punto 3, indipendente da gruppi.py: stessi gruppi con awk.
# Uso: awk -F';' -v SENZA_SPONSOR=0 -f calcoli/gruppi.awk dati/prove.csv dati/aziende-tutte.csv
# Per ogni azienda e strumento tiene il massimo fra i valori delle fonti (1 > 0); senza fonti resta vuoto (= n).
FNR==1 { f++; next }
f==1 { if (SENZA_SPONSOR && $4=="sponsor") next
       k = $1 SUBSEP $2; if (!(k in v) || $3 > v[k]) v[k] = $3; letta[$1] = 1; next }
f==2 { a = $1; z = ($4=="s") ? "Cina" : "fuori"
       ver = v[a SUBSEP "verilator"]; emu = (v[a SUBSEP "emulatore"]=="1" || v[a SUBSEP "fpga"]=="1")
       if (!(a in letta)) g = "D1"
       else if (ver=="1") g = emu ? "B" : "A"
       else if (v[a SUBSEP "uvm"]=="1" || v[a SUBSEP "sim_comm"]=="1") g = "C1"
       else if (emu || v[a SUBSEP "cocotb"]=="1") g = "C2"
       else g = "D2"
       n[g, z]++; tot[z]++
       split("verilator cocotb uvm sim_comm emulatore fpga", S, " ")
       for (i = 1; i <= 6; i++) { x = v[a SUBSEP S[i]]; if (x=="1") nom[S[i], z]++; if (x!="") con[S[i], z]++ }
       if (g=="A" || g=="B") lista[g] = lista[g] a ", " }
END { split("A B C1 C2 D1 D2", G, " ")
      for (i = 1; i <= 6; i++) printf "%s fuori %d Cina %d totale %d\n", G[i], n[G[i],"fuori"], n[G[i],"Cina"], n[G[i],"fuori"]+n[G[i],"Cina"]
      for (i = 1; i <= 6; i++) printf "%s nominato fuori %d Cina %d, con fonte fuori %d Cina %d\n", S[i], nom[S[i],"fuori"], nom[S[i],"Cina"], con[S[i],"fuori"], con[S[i],"Cina"]
      print "A: " lista["A"]; print "B: " lista["B"]
      for (zz in tot) { d = n["D1",zz] + n["D2",zz]; printf "peso D %s: %d/%d = %.1f%%\n", zz, d, tot[zz], 100*d/tot[zz] } }
