Esito: PULITO. 0 / 0 / 2 / 3

# gstack plan-eng-review, giro 2, su `../PIANO.md` (23/12/2026)

Voti: critici / alti / medi / bassi. Modo ridotto: gli script di gstack non sono installati, quindi niente telemetria e niente registro. Dove la skill farebbe una domanda c'è la correzione proposta.
Percorsi da `lab/rtl-fpga/`. Prove mie in `/tmp/rev2/`, ognuna sotto il minuto; usano una copia del prototipo del giro 1 (`/tmp/rev01b/proto.py`).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** tutto il piano, CORSIA-v4, ISA-v4 (§1-§9), `PIANO-v4.md` r. 483-532, e il codice del §2 del piano; in più `controlla4.py`, `carica4.py`, `confronto.py`, `tb_parole.sv`.
- **Verificato con programmi:** i rilievi 1, 2, 3 e 4. Il 5 è provato con file e riga.
- **NON verificato:** il Rocket piccolo (il suo FNX-IR qui non c'è), Verilator, le ore e i tempi stimati. `schedule.cpp`, `verify_program.py` e `fast_run.py` non esistono ancora.

## I rilievi del giro 1
| Rilievo | Nel testo di oggi |
| --- | --- |
| `01` n. 1 (alto): P7 non vede i bit X | corretto: gira anche l'interprete, tutti i bit, e le liste dei nomi |
| `01` n. 2, `01b` M1: `scegli` conta la corsia | **corretto a metà**: vedi rilievo 1 qui sotto |
| `01` n. 3, `01b` M2: la ricerca perde `XRCV` e `XSEND` | corretto: `search.py` nostro sul grafo intero, conto dei nodi in P2 |
| `01` n. 4: P6 e P8 solo nel reset | corretto: metà corsa e stato a caso |
| `01` n. 5: 12.000 cicli | corretto: 24.000 con il secondo reset |
| `01` n. 6: `corsia.cpp` | corretto: è la base (ma vedi rilievo 4) |
| `01` n. 7, `01b` M3: `--no-lane` | corretto: controlli della v4, e un quarto di P2 |
| `01` n. 8, `01b` B1: prima letture, poi scritture | corretto, con il caso a mano |
| `01` n. 9: durata di `XSEND`, `XRCV` fuori dalla scelta | corretto (§3.3, §3.4) |
| `01` n. 10 e 11, `01b` B2, B3, B4 | corretti |

## Rilievi nuovi

### 1. MEDIO. `scegli` "senza la corsia": presa alla lettera, toglie anche i registri dei valori che la corsia manda ai core
- **Dove:** piano r. 26 e r. 47. Il giro 1 diceva di tenere gli `invio` dalla corsia ai core: nel testo non c'è.
- **Perché:** `registri4.py` r. 44-46 e 55-56 dà un registro alla copia di uno stato partendo dal suo padrone, e a un arrivo partendo dal nodo `invio`. Se padrone e nodo stanno nella corsia e si tolgono, il core che legge resta senza registro.
- **Prova** (`sc.py`, PicoRV32, 8 × 8, seme 1): senza la corsia mancano **338** registri a chi legge (249 `SEND` e 89 copie), e `scegli` risponde lo stesso "tutti i core stanno". Tenendo solo gli `invio` ne mancano ancora 89.
- **Effetto:** la compilazione si ferma sui chip veri; non esce un programma sbagliato.
- **Correzione:** scrivere: "`scegli` riceve il piano **intero**; dalla risposta si butta tutto quello che riguarda il core NX · NY (fuori, registri, conti); i registri della corsia li scrive solo `lane_registers.py`". È la strada del prototipo del giro 1, provata su 1.640 circuiti.

### 2. MEDIO. Il controllo a parte non guarda l'ordine delle memorie, e il piano non cita quello che già lo fa
- **Dove:** piano r. 51-52 e P3 (r. 62). Chiede che "ogni scrittura in memoria" abbia il valore giusto, non che le scritture siano nell'ordine giusto né che ogni `LLD` venga prima delle `LST`. Fra i guasti di P3 l'ordine non c'è.
- **Prova** (`mem.py`): una memoria con due scritture sullo stesso indirizzo. Metto la prima `LST` dopo la seconda (ciclo 20 invece di 16): valori e indirizzi sono tutti giusti, `modello_v5.Programma` e `Limiti` **accettano**, ma il registro letto vale 14.025 invece di 20.357. Il controllo (b), come è scritto, accetterebbe anche lui.
- **Anche per `LLD`:** il modello se ne accorge solo mentre gira (`isa-v4/modello_v4.py` r. 542), non al caricamento.
- **C'è già:** `compilatore-v4/controlla4.py` segue i nomi dei valori nello stesso modo e controlla tutte e due le cose (r. 280 e 283), più i registri del chip che mancano nel documento (r. 120). Il §2 non lo nomina.
- **Correzione:** nel §2 aggiungere `controlla4.py` come lista delle regole da coprire. Nel §3.9 (b) aggiungere: stesse scritture, nello stesso ordine del FNX-W; ogni `LLD` prima di ogni `LST` di quella memoria; nessun nome del chip mancante. In P3 i tre guasti uguali.

### 3. BASSO. Nessuna prova guarda la regola "`XSEND` della corsia finisce a t + L"
- **Dove:** piano r. 45. P1 è senza `XSEND`, P2 non ha un banco reattivo, P7 usa l'esecutore veloce, che non ha lotti.
- **Prova** (`reatt.py`, 60 circuiti a caso): tolta la regola (t + Lf), i controlli del §3.9 accettano 60 programmi su 60, e **4** possono bloccare un banco reattivo (s + L > VCPL + scadenza). Con la regola sono 0. Il guasto di P4 su questa regola resterebbe vivo.
- **Correzione:** il modello calcola già `reattivo` (`modello_v4.py` r. 327): aggiungere al §3.9 (a) "e `reattivo` deve essere vero".

### 4. BASSO. `calendario` di `corsia.cpp`, quando un banco è pieno, non dà errore
- **Dove:** piano r. 30 e 43. `corsia.cpp` r. 210: `if (t > CICLI - 200) return CICLI;`. Il Python invece si ferma con `ErroreTetto`.
- **Prova** (`cpp.py`, PicoRV32, 4 × 4, 926 istruzioni nella corsia): con banchi da 20 registri finisce con uscita 0, scrive VCPL 12.000 e lascia **3.096 nodi su 3.481 senza ciclo**. Con 256 è giusto (714).
- **Effetto:** se non sta la prima divisione, non c'è un "migliore trovato fin lì" a cui tornare. I controlli dopo fermano il programma, ma con un motivo falso.
- **Correzione:** `schedule.cpp` rende un errore distinto. Se non sta la partenza, quel seme si scarta con quel motivo. In P1, con i banchi piccoli: dove il Python dà `ErroreTetto`, errore anche qui.

### 5. BASSO. "Non si scrive niente" lascia lì il programma vecchio con lo stesso nome
- **Prova:** `compila4.py` r. 211-212 e 348 toglie i file vecchi **prima** di compilare, proprio per questo. `modello_v5.scrivi_file` (r. 298) li sostituisce solo se si arriva in fondo. Se la compilazione si ferma, `NOME` è ancora quello di prima e una prova può passare su quello.
- **Correzione:** nel §3 un passo 0: togliere `NOME.fnxp.json`, `.fnxp.bin`, `.fnxc.bin` e il rapporto. Vale anche fra una corsa con la corsia e una con `--no-lane`.

## Guasti possibili e chi li prende
| Guasto | Oggi | Dopo le correzioni |
| --- | --- | --- |
| Registro mancante per un valore dalla corsia | la compilazione si ferma | non succede (ril. 1) |
| Scritture in memoria scambiate | P2 e P7, se capita lo stesso indirizzo | ogni compilazione (ril. 2) |
| Riporto spezzato | §3.3, §3.9, P5 | uguale |
| Bit sbagliato in un registro sempre X | P7 con l'interprete | uguale |

**Misura del lavoro:** giusta, niente da tagliare. **Fuori, giusto così:** più FPGA, rimedi dei registri, lr10, nuova misura del VCPL. **In parallelo:** `verify_program.py` e `fast_run.py` si scrivono senza aspettare la ricerca; grafo, calendario e ricerca vanno in fila.

## GSTACK REVIEW REPORT
| Revisione | Giri | Stato | Rilievi |
| --- | --- | --- | --- |
| Eng Review | 2 | PULITO | 0 critici, 0 alti, 2 medi, 3 bassi |

**VERDICT:** pulito. Correggere i due medi nel testo prima di scrivere il codice. Voce esterna non lanciata da qui (compito: nessun altro agente). NO UNRESOLVED DECISIONS
