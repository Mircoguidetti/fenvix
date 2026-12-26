# Esito: SCEGLIERE A, CON CORREZIONI PRIMA DELLA CORSA LUNGA. Critici 0, alti 1, medi 5, bassi 3

Revisione gstack `plan-eng-review` di `docs/rtl-fpga/f2-exchange-prep/PIANO-metodo.md` (25/12/2026), con `tests/stuck.py` non ancora salvato in git. Solo lettura: nel repository non ho cambiato niente.
Le scelte sono segnate "deciso da Claude, da rivedere", perché nessuno poteva rispondere.

**In breve.** Il metodo è giusto, e le prove che ho fatto lo confermano. Però lo strumento oggi non prova "ogni bit di ogni registro": almeno 1.096 bit non sono provati e non finiscono nemmeno in elenco. La corsa in corso va rifatta dopo le correzioni.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo** (copie in `/tmp/f2x/r13/plan-work`, priorità minima, nessun circuito ricostruito):

| Prova | Esito |
| --- | --- |
| tutti i `<=` dei 14 file del circuito, confrontati con quelli presi da `assignments()` | 922 presi; 3 assegnazioni saltate e 6 copie intere escluse (rilievo 3) |
| `--worker 0`, domanda `right`: larghezze e bit a 1 di ogni registro, programma `early` | rilievi 1 e 3 |
| 116 bit del core scelti a caso, tenuti a 0 uno alla volta (`early`, FPGA 0) | 60 visti, 56 no |
| gli stessi 116 con i registri che partono da 0 invece che a caso | risposte identiche, 116 su 116 |
| tagli già trovati dai revisori: agenda bit 12 (`code`, FPGA 1), lunghezza del programma bit 11 (`code`), Vcycle della corsa bit 8 (`early`) | visti tutti e 3 |
| numero del lotto, bit 9 (`host`) | **non visto** (rilievo 2) |
| riporto di una somma dentro `1024'(...)`, che temevo si perdesse | non si perde: 300 e 300 |
| `merge` con parti di divisioni diverse e con una corsa parziale | accettate tutte e due (rilievo 8) |

**Verificato leggendo:** `stuck.py`, `moved.py`, `circuit_faults.py`, la parte `held` di `record_replay.py`, `replay_bench.cpp`, `replay.c` (i giri), i rapporti 13 e 13b, `RISULTATI.md` §5 e §7, `PASSAGGIO.md` §5, le regole di `CLAUDE.md`.

**NON verificato:**
- la prova intera e la sua durata: alle 12:39 la parte 0/10 era ancora al primo programma;
- le correzioni proposte: non le ho scritte né provate;
- i 116 bit con altri programmi: il confronto fra partenza a caso e da zero vale solo per `early`;
- la rottura del CRC del rilievo 4: è un ragionamento sul codice, non l'ho costruita;
- secondo parere: Codex non è installato e io non posso lanciare altri agenti. **Il revisore esterno chiesto da `CLAUDE.md` manca ancora per questo piano.**

## 1. Decisione: A, corretta (deciso da Claude, da rivedere)
**A**, con i rilievi 1, 2 e 3 corretti prima di lanciare la prova lunga.
- **Perché non C:** aggiungere un programma per ogni rilievo è il metodo che non ha chiuso. `CLAUDE.md:56` chiede di cambiarlo quando i rilievi sono sempre dello stesso tipo.
- **Perché non B:** due elenchi da tenere giusti. "Mosso" non risponde alla domanda "se si rompe, si vede?". Quello che `moved.py` ha in più, i fili e gli ingressi, si scrive come limite.
- **Perché A regge:** la domanda è quella giusta e la risposta la dà la ripetizione stessa. Esempio: `fnx4_passo.attivo` tenuto a 0 non si vede con `early`. `moved.py` non può dirlo, perché quel bit si muove.
- **Non serve di più** per una prova su una FPGA vera: niente bit a 1, niente coppie di bit, niente singoli posti di tabella. Bastano i limiti scritti (sezione 4).
- `circuit_faults.py` con `not_shown.txt` resta: copre rotture che `stuck.py` non può fare.
- `not_moved.txt` resta, con in testa "superato, e sbagliato: dà per mossi 4.826 bit che non lo sono". Non si cancella senza il sì di Mirco.

## 2. Il ragionamento è giusto?

| Punto | Giudizio |
| --- | --- |
| 6 giri invece di 24 | Prudente: sono i primi 6 degli stessi giri. Il commento però è falso (rilievo 7) |
| al più 2 FPGA al posto della vera | Prudente, ma sceglie quelle sbagliate (rilievo 2) |
| bit a cui nessuno dà mai 1: non si prova | Giusto. Finisce in elenco. I valori a caso dell'accensione possono solo far fare domande in più |
| gruppi di bit | Giusto. Un bit è "visto" solo se è stato provato da solo (`stuck.py:141-142`). Se due bit si nascondono a vicenda, l'elenco si allunga |
| simulazione che si chiude da sola | Prudente: conta come non visto |
| stesso nome = stesso registro | **NON prudente** (rilievo 1): accorcia l'elenco. Il piano non la cita fra le scorciatoie |
| maschera sui `<=` | Dove c'è, è giusta: il circuito giusto passa. Mancano 3 assegnazioni e 6 copie (rilievo 3) |

## 3. Rilievi

### 1. ALTO: 1.096 bit non sono provati e non compaiono da nessuna parte
**Dove:** `stuck.py:49-51` (il nome perde tutti gli indici) e `:68` (un numero per file e nome); `replay_bench.cpp:149` (`held.wide.at(id) = width`: vale l'ultimo che scrive).

**Prova** (`early`, circuito giusto):
```
exchange_skid.sv m_data      w 93   ones 0-92
exchange_skid.sv spare       w 93   ones 0-92
fnxs_exchange.sv ring_write  w 32   ones 6 21 24
fnxs_exchange.sv my_bell     w 32   ones 6 20
```
- **`exchange_skid` è usato 5 volte** (`exchange_shell.sv:88-102`), largo 93, 577, 18, 93 e 531 bit. Lo strumento ne vede uno largo 93: i bit 93-576 di `m_data` e `spare` mancano (968). Sugli altri il guasto è messo nei 5 canali insieme: un bit fermo solo nel canale degli indirizzi risulta visto grazie a quello dei dati. È la stessa unione di istanze che il piano rimprovera a `moved.py`.
- **`my_bell`, `ring_write`, `ring_read`, `bell` hanno 64 bit** e sono scritti a metà (`fnxs_exchange.sv:72-80`). Le due metà diventano la stessa cosa: 128 bit mancano. Il "bit 6" acceso è il bit 38 dell'indirizzo, perché la memoria simulata parte da 0x4000000000. Sono gli indirizzi fisici, cioè quello che su una macchina vera cambia di più.

**Perché è alto:** l'elenco è il limite dichiarato di tutta la ripetizione, e qui sbaglia per difetto. Chi lo legge crede provati bit mai toccati.

**Correzione:**
1. tenere nel nome gli intervalli costanti: `ring_write[63:32]`;
2. scrivere una copia del testo di `exchange_skid` per ogni canale (`exchange_skid_aw`, `_w`, `_b`, `_ar`, `_r`);
3. fermarsi con un errore se lo stesso numero dichiara due larghezze diverse. È il controllo che impedisce al difetto di tornare.

### 2. MEDIO: con le prime due FPGA, il taglio del lotto (bit 9) non si vede e la prova 1 del piano fallisce
**Dove:** `stuck.py:74` e `:96` (`rec.busy[:REALS]`); piano, "Prove del metodo stesso", punto 1.
**Prova:** in `host` i lotti da 512 in su sono dell'ultima FPGA (`programs.py:144-162`). Con la FPGA 0 e con la 1, `d_capo` della raccolta ha a 1 solo i bit 0-14 e 0-15: il bit 17, cioè il 9 del numero del lotto, mai. Tenuto a 0: `not seen`. `circuit_faults.py` invece lo vede, 2 volte su 16. I due elenchi si contraddirebbero.
**Correzione:** la prima e l'ultima, `[rec.busy[0], rec.busy[-1]]`. Il costo non cambia.

### 3. MEDIO: il lettore del testo salta 3 assegnazioni, e un commento su `e1` è falso
**Dove:** `stuck.py:43-48` e `:24-26`.

| Saltata | Perché |
| --- | --- |
| `fnxs_receive.sv:148`, `tail[...] <=` | sta dopo `if (g_oc[i] <= ring_size)`: il confronto si mangia l'assegnazione |
| `fnxs_receive.sv:151`, `head_to[...] <=` | lo stesso |
| `fnx4_macchina.sv:146`, `err <=` | viene dopo `endcase`, che la riga 47 non accetta |

`tail` e `head_to` sono le posizioni negli anelli. Lo strumento maschera solo il loro azzeramento e risponde "mai a 1" per tutti i 48 bit. Con 8 di quei bit tenuti a 0 insieme: `not seen`. L'errore è dalla parte prudente, ma l'elenco direbbe non provati due contatori che non ha provato lui.

**Copie intere:** `testa`, `ca`, `cd` vanno bene. Per `e1` il commento dice che basta tenere la copia dopo, `e2`. Non è vero: `e1.ferm`, `e1.vuoto` ed `e1.v` si usano prima (`fnx4_consegna.sv:223`, `:240`, `:277`). `passo[1]` conta solo per `in_viaggio` (`fnx4_raccolta.sv:112`).

**Correzione:**
1. dopo un confronto riprendere la ricerca subito dopo il suo `<=`, e accettare `endcase`;
2. fermarsi se resta un `<=` che non è né un'assegnazione presa né un confronto riconosciuto;
3. far scrivere allo strumento in `not_seen.txt` i registri non mascherati, almeno `e1` e `passo[1]`.

### 4. MEDIO: "un taglio di larghezza è un bit tenuto a 0" non vale per i confronti che ignorano un bit
**Dove:** piano, "La proposta"; `stuck.py:3`.
**Controesempio.** I bit 0, 5, 11, 20 e 29 di `m_u` (il CRC atteso) tenuti a 0 si vedono tutti: il messaggio buono viene rifiutato. Ma un circuito che confronta solo 4 bit del CRC su 32 passerebbe le ripetizioni. I messaggi sbagliati sono solo di 4 tipi (`replay.c:381`: bit 13, 28 e 5 del CRC, e un bit dell'ultima riga), quindi 4 bit scelti bene li prendono tutti. Un messaggio rovinato a caso passerebbe 1 volta su 16.
**Correzione:** togliere "chi taglia non deve più indovinare dove" e scrivere il limite. Non serve altro: i confronti hanno già le loro rotture in `circuit_faults.py` e nelle prove simulate.

### 5. MEDIO: la durata non è stimata, e una parte può superare il tempo di GitHub
**Misure** (macchina carica, quindi per eccesso): 603 s di preparazione, che ogni parte rifà; 0,8-3,8 s per un bit visto e circa 9 s per uno non visto, 5 s in media, con `early`. Per 1.599 bit su 4 processori sono circa 33 minuti solo per la prima FPGA del primo programma. Ne restano altri 22, alcuni molto più lunghi.
**Rischio:** la parte finisce a 340 minuti (`f2-exchange-prep.yml:98`) e si perde tutto, perché le righe `N|` escono solo alla fine (`stuck.py:225-229`).
**Correzione:** usare i tempi della parte in corso solo per scegliere il numero di parti, con 4 macchine insieme come oggi. Lanciarla quando cambiano circuito, programmi, banco o strumento, non a ogni push.

### 6. MEDIO: il piano non dice quali documenti e file cambiano
`moved.py` e `not_moved.txt` sono citati come limite valido in `README.md:21` e `:45`, `RISULTATI.md` §5 e §7, `PIANO.md` prova 8, `circuit_faults.py:33` e nel workflow (percorsi, filtro, parte `moved`). Se ne resta uno, due elenchi diversi si dicono tutti e due "il limite".
**Correzione:** cambiarli nello stesso commit, con i numeri scritti dalla macchina.

### 7. BASSO: "in 6 giri c'è ogni tipo di prova" è falso
**Dove:** `stuck.py:74`. Il messaggio sbagliato di soli crediti arriva dal giro 18, e gli altri bit del CRC dai giri 6 e 12 (`replay.c:389-390`). È prudente. Va corretto il commento.

### 8. BASSO: `--merge` accetta parti che non vanno insieme
**Dove:** `stuck.py:240-245`. Prova: `0/2`, `1/3` e `2/3` unite danno esito 0 ("20 bits"). Anche una corsa su pochi nomi viene presa per intera ("0 of the 7 bits"). Inoltre i gruppi dipendono dalla divisione (`:210`), quindi con un altro numero di parti l'elenco può cambiare.
**Correzione:** pretendere lo stesso numero di parti e il totale dei bit, e scrivere quel numero in testa a `not_seen.txt`.

### 9. BASSO: un guasto è messo in tutte le copie insieme
Tutti i core, tutte le corsie, tutti i posti di una tabella. Il piano cita solo "un posto solo di una tabella". Va scritto per intero (sezione 4).

## 4. Prove minime dello strumento
Le prime quattro durano pochi minuti e vanno prima della corsa lunga.

| Prova | Fallisce se |
| --- | --- |
| 1. Ogni `<=` dei file è classificato | un'assegnazione nuova sfugge al lettore |
| 2. Un numero ha una larghezza sola; `m_data` del canale W è largo 577, `ring_write` ha i bit 32-63 | si uniscono di nuovo cose diverse |
| 3. Tagli noti visti: agenda 12, programma 11, lotto 9, Vcycle 8, un bit di `tail`. Uno non visto: `attivo` con `early` | la maschera non arriva al circuito, oppure tutto risulta visto |
| 4. `--merge` rifiuta parti mancanti, mescolate o parziali | un elenco incompleto passa per intero |
| 5. Il circuito giusto passa tutti i programmi (c'è già: `stuck.py:107`) | la maschera cambia il circuito |
| 6. L'elenco rifatto su GitHub è uguale (c'è già nel piano) | l'elenco è vecchio |

Non servono prove su bit a 1, su coppie di bit, né una seconda corsa intera solo per il confronto.

## 5. Che cosa scrivere nei documenti
1. L'elenco dice quali bit dei registri possono restare a 0, **in tutte le copie insieme** (core, corsie, posti di tabella), senza che le ripetizioni se ne accorgano.
2. **Non dice niente** su: bit fermi a 1, due guasti insieme, una copia sola, fili e ingressi che non passano da un registro, confronti che ignorano dei bit, registri non mascherati (con i nomi).
3. "Visto" vuol dire: almeno un programma, con almeno una FPGA, si ferma. Non vuol dire provato con ogni valore.
4. L'elenco sbaglia per eccesso: 6 giri, 2 FPGA, bit a gruppi. Vale dopo i rilievi 1-3, non oggi.
5. Vale per le forme piccole del circuito e per questi 23 programmi. Per la forma dell'immagine vera si rifà.
6. Per i bit in elenco valgono solo le prove simulate del core e dello scambio.
7. `not_moved.txt` è superato e contiene un errore noto (giro 13).

**La regola di chiusura del piano va bene:** un bit scritto nell'elenco è un limite dichiarato, e il voto resta al revisore.

## 6. Punti richiesti dalla skill
- **Ambito:** accettato com'è. Meno di 8 file di codice, nessuna divisione necessaria.
- **Architettura:** rilievi 1 e 2. **Codice:** 3, 7, 8. **Prove:** sezione 4. **Prestazioni:** 5. **Documenti e limiti:** 4, 6, 9.
- **Esiste già e si riusa:** `Recorded`, `Replay`, `PROGRAMS`, il banco. Nessun doppione.
- **Fuori ambito:** bit a 1, coppie, singole istanze dei core, fili.
- **Guasto silenzioso senza prova:** uno, il rilievo 1.
```
testo del circuito -> assignments() -> maschera -> un circuito per forma -> right() -> search() -> N| -> merge -> not_seen.txt
                      [MANCA: 1, 3]    [MANCA: 1]                           [c'è]      [MANCA: 2]        [MANCA: 8]
```
- **Lavori paralleli:** nessuno, è tutto in fila.

**Compiti, in ordine** (circa 1-2 ore di Claude più la corsa: stima):
- [ ] T1 (P1): nomi con intervalli, copie di `exchange_skid`, errore su due larghezze. Rilievo 1
- [ ] T2 (P1): lettore del testo e controllo di ogni `<=`. Rilievo 3
- [ ] T3 (P1): prima e ultima FPGA. Rilievo 2
- [ ] T4 (P1): prove 1-4 della sezione 4
- [ ] T5 (P2): numero di parti dai tempi misurati, poi la corsa lunga. Rilievi 5 e 8
- [ ] T6 (P2): documenti e workflow nello stesso commit. Rilievi 4, 6, 7, 9
- [ ] T7 (P1): giro 14 con gstack e revisore esterno nuovo

Registro gstack: non salvato (PERSISTED: no). Questo rapporto è l'unico risultato.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | non installato; nessun altro agente disponibile |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN (non salvato) | 9 rilievi, 1 guasto silenzioso |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** assente, da fare a parte.
- **VERDICT:** alternativa A con le correzioni T1-T4 prima della corsa lunga; eng review required.

NO UNRESOLVED DECISIONS
