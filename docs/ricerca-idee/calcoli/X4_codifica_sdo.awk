# Stesso calcolo, scritto in modo indipendente (somme e divisioni a mano)
BEGIN {
  pd = (7300000 + 3400000) / 715278
  printf "ER: euro spostati dai controlli per dimesso      = %8.2f\n", pd
  printf "ER: euro per esito interno                       = %8.0f\n", 7300000/45251
  printf "ER: euro per esito esterno (abbattimento)        = %8.0f\n", 3400000/4749
  printf "ER: abbattimenti esterni per dimesso             = %8.2f\n", 3400000/715278
  printf "Italia (ipotesi ER rappresentativa): M EUR/anno  = %8.1f\n", pd*8045050/1000000
  printf "Italia: remunerazione teorica per dimissione EUR = %8.0f\n", 28600000000/8045050
  pv = 8045050*0.317
  printf "Privati (ipotesi quota letti): dimissioni/anno   = %10.0f\n", pv
  printf "Privati: dimissioni per ospedale (media)         = %10.0f\n", pv/567
  printf "Privati: EUR spostati dai controlli per ospedale = %10.0f\n", pv/567*pd
  split("5 15 45", m, " ")
  for (i=1;i<=3;i++) { h=8045050*m[i]/60; printf "Ore di codifica Italia a %2d min/SDO = %12.0f h = %6.0f persone; per ospedale privato medio = %6.0f h\n", m[i], h, h/1650, pv/567*m[i]/60 }
}
