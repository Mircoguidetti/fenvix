# U2 drawback - secondo modo: moltiplicatore "non chiesto / chiesto" (3-4x nel 2018) applicato al
# rimborso chiesto atteso sulla base dazi di oggi. Stessi dati, formula diversa.
BEGIN {
  chiesto18 = 1.0; dazi18 = 41.3
  for (m = 3; m <= 4; m++) {
    n = split("77 105 195", basi, " ")
    for (i = 1; i <= n; i++) {
      chiesto_oggi = basi[i] * chiesto18 / dazi18
      nc = chiesto_oggi * m
      printf "moltiplicatore %dx base %5.1f mld$: chiesto atteso %4.2f, non chiesto %5.2f mld$, fee 20%% = %4.2f mld$\n", m, basi[i], chiesto_oggi, nc, nc*0.20
    }
  }
}
