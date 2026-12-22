# Revisore esterno indipendente, codice del core v4 (V = 1), giro 1, 22/12/2026

Domanda: il core `lab/rtl-fpga/core-v4/rtl/` con `carica4.py` rispetta `ISA-v4.md` con V = 1? E le prove se ne accorgerebbero se no?

**Esito: PULITO. 0 critici, 0 alti, 2 medi, 2 bassi.** Non ho trovato nessun programma valido che il core esegue male. I due medi
sono: il caricatore non riconosce un core costruito con misure diverse, e le prove non arrivano ai limiti dichiarati.

## Cosa ha verificato / cosa NON ha verificato
- **Letto per intero:** i sei file `.sv`, `fnx4.vlt`, `carica4.py`, `motore4.cpp`, `banco4.cpp`, `rtl4.py`, `denso4.py`, `prove4.py`,
  `prove_modello.py`, `guasti4.py`, `chip4.py`, il nodo e il banco N4, `modello_v4.py`, `isa-v4.csv`, il progetto. `motore4.py`.
  Il contratto.
- **Provato:** script miei in `/tmp/rev-est-cod-g1/`, Verilator 5.054, sulla stessa RTL della cartella (controllato con `diff`).
- **Non verificato:** Vivado (qui non c'è): area, frequenza, che memoria sceglie davvero. `chip4.py` non l'ho rifatto. `prove4.py` e
  `guasti4.py` sul core sano non li ho rifatti: ho usato i loro casi sui guasti miei. Non ho letto gli altri rapporti.

## Rilievi

### M1 (MEDIO) — Un core costruito con misure diverse si carica senza errori e dà valori sbagliati
- **Dove:** `fnx4_macchina.sv:15` e `:217` (il registro delle misure porta solo L, NX, NY, W, CP); `carica4.py:25` e `:240-246`: CN, NLOT,
  NRIGHE, NAG, NRAC, NCON e XF vengono da una costante Python, non dal core. `fnx4_core.sv:21` dice "il caricatore rifiuta LLD e LST su un
  core così" (senza memoria): non è vero, in `carica4.py` `MEM` e `MEM_MASK` non ci sono.
- **Contro cosa va:** progetto §2.7, che promette il rifiuto oltre le misure "costruite" e legge il registro proprio per evitare "valori
  sbagliati senza nessun errore".
- **Prova** (`misure.py`, 6 programmi densi, `controlla_misure` passata in tutti, registro degli errori letto dopo):

  | Core costruito con | Corse sbagliate | Registro degli errori |
  | --- | --- | --- |
  | misure di partenza | 0 su 6 | 0 |
  | CN = 2 | 5 su 6 | 0 |
  | NLOT = 4 | 6 su 6 | 0 |
  | NRIGHE = 16 | 1 su 6 | 0 |
  | MEM_MASK = 0 | 6 su 6 | 0 |

- **Peso:** con i parametri di partenza non succede, perché oggi le due liste sono uguali. Ma `prove4.py` stesso usa già CN = 1 e CN = 2.
- **Correzione:** un secondo registro di sola lettura con CN, XF, NLOT, NAG, NRAC, NCON, NRIGHE (bastano i log2) e uno per i core con memoria;
  `controlla_misure` li confronta e rifiuta LLD e LST dove la memoria manca. Se no, togliere il commento e scrivere il limite in §2.7.

### M2 (MEDIO) — Le prove non arrivano ai limiti dichiarati: sei guasti insieme passano tutto
- **Dove:** `prove4.py` (`CONF`, `prove`) e `guasti4.py` (`PROVE`).
- **Prova** (`mut.py tutti`): una copia dell'RTL con sei guasti **insieme** passa **1.711 casi su 1.711** di `prove4.py` e **129 su 129** di
  quelli usati da `guasti4.py`. Con prove mie ognuno si vede subito:

  | Guasto | Limite dichiarato | Chi lo prende |
  | --- | --- | --- |
  | `fnx4_consegna.sv:195`, solo 3 bit di `i_riga` | 255 righe per lotto | `bordi.py 5` |
  | `fnx4_consegna.sv:65` e `fnx4_raccolta.sv:57`, solo 4 bit del numero di lotto | 64 lotti per verso | `lotti.py`, seme 7 |
  | `fnx4_core.sv:276-277`, solo 6 bit di indirizzo | W fino a 32.768 (`prove4.py` usa solo W = 64) | `bordi.py 3` |
  | `fnx4_core.sv:128`, solo 10 bit di `pc` | 4.096 parole di programma | `bordi.py 1` |
  | `fnx4_passo.sv:109` e `fnx4_core.sv:160`, solo 12 bit di periodo e NOP | VCPL 65.535 | `bordi.py 2` |
  | `fnx4_consegna.sv:207`, tolto `!e1.vuoto` | lotto senza posti (permesso: `posti` vuoto) | `bordi.py 7` |

  `chip4.py` usa memorie più grandi e può vedere il terzo, ma non sta né in `prove4.py` né in `guasti4.py`.
- **L'RTL vera è giusta su tutti e sei:** è un buco delle prove, non del core.
- **Correzione:** una prova "limiti" (4.096 parole, VCPL 65.535, W = 32.768 e una W non potenza di 2, 64 lotti nei due versi, lotto da 255
  righe con Q = 4, lotto senza posti, F = 8) e questi sei guasti nella lista.

### B1 (BASSO) — Un NOP lungo che supera la fine del periodo sfasa il core senza accendere l'errore
- **Dove:** `fnx4_core.sv:65` dice che `e_vuota` copre "il programma è più lungo del periodo"; `:119` e `:167`: con `fine` e `resto > 1`
  `carica` vale 0, quindi `e_vuota` anche.
- **Prova** (`vuota.py`, VCPL = 30, programma da 40 o 41 cicli): 40 NOP da 1 → errori = 16 (giusto); SET + NOP 39 + SET → **errori = 0**, e il
  secondo SET si esegue a periodo sbagliato.
- **Peso:** il caricatore rifiuta già questi programmi. Manca solo la difesa promessa dal commento.
- **Correzione:** aggiungere a `e_vuota` il caso `av && fine && !fine_testa`.

### B2 (BASSO) — Due commenti dicono un controllo che non c'è
- `denso4.py:7-8`: "nelle prove, anche qualche Vcycle di `modello_v4.Macchina`". L'unico uso di `MV.Macchina` è `prove_modello.py:44`, con i
  programmi di `genera_v4`. I programmi densi non passano mai dal modello Python in corsa, e il C++ non controlla le letture con una scrittura in volo.
- `motore4.cpp:6` dice che si prova in `prove4.py`: è `prove_modello.py`.
- **L'ho fatto io** (`a_python.py`): 145 programmi densi, 1.196 Vcycle, RTL uguale al Python per uscite, registri, riporti, memorie, cassette
  e parola. Nessun programma non valido.
- **Correzione:** aggiungere qualche programma denso a `prove_modello.py`.

## Cosa ho attaccato e regge
- **Tanti lotti e tante FPGA** (`lotti.py`, generatore mio): 369 programmi, 3.748 Vcycle, circa 143.000 lotti, 2-8 FPGA, Q 1-4, lotti di
  stato, ingresso e uscita a più righe, scadenze in mezzo al periodo, registri doppi ai bordi delle zone, porte pronte dal 10 al 100 %,
  ritardi fino a 300 cicli, partenze sfalsate fino a 200, ripartenze senza tempo morto. Altri 138 programmi (1.303 Vcycle) anche contro il modello Python.
- **Limiti** (`bordi.py`, `l64.py`): 4.096 parole; VCPL 65.535; W = 1, 100, 16.385 e 32.768; lotti da 255 righe con Q = 4 (1.020 righe su
  1.024); 3.900 passi di raccolta con CN = 1; 64 lotti in un verso con 125 voci di agenda (79 programmi); lotti senza posti.
- **Letti e seguiti ciclo per ciclo, senza trovare errori:** lettura del programma a periodi attaccati, parità delle zone doppie, durata della
  pausa, agenda con il periodo in anticipo, credito prenotato e reso all'avvio, apertura spostata di DP, consegna quando la FPGA parte o si
  ferma nello stesso ciclo, scolo, giri dei contatori della raccolta, dei posti e dei numeri di corsa.
- **Sintesi:** le memorie grandi (programma, dati, cassetta, coda degli XSEND, tabelle, righe) hanno lettura sincrona e una porta di scrittura;
  asincrone solo quelle piccole (al più 256 × 64, la fila dei lotti in uscita). Non ho trovato comportamenti che esistono solo nel simulatore.

**Note, non contate (non provabili qui):** `tab` esce intera dal core come porta di `fnx4_alu` (`fnx4_core.sv:204`), nella fase 3 era dentro:
può diventare 512 registri per core invece di LUTRAM. Da `pw` della raccolta a `x_togli` e alle code dei core non c'è nessun registro, mentre
per `av` ce ne sono DP. Sono da guardare nella prima sintesi.

## Esito
**PULITO**: 0 critici / 0 alti / 2 medi / 2 bassi.
