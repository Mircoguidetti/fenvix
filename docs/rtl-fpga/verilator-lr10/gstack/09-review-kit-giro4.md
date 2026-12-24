**Esito: PULITO. 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO.**

# Giro 4 sul kit: `review` di gstack (24/12/2026)

**Skill:** `review` di gstack, tutto il contenuto ("full review"), con tutti gli specialisti (`--all-specialists`). La cartella ne contiene uno solo, `cross-cutting.md`: l'ho passato io, senza altri agenti.
**Non fatto, come da incarico:** registro gstack, telemetria, GitHub, correzioni. Il secondo modello è il revisore esterno, lanciato a parte.
**Oggetto:** `lab/rtl-fpga/verilator-lr10/`, `../PIANO.md` e `../RISULTATI-KIT.md`.

**In breve:** i rilievi del giro 3 sono chiusi. La regola nuova ha ancora due casi in cui il confronto esce più basso del dovuto. Uno è muto, l'altro è segnalato con "almeno".

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le prove del kit, due guasti messi apposta in una copia, la regola di scelta su file fatti da me e sulle 25 corse vere del 3×3, i numeri di `RISULTATI-KIT.md` contro i file.
- **NON verificato:** niente è girato su AWS. Il caso `stopped` di `test_machine.sh` non è stato lanciato, come da incarico. Non ho riaperto l'articolo di Parendi, il listino AWS e la pagina dell'immagine Ubuntu. La corsa a tempo su lr10 era ancora accesa e non l'ho toccata.

## I rilievi del giro 3
| Rilievo | Stato | Prova |
| --- | --- | --- |
| gstack 1 e revisore esterno (ALTO): disturbo in scelta o opzioni non visto | **Chiuso per i casi segnalati** | Rifatti: opzioni a metà velocità con controllo lento, `full-pgo` 8 / 15,6 / 7, scelta a 5-6 e finali a 12. Ora esce sempre `UNSTEADY\|the number may be too low`. Resta il rilievo nuovo 1 |
| Revisore esterno: riferimento più basso di una mediana già misurata | **Chiuso** | `full-pgo` 12,2 poi 11,6: riferimento 12,2 (`test_choose.py`). Resta il rilievo nuovo 2 |
| gstack 2 e revisore esterno: più macchine | **Chiuso** | Il punto 10 dice "il più alto dei loro confronti" |
| gstack 3 e revisore esterno: resoconto 3×3 vecchio | **Chiuso** | Il kit di oggi, sulle stesse 25 righe, dà proprio le righe in fondo al file |
| gstack 4: modo dei thread nella corsa di prova | **Chiuso** | Messo "automatico" fisso in `train` in una copia: `good` ora fallisce |

## Rilievi nuovi
| N | Voto | Dove | Che cosa e prova | Correzione |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | PIANO §3 punto 9; `choose.py` (`report`), `choose.awk` | **Se tutte e 3 le corse di un'opzione sono lente allo stesso modo e il controllo no, il kit tace.** Prova: guida 12, `full-pgo` 7 / 7 / 7 (vero 15,6), controllo 12, finali 12. Escono `REFERENCE 12.0000`, 5,5× = 66, `UNSTEADY\|nothing`, `MISSING\|nothing`. Il valore giusto era 85,8. Stesso silenzio con `thread-pgo` lento. L'errore è a nostro favore. Il piano dichiara questo limite solo per il giro largo. Non è più grave perché il disturbo deve coprire proprio quelle 3 corse e finire prima del controllo, e non ho prove che succeda sul server | Scrivere il limite nel punto 9 e in `RISULTATI-KIT.md` §4. Oppure una corsa di controllo dopo ogni configurazione |
| 2 | MEDIO | PIANO §3 punti 6 e 10; `choose.py` (`groups`), `choose.awk` (`look`) | **Una corsa fuori tempo cancella dal confronto una mediana già misurata.** Il punto 10 promette che un disturbo non può abbassare il confronto "sotto una velocità che Verilator ha già fatto". Prova con `bench.sh` e strumenti finti: `full-pgo` fa 5 corse giuste a 13,65, la terza finale si blocca. Esce `REFERENCE 11.5500`, 5,5× = 63,53 invece di 75,08, sotto la scritta "the highest of the medians of this run". Lo stesso succede se è la corsa di controllo a non finire: "guida" sparisce e il riferimento scende da 12 a 9,27. Non è più grave perché escono `ERROR\|run` e "at least" | Per `REFERENCE` contare anche le mediane complete dei modi fuori tempo: quelle corse erano giuste. Restano fuori solo i programmi con risultato sbagliato |
| 3 | BASSO | `RISULTATI-KIT.md` §1, riga "Cinque configurazioni" | **"Non manca niente" è del resoconto vecchio.** Il file citato, con la regola di oggi, finisce con `MISSING\|the number is "at least"\|control` e `UNSTEADY`. La corsa di controllo è stata provata solo con strumenti finti, e il documento non lo dice | Scrivere: 25 corse su 25 giuste; la corsa di controllo è nata dopo ed è provata solo con strumenti finti |
| 4 | BASSO | `RISULTATI-KIT.md` §1, riga "Guasti" | **"17 casi, tutti visti" conta anche il giro senza guasti.** `test_bench.sh` ha 17 casi, ma `good` non ha nessun guasto: i casi con un guasto sono 16 | "16 guasti, tutti visti, più un giro senza guasti" |

## Controlli senza rilievi
- **Prove del kit:** `test_choose.py 200`, `test_bench.sh` (17 casi), `test_fake_aws.py` (19 + 15 + 1 = 35 casi), `test_machine.sh` (7 casi su 8): passano.
- **Corsa di controllo:** tolta da una copia, il caso `good` fallisce. Se manca, il kit scrive "almeno".
- **Le due scritture della regola:** stessa risposta anche su tutti i miei file.
- **Numeri di `RISULTATI-KIT.md`:** tempi e memoria di lr10, 0,78 e 1,01 kHz, 21,5 e 30,7 kHz, 4.520 e 2.190, tabella dei costi, circa 19 € della tabella di marcia: uguali ai file. 25 corse: 2 + 6 + 12 + 5.
- **Impronte di lr10:** le tre corse salvate sono uguali a `corsa-s8192.txt`.
- **Conto delle corse del piano:** 16 + 12 + 12 + 1 + 5 + 2 = 48 (50 su c8a), giusto.
- **Pacchetti e commit:** i 15 pacchetti sono nell'elenco di Ubuntu 24.04; il commit di Verilator è quello di `v5.054`.
- **Soldi e macchina accesa:** `cost.py` torna con la tabella. I file di `aws/` hanno date precedenti alle correzioni di questo giro. Riletti freni, allarme e raccolta: nessun percorso oltre il tetto.
- **Segreti:** ricerca di chiavi e token: niente.
- **Prove allentate** (`gate-integrity.md`): nessuna.

`Pre-Landing Review: 4 issues (0 critical, 4 informational)`. `Gate edits: none: sola lettura`.

PULITO
