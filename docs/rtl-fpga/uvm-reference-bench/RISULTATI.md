# Banco UVM di riferimento: risultati (24/12/2026)

**Il banco c'è e gira in Verilator 5.054 senza guscio.** È nostro, perché un banco pubblico adatto non esiste (`SCELTA.md`). Il numero di
agenti si sceglie al lancio. Sul chip giusto dà 0 errori con 6, 22 e 97 core; con il chip rotto apposta li dà.

- **Chip del test di riferimento:** lr10, 97 core (`BigRocket10x10CoreMeshConfig`).
- **Chip per lavorare qui:** 3×3 con 6 core, 5×5 con 22 core, stessa famiglia.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, facendo girare il banco:** le tabelle qui sotto. Le righe complete sono in `lab/rtl-fpga/uvm-reference-bench/results/`.
- **Verificato, con file sbagliati apposta:** lo script finale `check_results.py` controlla ogni casella delle due tabelle e si ferma su 22 errori
  diversi su 22 (`results/checker-test.txt`).
- **NON verificato:**
  - quanto il banco rallenta o accelera: nessuna misura di velocità, è il lavoro dei pacchetti. I secondi nei file sono di macchine condivise;
  - il banco con il guscio o con il motore;
  - lr10 rotto apposta: i guasti sono provati solo sul 3×3;
  - la maschera dei byte sulle porte dei core: il banco la controlla solo sui due bus esterni;
  - i dati comuni su lr10: quel controllo si accende solo guardando tutti i core, cioè con 99 agenti. Con 22 se ne guardano 20 su 97;
  - lr10 con più di 22 agenti e con più di un seme; corse di ore;
  - che il chip con il reset sincrono si comporti in tutto come l'originale. È lo stesso cambio già fatto per portarlo nel motore.

## Dove si collegano gli agenti
| Agenti | Dove | Tipo |
| --- | --- | --- |
| 1 | bus di memoria, `mem_tl_0` | attivo: risponde al chip |
| 2 | anche bus delle periferiche, `mmio_tl_0` | attivo: raccoglie i risultati dei core |
| da 3 in poi | porta TileLink del core 0, 1, 2 e così via | passivo: guarda e controlla |

Il massimo è 2 più il numero dei core: 8 sul 3×3, 24 sul 5×5, 99 su lr10. Si sceglie con `+AGENTS=n`, senza ricompilare.

**Cosa costa al guscio:** ogni agente di core guarda 435 bit del chip a ogni ciclo. Con 22 agenti sono 20 core, cioè 8.700 bit per ciclo
(20 × 435). È il numero da usare quando si progettano i pacchetti.

## Prove sul chip giusto
| Chip | Agenti | Corse | Esito |
| --- | --- | --- | --- |
| 3×3, 6 core | 1, 2, 4, 8 | 12, tre semi ciascuno | 12 su 12: `UVM_ERROR 0`, `UVM_FATAL 0`, test finito |
| 3×3, memoria senza attese e molto lenta (0 e fino a 200 cicli) | 8 | 4 | 4 su 4, uguale |
| 5×5, 22 core | 14, 22, 24 | 9, tre semi ciascuno | 9 su 9, uguale |
| lr10, 97 core | 1, 8, 22 | 3, un seme | 3 su 3: `UVM_ERROR 0`, `UVM_FATAL 0`, test finito; con 22 agenti un avviso sulla finestra (vedi Limiti) |

I controlli sono cinque: protocollo, coerenza, dati, risultati e traffico. Quali sono accesi dipende dagli agenti, e ogni corsa lo stampa:
- con 1 agente protocollo e traffico della memoria; con 2 anche i risultati; da 3 in poi anche coerenza e dati dei core guardati;
- i dati comuni solo guardando tutti i core: 8 agenti sul 3×3, 24 sul 5×5.

Un controllo acceso che non ha mai lavorato è un errore; per i dati comuni lo guarda lo script finale, non il banco.

Due cose da sapere per leggere i file: gli agenti di core guardano soltanto, quindi con 2, 4 o 8 agenti il chip finisce allo stesso ciclo; e con la
memoria senza attese il seme non cambia niente, quindi quelle 2 corse sono una prova sola.

## Prove con il chip rotto apposta (3×3)
Con lo stesso chip e nessun guasto acceso: 4 corse su 4 con 0 errori. Ogni guasto è contato: in tutte le corse ha agito davvero.

| Guasto | 1 agente | 2 | 4 | 8 |
| --- | --- | --- | --- | --- |
| 1. una risposta al core 1 si perde | tempo, traffico | tempo, traffico | tempo, traffico | tempo, traffico |
| 2. la L2 dà il permesso di scrivere a chi vuole leggere | non visto | risultati | coerenza, risultati | coerenza |
| 3. un bit cambiato nei dati della L2 | non visto | risultati | risultati | dati, risultati |
| 4. un bit cambiato nel risultato del core 1 | non visto | risultati | risultati | risultati |
| 5. il core 1 non parte | tempo, traffico | tempo, traffico | tempo, traffico | tempo, traffico |
| 6. una risposta con la misura sbagliata, innocua per il programma | non visto | non visto | protocollo | protocollo |
| 7. la L2 dimentica che un blocco è stato scritto e lo perde | non visto | risultati | dati | dati |

"Non visto" con pochi agenti è giusto: chi guarda solo il bus di memoria non può vedere un errore fra due core. È anche il motivo per cui
servono tanti agenti.

## Lo stesso banco su lr10
- **Porte:** confrontate una per una da un programma, 3×3 contro lr10 (`results/ports-3x3-lr10.md`). Le 50 porte esterne sono uguali. Delle 51 del
  core cambia solo il numero del core (3 bit contro 7), che il banco non usa. **Porte usate dal banco che cambiano: 0.**
- **Dove gira:** su GitHub Actions, macchine gratuite (`.github/workflows/uvm-reference-bench.yml`). Corsa 51585514384,
  righe copiate dal registro pubblico in `results/lr10.txt`. Nel container Verilator è stato chiuso
  per mancanza di memoria mentre si compilava anche il 5×5 (visto durante il lavoro, registro non salvato). Verilator per lr10 usa circa 7 GB
  (7.106 MB nel registro della corsa GitHub 51575572273).

## Limiti da sapere
- **Licenza:** il Verilog di lr10 non ha licenza (`SCELTA.md`). Non è nel nostro repository, si scarica quando serve. Prima di pubblicare numeri o
  dare il banco a un cliente bisogna chiederla agli autori: serve un sì di Mirco.
- **Finestra del traffico:** `+WINDOW` deve essere almeno il doppio del silenzio più lungo del chip giusto. Il banco lo misura e avvisa.
  I 50.000 cicli di serie vanno bene su 3×3 e 5×5 con i ritardi normali. Sul 5×5 con memoria lenta il revisore esterno ha misurato 39.035
  cicli di silenzio: lì serve `+WINDOW=100000`. Su lr10 un core giusto tace fino a 54.884 cicli: serve `+WINDOW=120000`, che basta fino a 22 agenti;
  con più agenti va misurato di nuovo. Le tre corse della tabella
  avevano `+WINDOW=100000 +MAX_OPEN=300000`, perciò quella con 22 agenti ha dato l'avviso; il file per GitHub ora usa 120.000.
- **È un banco nostro:** in ogni numero va detto. Un cliente può obiettare che non è un banco da azienda; l'alternativa pubblica non c'è.

## Cambi rispetto al piano (deciso da Claude, da rivedere)
- **Sette guasti e non cinque.** Il sesto prova il controllo del protocollo, il settimo la rilettura dei dati.
- **Tre giri del programma:** con uno solo i core non rileggevano mai quello che avevano scritto. L'ha trovato la revisione.
- **Finestra del traffico da 20.000 a 50.000 cicli:** sul 5×5 un core giusto può tacere per 24.889 cicli con i ritardi normali.
- **Coerenza:** tolto un controllo sul canale A, che dava errore su un comportamento lecito.
- **lr10 su GitHub Actions** e non nel container, per la regola 4 di Mirco.

## Come si rifà
`bash lab/rtl-fpga/uvm-reference-bench/run_all.sh CARTELLA` rifà le prove su 3×3 e 5×5 e controlla ogni risultato, in circa 35 minuti. lr10 riparte
cambiando `ci-trigger.txt`.

## Revisioni
| Cosa | Giro | gstack | Revisore esterno |
| --- | --- | --- | --- |
| Piano | 1, 2 | non pulito | non pulito |
| Piano | 3 | PULITO | PULITO |
| Codice | 1 | `review`: 1 CRITICO, 2 ALTO, 3 MEDIO, 2 BASSO (`gstack/07-review-codice.md`) | 0 CRITICO, 3 ALTO, 1 MEDIO, 2 BASSO (`gstack/08-revisore-esterno-codice.md`) |
| Codice e risultati | 2 | `review`: PULITO, 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`gstack/09-review-codice-giro2.md`) | PULITO, 0 CRITICO, 0 ALTO, 1 MEDIO, 5 BASSO (`gstack/10-revisore-esterno-giro2.md`) |
| Correzioni del giro 2 | 3 | revisore nuovo che ha seguito `review`: PULITO, 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO (`gstack/11-rilettura-giro3.md`) | lo stesso, riceve solo file e domanda |
| Ultime correzioni | 4 | revisore nuovo: PULITO, 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO, poi prova automatica (`gstack/11-rilettura-giro3.md`) | lo stesso |
