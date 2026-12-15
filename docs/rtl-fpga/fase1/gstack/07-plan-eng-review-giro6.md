# gstack plan-eng-review: correzione dopo il revisore esterno, giro 6, e allineamento al piano v4

- Skill: gstack `plan-eng-review`, bersaglio: K1 di `PROGETTO-fase1.md` e posizione dei file. Decisioni "deciso da
  Claude, da rivedere".
- Revisore giro 6 (rilettura di K1-K4): **NON PULITO**, 1 ALTO (ordine delle scritture con porta lettura-scrittura),
  K2, K3, K4 confermati con prove (divisione per zero: Verilator dà 0 in tutti i casi).

## Difesa

Il revisore ha eseguito con Verilator una memoria con 3 porte di scrittura e 1 lettura-scrittura: la porta
lettura-scrittura perde sempre e l'ordine delle porte di scrittura è alfabetico inverso. La regola K1 ("ordine inverso
del testo MLIR") era dedotta da due casi. Difesa non trovata: accettato.

## Sezione 1. Architettura: due forme

- Forma A: dedurre l'ordine da regole sulle versioni di firtool (porte alfabetiche, lettura-scrittura prima).
- Forma B (scelta, L1): v0 rifiuta con errore le memorie con più di una porta che scrive; in S8, se servono, la regola
  si legge dal Verilog di firtool per quella memoria. Motivo: A ha già sbagliato due volte in silenzio; B non può dare
  un risultato sbagliato in silenzio e PicoRV32 e le cache di Rocket viste dai revisori hanno un solo scrittore.

## Allineamento al piano v4 (arrivato sul ramo durante il lavoro, `PIANO-v4.md` sez. 5)

Reality row binding-decisions: il piano v4 fissa `lab/rtl-fpga/installa.sh` (script per tutti i thread) e
`docs/rtl-fpga/contratti/FNX-IR.md` (contratto con padrone la fase 1). Lo script è spostato lì; il contratto si scrive
con il convertitore. Nessun'altra scelta del progetto contraddice il v4.

## Sezioni 2-4

- Qualità: L1 toglie una regola fragile.
- Test: memoria con due scrittori → errore esplicito.
- Prestazioni: nessun cambio.

## Completion summary

1 correzione (L1) + spostamento dello script. Unresolved: 0. Va a un revisore nuovo (giro 7, rilettura).
