# Revisione esterna 3: kit della seconda corsa breve (HEAD a1a12974)

**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 3.
Non ho trovato nessun caso provato in cui resti una macchina accesa, si perda o si falsi una misura, o esca un "RIUSCITA" falso.

## Rilievi provati

### 1. BASSO: se un file non arriva sulla macchina, le due ore scritte da `launch.sh` sono sbagliate
- **Dove:** `aws/on_machine.sh:140` (`HOLD_MIN=60`) e i 3600 secondi / `shutdown -h +60` dei dati utente (`aws/launch.sh:31-32`), contro `aws/launch.sh:115-117`, che calcola le ore con 90 minuti.
- **Che cosa succede:** la riga START esce prima dello scarico. `launch.sh` promette la prova dell'allarme fino a 60 minuti dopo e i risultati fino a 90. Se poi manca un file, la macchina si spegne dopo 60: la prova si può fare solo per i primi 30.
- **Prova (AWS finto, `misura.c` cambiato):** START alle 13:55, `launch.sh` scrive "NON DOPO LE 14:55 ... Dopo le 15:25 si possono perdere anche i risultati". La macchina scrive `FNX|END|0min|file|rows=3|errors=1|off=...`, cioè 59,99 minuti dopo la partenza. `collect.sh` lanciato al minuto 40, quindi dentro l'ora promessa: "NON FATTA: la macchina si spegne da sola fra meno di 30 minuti".
- **Danno:** piccolo. In quel caso le misure non ci sono comunque, e il comando consiglia di tornare dopo 10 minuti. Si perde solo la prova dell'allarme.
- **Correzione minima:** 90 al posto di 60 in `on_machine.sh:140`, 5400 e +90 nei dati utente.

### 2. BASSO: due compilazioni non hanno un tempo massimo, ma i testi dicono che ogni passo ce l'ha
- **Dove:** `aws/on_machine.sh:97` (gcc della barriera) e `:132` (`(link_host)`, cinque gcc) partono senza `limit`. Il commento alla riga 4 dice "Every step has its own time limit"; PIANO §2 e RISULTATI §3, prova 4, dicono "ognuna ha un tempo massimo".
- **Prova:** lettura del codice. La prova `static` somma `FAKES_MIN` ma non `link_host`.
- **Danno:** quasi nessuno: sono compilazioni brevi, sono gli ultimi passi e i freni a 120 minuti restano.
- **Correzione minima:** `limit "$GCC_MIN"` davanti ai gcc delle due funzioni.

### 3. BASSO: "al più 40 minuti" può essere 45
- **Dove:** `aws/common.sh:11`.
- **Prova:** i massimi di `collect.sh` sono 10 (`WAIT_END_MIN`) + 15 (`ALARM_READY_MIN`) + 10 (`JUDGE_MIN`) + 10 (`aws ec2 wait instance-terminated`, 40 controlli ogni 15 s) = 45.
- **Correzione minima:** scrivere 45.

## Osservazione NON provata (non è un rilievo)
**Il blocco delle due pagine dipende da `flock`.** `common.sh:11` lo salta senza dirlo se `flock` manca, mentre PIANO §3 dice "il secondo si ferma subito".
- **Che cosa so:** `util-linux` e `util-linux-core` non compaiono nella colonna Container della [tabella dei pacchetti di Amazon Linux 2023](https://docs.aws.amazon.com/linux/al2023/ug/al2023-container-ami.html), e la [pagina dei programmi di CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/vm-specs.html) non nomina `flock`.
- **Che cosa non so:** se nella CloudShell vera c'è. Non si può vedere senza un account.
- **Effetto provato togliendo `flock` in una copia:** con due pagine insieme, 6 giri su 6 danno "NON FATTA", anche con l'allarme buono (3 su 3). Mai un "RIUSCITA" falso, e nessun allarme rimasto. Si perde solo la prova.
- **Rimedio da una riga:** prendere il blocco con Python, che CloudShell ha di sicuro: `python3 -c 'import fcntl; fcntl.flock(9, fcntl.LOCK_EX | fcntl.LOCK_NB)'`. Il descrittore 9 è della shell, quindi il blocco resta.

## Che cosa ho provato
- **Prove del kit, rifatte nella mia copia:** passate le 56 prove, in più gruppi. NON rifatti: il giro delle 127 interruzioni, la prova con la rete, i guasti (`run_faults.py`). Per quelli ho letto il codice e, per i primi due, `results/tests.txt`.
- **Sequenze nel tempo non coperte dalle prove (AWS finto modificato in una mia copia):**

| Caso | Esito |
| --- | --- |
| la storia dell'allarme arriva 3 minuti dopo | RIUSCITA, uno scatto solo |
| risposta dello scatto persa, storia in ritardo di 2 minuti, macchina che si spegne dopo 1 o 3 | RIUSCITA (due scatti, stesso codice) |
| pagina chiusa allo scatto, ritorno subito, dopo 20 o dopo 70 minuti | RIUSCITA |
| spegnimento che dura 14 minuti | nessun esito finché non è finito, poi RIUSCITA |
| azione "riuscita" ma macchina accesa dopo 10 minuti | NON RIUSCITA, poi terminata |
| storia in ritardo di 12 minuti | "NON FATTA" con l'allarme buono: errore prudente. Non ho nessuna prova che AWS tardi così tanto |
| `launch.sh` chiuso all'accensione, all'allarme o durante l'attesa, ritorno dopo 2, 5 o 12 ore | chiude tutto, non resta niente |

- **Macchina vera, il punto che RISULTATI dà per non verificato:** con **gcc 8.5.0 e glibc 2.28** (immagine Docker ufficiale `gcc:8.5.0`, stesse versioni di Rocky 8) si compilano gli strumenti di AWS, `misura`, `barriera` (gira con 8 thread), i programmi delle FPGA finte e i file host collegati alla libreria di AWS: tutti codice 0. Con la **bash 4.4.20 di Rocky 8.10** tutti i comandi in `aws/` hanno la sintassi giusta. Non è la macchina di AWS, quindi la corsa resta la prova finale.
- **Fatti di AWS controllati:** [CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html) chiude dopo 20-30 minuti senza tasti e tiene la cartella personale per regione; l'allarme che termina una macchina [vuole il ruolo](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/UsingAlarmActions.html) `AWSServiceRoleForCloudWatchEvents`, creato con il comando usato qui; la [storia](https://docs.aws.amazon.com/goto/WebAPI/monitoring/DescribeAlarmHistory) resta anche a allarme cancellato e senza opzioni dà gli allarmi su metrica. La stessa tabella di Amazon Linux elenca `tzdata` nell'immagine per contenitori: serve per l'ora italiana.
- **Numeri rifatti a mano:** 9,11 e 10,43 µs, la tabella a 9,27 kHz, −12,4% / +18,0%, 1,06%, circa 3,60 € senza `collect.sh`: giusti.

## Che cosa resta non verificabile gratis
Il motivo di spegnimento e le parole della storia che lascia un allarme vero. Se sono diversi da quelli previsti l'esito è "DA LEGGERE", non un esito falso. I documenti lo dicono già.

## Verdetto
**PULITO**: zero critici e zero alti provati.
