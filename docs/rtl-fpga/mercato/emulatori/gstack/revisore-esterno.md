# Revisore esterno di EMULATORI.md (un'istanza nuova di Claude a ogni giro, solo file e domanda)

## Giro 1 (19/12/2026)

Esito: **NON PULITO** (0 CRITICO, 1 ALTO, 6 MEDIO, 5 BASSO). Ha rifatto i conti (uguali), riletto tutti i file del
repo citati e tutte le fonti web (uguali), cercato fonti contrarie sulle attese per l'emulatore (nessuna).
Le skill gstack dello stesso giro (`01-plan-ceo-review.md`, `02-review.md`): NON PULITO, 0 CRITICO, 3 ALTO, 3 MEDIO,
1 BASSO; l'istanza gstack non aveva lo strumento Agent, quindi gli specialisti sono stati applicati da lei sola.

Rilievi e cosa ho fatto (prima ho controllato ogni prova; tutte reggono):
- A1 (e gstack 3) ALTO: "S_c decide da solo" contraddetto da ANALISI.md e da §5. Corretto: S_c per il gruppo C, le tre
  misure di ANALISI.md per il posto in mezzo.
- gstack 1 ALTO: costo per ora usato come costo per test. Rifatto il conto (emulatore 21,6-50,4 volte più veloce):
  per lo stesso test l'emulatore costa 0,12-0,68 volte noi al prezzo medio. Programmi in `lab/.../costo_test.py` e
  `.awk` (uscite uguali). Il §1 punto 3 ora dice che la porta è il tempo, non il costo.
- gstack 2 / M5: verdetto "Sbagliato" su Etched. Corretto in "Non deciso dalle fonti".
- M1 / gstack 4: soglia 2,2 era di S. Corretto in 2,43 (1,58 a prezzo 0), `calcoli/uscita_costo.txt`.
- M2 / gstack 5: intervallo S_c ora 0,76-11,5.
- M3: "almeno 228-571 $" non è un minimo per test. Corretto ("un sistema Palladium"; lavori insieme sulla macchina).
- M4: aggiunta la fonte SemiEngineering 29/10/2020 (HPE "keep the emulator busy", Arteris 24 x 7), riletta da me.
- M6: aggiunta la riga Rizzatti (sotto 1 cent per porta, sotto 10 M$ per 1 miliardo), anche in `conti.py`/`.awk`.
- B1 / gstack 6: 50 M$ di SemiAnalysis era un esempio. Tolto dalla tabella come cliente, scritto come esempio.
- B2 / gstack 7: Wilson 2024 ora punta al PDF, dove le due frasi ci sono (lette con lo strumento).
- B3: la cartella `gstack/` ora c'è. B4: deepchip 580 ora RIPORTATO. B5: link al PDF Cadence aggiunto.
