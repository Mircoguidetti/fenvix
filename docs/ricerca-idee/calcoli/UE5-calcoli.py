# UE5 - EvenUp -> Italia (danno alla persona). Cosa si conta:
# A) spesa annua RC auto per danni alla persona (feriti + morti) [UE5018]
# B) compensi di chi assiste i danneggiati se il 10-20% [UE5011] fosse applicato a una quota di pratiche assistite (ipotesi 30%/50%/70%, NON verificata)
# C) EvenUp: ricavi a contratto per studio e per caso [UE5049 in UE3049; 20.000 casi/settimana]
# D) prezzi annui di chi vende software simile in Italia [UE5020 Docsy, UE5033 Lexroom]
# E) aggiornamenti tabellari verificati [UE5038, UE5006, UE5002]
# F) Taddia: pratiche per sede [UE5029]; malasanita' [UE5055, UE5054]
feriti_bn, morti_bn = 4.5, 2.5
A = feriti_bn + morti_bn
print(f"A spesa danni alla persona RC auto 2025: {A:.1f} mld EUR")
for quota in (0.3, 0.5, 0.7):
    lo, hi = A*quota*0.10, A*quota*0.20
    print(f"B quota assistita {quota:.0%}: compensi assistenza {lo*1000:.0f}-{hi*1000:.0f} mln EUR/anno")
evenup_arr = 150e6; studi = 2000; casi_sett = 20000
casi_anno = casi_sett*52
print(f"C EvenUp ricavi per studio: {evenup_arr/studi:,.0f} $/anno; casi/anno {casi_anno:,}; ricavo per caso {evenup_arr/casi_anno:,.0f} $")
docsy = 72*12; lex_arr = 23e6; lex_studi = 20000
print(f"D Docsy minimo {docsy} EUR/anno; Lexroom ARR per cliente {lex_arr/lex_studi:,.0f} EUR/anno")
micro_25, micro_26 = 963.40, 988.45
tun_24, tun_25 = 2612.40, 2656.80
print(f"E micro +{(micro_26/micro_25-1)*100:.2f}% (atteso 2,6); TUN punto base +{(tun_25/tun_24-1)*100:.2f}% (atteso 1,7)")
print(f"F Taddia pratiche per sede: {30000/100:.0f}/anno (con 'piu' di 100' sedi: tetto)")
medmal = 16094; costo_pub, costo_priv = 83000, 36000
print(f"F malasanita' sinistri 2023: {medmal}; liquidato medio Marsh 78.000 EUR")
# G) valore del pilot: pratiche per agenzia media (300) x tempo risparmiato (ipotesi 3-6 ore) x 40 EUR/ora (ipotesi NON verificata)
for ore in (3, 6):
    print(f"G sede con 300 pratiche, {ore} ore risparmiate a 40 EUR/h: {300*ore*40:,} EUR/anno")
