# Ricontrollo indipendente (awk) dei numeri chiave di K5_mercato_backport.py, scritto da capo.
BEGIN {
  nonmicro_ue = 22773 - 22773*0.9713*0.82;  base_ue = nonmicro_ue + 1500/2
  nonmicro_it = 3303 - 3303*0.9713*0.82
  printf "base UE %d, Italia %d\n", base_ue, nonmicro_it
  printf "BSP UE %d-%d, IT %d-%d\n", base_ue*0.3*1, base_ue*0.6*3, nonmicro_it*0.3, nonmicro_it*0.6*3
  printf "Tetto UE %.1f-%.1f M EUR; IT %.1f-%.1f M EUR\n", base_ue*0.3*18400/1e6, base_ue*1.8*40000/1e6, nonmicro_it*0.3*18400/1e6, nonmicro_it*1.8*40000/1e6
  lo = 4600*0.10*0.10; hi = 5840*0.30*0.40
  printf "Modo A: %d-%d backport; EUR %d-%d\n", lo, hi, (lo*2+80+40)*60, (hi*8+400+200)*100
}
