# 34. Review delle istruzioni nuove: `COME-SI-LANCIA.md`, messaggio nuovo, messaggio vecchio (25/12/2026)

**Critici 0, alti 0, medi 0, bassi 3.** Nessuno impedisce di dare i comandi.

Skill: gstack `review` completa, con `cross-cutting` (l'unica lista di specialisti di questa versione), fatta tutta da me. Saltati, come chiesto: altri modelli o agenti, telemetria, commit, GitHub. Il revisore esterno **non** è qui; il file 33 non l'ho letto.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** ogni frase, numero e comando dei tre testi contro `launch.sh`, `collect.sh`, `limits.sh` e `cost.py` al commit 27726365. `cost.py` eseguito; i due script scaricati con l'indirizzo dei comandi e confrontati, mai eseguiti.
- **NON verificato:** AWS vero (accensione, allarme, spegnimento); durate e spesa restano STIMATE. I bassi 2 e 3 sono provati su poche righe ricopiate dagli script, con risposte finte.

## Problemi provati
1. **BASSO: chi ha già lanciato i comandi vecchi non trova scritto con che cosa raccogliere** (riga 3 di `COME-SI-LANCIA.md`, prima riga del messaggio nuovo, terza riga del vecchio). I comandi vecchi spariscono, "non lanciare questi" vieta anche la raccolta nuova, e chi ha perso quello stampato deve aspettare una risposta, con la macchina a 3,90 € l'ora. Ma la raccolta nuova va bene lo stesso.
   Prova: `collect.sh` è lo stesso file nei due commit (`git rev-parse`: `f26b32f6…` tutti e due) e cerca la macchina per etichetta, non per commit (riga 20). In più scrive solo "ATTENZIONE: ALTRA CORSA" (riga 80).
   - `COME-SI-LANCIA.md`: "**Se hai già lanciato i comandi vecchi (quelli del 24/12), non lanciare il comando 1.** Per raccogliere usa il comando che ti ha stampato il lancio oppure il comando 2 qui sotto: vanno bene tutti e due (con il 2 può comparire "ALTRA CORSA": è normale)."
   - Messaggio nuovo: "**Se hai già lanciato i comandi vecchi, non lanciare il comando 1:** raccogli con il comando 2 qui sotto e incolla qui i risultati. Se scrive "ALTRA CORSA" è normale."
   - Messaggio vecchio: "Se avevi già lanciato quelli vecchi, non lanciare di nuovo. Per raccogliere i risultati usa il comando che ti ha stampato il lancio, oppure il comando 2 del messaggio nuovo."
2. **BASSO: il messaggio nuovo toglie l'attesa di 5 minuti** ("Se ti stampa il comando di raccolta, lancia quello"). Se AWS non dice com'è finita l'accensione, `launch.sh` (righe 114-115) scrive "Fra 5 minuti lancia questo comando". Lanciato subito, con la macchina non ancora in elenco, `collect.sh` (righe 24-28) risponde "Non c'è niente da spegnere" ed esce con 0: provato con un elenco vuoto e `unknown.txt`. La macchina resterebbe accesa senza allarme; la fermerebbero solo i suoi freni interni, a 5 ore e 30.
   - Messaggio nuovo: "**Se il lancio dice FERMO o ERRORE:** non rilanciarlo. Se ti stampa il comando di raccolta, lancialo quando dice lui (a volte dopo 5 minuti), poi incolla qui il testo."
3. **BASSO: il lancio può fermarsi senza scrivere né FERMO né ERRORE**, e i testi non dicono che cosa fare. Per esempio, se `aws` fallisce alla riga 72 o 77, `set -e` chiude lo script e resta solo la frase inglese di AWS. Prova con `aws` finto: esce "Unable to locate credentials", codice 253, nient'altro. Succede solo prima dell'accensione, quindi non si spende.
   - `COME-SI-LANCIA.md`, in fondo al paragrafo ERRORE: "Lo stesso se si ferma senza scrivere "CORSA PARTITA", FERMO o ERRORE."
   - Messaggio nuovo, in fondo allo stesso paragrafo: "Se si ferma senza scrivere "CORSA PARTITA", incolla qui il testo."

## Tornano
| Che cosa | Prova |
| --- | --- |
| Comandi | uguali nei due testi; gli script scaricati sono identici a quelli del commit |
| Costi c8a | 199 min = 12,91 €; 19 min = 1,23 €; 345 min = 22,39 €; 3,89 € l'ora; 35-45 min = 2,27-2,92 € |
| Tempi | 25+10 = 35 min; 140 = 2 ore e 20; 290 = 4 ore e 50; 330 = 5 ore e 30; avvio 15 min; raccolta 10 min |
| Blocco FERMO | il lancio vecchio scriveva già `machine.txt`; il blocco viene prima di ogni chiamata ad AWS |
| `FNX_ANCORA` | `\| FNX_ANCORA=si bash`, come in `launch.sh` riga 5 |
| Il numero di prima | si stampa prima: `on_machine.sh` fa la tappa nuova dopo `final` |
| "già girato qui su lr10 vero" | `results/lr10-all-cores.txt`: ciclo 491.403, `ok` |
| "nessun problema grave aperto" | file 31 e 32: PULITO sul codice. Per questi testi vale solo dopo il revisore esterno |
| Che cosa chiedeva il CONTROLLO, paragrafo 2 | c'è tutto: inizio con l'avviso, stop da solo, modo di ripartire, costo in più, massimo invariato, "decidi tu", una coppia sola di comandi |

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Gate edits: none: nessuna prova toccata.

PULITO
