"""Conti dello studio su VeriFire (17/12/2026). Ogni numero in ingresso ha etichetta e fonte nel commento.
Controllo: conti_verifire.awk rifà le stesse formule con i numeri riscritti a mano (controlla la trascrizione)."""

# DICHIARATO, blog AWS 06/11/2024: "up to 125 MHz" e simulazione tradizionale "peak of 125 Hz"
verifire_hz = 125e6
sim_trad_hz = 125.0
# DICHIARATO, stesso blog: ambienti Verilator di esempio su F1 a 300 Hz - 1 kHz
verilator_f1_min, verilator_f1_max = 300.0, 1000.0
# DICHIARATO, blog AWS 20/05/2025: costruzione 2,5 h su F1, 30 min su F2 ("80%" solo nei metadati della pagina)
build_f1_min, build_f2_min = 150.0, 30.0
# STIMATO (nostro), HANDOFF.md: vecchio tetto del motore su 8 FPGA, lr10 = 47 kHz (giudicato ottimista in PIANO.md,
# tenuto solo per confronto); OBIETTIVO del piano: 27,8 kHz = 3x del miglior Verilator multithread (fase2/NUMERI.md)
fenvix_tetto_hz, fenvix_3x_hz = 47e3, 27.8e3
# DICHIARATO, comunicato Aldec 02/06/2021: HES-DVM Proto Cloud Edition 2.359,50 $ al mese
aldec_mese = 2359.50
ore_mese = 730.0  # 8.760 h / 12, convenzione AWS per i prezzi mensili

# RIPORTATO da PIANO-v3.md: m7i.4xlarge 0,8064 $/h; cambio 1,0855 $/EUR e IVA 22% come nel piano
m7i_usd, cambio, iva = 0.8064, 1.0855, 1.22

r = {
  "fattore dichiarato VeriFire / simulazione tradizionale": verifire_hz / sim_trad_hz,
  "VeriFire 125 MHz / Verilator F1 1 kHz": verifire_hz / verilator_f1_max,
  "VeriFire 125 MHz / Verilator F1 300 Hz": verifire_hz / verilator_f1_min,
  "riduzione tempo di costruzione F1->F2 (%)": (1 - build_f2_min / build_f1_min) * 100,
  "VeriFire 125 MHz / vecchio tetto Fenvix 47 kHz": verifire_hz / fenvix_tetto_hz,
  "VeriFire 125 MHz / soglia Fenvix 3x 27,8 kHz": verifire_hz / fenvix_3x_hz,
  # IPOTESI non scritta dal venditore: il "10x" riferito al Verilator di esempio a 1 kHz
  "IPOTESI: VeriFire 'typically 10x' su Verilator a 1 kHz (Hz)": 10 * verilator_f1_max,
  "Aldec Cloud Edition $/h (730 h/mese)": aldec_mese / ore_mese,
  "sintesi in piu su m7i.4xlarge, 11 h (EUR con IVA)": m7i_usd * 11 / cambio * iva,
  "sintesi in piu su m7i.4xlarge, 16 h (EUR con IVA)": m7i_usd * 16 / cambio * iva,
}
for k, v in r.items():
    print(f"{k}: {v:,.2f}")
