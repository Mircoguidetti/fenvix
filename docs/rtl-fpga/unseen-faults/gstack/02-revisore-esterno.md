# Revisore esterno sul piano (25/12/2026)

Un'altra istanza di Claude, nuova: solo i file e la domanda. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 3 medi, 2 bassi.** Tutti corretti nel piano.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| MEDIO | guasti che cambiano qualcosa solo con le memorie piene | seme 2 numero 16; 2 su 84 provati | si decide con memorie qualunque; lo stato con memorie piene si carica con `hard_states --load` |
| MEDIO | non è scritto con quale chip si confronta lr10 | `compila4.py` riga 256 riscrive il chip: 13.715 registri contro 13.847 sul 3x3 | su lr10 quello dato al compilatore |
| MEDIO | manca la regola se su lr10 gli stati non bastano; la prova contraria è una istruzione sola, scelta non si sa come | §6 | percentuale dell'esame con quel numero di stati; 20 istruzioni, seme 31 |
| BASSO | il motore si ferma anche su una lettura con una scrittura in viaggio | 272 coppie così vicine nel 3x3; 43 guasti provati, nessuno ci arriva | aggiunto alla formula |
| BASSO | stato trovato che non fa differenza nel motore: non dice che è sbagliata la formula | C, prova 2 | ci si ferma |
