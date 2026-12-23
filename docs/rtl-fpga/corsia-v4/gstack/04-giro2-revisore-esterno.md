# Giro 2, revisore esterno indipendente (23/12/2026)

Voti: **0 critici / 0 alti / 0 medi / 3 bassi.** Esito: **PULITO**.

Ho letto i file del giro, il `git diff` sui quattro documenti e le fonti indicate. Non ho letto gli altri pareri in `gstack/`. Non ho cambiato nessun
file tranne questo. I miei esperimenti stanno in `/tmp/rev` (non salvati nel repo).

## Rilievi

### 1. BASSO. "`corsia_isa.py` li fa tutti" non è vero per due pezzi, e uno non si può fare con il §8 com'è
- `CORSIA-v4.md` §9: K1 chiede che "le misure sono quelle del circuito costruito", K3 che per un core normale valga "come in v4". Poi il testo dice che
  `prova/corsia_isa.py` "li fa tutti su una FPGA", con un elenco di eccezioni che non comprende questi due.
- Prova 1: `controlla` non riceve le misure del circuito. L'`esempio()` di `prove.py`, scritto per Lf 4 e Sc 4, passa anche con `Lf` = 2, 3 e con `Sc` = 1, 3
  (risposta 0 in tutti e quattro i casi).
- Prova 2: un core normale con 5.000 parole (il massimo è P = 4.096) passa: risposta 0. In `carica4.py` il controllo c'è (`len(w) <= P`).
- Prova 3: per L, NX, NY, P la porta dell'host ha i registri 18-20 (`fnx4_macchina.sv`), che `controlla_misure` legge prima di caricare. Per `Lf`, `Sc`, `Pc` il §8 non
  dà nessun posto. Un programma fatto per Sc 4 su un circuito con Sc 5 leggerebbe valori vecchi senza errori.
- Perché basso: chi fa il caricamento e chi fa il circuito è lo stesso lavoro (C7, `PIANO-v4.md`), e C2 e C3 non toccano quella porta.
- **Correzione:** nel §8 una riga con il posto dove si leggono Lf, Sc e Pc (per esempio spazio 3, posti 40-42, sola lettura); nel §9 aggiungere alle eccezioni di
  `corsia_isa.py` "le misure del circuito costruito e il tetto P dei core normali".

### 2. BASSO. La coda degli `XSEND` della corsia si riempie 10 cicli prima di quanto conta il caricatore
- Il §5 dice che nelle regole dei lotti un `XSEND` della corsia conta s + L. È giusto per la partenza (la raccolta aspetta `atterra`, L + DP cicli). Ma nella coda il
  valore entra a s + Lf. `carica4.py`, `_riempimento`, conta l'entrata alla latenza dei core normali. Il §10, C7 punto (e), non lo dice.
- Prova (chiamando `_riempimento` con XF = 512; corsia con 1 `XSEND` per ciclo, ogni casella in due lotti):

  | `XSEND` di fila | Picco contato con s + L | Picco vero con s + Lf | Coda |
  | --- | --- | --- | --- |
  | 1.000 | 503 | 508 | 512 |
  | 1.010 | **508, accettato** | **513, non ci sta** | 512 |

- Il conto ha già qualche ciclo di margine (`MARGINE_CODA`), e se la coda trabocca il core accende `e_piena`: non è un errore muto. Su lr10 la corsia ha al più 4 `XSEND`.
  Per questo è basso.
- **Correzione:** nel §10, C7 (e), aggiungere "nel conto della coda l'entrata è a s + Lf, non a s + L".

### 3. BASSO. I numeri misurati sui due calendari di lr10 non hanno un programma salvato
- `CORSIA-v4.md` (in testa) e `PIANO.md` (scelte 3 e 11) danno come MISURATI 109 e 27 valori da fuori, 160 e 223 parole di stato, 1.751 e 2.181 parole. In
  `prova/` non c'è nessun programma che li conti, né il percorso dei calendari (`grep` di 109, 2181, 223, pkl in `prova/`: niente). La regola del progetto chiede un
  programma salvato per ogni calcolo.
- **I numeri sono giusti:** li ho rifatti dai due `.pkl` in `project-files/corsia-lr10/salvati/`. FPGA 5 (VCPL 2.027): 14.537 valori nei banchi − 5.420 arrivati
  − 680 copie − 160 stati − 8.168 calcolati = 109; posto più lungo 1.751. FPGA 6 (2.541): 14.145 − 5.701 − 365 − 223 − 7.829 = 27; posto più lungo 2.181.
- Stesso tipo di cosa in P4: "di cui 2 visibili dalla sola parola" è una costante scritta nel programma (`diretti = 2`), non un conto. È vero, ma non è misurato.
- **Correzione:** salvare il conto in `prova/` con il percorso dei calendari; in P4 contare i casi dal campo `c`.

## Punti confermati

**Prove rilanciate:** P1-P5 passano tutte, in 23 secondi, con le stesse righe di `risultati.txt`.

**Controesempi cercati sul circuito, nessuno trovato.** P2 scrive ogni registro una volta sola e non ha pause né periodi. Ho quindi scritto un'altra prova su `corsia.v`
(Lf 4), con le parole da 72 bit del contratto:
- 150 programmi a caso, tutti accettati da `controlla` con K1-K12 compresi i riporti (K10 acceso);
- registri riscritti appena il contratto lo permette (da 1 a 4 registri per banco), valori che passano da un Vcycle al dopo;
- 8 periodi attaccati, VCPL 30, 60 e 97, quindi effetti fino all'ultimo ciclo e letture dal ciclo 0;
- 2.902 pause, da hmax + 6 cicli in su, con gli arrivi che continuano a entrare durante la pausa.

Risultato: 421.536 uscite con ciclo, posto, registro e valore, 48.776 arrivi, **0 programmi diversi**.

**Pausa (§6):** la formula è uguale al minimo cercato su tutte le coppie anche con 400 misure a caso di NX, NY, L, Lf e Sc (Sc fino a 20): 0 differenze.

**Tempi:** t + 4, t + 9, t + 19 e il ciclo 33 tornano con `corsia.v` (scrittura alla fine di t + Lf, lettura al ciclo t + Lf dall'inoltro) e con `fnx4_core.sv`
(`inj_v` visto dalla rete al ciclo t + L).

**Zone doppie a 0 in ogni core:** giusto. In `fnx4_core.sv` il bit che gira si decide sull'`rd` del `SEND` con le zone di chi manda.

**Lavori di C7:** giusti. `inj_rd` è da 8 bit; un messaggio per il core 324 in un toro 18 × 18 vuole la riga 18, che non c'è, quindi gira e non arriva.

**Codifica:** codici e campi tornano con `isa-v4.csv` e con i campi che legge `corsia.v` (`SET`, `FSHR`, `SLICE` con w = 16, `SEND`, `XSEND`).

**Diff sui quattro documenti:** applica tutte le righe di `RIMISURA.md` §3 e le due note, e nient'altro. Il numero di righe dei file non cambia (305, 352, 244, 215). I valori
tornano con `rimisura/frequenza.txt`. Di 674, 789, 2,46×, +4,5% e 1,056 non resta niente in `registri/RISULTATI.md`; gli 1.831 rimasti sono di Lf 2.

## Punti aperti (non sono rilievi)
- La prova mia e P2 coprono solo la corsia: nessuna prova esegue insieme corsia e core normali, perché gli incroci non ci sono ancora (C7). Il testo lo dice.
- Quanto costano sul VCPL i valori da fuori dal ciclo 33: lo misura C5b. Il testo lo dice.
- Le correzioni ai tre bassi non cambiano nessuna regola che serve a C2 e C3.
