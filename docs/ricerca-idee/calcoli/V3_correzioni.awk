# V3 correzioni - secondo modo (awk). Uso: awk -f V3_correzioni.awk
# Diverso da V3_correzioni.py: (D) dal BASSO, pezzi venduti x grammi di imballaggio per pezzo x contributo, invece di
# tonnellate x composizione; (A) dal prezzo che il mercato paga per DDS (V3012) invece che dalle ore.
# Dati in comune: i contributi 2026 per materiale (V4005). Pezzi e grammi sono IPOTESI.
# CORRETTO giro 2: plastica B2.2 = 856 EUR/t (in vigore dal 1/10/2026, V4005 r.81-82, r.103; prima 724).
# Aggiunto (G2-V3-3): EUR per tonnellata di ogni caso, da confrontare col CAC medio del .py.
BEGIN {
  fee = 0.30
  # D1 vino: 1,5 M bottiglie/anno; vetro 450 g/bottiglia (40 EUR/t); cartone da 6 da 300 g (45 EUR/t); export 60%
  t_v = 1500000 * 0.450 / 1000; t_c = 1500000 / 6 * 0.300 / 1000
  cac = t_v * 40 + t_c * 45
  printf "D1 vino: %.1f EUR/t (composizione dal basso: %.0f%% vetro, %.0f%% cartone, 0%% film; il .py ha 2%% film -> 57)\n", cac/(t_v+t_c), 100*t_v/(t_v+t_c), 100*t_c/(t_v+t_c)
  printf "D1 vino 1,5 M bottiglie: vetro %.0f t + cartone %.0f t -> CAC %.0f EUR/anno; export 60%% %.0f; fee 30%% sul 25-100%% non chiesto: %.0f-%.0f\n", t_v, t_c, cac, cac*0.6, cac*0.6*0.25*fee, cac*0.6*fee
  # D2 pasta: 20 M confezioni; film 6 g (B2.2 856 EUR/t); cartone da 20 confezioni da 400 g (45 EUR/t); export 40%
  t_f = 20000000 * 0.006 / 1000; t_c2 = 20000000 / 20 * 0.400 / 1000
  cac2 = t_f * 856 + t_c2 * 45
  printf "D2 pasta: %.1f EUR/t (%.0f%% film, %.0f%% cartone; il .py 'secco' ha 30%% film -> 288)\n", cac2/(t_f+t_c2), 100*t_f/(t_f+t_c2), 100*t_c2/(t_f+t_c2)
  printf "D2 pasta 20 M confezioni: film %.0f t + cartone %.0f t -> CAC %.0f EUR/anno; export 40%% %.0f; fee 30%% sul 25-100%% non chiesto: %.0f-%.0f\n", t_f, t_c2, cac2, cac2*0.4, cac2*0.4*0.25*fee, cac2*0.4*fee
  # A) EUDR: tetto di prezzo = quello che il mercato paga gia' per DDS (3.990 EUR / 50 DDS, V3012)
  for (n = 10; n <= 200; n *= 2) printf "A %d DDS/anno x %.1f EUR/DDS (prezzo di mercato) = %.0f EUR/anno: tetto di quanto un cliente paga oggi\n", n, 3990/50, n*3990/50
}
