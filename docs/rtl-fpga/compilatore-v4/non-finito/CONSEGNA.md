# Consegna: compilatore v4 (25/12/2026, aggiornata il 28/12)

**In breve.** La prima parte è chiusa: pulita per tutti e due i revisori ai giri 19 e 20. I lotti e l'ordine degli invii sono nello stesso codice, provati e misurati; puliti per tutti e due i revisori ai giri 22 e 23. La corsa intera delle prove su GitHub Actions è finita e letta. Di qui non resta niente da fare. **Il lavoro dopo, A3 (il programma vero del core v4 per più FPGA), è fatto** in `lab/rtl-fpga/multi-fpga/`, che usa questa cartella senza cambiarla.
Tutto sta in `lab/rtl-fpga/compilatore-v4/`: non c'è più codice da ricostruire.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** in quattordici giri (10-23) nessun programma sbagliato; con i lotti spenti i 563 casi fissati della prima parte escono uguali; prove e guasti dei lotti passano.
- **NON verificato:** lo scambio fra FPGA (X) è STIMATO. La corsa intera dei cambiamenti a macchina è sul commit `79b2b5df`, prima dell'innesto delle memorie da file: le righe nuove di quell'innesto le ha provate chi l'ha fatto (`docs/rtl-fpga/memory-images/INNESTO-A.md`), tutte insieme non sono state rifatte.

## A che punto è
| Pezzo | Dove | Stato |
| --- | --- | --- |
| Prima parte | `RISULTATI-compilatore-v4.md`, rapporti `gstack/20`-`35b` | chiusa: giri 19 e 20 puliti |
| Lotti e ordine degli invii | `RISULTATI-lotti-invii.md`, piano `PIANO-lotti-invii.md` | chiusi: giri 22 e 23 puliti (`gstack/35`-`38b`); riletture finali pulite (`39`-`40b`) |
| Prove lunghe | `.github/workflows/compiler-v4.yml` | finite il 25/12, log in `risultati/`; ripartono cambiando `github/run.txt` |

## Il prossimo passo, in ordine
1. Chi ha la CL mette la maschera di `memory_mask.py` nei comandi della sintesi: oggi è tutta a 1.

`XRCV`, scadenze e formato v4 (A3) sono fatti: `lab/rtl-fpga/multi-fpga/`, risultati in `docs/rtl-fpga/multi-fpga/RISULTATI.md`. Che cosa sapere prima di toccarli: [`../PASSAGGIO.md`](../PASSAGGIO.md).

## La cartella `unfinished/`
`lab/rtl-fpga/compilatore-v4/unfinished/` è il lavoro com'era il 24/12/2026: le correzioni del giro 9 e i lotti prima dell'unione. **Non serve più**: tutto è nel codice. Resta perché niente si cancella senza il sì di Mirco. Lo stesso vale per `RISULTATI-lotti-invii.md` in questa cartella: è la bozza del 24/12, quella buona è una cartella più su.

## Comandi
Come nel LEGGIMI (`lab/rtl-fpga/compilatore-v4/LEGGIMI.md`). Le prove veloci: `python golden.py`, `python coverage_check.py rules`, `python prove.py mano`, `python test_batches.py`.
Un programma compilato di prova si rifà: i file di lavoro grandi (Rocket a 64 core, lr10) non sono nel repo.
