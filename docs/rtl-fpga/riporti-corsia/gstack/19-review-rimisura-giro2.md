# 19 - gstack `review` completa, rimisura dopo le correzioni (23/12/2026)
Oggetto: `RIMISURA.md`, `git diff`, `rimisura.py`, `rimisura.sh`, `frequenza.sh`, `risultati/rimisura/`. "Full review" con `--all-specialists`, fatta in fila da un solo revisore; saltati preambolo, telemetria, domande e voce esterna. **Non rilanciati:** sr1, br1, br6.
PR type: mixed. Database, API, migrazioni, interfaccia, macchine a stati, sicurezza: niente da guardare. Test, affidabilità, manutenzione, prestazioni, semplificazione, casi limite: nessun difetto provato nei programmi. Gate edits: none.

## Provato
- **I 13 rilievi dei rapporti 17 (7) e 18 (6) sono corretti,** tranne un resto del 17 n. 7 (rilievo 1 qui sotto). Aperte tutte le righe citate dal §3: numeri "oggi", righe e percorsi giusti; i tre documenti sono uguali al commit 22287801.
- **`frequenza.sh` rifatto:** uscita identica a `frequenza.txt`; se manca un `.json` si ferma (uscita 2). Conti rifatti a parte: +1,5 / +0,9 / +8,6%, a 240,8 MHz −0,4 / −1,0 / +6,7%, due gruppi −0,1 / −0,5 / +3,9%, corsa lunga +4,6 / −0,6%; 2,39×, 2,08×, 2,10×.
- **§1 contro i `.json`:** tutto torna; il 6 core è uguale al pubblicato in ogni campo tranne i secondi. Conto awk rifatto sui 9 `.tsv`: identico. PicoRV32 k 16 rifatto: 200 / 200 / 160, "uguale", 0 di 16.
- **Soglie 721, 810, 1.914:** già nei rapporti 15 e 16 (08:12-08:13), prima della fine delle corse (08:20-08:37).

## Rilievi
1. **BASSO - `RISULTATI.md` r. 106 (e r. 13) dice ancora che il B 2 da 1.851 "non è contato".** Ora lo è: `br6_k256_Lf4_s4.json`, B 2, 0 spezzati su 2.118, e §1 di `RIMISURA.md`. *Correzione:* togliere 1.851 dall'elenco e scrivere "contato dopo: 0 (`RIMISURA.md`)"; a r. 13 aggiungere "tranne la forma scelta".
2. **BASSO - `RIMISURA.md` r. 47: "i due gruppi li reggono con 0,087 ns".** Vivado ha misurato un gruppo solo; `registri/RISULTATI.md` r. 63 e 247-248 dà i due insieme come STIMATO. *Correzione:* "un gruppo da 4 li regge con 0,087 ns (MISURATO; due insieme STIMATO)".
3. **BASSO - l'elenco "con una nota sola" non segue la nota allargata.** La nota ora comprende i numeri "non contati", ma mancano quelli che `RISULTATI.md` §2 segna così: 16 PicoRV32 (`RISULTATO.md` r. 115-121 e 145-146, tra cui 409) e Rocket a 64 core (`RISULTATO.md` r. 206-210 e 219-234; `registri/RISULTATI.md` r. 31, 82, 109, 120-128). *Correzione:* aggiungere le righe, o scrivere che l'elenco non le comprende.

Pre-Landing Review: 3 rilievi (0 critici). La nota in testa e i numeri nuovi restano giusti: nessuno dei tre cambia un risultato o la scelta di Lf 4.
PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO
