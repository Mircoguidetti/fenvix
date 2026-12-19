# Costo per lo STESSO test: emulatore contro f2.48xlarge, con i numeri di EMULATORI.md e del repo.
# emulatore $/h di solo software: 228-571 (EMULATORI.md §2, conti.py punto 2)
# velocita' emulatore / nostro traguardo: 21,6-50,4 (ANALISI.md §1 punto 3)
# f2.48xlarge 15,84 $/h; prezzo medio nostro 23 $/h (PREZZI.md §1)
# hardware: capacita' 2,5-50 M$ (EMULATORI.md §2), ammortamento 5-7 anni: RIPORTATO, SemiAnalysis "The 5-7 year depreciation schedule" (su Palladium); qui usato anche per ZeBu nel caso basso (STIMATO)
# Ipotesi: caso A = il test occupa tutto l'emulatore da 1 miliardo di porte (limite: un chip cosi' non entra nelle
# nostre 8 FPGA); caso B = un test della taglia di lr10 (circa 20 M porte, PREZZI.md §2.3) usa 20M/1G = 2% della
# macchina, che gira piena di altri lavori (granularita' Palladium Z1 4 M porte). Banco gia' portato sull'emulatore
# (nessun freno dal banco UVM sulla CPU). Tutto STIMATO.
emu_lo, emu_hi = 2e6/8760, 5e6/8760
v_lo, v_hi = 21.6, 50.4
for nome, noi in (("solo f2", 15.84), ("f2 + prezzo medio 23", 15.84 + 23)):
    lo = emu_lo / v_hi / noi; hi = emu_hi / v_lo / noi
    print(f"{nome}: emulatore/noi per test, solo software = {lo:.2f}-{hi:.2f}")
    hw_lo = 2.5e6 / (7*8760); hw_hi = 50e6 / (5*8760)
    lo2 = (emu_lo+hw_lo) / v_hi / noi; hi2 = (emu_hi+hw_hi) / v_lo / noi
    print(f"{nome}: emulatore/noi per test, software+hardware = {lo2:.2f}-{hi2:.2f}")
quota = 20e6 / 1e9
for nome, noi in (("solo f2", 15.84), ("f2 + prezzo medio 23", 15.84 + 23)):
    lo = quota * emu_lo / v_hi / noi; hi = quota * emu_hi / v_lo / noi
    print(f"{nome}: caso B (2% della macchina), solo software = {lo:.4f}-{hi:.4f}")
    lo2 = quota * (emu_lo+hw_lo) / v_hi / noi; hi2 = quota * (emu_hi+hw_hi) / v_lo / noi
    print(f"{nome}: caso B (2% della macchina), software+hardware = {lo2:.4f}-{hi2:.4f}")
