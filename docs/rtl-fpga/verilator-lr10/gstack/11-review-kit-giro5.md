**Esito: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.**

# Giro 5 sul kit: `review` di gstack (24/12/2026)

**Skill:** `review` di gstack, tutto il contenuto ("full review"), con tutti gli specialisti (`--all-specialists`). La cartella ne contiene uno solo, `cross-cutting.md`: l'ho passato io, senza altri agenti.
**Non fatto, come da incarico:** registro gstack, telemetria, GitHub, correzioni. Il secondo modello è il revisore esterno, lanciato a parte.
**Oggetto:** le correzioni dopo il giro 4: `choose.py`, `choose.awk`, `test_choose.py`, `PIANO.md`, `RISULTATI-KIT.md`.

**In breve:** la correzione del confronto funziona e non ha rotto niente. Resta un punto in cui codice e piano non dicono la stessa cosa: l'avviso di macchina disturbata salta le cose che hanno avuto una corsa fuori tempo.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le vecchie prove rifatte, `test_choose.py 300`, `test_bench.sh` (17 casi), tre copie con la correzione tolta, due giri completi di `bench.sh` con strumenti finti, il §3 del piano contro il codice, le frasi cambiate nei due documenti.
- **NON verificato:** niente è girato su AWS. `test_fake_aws.py` e `test_machine.sh` non sono stati rilanciati: i file di `aws/` hanno date precedenti al giro 4. Articolo di Parendi e listino AWS non riaperti. La corsa a tempo su lr10 era ancora accesa e non l'ho toccata.

## I rilievi del giro 4
| Rilievo | Stato | Prova |
| --- | --- | --- |
| gstack 2 e revisore esterno (MEDIO): una corsa fuori tempo toglie dal confronto una mediana già misurata | **Chiuso** | Con `bench.sh` e strumenti finti, terza finale di `full-pgo` bloccata: ora `REFERENCE 13.6500`, 5,5× = 75,08 (prima 11,55 e 63,53). Prova del revisore esterno: ora 12,9 e 70,95 (prima 12,5 e 68,75). Con "sbagliata" al posto di "fuori tempo" resta 11,55, come vuole il piano |
| gstack 1 e revisore esterno: opzione lenta in tutte e 3 le corse | **Chiuso, dichiarato** | Punto 9 del piano e §4 di `RISULTATI-KIT.md` |
| gstack 3 e revisore esterno: "non manca niente", corsa di controllo | **Chiuso** | Il testo ora dice che è provata solo con strumenti finti |
| gstack 4: "17 casi, tutti visti" | **Chiuso** | "16 guasti, più un giro senza guasti": giusto |
| Revisore esterno: 519 e 423 secondi | **Chiuso** | Sono due corse diverse. Quella da 519 s ha davvero `--x-assign 0` e 4 thread |
| Revisore esterno: "velocità più alta" | **Chiuso** | Ora dice "la mediana più alta di tutta la misura" |
| Revisore esterno: righe tagliate a 300 caratteri | **Lasciato, scritto** | Tabella delle revisioni del piano |

## Rilievi nuovi
| N | Voto | Dove | Che cosa | Correzione |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | `choose.py`, `report()`, ciclo di `speeds`; `choose.awk`, ciclo di `kind`; PIANO §3 punto 9 | **L'avviso di macchina disturbata tace proprio dopo una corsa fuori tempo.** Il piano dice "se due corse uguali, in qualunque tappa, distano più del 10%, il kit scrive quali". Il codice salta tutte le corse di quel gruppo. Ora le stesse corse contano per il confronto, ma non per l'avviso | Nell'avviso contare tutte le corse giuste, anche dei gruppi fuori tempo, e nominare quelli in cui una corsa giusta è seguita da una fuori tempo. Oppure scrivere l'eccezione nel punto 9 |
| 2 | BASSO | PIANO, "La domanda" | **Frase rimasta alla regola vecchia.** Dice che il 5,5× si conta "sul più veloce fra questo numero e i 9,27 kHz". Per il punto 10 conta la mediana più alta di tutta la misura. Nella prima prova qui sopra il numero è 11,55 e il confronto è 13,65: con la frase si avrebbe 63,53, con la regola 75,08 | "si conta come dice il §3, punto 10" |

### Prove del rilievo 1
I due programmi danno la stessa risposta in tutti i casi.
- **Corse giuste lontane fra loro.** Guida 28 fissato: giro largo 12, scelta 7 / 7,1 / 7,2, controllo fuori tempo; `full-pgo` 8. Esce `REFERENCE 9.2700` e `UNSTEADY|nothing`, con 12 contro 7 nella stessa configurazione. In una copia che conta tutte le corse giuste esce `guide-28-pinned 7.0000-12.0000`.
- **Opzioni.** `full-pgo` 13 / 15,6 / 9, poi una finale fuori tempo. Esce `REFERENCE 13.0000` e `UNSTEADY|nothing`. Nella copia esce `full-pgo-28-pinned 9.0000-15.6000`.
- **Giro completo con `bench.sh`.** Guida 20 fissato fa 4 corse a 10,5, poi il controllo si blocca. Esce ancora `UNSTEADY|nothing`.

**Perché non è ALTO.** Il risultato non è muto: escono `ERROR|run ... stopped` e `MISSING|the number is "at least"`, e tutte le corse restano stampate. Serve una corsa oltre 360 s, cioè sotto circa 1,25 kHz. Le prove nuove di `test_choose.py` con una corsa fuori tempo guardano solo il confronto, non l'avviso: per questo non lo vedono.

## Controlli senza rilievi
- **Le due scritture della regola:** uguali sui casi noti, su 300 file a caso e su tutti i miei file.
- **Le prove nuove servono:** tolta la correzione da `choose.py`, da `choose.awk` o da tutti e due, `test_choose.py` fallisce ogni volta.
- **Resto del §3 (punti 1-8 e 10):** codice e piano dicono la stessa cosa. Un gruppo con meno di 3 corse giuste (5 per le finali) non entra nel confronto.
- **25 corse vere del 3×3:** il kit di oggi ridà le righe salvate in fondo al file (30,7249 e 168,99).
- **Tabella delle revisioni del piano:** i conti dei giri 2, 3 e 4 sono uguali ai rapporti.
- **Numeri cambiati o vicini alle correzioni:** 423 s, 7,5 GB, 966 s, 387 s, 1.519 s, 0,78 e 1,01 kHz, 21,5 e 30,7 kHz, 4.520 e 2.190: uguali ai file.
- **Danni che non si annullano** (`cross-cutting.md`): le correzioni non toccano soldi, macchina o segreti.
- **Prove allentate** (`gate-integrity.md`): nessuna trovata; non c'è una versione precedente in git con cui confrontare.

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. `Gate edits: none: sola lettura`.

PULITO
