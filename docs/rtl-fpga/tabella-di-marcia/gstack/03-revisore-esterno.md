# Revisore esterno: tabella di marcia (24/12/2026)

**Esito: NON PULITO.** 0 critici, 1 alto, 4 medi, 2 bassi. TM = `TABELLA-DI-MARCIA.md`, P4 = `PIANO-v4.md`.

## Controllato e giusto
Rilanciati `calendar.py`, `calendar.awk`, `clock55.py`: stessi inizi, fini, date e clock dei file salvati e di TM. Costi delle fasi uguali a P4 §7; sintesi 8,43 € e tetto 17,40 € (`costo.py`); Verilator 6 × 2,856 / 1,0855 × 1,22 = 19,26 €; quota: serve dal giorno 36 = 30/01.
Non controllato: niente rete, quindi prezzi AWS e stato della quota dopo il 21/12. Le durate restano stime.

## Rilievi

**1. ALTO. Decisioni riservate a Mirco passano a Claude senza la parola "proposta".**
- P4 r. 474: "Se manca una delle due cose, decide Mirco" (lr10 non ci sta, o il clock non basta). P4 r. 895: "Decide lui anche se lr10 non sta nella FPGA o se il clock non basta". P4 r. 509: il circuito della corsia "solo dopo il sì di Mirco".
- TM r. 22: se non ci sta, "meno core per FPGA", chi: Claude. TM r. 23: se il clock non basta, "clock più alto, corsia, compilatore", senza la sua decisione. TM r. 65: le alternative gratis Claude le fa "senza chiedere"; la corsia costa 0 €. In TM §4 "Serve Mirco" queste decisioni non ci sono.
- TM r. 6 promette: "dove propone qualcosa di diverso c'è scritto **proposta**".
- Correzione: due righe in §4 ("se lr10 non ci sta o il clock non basta: decide Mirco"; "corsia: sì o no") e il richiamo nelle tappe 3 e 4.

**2. MEDIO. Corsia decisa troppo tardi.**
- TM r. 109: si decide "nella tappa 4", cioè dopo la sintesi di lr10. P4 r. 129: deciderla dopo "vuol dire rifare questa sintesi, o le 30". P4 r. 894: "**prima** di quella sintesi".
- Costo non scritto: altra sintesi 9-20 € con un altro sì (P4 r. 836) e 8 giorni di circuito (P4 r. 509), assenti anche da `works.csv`.
- Correzione: decidere prima della sintesi di lr10, oppure tenere la proposta scrivendo questi costi.

**3. MEDIO. Manca un'azione di Mirco per le tappe 5-8.**
- TM r. 24-26: "sì di Mirco alla spesa, poi Claude". TM r. 12: "**Con te:** soldi, comandi su AWS". Si contraddicono.
- P4 r. 216: per i lavori a pagamento "Mirco crea un utente con permessi limitati e le sue chiavi". `FASE0-crediti-quota.md` r. 147: le chiavi "si creano più avanti". `P10-kit-sintesi-piano.md` r. 6: "non lancio niente su AWS: li incolla Mirco". TM §4 non chiede né le chiavi né i lanci.
- Correzione: riga in §4 prima della tappa 5: o crea le chiavi, o lancia lui.

**4. MEDIO. Il tetto di 3.818 € non è tutto.**
- TM r. 87 mette le 5 sintesi e Verilator fuori dallo stimato, ma non dice che sono fuori anche dal tetto. P4 r. 834-836: le 5 sintesi "non hanno una riga nella tabella".
- Conto: 3.818 + 75 + 19 = 3.912 €, senza le altre voci fuori tabella di P4 §7.
- Correzione: scrivere "circa 3.912 €, più le voci a parte di P4 §7".

**5. MEDIO. Due lanci di inizio gennaio non stanno insieme nella quota.**
- TM r. 78-79: Verilator su c7i.16xlarge (64 vCPU) e sintesi di lr10 (m7i.4xlarge, 16 vCPU), tutti e due "Primi di gennaio". Quota Standard 64 (`PIANO-3a.md` r. 232), che conta C e M (P4 r. 238). 64 + 16 = 80 > 64. `lancia.sh` r. 129 in quel caso si ferma con errore. Non costa soldi.
- Correzione: "uno alla volta: prima Verilator, poi, a macchina spenta, la sintesi".

**6. BASSO. "Con 140 MHz il 3× è sicuro o quasi" (TM r. 48).**
- La riga 46 dà 2,9-3,9× a 140 MHz con gli invii alla fine: il caso basso è sotto 3. Sono stime.
- Correzione: "il 3× sulla carta c'è quasi sempre (2,9-5,9×)".

**7. BASSO. Ora in cui si perdono i dati (TM r. 77).**
- 11:35 / 13:35 è `LIMITE_MIN` = 1.055 min; la macchina si cancella a `TETTO_MIN` = 1.100 min: 12:20 / 14:20. Se all'ora limite dice "NON ANCORA FINITA" si deve rilanciare fino ad allora (`raccogli.sh` r. 89): TM non lo dice.
- Correzione: aggiungere l'ora vera e "se non è finita, rilancia lo stesso comando".
