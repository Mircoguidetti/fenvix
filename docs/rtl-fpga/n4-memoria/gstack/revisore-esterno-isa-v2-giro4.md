# Revisore esterno, ISA v2, giro 4 (diff `bbf1b28..b6304ae`, escluse le tabelle "Revisione")

Revisore: istanza di Claude indipendente (ha ricevuto solo i file e la domanda). Non ha letto `n4-memoria/gstack/`.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO)

## Cosa ho controllato, con la prova

1. **Nota sul numero di versione, `ISA.md` §9 (r. 218-221).**
   - "`PIANO-v4.md` r. 396 dava `isa` = 2 alla regola degli ingressi nel giro di N Vcycle": vero. `PIANO-v4.md` r. 396
     è la riga "Regola nell'ISA: con il giro di N Vcycle gli ingressi restano quelli dell'ultimo ciclo scritto ... Il
     cambio alza la versione (campo `isa` = 2 ...)".
   - "e 'il numero dopo' allo scambio sovrapposto": vero, stessa riga: "nel piano 'ISA v2' resta il nome dell'ISA dello
     scambio sovrapposto, che quando arriva prende il numero dopo".
   - "che `PIANO-v4.md` e `controllo-piano/CONTROLLO.md` (D4) chiamano 'ISA v2'": vero. `PIANO-v4.md` r. 292 ("ISA v2:
     due Vcycle in volo, stato in doppia copia") e r. 399; `CONTROLLO.md` r. 165 ("l'ISA v2 dello scambio
     sovrapposto") e r. 361 (riga D4, "ISA v2 prima o dopo il core della fase 3?").
   - "(non ancora scritta qui)": vero. `grep -n -i "giro di N\|fermata" docs/rtl-fpga/contratti/ISA.md` trova solo la
     nota stessa (r. 218); §6 r. 161 dice ancora "Un ingresso non scritto per un ciclo è un errore".
   - "Ora `isa` = 2 è il banco diviso": coerente con il titolo (r. 1, "versione 2 (19/12/2026)") e con §9 "Versione 2".
   - Il giro 3 aveva segnalato che la nota vecchia dava `isa` = 2 allo scambio sovrapposto: la nota nuova lo corregge.
2. **"v1" in `N4-MEMORIA.md` r. 310 ("le 2 scritture di `ISA.md` v1 §4").** Vero: `git show
   dbf4e7d:docs/rtl-fpga/contratti/ISA.md`, §4 (r. 113), r. 122: "Un core riceve al più un messaggio per ciclo (una
   porta di scrittura dalla rete, oltre a quella della pipeline)" = 2 scritture. Coerente con r. 68 dello stesso file,
   che diceva già "v1 §4".
3. **"v1" in `PIANO-A4-A2.md` r. 46 ("`ISA.md` v1 §4, r. 122-123; nella v2 la regola è cambiata").** Vero: nella v1
   (`dbf4e7d`) la frase citata sta alle r. 122-123 e §4 inizia a r. 113; nella v2 §4 inizia a r. 127 e la regola è il
   banco diviso (§9).

## Osservazioni senza voto (non sono errori provati)

- "la regola degli ingressi prende `isa` = 3 e lo scambio sovrapposto il numero dopo" presuppone che la regola degli
  ingressi arrivi prima. È lo stesso ordine di `PIANO-v4.md` r. 396, ma `CONTROLLO.md` D4 lascia aperto quando si
  scrive l'ISA dello scambio sovrapposto ("l'ISA v2 si scrive in parallelo"): se arrivasse prima, prenderebbe 3. Non è un
  errore (la regola della v1, r. 5 di `dbf4e7d`, è "ogni cambio alza la versione", quindi il numero va a chi arriva);
  si potrebbe scrivere "nell'ordine del piano".
- `PIANO-v4.md` r. 396 cita ancora "ISA.md r. 5 e r. 175", righe della v1: file di un altro thread, già passato al
  coordinatore nei giri prima; fuori da questo diff.
