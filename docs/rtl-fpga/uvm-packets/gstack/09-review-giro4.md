# Pacchetti UVM, giro 4: revisione delle ultime correzioni e dello stato finale (24/12/2026)

**Esito: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.** Le correzioni risolvono tutti i rilievi del rapporto 08. I risultati di GitHub Actions sono riportati come sono.
I due bassi sono frasi di `RISULTATI.md`; nessun sì o no cambia.

Rivisto: commit acedb3e0 (con le differenze di 0ab601cd e f9e8ee87) più `RISULTATI.md` non ancora salvato. Il commit a97de00 non esiste nel repository. I segnaposto `@@G4@@` e `@@C4@@` non li ho contati.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, i rilievi del rapporto 08:**

| Rilievo | Prova | Esito |
| --- | --- | --- |
| M1, risposta a 4× con la regola prudente | riletta la prima tabella, la sezione 6 e il paragrafo sui 5,6 µs contro `analysis.txt` | corretto: "per nessun numero di agenti è provato", "la metà dei 10,5" |
| B1, limite di UVM sopra il costo del banco | limite cercato con un terzo programma mio, a passi di 0,001: con 22 agenti 5,57, 14,53 e 19,29; con 4 agenti a 7,8× 14,64 | corretto: `analyze.py` e `analyze.sh` danno gli stessi numeri per ogni motore e numero di agenti (0,01 di differenza in un caso del mio, per il passo) |
| B2, che cosa misurano (a), (b), (c) | rifatto da `measure.csv`: il banco a pacchetti intero costa 36,41 µs | corretto |
| B3, condizione delle stime 7,8× e 10,5× | letta la sezione 5 di `COSTO-CLIENTE.md` | la condizione c'è; resta il B1 qui sotto |
| nota sulla fonte dei 2.416.819 e 583.106 | trovati nei due file citati | corretto |

- **Verificato, i file salvati:** rilanciati `analyze.py` e `analyze.sh`: uscite uguali byte per byte a `analysis.txt` e `analysis_awk.txt`.
- **Verificato, GitHub Actions:** ho riscaricato i log e rifatto il filtro. `3x3`, `3x3f`, `5x5`, `patches-8` (commit 542f3b41) e `lr10-22` (commit 3819439d, come dice il testo) sono uguali byte per byte a quelli in `results/`.

| Corsa | Contato da me | Nel testo |
| --- | --- | --- |
| 3×3; 3×3 con guasti; 5×5; lr10 | 12 su 12; 28 su 28; 9 su 9; 1 su 1, anche ciclo finale ed errori | uguale |
| lr10 | 316.253 cicli, 9.019 operazioni, 0,396 µs per ciclo | uguale (0,40) |
| rovinate, 8 agenti | 421 uguali, 20 diverse: 19 `CAPACITY`, 1 misura 7 (`mem1`); 55 uguali senza errori | uguale |
| rovinate, 1 agente | 438 uguali, 3 diverse: `mem1` e `r161` misura 7, `mem10` `CAPACITY`; 310 senza errori | uguale |
| `checks_seen.py` con le due liste | 44 controlli, 7 fra età e finestre, mai visti uguali: 0 | uguale |

- La corsa `patches-1` su GitHub è **finita durante questa revisione**: 438 su 441, e le 441 righe sono identiche alla lista fatta in casa. `results/patches-1.txt` è ancora quello vecchio (437 righe): va sostituito.
- **Verificato, gli altri numeri di `RISULTATI.md`:** le tabelle delle sezioni 4, 5 e 6, le percentuali, 35% e 14%, 57.863 operazioni, 4,18× a 5,2×, 141 guasti scelti e 300 a caso, 18.944 confronti, i voti dei giri 1-3.
- **Verificato, dati del chip nei file che diventano pubblici:** cercati valori da 16 cifre o più in tutti i file delle due cartelle, in `RISULTATI.md` e nella lista nuova `patches-1`. Tolte le impronte, restano una costante del nostro
  banco di prova e un valore inventato nel rapporto 07. Nessun Verilog del chip nei rapporti. Nella storia di git ci sono solo quelli già dichiarati, nel rapporto 05 al commit 3819439d.
- **NON verificato:** la scelta del 4× da parte di Mirco alle 18:50 (il testo dice dove sta, ma quel thread non l'ho letto; l'ora è compatibile con la fine della misura); le misure di tempo e la conversione della logica, che non ho rifatto;
  "la macchina era ferma, tranne pochi secondi"; le ore della sezione 9; 2,415 della sezione 6 (già rifatto nel giro 3).
- **Passi di gstack:** `review` completa, specialisti fatti da me uno dopo l'altro. Non ho usato telemetria, programmi di gstack, altri agenti o modelli esterni. Nessun file esistente cambiato.

## BASSO
**B1. A 5,2× si riporta solo la metà buona del conto** (sezione 6, dopo la tabella del 4×).
- Il testo dice: "A 5,2× con 22 agenti il caso peggiore con (a) è ancora sopra 4× (4,18, conto del revisore, `gstack/08`)". Lo stesso conto del rapporto 08 continua: con la regola del piano **no**.
- **Prova, rifatta da me:** regola del piano, 22 agenti, 5,2×: mezzo 3,42-3,99, peggiore 2,98-3,25. Il mezzo, che a 5,5× era "aperto" (3,55-4,14), qui è **no**. UVM può costare fino a 3,8 µs, non 5,6.
- Perché conta: 5,2× è la stima bassa di oggi se il programma che manda i dati prima non passa la revisione. *Rimedio:* aggiungere "con la regola prudente no: 3,42-3,99×, e UVM può costare fino a 3,8 µs".

**B2. "Nel numero basso di ogni riga della sezione 6 gli si mette il banco a pacchetti" non vale per tutte le righe** (sezione 4, "Il conto è severo con noi").
- **Prova:** 22 agenti, regola del piano, caso peggiore. I pacchetti costano 10,5 + 6,2 = 16,7 µs, il banco corretto nella sua ripetizione più bassa 13,8. Il conto usa 13,8 e dà 3,08× a 5,5×; con i pacchetti darebbe 3,16×.
- Il numero in tabella è giusto e più severo della frase. *Rimedio:* "il meno caro fra il banco corretto e i pacchetti con la logica a costo zero, che quasi sempre sono i pacchetti".

## Nota, senza voto
- La lista con 8 agenti fatta in casa (`w/v9/patches-8.txt`) ha 28 diverse e non 22. Le 12 righe cambiate riguardano solo il banco **corretto**, costruito lì con un `pk_log.svh` di prima del commit c1d16e2a, che
  scriveva dati anche nelle operazioni che non ne hanno. I pacchetti sono uguali in tutte e due le liste. `RISULTATI.md` usa quella di GitHub, che è giusta. Il banco corretto della misura è costruito con i file di adesso.

## Specialisti
| Passata | Esito |
| --- | --- |
| Correttezza degli script (`analyze`, `checks_seen`, `collect`) | nessun rilievo |
| Prove e casi limite | nessun rilievo |
| Sicurezza e dati pubblici | nessun rilievo |
| Misura e conti | B1, B2 |
| Chiarezza per chi non è tecnico | nessun rilievo sul riassunto in cima: dice le due risposte e perché |
| Trasversale, danni che non si annullano | nessun rilievo |

Pre-Landing Review: 2 issues (0 critici, 0 alti, 0 medi, 2 bassi). Gate edits: none, le ultime correzioni non allentano nessun controllo.

## Voto
| CRITICO | ALTO | MEDIO | BASSO |
| --- | --- | --- | --- |
| 0 | 0 | 0 | 2 |

PULITO
