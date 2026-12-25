# Revisione gstack prima dell'innesto, giro 4

Skill `review` completa, fatta da un'altra istanza di Claude su a97ec8a1 (base 5bbe2b14). Rapporto accorciato senza cambiare i giudizi.

**NON PULITO: 0 critici, 1 alto, 1 medio, 2 bassi.** "Nel circuito e nei comandi AWS non ho trovato errori. L'innesto però rompe una prova obbligatoria del compilatore."

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| A1 alto | dopo l'innesto `compilatore-v4/test_batches.py masks` si ferma: costruisce il caricatore con `__new__`, senza `picco`, che `controlla_misure` adesso legge. Le 14 prove brevi non lo vedono | oggi `ALL GOOD`; nella copia `AttributeError: 'Caricatore' object has no attribute 'picco'` | con il sì del coordinatore, `v.picco = {}` nella prova: stessi conti di prima (75 e 59), e tre errori messi apposta si vedono. La prova è in `short_tests.sh` |
| M1 medio | dopo l'innesto fallisce anche `lane-compiler/sources.py check`, e non era scritto | nella copia: `changed since the proofs: lab/rtl-fpga/core-v4/modello/carica4.py` | con il sì del coordinatore, impronta riscritta dopo le prove della corsia. Scritto in `RISULTATI.md`, e nelle prove brevi |
| B1 basso | "208 trovati su 208": i cambi sono 207. E `faults_core.txt` dava la base sbagliata per la corsa di GitHub | `len(run_faults.FAULTS)`; date dei commit | corretti; la corsa è stata ricostruita e il suo circuito confrontato con quello dell'innesto: identico |
| B2 basso | `test_aws_finto.sh`, riga 180: a volte dà un errore che non c'è (era già così) | 380 falsi allarmi su 4.000, a macchina carica | corretta: il primo comando adesso scrive una riga sola |

**Rifatto e giusto:** 13 prove brevi su 14, e la quattordicesima (B2) passa rilanciata; `pair-k1` su 32 programmi; le modifiche 4, 5 e 6 delle memorie da file, prima e dopo le nostre; `same_rule.py`; i 179 nomi dei guasti del core; `lane-compiler/tests.py`, 47 su 47.

**Non rifatti:** `pair-k1-256` (fermato dal suo tempo massimo), `space.py`, `space_large.py`, i guasti interi, le 2.042 prove, `fault_in_real_file.py`, i posti di lr10, Rocket e PicoRV32. `specialists/` ha una sola passata, fatta dallo stesso revisore. Codex non è installato: c'è il revisore esterno ([06b](06b-revisore-esterno.md)).
