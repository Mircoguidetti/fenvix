# K1, giro 4, skill gstack `review` completa: **PULITO**

Commit 5d2945c3. Riviste le correzioni del giro 3 e il conto delle taglie grandi (contro 1a405848), nel contesto di K1 (contro 653ecef1). **0 critici, 0 alti, 0 medi, 1 basso.**

I rilievi del giro 3 sono chiusi. Le correzioni non introducono errori gravi. Le prove ancora "in corso" in `RISULTATI.md` non erano finite: questo "pulito" non le sostituisce.

## Rilievo

### 1. BASSO: `LEGGIMI.md` non dice che con la taglia sbagliata non si decide
- **Dove:** `lab/rtl-fpga/core-v4-shell/LEGGIMI.md:61-63`. La riga 61 elenca "in quest'ordine" come si legge la corsa, e al punto 2 dice "build fermata dal tempo massimo: NON RIESCE". Il caso nuovo di `regola.py:254-255` viene prima di quel punto e lì non c'è. La riga 63 scrive solo l'altra eccezione, i core diversi da 64.
- **Prova** (`/tmp/rev10-w.py`): chiesti 8 × 8 core con memoria in 2, contati 64 con memoria in 64, build fermata dal tempo massimo dopo `post_place`, comando con 1. Seguendo il documento: "NON RIESCE", e con 1 la tabella dice "strada B". Il programma: "NON SI DECIDE NIENTE: core, memorie o URAM contati nel circuito non sono quelli chiesti".
- **Peso:** sbaglia solo il documento. Il programma risponde bene e spiega il perché.
- **Correzione:** una riga in più sotto la 63, per esempio: "**Se core, memorie o URAM contati non sono quelli chiesti** il programma dice NON SI DECIDE NIENTE, anche a 64 core e comunque sia finita la build". La riga 61 non si tocca: `regola.py --prova` la confronta alla lettera.

## I rilievi del giro 3

| Rilievo | Stato | Come l'ho controllato |
| --- | --- | --- |
| Esterno 1 (MEDIO): uno spazio in più riporta alla tabella dei 64 core | **chiuso** | 6.048 combinazioni di fine corsa, taglia, conto e numero di rifatte: mai "strada B", "si rifà la sintesi", V4, SOTTO o INCERTO con core diversi da 64 o taglia sbagliata. Su quelle con la riga della taglia, 5 modi di rovinarla (spazi, tabulazione, caratteri invisibili): stessa risposta. Tolta la correzione in una copia, `--prova` fallisce |
| Esterno 2 (BASSO): `test_macchina.sh` non provava il caso | **chiuso** | il caso nuovo `fino_opt` passa a 4 × 2, 8 × 8 e 18 × 18. Con il `regola.py` di 187ee8ad, quello con l'errore, `fino_opt` **fallisce**: quindi lo vede |
| Esterno 3 e skill 1 (BASSO): riga 63 di `LEGGIMI.md` | **chiuso** | adesso nomina `FNX\|taglia` e `FNX\|taglia_costruita` |
| Esterno 4 (BASSO): 64 core e maschera sbagliata, la regola decideva | **chiuso** nel programma | prima "strada B", adesso "NON SI DECIDE NIENTE". Il testo cercato è quello che scrive `rapporti.tcl:262`, e il taglio a 150 caratteri non lo tocca. Tolta la correzione, `--prova` fallisce. Resta il documento (rilievo 1) |
| Skill 2 (BASSO): cartella da 400 MB se una taglia non si prepara | **chiuso** | la funzione vera `main`, con una preparazione finta: fallisce la prima, la seconda o tutte e due, in ordini diversi. Non resta nessuna cartella |

Con 64 core, e con le righe nel formato del 24/12, le risposte sono identiche a quelle del `regola.py` di 653ecef1.

## Il conto delle taglie grandi (`space_large.py`)
- **La retta da 64 a 128 core è lecita per le memorie:** in `fnx4_raccolta.sv` e `fnx4_consegna.sv` nessuna memoria dipende dal numero di core. Lo confermano i registri già presenti in `/tmp`: raccolta 39 Block RAM con 4, 64 e 128 core; consegna 46 con 64 e 128. La consegna con 4 l'ho rifatta io: 46.
- **Il giudizio funziona** (`/tmp/rev10-sl.py`, numeri inventati): con numeri coerenti passa, e a 324 core dà 4,5 × 324 + 102 = 1.560 Block RAM, il 92,9 % di quelle libere. Cinque numeri rovinati apposta (consegna 32, 64 e 128, raccolta 256) lo fanno fallire tutti. Un sesto, la raccolta da 4 core con il 30 % di LUT in meno, non lo fa fallire: è giusto così, perché la differenza (circa 1.300 LUT nella realtà) finisce in "what is left of the 2 x 2" e pesa lo 0,1 % del chip.
- **Non provato:** se con i numeri veri le rette stanno dentro il 5 %. Se non ci stanno, il programma lo dice e finisce in errore.

## Altre prove
- `regola.py --prova`, `fai_aws.py --controlla` (7 file, 22 della corsa), `make_rtl.py --check`, `prova_rapporti.py` (16 errori su 16): passano.
- **Workflow:** la spiegazione regge leggendo `yowasp_runtime`: ogni avvio che non trova la copia compilata la riscrive sullo stesso file, senza blocco, mentre altri la leggono. Che sia questa la causa delle fermate di `space.py` e `stima_yosys.py` su GitHub **non è provato**: lo dirà la prossima corsa. `space_large.py` invece si era fermato dentro Yosys, sulla consegna.
- **Riga 6 della tabella** ("0 sbagliati" anche per il core di prima e le memorie a caso): nella corsa 51701565621 le 2 parti `pair` e le 2 `random` sono riuscite. Da quel commit, 9dc83739, nessun file del circuito è cambiato.
- I file toccati da K1 sono fra quelli permessi. Nessuna chiave o password nel diff.

## Note, non sono rilievi
- `space_large.py` dice "about 10 minutes". Su questa macchina, carica, la consegna a 128 core da sola ha preso 498 secondi e la CL 5 × 5 784. Conviene scrivere il tempo vero quando la prova finisce.
- In `prova_design.py` la pulizia scatta solo con `RuntimeError`, l'unico errore che `prepara` lancia di suo. Con un altro errore la cartella resta.

## Che cosa non ho provato
Sintesi di CL intere, `space.py`, `space_large.py`, `stima_yosys.py` e `run_faults.py` interi; gli altri casi di `test_macchina.sh`; `test_aws_finto.sh` e `test_collect.py`, che questo giro non cambia; `prova_design.py` intero con Yosys; Vivado vero, che gratis non si può.

## Come ho lavorato
Skill `review` per intero, sola lettura: diff, chi usa i file cambiati, prove allentate (`gstack-gate-diff`: 1 pezzo in elenco, nessuno segnalato), ruolo trasversale (`cross-cutting`, l'unico specialista della skill installata). L'ho fatto io in sequenza, come chiesto: non è un secondo lettore indipendente. Codex non è installato.
Domande della skill: una sola, se mandare statistiche d'uso a gstack. Non ho attivato niente, le statistiche restano spente: qui **non** ho seguito la raccomandazione, perché manderebbe dati fuori. Il registro di gstack non l'ho scritto. Modifiche alle prove (Gate edits): nessuna.
`/tmp/rk3` non è cambiato. Le mie copie sono in `/tmp/rev10` e `/tmp/rev10-*`. Nessuna spesa, nessuna macchina accesa.
