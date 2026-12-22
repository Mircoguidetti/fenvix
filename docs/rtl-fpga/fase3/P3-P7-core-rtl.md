# Fase 3, P3-P7: core RTL ISA v2 provato con Verilator, N1, guasti (21/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 su questa macchina, 4 core): le prove della tabella sotto, con i comandi. Il
  core RTL dà gli stessi effetti della copia v2 del modello C++ a ogni ciclo e lo stesso stato intero a ogni Vcycle,
  su programmi a caso validi e densi (L 6, 8, 14), sulle prove dirette del modello, su PicoRV32 intero e su Rocket
  piccolo (24.000 Vcycle).
- NON verificato: sintesi, aree e frequenza (fuori da questo lavoro, PROGETTO-fase3.md §5: serve la fase 3 a
  pagamento); il tempo vero della porta dell'host dal PCIe; le forme O8 vere (W per core nell'ISA e nel compilatore:
  qui c'è il parametro e la prova del rifiuto).
- Campi: le prove arrivano fino a questi valori, non oltre (MISURATO dalle prove, sezione Risultati). Programmi a
  caso: fino a 3.582 parole per core, memoria fino a 32.768 parole (base su tutti i 15 bit), caselle degli XSEND su
  tutti i 16 bit, registri d'arrivo dei SEND fino a 2.039 (il resto, 2.040-2.047, lo scrive l'host), NOP fino a 497
  cicli, fino a 64 core per FPGA (8 × 8; il campo `core` ha 11 bit) e 2 FPGA. Prove dirette (`test_n1.py`): `NOP #n`
  fino a 65.535 (tutti i 16 bit) e il buffer degli XSEND pieno, 4.096 voci con un programma di 4.096 parole (P intera):
  di più non si può, perché ogni XSEND è una parola di programma. NON provati: tori più grandi di 8 × 8 (nessuna
  prova, nemmeno Rocket, che è 8 × 8) e più di 2 FPGA.
- Bit 4 degli errori (coda del programma vuota): non si accende con nessun programma delle prove, solo con un
  guasto (`CL-bozza.md`).
- Stima e tempo vero: il piano dava P3-P7 = 11,5 g da senior (STIMATO, PROGETTO-fase3.md §3). Il primo giro del
  codice è stato scritto in meno di un'ora (MISURATO dagli orari di git: fra il commit f61eb465 di P1-P2 alle 14:04
  UTC e il commit dd33b9a7 alle 15:02, insieme ad altro lavoro di P1-P2; un orario d'inizio più preciso non c'è).
  È molto meno della stima: per la regola del progetto il codice si è rivisto da capo con la `review` completa e il
  revisore esterno (P8, sezione Revisione), e quello che mancava (copertura dei campi larghi, del predicato delle
  LST e dei bit di errore della rete) si è aggiunto e riprovato.

## Cosa c'è

| File | Cosa |
| --- | --- |
| `lab/rtl-fpga/fase3/rtl/fnx_core.sv` | core: coda del programma (4 parole, per `NOP #n`), decodifica, 26 istruzioni, memoria locale, buffer degli XSEND, porta dell'host; banco dei registri N4 (`rf_diviso_rete256_lutram.v`) usato così com'è dal suo posto |
| `lab/rtl-fpga/fase3/rtl/fnx_nodo.sv` | nodo del toro senza code né arbitri (prima x poi y), errori di scontro |
| `lab/rtl-fpga/fase3/rtl/fnx_macchina.sv` | NX × NY core e nodi, contatore del Vcycle (preparazione di 4 cicli, poi VCPL cicli), porta dell'host N1, registro degli errori |
| `lab/rtl-fpga/fase3/rtl/fnx.vlt` | configurazione di Verilator: gli array del banco N4 visibili al banco di prova senza cambiare il file |
| `lab/rtl-fpga/fase3/banco/banco.cpp` | banco di prova: include la copia v2 di `motore.cpp`; fa da host; traccia dai segnali veri di scrittura; i due confronti di PROGETTO-fase3.md §2 |
| `lab/rtl-fpga/fase3/banco/rtl.py` | `rtl.Macchina`: stessa interfaccia di `veloce.Macchina`, costruisce la libreria per configurazione |
| `lab/rtl-fpga/fase3/banco/genera.py` | programmi v2 a caso costruiti già validi e densi, con la copertura |
| `lab/rtl-fpga/fase3/banco/test_caso.py`, `test_dirette.py`, `test_n1.py`, `test_guasti_rtl.py` | prove |
| `lab/rtl-fpga/fase3/programmi/prova_v2.py --rtl` | chip veri sul core RTL, contro modello e interprete |
| `docs/rtl-fpga/fase3/CL-bozza.md` | bozza del contratto core ↔ host e testo della regola N1 per l'ISA |

Tempi del core (deciso da Claude, da rivedere; PROGETTO-fase3.md §4): lettura dei registri al ciclo t (dato a t+1),
ALU a t+1, memoria letta alla fine di t+1 per `LLD`, scrittura alla fine di t+L−1 (visibile da t+L), `SEND` nella rete
al ciclo t+L, un salto per ciclo, arrivo scritto alla fine del ciclo t+L+h (visibile da t+L+h+1). Il core vuole
**L ≥ 3** (lettura del banco 1 ciclo, memoria 1 ciclo dopo l'ALU), non L ≥ 6 come scriveva il piano: il piano contava
già gli stadi veri del prodotto e della URAM, che qui in simulazione non ci sono. Le prove a caso girano a L 6, 8 e
14 come da piano.

## Risultati (MISURATO, 21/12/2026)

Python: `/home/claude/strumenti/venv/bin/python`, dopo `source /home/claude/strumenti/ambiente.sh`.

| Prova | Comando (da `lab/rtl-fpga/fase3/banco`) | Esito |
| --- | --- | --- |
| A caso, L 6 | `python test_caso.py --L 6` | 209 programmi, 627 Vcycle, 12 configurazioni (1-64 core, anche 2 FPGA, memorie da 64 e 32.768 parole, un core con VCPL 4.000), tutti uguali; ogni voce di copertura ≥ 1.000 (la più bassa: "LLD a t+L dopo LST stesso indirizzo" 1.004, contata ora solo dopo una LST con predicato 1 sicuro); campi larghi sopra soglia (per esempio "NOP n ≥ 256" 24, "programma > 2.048 parole" 17); 237 s |
| A caso, L 8 | `python test_caso.py --L 8` | 180 programmi, 540 Vcycle, tutti uguali, copertura ≥ 1.000 (LLD dopo LST 1.002), campi larghi sopra soglia, 250 s |
| A caso, L 14 | `python test_caso.py --L 14` | 167 programmi, 501 Vcycle, tutti uguali, copertura ≥ 1.000 (LLD dopo LST 1.005), campi larghi sopra soglia, 251 s |
| Prove dirette | `python test_dirette.py` | 25 prove di test_modello (v2), test_v2 e test_doppio uguali sul core RTL; 19 saltate perché il loro programma non è per questo core (15 con L 1-2, 4 con isa 1 o R ≠ 2.048), elencate dalla prova |
| N1 | `python test_n1.py` | 10 prove: lettura completa a ogni Vcycle uguale al modello; scrittura e rilettura di ogni spazio; fotografia ripristinata in una macchina nuova e corsa uguale; comando a motore in corsa senza effetto e con l'errore acceso (in preparazione e in corsa); registri della macchina in preparazione e in corsa: stato, ciclo, VCPL, errori e Vcycle fatti letti giusti, scritture a motore non fermo con il bit 0 e senza effetto (stessa durata, un Vcycle contato, valore riletto giusto: l'elenco esatto in `CL-bozza.md`); ciclo dopo il reset e dopo un Vcycle con VCPL 0; i posti senza scrittura che non cambiano a motore fermo, il programma riletto su 64 bit, una sola lettura di un core con il bit 0; errori spenti solo nei bit scritti a 1; Vcycle con VCPL 0; buffer degli XSEND letto in ordine di emissione; memoria oltre W che legge 0 e non scrive; (la tabella riga per riga è in `CL-bozza.md`) scontri sul collegamento x, sul collegamento y e due arrivi accendono i bit 1, 2, 3 degli errori (solo RTL) e lo stesso programma senza scontro no; core senza memoria (O8) rifiutato con LLD/LST e accettato senza, e la sua memoria letta 0 con la porta; `NOP #n` fino a 65.535; buffer degli XSEND pieno (4.096 voci) |
| Guasti | `python test_guasti_rtl.py` (diviso in 3 processi con `--parte 0/3`, `1/3`, `2/3`) | 112 guasti (le 26 istruzioni, tempi e durata del Vcycle, rete e suoi errori, banco dei registri, porta dell'host compresi i registri della macchina in corsa, larghezza dei campi, buffer degli XSEND, banco di prova): 112 presi: 111 in 3.284 + 3.344 + 3.492 s (`/tmp/giro9/`), più quello aggiunto dopo il giro 9 in 295 s (`/tmp/giro10/`). Conta come preso solo una differenza col modello o una prova fallita (non un errore del modello o del generatore). I 9 guasti dei campi tagliati (indirizzo del programma 11 bit, base 6, casella 6 e 8, core d'arrivo 4, NOP 8, 9 e 15, registro d'arrivo 6) li prendono i programmi larghi e le prove dirette aggiunte; il buffer degli XSEND di 256 voci lo prende la prova del buffer pieno; un Vcycle un ciclo più lungo lo prende il controllo della durata (VCPL cicli di corsa, VCPL + 4 in tutto), nuovo nel banco. Il bit 4 degli errori lo accende il guasto "coda del programma corta" (`bit_coda_vuota`, errori 0b10000) |

Chip veri, da `lab/rtl-fpga/fase3` (`python programmi/prova_v2.py FNX --rtl ...`): a ogni ciclo gli effetti del
core RTL uguali al modello, a ogni Vcycle lo stato intero uguale al modello e lo stato per nome uguale all'interprete
della fase 1.

| Chip | FNX-IR (sha256) | k, toro, VCPL | Vcycle | Esito |
| --- | --- | --- | --- | --- |
| PicoRV32, firmware intero (`--pico`) | 42c73f1085104117 | 8, 3 × 3, 587 | 621.533 | tutto uguale; firmware "ok", fine 3331305460, come la fase 1; 406.420.983 cicli RTL (814 Vcycle/s con il modello, con le prove dei guasti in parallelo sulla macchina: circa 13 min di corsa; 1.037 Vcycle/s nella corsa del giro 1, da sola); 126 letture complete con N1 (ogni 5.000 Vcycle e dopo l'ultimo), l'ultima in 0,1 s: se tutte uguali, circa il 2% della corsa (STIMATO) |
| Rocket piccolo (`--cicli-rif 24000 --ogni-n1 12000`, reset nei primi 20 cicli; FNX-IR da `fase1/prova_rocket.py` con il FIRRTL di `installa-rocket.sh`) | 4041872d83d8be5f | 64, 8 × 8, 1.232 | 24.000 | tutto uguale; 36.972.627 cicli RTL (73 Vcycle/s con modello e interprete, circa 5 min 30 s di corsa); 3 letture complete con N1 (Vcycle 0, 12.000 e dopo l'ultimo), l'ultima in 7,0 s: se tutte uguali, circa il 6-7% della corsa (STIMATO) |

Tutte le prove di questa pagina, chip compresi, sono rifatte con il codice finale dopo il giro 1 della revisione
e di nuovo dopo il giro 2 e dopo il giro 3 (21/12, log in `/tmp/giro2/`, `/tmp/giro3/` e `/tmp/giro4/`, non nel repo; i Vcycle/s e i tempi delle letture scritti per i chip sono della corsa in `/tmp/giro3/`, quella in `/tmp/giro4/` hanno dato gli stessi cicli RTL con la macchina più carica). Rispetto alla prima corsa i cicli RTL sono di più di un ciclo per core
a ogni Vcycle (PicoRV32 + 9 × 621.533, Rocket + 64 × 24.000): è la lettura del numero di XSEND di ogni core con la
porta dell'host, aggiunta per il guasto "buffer XSEND non azzerato".

## Scelte e scarti dal piano (deciso da Claude, da rivedere)

- La copertura la conta il generatore sul programma, non il banco sui segnali: il programma è lo stesso a ogni
  Vcycle e il banco confronta ogni Vcycle, quindi ogni cosa contata è successa e il core l'ha fatta uguale al modello.
  Le letture "proprio a t+L" si contano per difetto (un registro letto e riscritto nello stesso ciclo non si conta).
- Le prove dirette non sono nuove: sono quelle del modello (test_modello v2, test_v2, test_doppio), che hanno già i
  valori limite di ogni istruzione, fatte girare sul core.
- N1 si legge a ogni Vcycle nelle prove a caso e dirette; sui chip ogni N Vcycle (PicoRV32 5.000, Rocket 12.000) e
  dopo l'ultimo, come da piano (costo ≤ 10%).
- XSEND fra FPGA: il banco simula F macchine (F = 2 nelle prove a caso) e fa da host fra loro.

## Revisione (P8)

Skill gstack `review` completa (modalità full, tutti gli specialisti; gli specialisti girano dentro la stessa istanza,
perché un sotto-agente non ne lancia altri: lo dice il file) e revisore esterno (un'altra istanza di Claude, solo
file e domanda). Codex non c'è. Solo rilievi provati (comando, test o controesempio).

| Giro | gstack (critici/alti/medi/bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0/0/2/2 (`gstack/07-review-P3-P7.md`) | 0/0/2/2 (`gstack/revisore-esterno-P3-P7-giro1.md`) | PULITO tutti e due; medi e bassi corretti sotto |
| 2 | 0/0/0/1 (`gstack/08-review-P3-P7-giro2.md`) | 0/0/0/3 (`gstack/revisore-esterno-P3-P7-giro2.md`) | PULITO tutti e due; bassi corretti sotto |
| 3 | 0/0/0/0 (`gstack/09-review-P3-P7-giro3.md`) | 0/0/0/1 (`gstack/revisore-esterno-P3-P7-giro3.md`) | PULITO tutti e due; il basso corretto sotto |
| 4 | 0/0/0/1 (`gstack/10-review-P3-P7-giro4.md`) | 0/0/0/1 (`gstack/revisore-esterno-P3-P7-giro4.md`) | PULITO tutti e due; i bassi corretti sotto |
| 5 | 0/0/0/2 (`gstack/11-review-P3-P7-giro5.md`) | 0/0/0/1 (`gstack/revisore-esterno-P3-P7-giro5.md`) | PULITO tutti e due; i bassi corretti sotto |
| 6 | 0/0/0/3 (`gstack/12-review-P3-P7-giro6.md`) | 0/0/0/3 (`gstack/revisore-esterno-P3-P7-giro6.md`) | PULITO tutti e due; i bassi corretti sotto |
| 7 | 0/0/0/3 (`gstack/13-review-P3-P7-giro7.md`) | 0/0/0/4 (`gstack/revisore-esterno-P3-P7-giro7.md`) | PULITO tutti e due; i bassi corretti sotto |
| 8 | 0/0/0/3 (`gstack/14-review-P3-P7-giro8.md`) | 0/0/0/2 (`gstack/revisore-esterno-P3-P7-giro8.md`) | PULITO tutti e due; i bassi corretti sotto |
| 9 | 0/0/0/1 (`gstack/15-review-P3-P7-giro9.md`) | 0/0/0/1 (`gstack/revisore-esterno-P3-P7-giro9.md`) | PULITO tutti e due; lo stesso basso, corretto sotto |
| 10 | 0/0/0/0 (`gstack/16-review-P3-P7-giro10.md`) | 0/0/0/0 (`gstack/revisore-esterno-P3-P7-giro10.md`) | PULITO tutti e due, nessun rilievo |

Rilievi del giro 1 (confermati: tutti; nessuno ribaltato) e correzioni:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| M1 (tutti e due): "LLD a t+L dopo LST" contava anche LST con predicato 0 | registri costanti 1 e 0 (1.740, 1.741) per il predicato; si conta solo dopo una LST che scrive di sicuro | `test_caso.py`: 1.004 / 1.002 / 1.005 a L 6 / 8 / 14 |
| M2 (tutti e due) e B2: campi larghi mai provati (casella ≤ 63, registro d'arrivo ≤ 1.831, base ≤ 63, NOP ≤ 9, programmi ≤ 414 parole, ≤ 16 core); 5-7 guasti di larghezza non presi | generatore su campi larghi (tutti i bit, tranne `NOP #n`: fino a 497); configurazioni nuove (memoria 32.768, 8 × 8, VCPL 4.000); 7 guasti di larghezza nuovi | 7/7 presi; valori raggiunti nella sezione in cima |
| B1 / B3: bit 1-4 degli errori mai accesi, `CL-bozza.md` li diceva provati | `prova_errori_della_rete` (bit 1-3), 3 guasti che spengono i bit (presi), `bit_coda_vuota` (bit 4); testo di `CL-bozza.md` corretto | `test_n1.py` 6/6; guasti presi |
| B4: la regola 2 di `CL-bozza.md` non diceva la lettura per nome prima dello scambio | aggiunta (ISA §6) | testo |
| Note: guasti contati presi anche su errore del modello; campi delle viste non usati; ora d'inizio non verificabile | tolti dal conteggio; tolti i campi e i `public` che non servono; orario rifatto dai commit | `test_guasti_rtl.py` 65/65 |

Rilievi del giro 2 (confermati: tutti) e correzioni:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (esterno) `NOP #n` provato solo fino a 497: un guasto a 9 bit non preso | `prova_nop_lunghi` (n fino a 65.535); guasti a 9 e 15 bit | presi |
| B (esterno) buffer degli XSEND usato al più per 133 voci: un buffer di 256 voci non preso | `prova_buffer_xsend_pieno` (4.096 XSEND, P intera); guasto "buffer di 256 voci" | preso |
| B (tutti e due) "tori più grandi di 8 × 8 e più di 2 FPGA provati con Rocket": falso | frase corretta: non provati | testo |
| Note: durata del Vcycle non controllata; commento del predicato (V, non C); "senza scontro" provato solo in x | controllo della durata nel banco e guasto "Vcycle un ciclo più lungo"; commento corretto; "senza scontro" per tutti e 3 i casi | preso; `test_n1.py` 8/8 |

Dopo le prove del giro 2 è cambiato il testo di un messaggio d'errore del banco (cicli "in tutto" contati con il
ciclo finale); dopo il giro 3 il banco ha il comando in corsa di sola lettura e la costante `NPREP`: tutte le prove
sono rifatte con il banco finale (`/tmp/giro4/`). Dopo il giro 4 sono cambiati solo `test_n1.py`,
`test_guasti_rtl.py` e i testi: rifatti quei due (`/tmp/giro5/`); le prove a caso, dirette e dei chip non usano quei
file e il loro risultato del giro 4 vale. Lo stesso dopo il giro 5 (`/tmp/giro6/`: `test_n1.py` 10/10, guasti 93/93) e dopo il giro 6 (`/tmp/giro7/`: `test_n1.py` 10/10, guasti 102/102) e dopo il giro 7 (`/tmp/giro8/`: `test_n1.py` 10/10, guasti 104/104) e dopo il giro 8 (`/tmp/giro9/`: `test_n1.py` 10/10, guasti 111/111) e dopo il giro 9 (`/tmp/giro10/`: il guasto nuovo preso; il resto non cambia).

Rilievo del giro 3 (confermato) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (esterno) `CL-bozza.md` diceva provato "tutto", ma 6 comportamenti dei registri della macchina a motore in corsa non li provava nessuna prova (6 guasti non presi) | `prova_registri_della_macchina_in_corsa` in `test_n1.py` e 6 guasti nuovi (scrittura dei registri della macchina senza errore, lettura di un core senza errore, VCPL scritto in corsa, errori spenti in corsa, ciclo letto male, stato 1 in corsa); il comando in corsa del banco può ora anche solo leggere | vedi Guasti |
| Note: 6,3% di Rocket (viene 6,4-6,7%); il 4 di NPREP scritto a mano nel banco; import ripetuti in `test_n1.py` | "circa il 6-7%"; costante `NPREP` nel banco; import in una funzione sola | testo, `test_n1.py` |

Rilievi del giro 4 (confermati: tutti e due, sullo stesso punto) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (tutti e due) `CL-bozza.md` diceva ancora provato "tutto", ma altre righe del contratto non le provava nessuna prova (in tutto 11 guasti dei revisori non presi: in preparazione VCPL ed errori scritti e lettura di un core senza errore; `avvio` in corsa senza errore; errori e Vcycle fatti letti 0 in corsa; scrittura degli errori che spegne tutto; VCPL 0 non contato; buffer degli XSEND in ordine rovescio; core senza memoria che legge un valore) | `prova_porta_della_macchina`, controlli nuovi in `prova_scrivi_e_rileggi` (memoria oltre W) e `prova_core_senza_memoria`; 11 guasti nuovi; in `CL-bozza.md` la tabella riga per riga con la prova di ognuna e quello che resta non provato | vedi Guasti |

Rilievi del giro 5 (confermati) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (tutti e due) regola 1 "in preparazione" provata solo in parte: errori e Vcycle fatti letti in preparazione non controllati, `avvio` scritto in preparazione e scritture dei registri 4-15 senza prova; il valore del ciclo in preparazione non scritto nel contratto | controlli nuovi in `prova_porta_della_macchina`; nel contratto il valore del ciclo fuori dalla corsa e cosa fa una scrittura nei posti "—" (provato) | 6 guasti nuovi, vedi Guasti |
| B (gstack) bit 63 del programma mai riletto con la porta | `prova_scrivi_e_rileggi` scrive e rilegge parole con il bit 63 | guasto "programma letto senza il bit 63" |

Rilievi del giro 6 (confermati: tutti; stesso tipo nei due revisori) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (tutti e due) ciclo "0 dopo il reset" e "0 dopo un Vcycle con VCPL 0" scritti nel contratto ma non letti da nessuna prova | letti in `prova_porta_della_macchina` | 2 guasti nuovi |
| B (tutti e due) scritture a motore non fermo nei registri 2, 4, 5, 6-15 e in `avvio`: provato solo il bit 0, non "senza effetto" (guasti che cambiano il ciclo, fermano il motore, cambiano i Vcycle fatti o fanno ripartire la preparazione non presi) | per ognuna: stessa durata del Vcycle di una lettura sola, un Vcycle contato, valore giusto letto subito dopo, anche per il registro 5 | 4 guasti nuovi |
| B (gstack) posti "—" del core: provato solo il posto scritto (una scrittura in 33 o 4.096 che cambia lunghezza o tabella non presa) | dopo le scritture si rileggono anche lunghezza e tabella | 2 guasti nuovi |
| Note: "registro 15" non nel contratto; "7 guasti" del giro 5 erano 6 + 1 | riga 6-15 nel contratto (letti 0, provato); numero corretto | 1 guasto nuovo |

Rilievi del giro 7 (confermati) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (tutti e due) "senza effetto" scritto anche per VCPL, errori e comandi ai core, provato solo per gli altri | durata, conto e valore controllati anche per VCPL (preparazione e corsa), errori, un registro di un core, una parola di programma; la frase del contratto ora elenca esattamente cosa è provato | `test_n1.py` |
| B (tutti e due) registri 6-15 provati solo sul 6 e sul 15 | letti e scritti tutti, da 6 a 15 | guasto "registro 9 letto come VCPL" |
| B (gstack) ciclo in preparazione dopo un Vcycle con VCPL 0 non letto | letto | guasto "ciclo letto in preparazione come VCPL − 1" |
| B (esterno) posti "—" a motore fermo: VCPL e voci 1, 2, 4.095 del buffer non riletti | riletti | `test_n1.py` |
| B (esterno) 3 guasti "scritti in corsa" senza la condizione di motore non fermo | condizione aggiunta: ora li prende solo la prova nuova | guasti presi |
| Note: la regola 3 non diceva che il numero degli XSEND riparte da 0; `avvio` parte con qualsiasi valore | testo del contratto | testo |

Rilievi del giro 8 (confermati) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B (tutti e due) parola del programma (e registro di un core) scritta a motore non fermo: il valore riletto dopo non si guardava | riletto e confrontato con quello di prima | guasto "programma scritto anche a motore non fermo" |
| B (tutti e due) `avvio` "con qualsiasi valore" e "letto 0" a motore fermo senza prova | scritto con 0, 2, 0xFFFF, 1: ogni volta un Vcycle; letto 0 | 2 guasti nuovi ("avvio solo con il bit 0 a 1", "avvio solo con il valore 1") per la scrittura; per "letto 0 a motore fermo" il guasto "avvio letto come VCPL solo a motore fermo" (aggiunto dopo il giro 9: "avvio letto come VCPL" lo prendeva già la lettura in corsa) |
| B (gstack) un controllo del buffer degli XSEND perso nella correzione del giro 7 | rimesso | guasto "tabella scritta anche nel buffer degli XSEND" |
| Note: guasti di stato e ciclo scritti a motore fermo tolti dalla lista al giro 7; "registro 15" in `CL-bozza.md`; data | rimessi (2 guasti); "registri 6-15"; data 21-22/12 | testo |

Rilievo del giro 9 (confermato da tutti e due) e correzione:

| Rilievo | Correzione | Prova |
| --- | --- | --- |
| B il guasto "avvio letto come VCPL" lo prendeva già la lettura in corsa: la riga nuova "avvio letto 0 a motore fermo" non era provata da nessun guasto, e il testo diceva "3 guasti nuovi" | aggiunto il guasto "avvio letto come VCPL solo a motore fermo"; testo corretto | preso con `('avvio letto a motore fermo', 0)` (`/tmp/giro10/guasto_nuovo.log`, MISURATO) |
