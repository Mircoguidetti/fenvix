# Rilettura esterna delle ultime correzioni (commit 3007da8c)

**PULITO.** Critici 0, alti 0, medi 0, bassi 1. Le correzioni fanno quello che dicono e non rompono niente.

## Rilievo provato

### 1. BASSO: il documento dice 109 minuti, le righe salvate nello stesso commit ne dicono 102
- **Dove:** `docs/rtl-fpga/f2-short-run/RISULTATI.md:49`, contro `lab/rtl-fpga/f2-short-run/results/tests.txt:54`. Il documento manda proprio a quella cartella per le righe stampate.
- **Prova:** `git show HEAD:lab/rtl-fpga/f2-short-run/results/tests.txt | grep static` stampa `steps at their maximum 102 min of 120`. La stessa prova, rifatta sul commit, stampa `109 min of 120`.
- **Il numero giusto è 109**, rifatto anche a mano. È vecchio il file: è stato salvato al commit b8b76903, prima di queste correzioni.
- **Correzione minima:** mettere nel commit `tests.txt` rifatto. In `/home/claude/fenvix` c'è già, non ancora in un commit: dice 109 e "57 tests and the sweep: all passed" (letto, non rifatto da me).

## Il blocco sul descrittore 9 (`aws/common.sh:9-12`)
Provato con il vero `common.sh` e un comando di prova:

| Caso | Che cosa succede |
| --- | --- |
| `cat … \| bash`, cioè come `curl … \| bash`, e una seconda copia | la seconda è rifiutata, codice 1; la prima finisce |
| la prima è finita, il file del blocco c'è ancora | la nuova parte: il file da solo non blocca |
| solo la shell uccisa con `kill -9`, un `sleep` figlio ancora vivo | rifiutata finché vive il figlio, poi parte da sola |

- Il blocco resta quando Python esce, perché il descrittore è della shell. Dura quanto lo script.
- Il figlio che dura di più è `aws ec2 wait`, circa 10 minuti: "al più 45 minuti" copre anche questo caso.

**Osservazione, non contata:** se manca `python3`, o se la cartella personale non si può scrivere, il comando si ferma con il messaggio sbagliato "sta già girando in un'altra pagina". Riprodotto in tutti e due i casi. In CloudShell non dovrebbe capitare per Python: [AWS lo dà già installato](https://docs.aws.amazon.com/cloudshell/latest/userguide/vm-specs.html). Si ferma prima di accendere, quindi non si spende. Volendo, in `only_one`: `command -v python3 >/dev/null || die "manca python3"`.

## I tempi
- **90 minuti:** giusti nelle due strade di errore. I dati utente scrivono `$(($(date +%s) + 5400))` e `shutdown -h +90`; `on_machine.sh:140` ha 90.
- **Tetto di 120:** rispettato. Con `on_machine.sh` non scaricato si arriva al più a circa 5 + 90 minuti; negli altri casi `end` non supera mai il tetto.
- **Somma dei massimi:** 109, con i due tempi nuovi: 2 minuti per la barriera e 5 per i cinque gcc dei file host.
- **45 minuti:** 10 + 15 + 10 + 10, giusto (per una macchina).

## I dati utente
Generati con la vera funzione `user_data`: 3.227 byte su 16.384, sintassi giusta (`bash -n`). La riga `END` eseguita dà adesso + 5.400 secondi. Le parti da calcolare sulla macchina restano da calcolare lì.

## I numeri di RISULTATI.md
- **Rilievi per giro:** le sei righe della tabella sono uguali ai sei rapporti in `gstack/`.
- **Guasti:** `faults.txt` ha 91 righe "seen" e `91 of 91`. I 91 testi cercati ci sono ancora, una volta sola ciascuno, nei file corretti. Non ho rifatto i guasti, e il giro salvato è di prima di queste correzioni.
- **127 casi:** giusto, rifatto da me.
- **19,96 kHz, 9,11 µs, 10,43 µs:** giusti.
- **gcc 8.5.0:** lo dice davvero il rapporto esterno del giro 3.

## Prove eseguite
- Le quattro chieste: passate.
- Poi tutte tranne quella con la rete (`network_real_sdk`): 56 prove e i 127 casi di pagina chiusa o errore di AWS, 0 sbagliati.
- La prova del file cambiato ora raccoglie dopo 40 minuti e pretende "RIUSCITA": controlla la correzione dei 90 minuti.

**Non verificato:** AWS vero, CloudShell vera, FPGA vera.

**PULITO**
