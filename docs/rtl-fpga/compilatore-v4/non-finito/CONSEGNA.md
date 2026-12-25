# Consegna: compilatore v4 (25/12/2026)

**In breve.** La prima parte è chiusa: pulita per tutti e due i revisori ai giri 19 e 20. I lotti e l'ordine degli invii sono nello stesso codice, provati e misurati; puliti per tutti e due i revisori ai giri 22 e 23. Manca solo la fine della corsa dei cambiamenti a macchina su GitHub Actions.
Tutto sta in `lab/rtl-fpga/compilatore-v4/`: non c'è più codice da ricostruire.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** in quattordici giri (10-23) nessun programma sbagliato; con i lotti spenti i 563 casi fissati della prima parte escono uguali; prove e guasti dei lotti passano.
- **NON verificato:** lo scambio fra FPGA (X) è STIMATO. La corsa intera dei cambiamenti a macchina sul codice di oggi gira su GitHub Actions: finché non è finita non si può dire che ogni istruzione è vista da una prova.

## A che punto è
| Pezzo | Dove | Stato |
| --- | --- | --- |
| Prima parte | `RISULTATI-compilatore-v4.md`, rapporti `gstack/20`-`35b` | chiusa: giri 19 e 20 puliti |
| Lotti e ordine degli invii | `RISULTATI-lotti-invii.md`, piano `PIANO-lotti-invii.md` | chiusi: giri 22 e 23 puliti (`gstack/35`-`38b`) |
| Prove lunghe | `.github/workflows/compiler-v4.yml` | in corso; partono cambiando `github/run.txt` |

## Il prossimo passo, in ordine
1. Quando GitHub Actions finisce: chiudere le righe `NOT SEEN` con una prova o un motivo in `mutants.txt`, e mettere i log in `risultati/`.
2. Chi ha la CL mette la maschera di `memory_mask.py` nei comandi della sintesi: oggi è tutta a 1.

`XRCV`, scadenze e formato v4 aspettano il risultato della sintesi, e **non partono finché Mirco non riapre** (25/12: i lavori in corso finiscono, niente di nuovo). Prima del formato v4 entra l'innesto delle memorie da file (`docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md` sul ramo `claude/agenti`): cambia gli stessi file.

## La cartella `unfinished/`
`lab/rtl-fpga/compilatore-v4/unfinished/` è il lavoro com'era il 24/12/2026: le correzioni del giro 9 e i lotti prima dell'unione. **Non serve più**: tutto è nel codice. Resta perché niente si cancella senza il sì di Mirco.

## Comandi
Come nel LEGGIMI (`lab/rtl-fpga/compilatore-v4/LEGGIMI.md`). Le prove veloci: `python golden.py`, `python coverage_check.py rules`, `python prove.py mano`, `python test_batches.py`.
Un programma compilato di prova si rifà: i file di lavoro grandi (Rocket a 64 core, lr10) non sono nel repo.
