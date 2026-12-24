# plan-eng-review: che cosa sblocca E2 (24/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-24-12-e2.md`, ramo al commit 917fbee9.

## Scope
Chi riporta i cambi del §3 di E2 e quando; quali lavori sblocca E2; i testi. Solo lettura, più una prova in una copia. Ambito accettato.

## Architecture
- In W aspettano E2 tre lavori: K1, E3, H1. Nessuno dei tre aspetta un thread in corso. Il riporto non è in W, ma L2 ne ha bisogno: segnalato.
- **Riporto e K1 nella stessa mano, in fila.** La coda degli `XSEND` è in `fnx4_core.sv`, lo stesso file di E2, e la maschera passa dal top e da `fai_aws.py`, che il riporto cambia. Due thread si scontrerebbero.
- **Riporto adesso, non dopo i thread in corso.** L'unico che usa il core vero cambia a testo solo passo e consegna, che non si toccano. Provato in una copia: 7 prove su 7 con il core nuovo. Aspettare vorrebbe dire fermare la catena della prossima sintesi per un rischio misurato a zero.
- **E3 in una cartella nuova, innesto per ultimo.** Tocca top e comandi AWS, come il lavoro 1: il confine è la riga in testa ai risultati di `cl-v4-merge`. Il controllo delle 15 aveva scartato E3 in anticipo perché il confine fra i due orologi dipendeva da E2; ora E2 c'è.
- **H1 in una cartella nuova, da un commit fissato.** Il nucleo `runtime-host/` resta com'è: lo leggono i thread delle memorie da file. Prima di chiudere rifà le prove sul circuito del giorno.
- Alternativa scartata: un thread solo per riporto, K1 ed E3. Più semplice, ma E3 perderebbe 1-2 giorni di attesa senza motivo.
- Alternativa scartata: far fare il riporto a K1 lavorando su altre copie. È quello che ha creato il debito di oggi.
- Alternativa scartata: riaprire il thread di E2. La lista è scritta e provata dai suoi revisori; un thread nuovo la verifica da capo.

## Code quality
Dopo il riporto il circuito sta in un posto solo. La copia di E2 cambia nome invece di sparire: rispetta "mai cancellare", e chi la cercasse si ferma.

## Tests
La prova che conta nel riporto è la 2: un guasto nel file vero deve far fallire le prove. Senza, si potrebbe avere "tutto giusto" sulla copia vecchia (trappola trovata dai revisori di E2). Nei comandi AWS, la 3: con il top vecchio ci si ferma prima di spendere.
In E3 la 3: elenco automatico dei fili che attraversano, perché una simulazione da sola non vede un sincronizzatore mancante.

## Performance
Block RAM a 324 core: 102 % dopo E2, 92 % dopo K1 (STIMATO, `CONTROLLO-24-12-sintesi.md`). Clock che serve a 324 core: 190-198 MHz.
GitHub Actions è pieno: i tre lavori cominciano nel container.

## NOT in scope
Lanciare lavori o sintesi, scrivere ai thread, cambiare W o la tabella di marcia, scegliere 324 o 266 core, accorciare la coda, le righe per fare l'immagine AWS.

## What already exists
`make_rtl.py` con le sostituzioni esatte, tutte le prove di E2, `memory_mask.py`, `exchange_platform.c`, `fnx_backend.h`, il disegno di H1. Si riusano.

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Sintesi pagata con il top vecchio | lavoro 1, prova 3 |
| Prove che guardano la copia vecchia | lavoro 1, prova 2; la copia cambia nome |
| `regola.py` non legge più la sintesi del 24/12 | lavoro 1, prova 4 |
| Riporto a metà sul ramo | un salvataggio solo, regola nel testo |
| Un segnale passa fra i due orologi senza modulo | lavoro 2, prova 3 |
| Programma host tarato su un circuito già cambiato | lavoro 3, prova 8, e misure lette dai registri |

## Corsie
| Lavoro | Cartella | Aspetta |
| --- | --- | --- |
| 1. Riporto, poi K1 | file veri di core v4 e CL, `cl-v4-merge/` | niente |
| 2. E3 | `cl-v4-clock/`, poi i file veri | niente; l'ultimo passo aspetta il lavoro 1 |
| 3. H1 | `host-v4/` | niente |
