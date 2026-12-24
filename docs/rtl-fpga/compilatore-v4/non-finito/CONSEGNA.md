# Consegna: compilatore v4 (24/12/2026)

**In breve.** La prima parte funziona ed è sul ramo, ma non è chiusa: il giro 9 ha trovato un difetto alto. La correzione è scritta e non ancora rivista. La seconda parte (lotti, invii presto, maschera delle memorie) è scritta, provata e misurata, ma nessuno ha rivisto il codice.
**Il lavoro qui è fermo dal 24/12/2026** per ordine del coordinatore: riparte nel progetto nuovo. Nessun processo è rimasto in corso.
**Non finito sta solo in due cartelle:** `lab/rtl-fpga/compilatore-v4/unfinished/` (codice e log) e questa (`non-finito/`).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato oggi:** le due copie ricostruite da `restore.sh` passano le impronte fissate (559 casi la prima parte, 743 la seconda) e `rules` passa sulla prima.
- **NON verificato:** la correzione del giro 9 non ha avuto né gstack né revisore esterno, e le prove lunghe non sono state rifatte. Il codice dei lotti non è mai stato rivisto. Lo scambio fra FPGA (X) è STIMATO.

## A che punto è
| Pezzo | Dove | Stato |
| --- | --- | --- |
| Prima parte, codice del giro 9 | `lab/rtl-fpga/compilatore-v4/`, commit `a5e90ee0` | rivista 9 volte. Giro 9: gstack 0 / 0 / 1 / 4 pulito, esterno 0 / 1 / 2 / 4 non pulito (`../gstack/19`, `19b`). Nessun programma sbagliato |
| Correzioni del giro 9 | `unfinished/part1-round9/corrections.patch` | scritte, non riviste |
| Seconda parte: codice e prove | `unfinished/part2/compilatore-v4/` | scritta, non rivista. Contiene la prima parte di `a5e90ee0`, senza le correzioni del giro 9 |
| Seconda parte: log e misure | `unfinished/part2/logs/` | MISURATI qui, su 4 core |
| Seconda parte: risultati | `RISULTATI-lotti-invii.md` in questa cartella | bozza: i segnaposto `@...@` sono da riempire |
| Piano della seconda parte | `../PIANO-lotti-invii.md` | chiuso, pulito al giro 5 |

**Il difetto alto.** Il compilatore rifiutava chip validi con poche memorie grandi (anche piene al 21 %). La correzione è in `dividi4.py`: prima di rifiutare prova a sistemare da capo tutte le memorie. I 9 chip portati dai revisori ora compilano e girano come l'interprete. Sui 553 casi fissati di prima non cambia niente.
Nella patch ci sono anche i medi e i bassi del giro 9, 4 prove nuove e 12 guasti nuovi, tutti presi. I documenti nella patch dicono già "193 guasti presi" e "PicoRV32 ricompilato uguale": sono numeri da confermare con le prove del passo 2.

## Il giro 9, a che punto è
- **La revisione è finita**: i due rapporti ci sono (`../gstack/19`, `19b`) e l'esito è "non pulito", per l'alto qui sopra.
- **Le correzioni sono scritte** per l'alto, i medi e i bassi, e provate una per una. Non sono state rilette da nessuno.
- **A metà:** i cambiamenti a macchina su `dividi4` (330 da provare) sono stati fermati, e il log non dice quanti ne erano già passati: vanno rifatti da capo. Gli 11 sfuggiti fino a lì sono in `part1-round9/mutants-dividi4-partial.log`. Due erano già in `mutants.txt` con il nome vecchio della funzione. Per gli altri 9 ci sono prove e casi aggiunti dopo l'avvio di quella corsa, ma non ho ricontrollato che li prendano (`tools/unseen_again.py`): chi sfugge ancora vuole una prova o un motivo in `mutants.txt`.
- **Da fare:** le prove lunghe (`all_tests.sh`, `guasti` con i due gruppi di semi, `errors`, `reasons`), PicoRV32 ricompilato, i log e il conto dei cambiamenti a macchina nei risultati.

## Il prossimo passo, in ordine
1. Applicare la patch e finire i cambiamenti a macchina su `dividi4`.
2. Rifare tutte le prove, ricompilare PicoRV32, aggiornare numeri e log.
3. Giro 10: gstack `review` completa e revisore esterno nuovo, sul diff da `a5e90ee0`. Se è pulito o restano solo bassi: correggere e chiudere la prima parte. Il commit di chiusura serve alla corsia C2.
4. Unire le correzioni nella seconda parte, fare i cambiamenti a macchina sui file nuovi, riempire la bozza dei risultati, poi gstack e revisore esterno sul codice dei lotti.
5. Chi ha la CL mette la maschera di `memory_mask.py` nei comandi della sintesi: oggi è tutta a 1.

`XRCV` e il formato v4 aspettano il risultato della sintesi.

## Comandi per ripartire
Servono KaHyPar 1.3.7, numpy 2.2.6, Python 3.13 e g++ (`lab/rtl-fpga/installa.sh`; qui stavano in `/home/claude/strumenti`).
```
source /home/claude/strumenti/ambiente.sh
lab/rtl-fpga/compilatore-v4/unfinished/restore.sh /tmp/v4work     # due copie di lavoro; il repository non cambia

cd /tmp/v4work/part1/lab/rtl-fpga/compilatore-v4                  # prima parte con le correzioni
python golden.py                                                  # mezzo minuto: 559 uguali
python coverage_check.py rules
python coverage_check.py mutants --modules dividi4                # lungo
python prove.py                                                   # tutte le prove, circa un quarto d'ora

cd /tmp/v4work/part2/compilatore-v4                               # seconda parte
python golden.py                                                  # 743 uguali
python test_batches.py                                            # le prove dei lotti

git apply lab/rtl-fpga/compilatore-v4/unfinished/part1-round9/corrections.patch     # dalla radice: mette le correzioni nella prima parte
```
`coverage_check.py rules` nella copia della seconda parte cerca i piani in `docs/` e lì non li trova: usare `part2/tools/rules.py`. Gli aiuti in `part2/tools/` hanno scritto dentro `/tmp/p2`: prima `ln -s /tmp/v4work/part2 /tmp/p2`.

## Che cosa non è salvato, perché si rifà
I programmi compilati e i file di lavoro (5,7 GB: PicoRV32, Rocket a 64 core, lr10). I log con i risultati sono in `lab/rtl-fpga/compilatore-v4/risultati/` e in `unfinished/part2/logs/`; per rifare il Rocket a 64 core con lo scambio ci vogliono circa 18 minuti.
