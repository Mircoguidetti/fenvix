# Codice del core v4, giro 4: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 2 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutto il codice letto (di `guasti4.py` la lista); 1.035 casi con semi nuovi, 0 errori; raccolta al limite esatto (passi = VCPL);
  apertura, avvio, scolo, crediti e larghezze seguiti a mano.
- NON verificato: prove e guasti interi, toro 12 × 8, chip veri, banco N4, area e frequenza.
- **Nessun programma valido e accettato che dia un valore sbagliato o si blocchi; lo scambio misurato non ha mai superato il conto.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | una pausa nel secondo periodo se una FPGA parte in ritardo per la sua agenda (nA = 64, 4 lotti: 26 cicli) | come 19-B1 |
| B2 | i registri 4 (ciclo), 8 (maschera) e 10 (ingressi fermi) non li rilegge nessuna prova | riletti in `caso_comandi`, tre guasti nuovi |
