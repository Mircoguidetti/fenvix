# plan-eng-review: i prossimi lavori (25/12/2026)

gstack 1.114.1.0, commit ab58606, skill `plan-eng-review` intera, seguita a mano: gli script non sono installati, Codex nemmeno. Oggetto: `../CONTROLLO-25-12-prossimi-lavori.md` e `../CONTROLLO-25-12-orologio.md`, ramo comune al commit 73e28dc2.

## Scope
La domanda: che cosa può partire adesso a 0 €, che cosa aspetta e perché, quando si corregge il reset. Non si lancia niente da qui.

- **Che cosa c'è già:** `one_shape.py`, `f2-exchange-prep`, `fase3a/`, `uvm-packets`, `uvm-reference-bench`, `lr10-program`, `g1-g2`. Ogni lavoro parte da lì e nessuno riscrive.
- **Il minimo:** ogni lavoro ha una cartella nuova; solo U3 tocca file veri, quelli del guscio, che nessun ramo sta cambiando.
- **Decisione tenuta:** più lavori insieme e non uno alla volta, per la regola 3 di Mirco. Il limite vero sono le macchine di GitHub, non i container.

Controlli sulla realtà:
| Controllo | Esito |
| --- | --- |
| premise-table | gli appunti dicevano "sembra poter partire" per i pacchetti: provato, passa. "Verilator accetta `uvm_hdl_*`" era non verificato nel piano: provato, sì. "Il reset può essere corto": provato sul ponte, minimo 3 cicli |
| already-done | nessun ramo ha le cartelle dei lavori; la campagna sui chip è già in corso altrove, tolta dall'elenco |
| surface-check | percorsi e testi controllati da `check_paths.py` |
| binding-decisions | regole 1-7 di Mirco, cartelle dell'altro account, zero macchine, A3 solo quando lo dice Mirco: rispettate |
| numbers | 188.842 operazioni, 63 s; 3 e 6 cicli; 17 programmi su 21: da file salvati. Stime in giorni: dalla tabella, non rifatte |
| deferred-asks | seconda metà del banco di riferimento: mancava negli appunti, aggiunta |
| pr-count | nessuna pull request: merge normali su `claude/agenti` |

## Architecture
```
corsa breve (kit) ---> sì di Mirco ---> Q1
f2-exchange-prep --chiuso--> circuito piccolo ---> sì di Mirco ---> Q2
g3-g4 ---> registri UVM ---> reset asincrono ---> banchi pubblici
uvm-packets + lr10-program ---> pacchetti attaccati ---> prova su FPGA
324 core --innestati--> reset di consegna ---> sintesi a pagamento
```
- **[P1] (9/10) Pacchetti prima di U3.** Il piano li metteva dopo perché avrebbero toccato il guscio. `pk_logic.sv` ha già porte di lettura, scrittura e fermata: il guscio non serve. Deciso da Claude, da rivedere: partono in parallelo.
- **[P1] (9/10) U3 e memorie da file.** `motore.cpp` lo cambia l'innesto A. U3 non lo tocca: scrivere una memoria resta una fermata. Alternativa scartata, aspettare l'innesto: fermerebbe anche registri, asserzioni e prove di G3, che non ne hanno bisogno.
- **[P2] (9/10) Reset asincrono insieme a U3:** scartato, tutti e due cambiano `genera.py`.
- **[P2] (9/10) Reset corto subito:** scartato, conflitto sicuro con i 324 core su `sources.txt`, e l'errore non è raggiungibile. Alternativa scartata, non correggerlo: basterebbe un ponte nuovo più veloce per farlo tornare, e correggerlo costa poche ore.

## Code quality
- I testi di incarico dei lavori 1 e 2 restano in un foglio solo; il nuovo li richiama. Nessuna copia.
- `lr10-program/compile.sh` prende dalla storia solo `lab/` e in una cartella vuota si ferma. Non è un file di questo lavoro: scritto come trappola, con il rimedio nello script di prova.

## Tests
| Lavoro | Rischio di passare senza provare niente | Prova che lo chiude |
| --- | --- | --- |
| corsa breve | allarme morto, la macchina si spegne da sola | storia dell'allarme e motivo della fine |
| circuito piccolo | programmi figli sulla forma vecchia | ogni figlio stampa la forma |
| registri UVM | scrittura persa su una copia del registro | confronto con Verilator dopo ogni scrittura |
| pacchetti | stesso esito perché nessuno guarda | i 7 guasti del chip, visti dove si vedono oggi |
| banco sul guscio | copia del chip diversa dall'originale | uguaglianza in Verilator come prima prova |
| reset | simulato un ponte diverso da quello vero | sorgenti del ramo comune; rifatto anche con la modifica dei 324 core |

## Performance
- Container: nessun lavoro parte con GitHub. `rifai_g12.sh` meno di un'ora, da dividere. Il compilatore usa 2,2 GB sul 3×3.
- lr10 intero non sta nel container: aspetta le macchine.

## Failure modes
| Guasto | Prova | Messaggio | Silenzioso? |
| --- | --- | --- | --- |
| Due account fanno lo stesso lavoro | Mirco avvisa l'altro | nel foglio | no |
| `f2-exchange-prep` chiude con programmi diversi | registrazioni rifatte alla fine | nel testo di incarico | no |
| Innesto B delle memorie sui file del guscio | conflitto di git | il thread si ferma | no |
| Il ponte cambia e il reset si accorcia | `reset_length.sh` | nel foglio | **sì**, se nessuno lo rilancia: per questo la correzione si fa comunque |

## Lavori in parallelo
| Lavoro | Cartelle | Dipende da |
| --- | --- | --- |
| corsa breve | `f2-short-run` | niente |
| circuito piccolo | `small-cl` | niente per partire |
| registri UVM | `uvm-registers`, `g1-g2` | niente |
| pacchetti | `uvm-attach` | niente |
| banco sul guscio | `uvm-bench-wrapper` | niente; legge `g1-g2` al commit fissato |
Nessuna cartella in comune: tutte corsie separate.

## NOT in scope
Lanciare, spendere, scrivere ad altri thread, correggere adesso il reset, D1, A3, RA, U5, il traduttore, la campagna sui chip.

## Decisioni aperte
Nessuna blocca la partenza. Restano a Mirco: avvisare l'altro account; il sì a Q1 e Q2; l'account AMD.

## Esito
| Voce | Esito |
| --- | --- |
| Scope | tenuto, con un lavoro in più (banco di riferimento) |
| Architecture | 4 punti, tutti decisi |
| Code quality | 1 trappola scritta |
| Tests | 5 rischi, ognuno con la sua prova |
| Performance | 0 problemi, lr10 aspetta |
| Failure modes | 1 silenzioso, coperto dalla correzione |
| Outside voice | un'altra istanza di Claude: `27-revisore-esterno-prossimi-lavori.md` |
