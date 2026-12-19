# Giro 2: costo per test emulatore/noi quando il banco UVM NON e' riscritto per l'emulatore.
# Limite: come costo_test.py usa l'ora del sistema intero per un test; se piu' lavori girano insieme sull'emulatore il suo costo per test scende (STIMATO).
# Emulatore con banco UVM non ottimizzato: meno di 10 volte la simulazione pura (DVCon Mentor, EMULATORI.md §4).
# Noi con banco UVM: S_c volte il simulatore a pagamento a 1 core (MERCATO.md §6: 0,76-11,46; pareggi 1,58 e 2,43).
# Quindi velocita' emulatore/noi <= 10/S_c, e costo per test emulatore/noi >= C_emu * S_c / (10 * P_noi).
C = (2e6/8760, 5e6/8760)          # $/h solo software, stesso modello di costo_test.py (sistema intero)
for nome, P in (("f2 + prezzo medio 23", 15.84 + 23), ("solo f2", 15.84)):
    for sc in (0.76, 1.58, 2.43, 5.22, 11.46):
        print(f"{nome}: S_c {sc:.2f}: emulatore/noi per test >= {C[0]*sc/(10*P):.2f}-{C[1]*sc/(10*P):.2f}")
    print(f"{nome}: emulatore piu' caro di noi per ogni S_c >= {10*P/C[0]:.2f} (software 2 M$) / {10*P/C[1]:.2f} (5 M$)")
