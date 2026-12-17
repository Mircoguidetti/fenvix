# Review del codice del riparto dei registri (REGISTRI.md, piano A), 17/12/2026

## Cosa ha verificato / cosa NON ha verificato
- Verificato: la review gstack `review` in modalità completa con `--all-specialists` sul diff non committato da
  `cbcccf9` (`compilatore/registri.py` nuovo, `calendario.py`, `compila.py`, `compila_fpga.py`, `sposta.py`, `mgen.py`,
  `analisi/misura_fra_fpga.py`, `analisi/registri.py`, `analisi/collo_core.py`, `test/test_registri.py` e
  `test/test_guasti_registri.py` nuovi, `test_guasti_compila.py`, `test_guasti_sposta.py`, `test_compila_fase1.py`,
  `test_compila_fpga.py`); le correzioni con le prove rifatte (righe sotto).
- NON verificato qui: le corse vere del 64 core (k 80 e k 96, con e senza spostamento) e il modello C++: passo dopo,
  `NUMERI.md`. Il revisore esterno: sotto, quando c'è.

## Prima della review (durante il codice)
- I 16 guasti di `test_guasti_registri.py` alla prima corsa: 13 presi, 3 no. Un caso nuovo per ognuno (REGISTRI.md §6
  punto 6). Costruendo il caso (m) è venuto fuori un errore vero del conto: i valori `next` vivono fino alla `scrivi`
  di fine Vcycle e la stima non li contava (core d'arrivo stimato 1.984, vero 2.718; riparto fermo al giro 4).
  Corretto (§6 punto 5). Dopo: 16 guasti, tutti presi.

## Giro 1 della review gstack
Dispatching 10 specialists: testing, maintainability, security, performance, data-migration, api-contract,
simplification, state-machines, reliability, cross-cutting; più l'audit dei casi limite (agente "defensive-security
and chaos engineer"). Codex non installato: la seconda opinione è il revisore esterno.

| specialista | esito |
|---|---|
| security, data-migration, state-machines, reliability, casi limite | NO FINDINGS |
| testing | 3 INFORMATIONAL: (1) le righe di `compila.py` che copiano `riparto_registri` quando la scansione tiene lo spostamento non sono provate (tolte, le prove passavano); (2) i 300 circuiti a caso confrontavano solo `compila.py` di `cbcccf9`, non `calendario.py` e `sposta.py` (guasto di prova: numerazione dei registri al contrario, non preso); (3) intestazione di `test_registri.py` vecchia (`giri_max` 3, 1.983). Tutti corretti: prova forzata della scansione con lo spostamento tenuto; confronto con l'intera cartella `compilatore/` di `cbcccf9` estratta con `git archive` in un processo a parte (il guasto ora è preso: "circuito 0 sposta=False: diverso", e diventa il guasto 17 di `test_guasti_registri.py`); intestazione corretta. |
| maintainability | 3 INFORMATIONAL: (1) docstring di `temporanei` vecchia (non diceva dei `next`): corretta. (2) 2.048 scritto in più posti: non cambiato, motivo: è il numero fisso dell'ISA (`isa.py` ferma `rd` oltre 2.047) e il guasto "tetto dei registri largo" prova che il riparto e il calendario restano allineati. (3) `RIPARO_REGISTRI` variabile di modulo: non cambiato, motivo: serve solo alle prove e a `analisi/registri.py` (misura del compilatore di prima), come `TS.BASE`; un argomento nuovo in tutte le chiamate toccherebbe 4 file in più. |
| api-contract | 1 INFORMATIONAL: `analisi/collo_core.py` sostituisce `calendario.pianifica` con una funzione senza `solo_conto`: col riparto si fermava con `TypeError`. Corretto: accetta `solo_conto` e salta l'analisi in quel caso. |
| performance | 1 INFORMATIONAL: un riparto calcola il calendario 4 volte dove ne bastano 2 (la compilazione che si ferma, il giro 1, l'ultimo giro, la compilazione finale). Non cambiato ora, motivo: tocca la forma di `ErroreRegistri` e di `_compila_divisione`; il costo vero si misura sulla corsa del 64 core a k 80 e, se pesa, si corregge lì. |
| simplification | 2 INFORMATIONAL (advisory): `_registri`/`_conta_registri` sono due involucri di `_alloca`; il `for ... else` finale di `ripara` ripete il conto. Non cambiati, motivo: i nomi tengono il testo del guasto "solo_conto lasciato di serie" e la lettura del giro; nessun difetto. |
| cross-cutting | 2 INFORMATIONAL: (1) REGISTRI.md §2 punto 8 dice che `mgen.py` stampa il riparto, non lo faceva: aggiunto. (2) `COMPILATORE.md` diceva ancora "più di 2.048 registri: il k sale": corretto (prima il riparto, poi il k), e in `NUMERI.md` un rimando a REGISTRI.md. |

Esito del giro 1: 0 CRITICAL, 13 INFORMATIONAL (9 corretti, 4 con il motivo scritto sopra).

Prove dopo le correzioni del giro 1 (MISURATO): `test_registri.py` passa (29 s); `test_guasti_registri.py` 17 guasti,
tutti presi; `test_compila_fase1.py` 275 uguali, le 11 combinazioni F_LARGO attese (asserzione nuova);
`test_compila_fpga.py --fase1` 102 uguali, le 3 attese (asserzione nuova). Corsa vera, 64 core F 8 k 80 senza
spostamento: compila, tutte e 8 le FPGA riparate in 1 giro (prima 2.273-2.606 registri, dopo al più 1.894), VCPL 6.084,
compilazione 560 s (`risultati/t8-64core-k80-riparato.txt`).

## Revisore esterno, giro 1 (nuovo, solo file e domanda): PULITO
0 CRITICO, 0 ALTO, 4 MEDIO, 3 BASSO. Ha rifatto a mano anche i chip della fase 1 contro `cbcccf9`: 2.720 compilazioni
su 2.720 uguali (escluso F_LARGO, differenza voluta). Rilievi, tutti guasti in copia non presi:
1. MEDIO: il limite di V = 4 salti non provato (con k 4 e 8 ogni core è entro 4 salti).
2. MEDIO: il margine del core d'arrivo (2.048 − M) non provato.
3. MEDIO: "letti da nessun altro nodo del core" per uscite e `next` non provato.
4. MEDIO: la memoria dei valori già portati in un core (`presenti`) non provata.
5. BASSO: "nessuna compilazione in più" (`primo`) non provato.
6. BASSO: il salto dei candidati già spostati non provato.
7. BASSO: `giri` controllato solo in 3 casi.

Correzioni (`test_registri.py`): `controlla` ora controlla in ogni caso riparato a mano i giri attesi, i salti (al
più V per giro), il conto stimato dei core d'arrivo al più 2.048 − M, con un giro le istruzioni spostate uguali a
quelle contate in info, e nei casi di lettori semplici i conti stimati uguali al vero (partenza) o fra il vero e il
vero + 2 (arrivo). Casi nuovi: (q) uscite lette anche da altri due nodi; (r) k 64 con tutto nel core 36 al centro del
toro 8 x 8; (p) k 2 con un solo core d'arrivo che si riempie fino a 1.984. (a) controlla che nessuna divisione si
compili due volte. Guasti nuovi in `test_guasti_registri.py`: i rilievi 1-5. Esito: 22 guasti, tutti presi
(MISURATO). Rilievo 6: guasto tolto dalla lista e scritto qui, motivo: nei casi misurati non cambia niente (un gruppo
diviso fra due candidati, dopo il primo spostamento, ha guadagno 0 e non si rimette in coda; misurato su `gruppi`,
1.091 vertici in più candidati, e su 1.000 somme a 32 bit); l'effetto possibile è solo sul conto in info, che ora
`controlla` confronta con le istruzioni spostate davvero.

## Giro 2 sulle correzioni: skill gstack (specialista testing) + revisore esterno nuovo
- gstack `review`, specialista testing (scelto per un diff di sole prove; *deciso da Claude, da rivedere*):
  1 INFORMATIONAL. Il confronto bit per bit con `cbcccf9` copre solo i 300 circuiti a caso (al più 21 registri per
  core); (f) confrontava il riparto con il codice di oggi, non con `cbcccf9`. Guasto di prova (registri numerati al
  contrario nei core con più di 500 valori fissi): non preso.
- Revisore esterno (nuovo, solo file e domanda): **PULITO**, 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO. Ha fatto girare
  i 22 guasti (tutti presi, 18 da un'asserzione, 4 da un errore del compilatore su un caso che deve compilare),
  misurato i conti stimati contro il vero nei casi "esatta" (le asserzioni sono vere, il "+2" serve solo in (q)),
  rifatto `test_compila_fase1.py` e `test_compila_fpga.py --fase1` (uguali, liste attese). MEDIO: le righe di
  `compila_spostando` che portano `riparto_registri` quando lo spostamento tiene un passo (il percorso di
  `sposta_piu_lente` con F > 1) non erano provate. Nota: V = 4 non è fissato dalla prova (deciso da Claude, da
  rivedere: resta legato a `V_SERIE`).

Correzioni: (f) ora confronta anche con il compilatore di `cbcccf9` (stesso processo a parte dei 300 circuiti, con la
divisione data); prova nuova con `sposta` forzato a tenere un passo su `compila(k=4, sposta=True)`. Guasti nuovi: i
due sopra. Esito (MISURATO): `test_registri.py` passa (33 s), `test_guasti_registri.py` 24 guasti, tutti presi.
Motivo per non mettere i chip della fase 1 nella prova salvata: chiedono CIRCT e minuti; (f) a 1.987 registri e il
revisore del giro 1 (2.720 compilazioni uguali a mano) coprono i core grandi.

Corsa vera con lo spostamento, 64 core F 8 k 80: lo spostamento della FPGA più lenta (3) non tiene passi, VCPL 6.084
come senza (`spostate [(3, 6084, 6084, False)]`), 1.229 s.

## Revisore esterno, giro 3 (nuovo, solo file e domanda): PULITO, 0 rilievi
Ha controllato che (f) gira davvero il codice di `cbcccf9` (moduli caricati dall'archivio, senza `_riparando`) sullo
stesso circuito e divisione, che i due guasti della numerazione e quello dell'info sono presi da asserzioni vere
(righe 467 e 430), e che `test_registri.py` intero passa (32 s).

Esito: review gstack completa (10 specialisti + casi limite) e specialista testing sulle correzioni; revisore esterno
3 giri: giro 1 PULITO (0/0/4 medi/3 bassi), giro 2 PULITO (0/0/1 medio/0), giro 3 PULITO (0 rilievi). Medi e bassi
corretti o scritti con il motivo sopra.

## Rilettura da capo (17/12 notte): il passo è finito molto prima della stima
Stima del §5 di `REGISTRI.md`: 16,5 ore. Tempo vero (STIMATO dai commit e dai rapporti di questa sessione): codice in
circa 2 ore, tutto il passo (codice, prove, guasti, corse, revisioni) in circa 4 ore. Regola del progetto: si rilegge
da capo e, se manca qualcosa del piano, si rifà.

**Revisore nuovo su ogni voce del piano (§2, §3, §4, §6; solo file e domanda): NON PULITO**, 0 CRITICO, 1 ALTO,
2 MEDI, 5 BASSI. ALTO: la misura A2 del §4 ("da misurare insieme ad A") non c'era. MEDI: il caso (i) mancava; l'esito
atteso di (g) ("i due candidati spostati") non era raggiunto né controllato (si spostava solo l'`or`). BASSI: `giri`
non controllato in tutti i casi riparati; (d) F = 2 senza controllo diretto di `info['div']`; `prova_scelta_di_k` non
aggiornata (§2 punto 7); bit per bit della fase 1 non in uno script salvato; due guasti presi solo dal codificatore
ISA. Nessuna prova "che non controlla niente" né numero senza fonte.

**Fatto** (dettagli in `REGISTRI.md` §6 punti 9 e 10): caso (g) nuovo (`coppie`), caso (i) nuovo
(`padrone_vicino`, con il motivo della differenza − 2 invece di − 1), `giri` in tutti i casi, controllo diretto di
`info['div']` in (d), differenza voluta in `prova_scelta_di_k` misurata sui due commit, `analisi/registri_base_fase1.py`
(2.176 su 2.240 uguali, 64 diverse tutte F_LARGO ferma prima e dopo), motivo scritto per i due guasti presi da
`ErroreISA`, misura A2 (`analisi/albero_contatori.py`, k 80 e k 96). Prove: `test_registri.py` passa (33 s),
`test_compila.py` 17 prove, `test_guasti_registri.py` 24 guasti tutti presi (alla prima corsa uno era perso perché un
controllo nuovo dava KeyError: riscritto come asserzione).

**Review gstack `review` completa, `--all-specialists`** (10 specialisti, in linea perché l'agente non poteva lanciare
subagent; voce esterna della skill non disponibile, sostituita dai revisori esterni qui sotto): 0 critici, 6
informativi (1 MEDIO: la frase su A2 diceva più di quello che lo script misura; 5 BASSI: un numero, 3.558 invece di
3.554; "ogni FPGA" invece di "le altre 7"; messaggi di F_LARGO; docstring; stampa con `--con-sposta`). Tutti corretti.

**Revisori esterni nuovi sulle correzioni:** giro 1 PULITO (2 BASSI, gli stessi due della review); giro 2 NON PULITO
(1 ALTO: intestazione e §4 dicevano "l'albero non è nel core più lento" mentre lo script vede solo i lettori con copie
`x:`, non i nodi interni; 2 BASSI); giro 3 PULITO (1 MEDIO: la FPGA 6 è padrone dei contatori di `sbus`, i suoi
lettori locali non sono visti; 2 BASSI); giro 4 PULITO (2 BASSI di parole); giro 5 PULITO (1 MEDIO: questo rapporto
mancava; 2 BASSI di parole). Tutto corretto; le correzioni del giro 5 sono passate a un revisore nuovo: giro 6 PULITO, 0
rilievi (riga 87 di `REGISTRO-GSTACK.md`).
