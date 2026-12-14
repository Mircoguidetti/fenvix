# Secondo modo: (1) conta hub sottraendo importi uno alla volta; (2) conta scan sottraendo; (3) ricalcolo per kg.
BEGIN {
  for (t = 1; t <= 2; t++) { cap = (t == 1) ? 42000 : 50500; f = 9600000; n = 0; while (f >= cap) { f -= cap; n++ }; printf "1bis tetto %d: %d hub\n", cap, n }
  split("0.10 0.15", q, " "); split("5000 8500", c, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { f = 9600000 * q[i]; n = 0; while (f >= c[j]) { f -= c[j]; n++ }; printf "2bis quota %s contributo %s: %d scan\n", q[i], c[j], n }
  # per 1000 kg di imballaggio: kg di ogni materiale x EUR/kg
  printf "3bis PET: %.0f -> %.0f EUR/t\n", 750*0.228+200*0.045+50*0.724, 750*0.304+200*0.045+50*0.856
  printf "3bis secco: %.0f -> %.0f EUR/t\n", 700*0.045+300*0.724, 700*0.045+300*0.856
  printf "3bis vino: %.0f -> %.0f EUR/t\n", 850*0.040+130*0.045+20*0.724, 850*0.040+130*0.045+20*0.856
}
