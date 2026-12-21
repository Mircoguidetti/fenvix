# Revisore esterno, P3-P7 (core RTL, banco, generatore, documenti), giro 1 (21/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 2, BASSO 2.

Commit rivisto: dd33b9a7 (ramo `claude/agenti`). Ho ricevuto solo i file e le domande. Non ho cambiato nessun file
del repo tranne questo. I miei programmi e i log sono in `/tmp/rev-est-f3-p3/` (fuori dal repo):
`guasti_rev.py` (guasti nuovi, stessa idea di `test_guasti_rtl.py`: copia dei sorgenti in una cartella temporanea),
`prove_rev.py` (prove nuove con i valori attesi scritti a mano dal contratto), `an/copertura.py`, `an/campi_chip.py`,
`vuota.py`, `log-*.txt`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator della macchina, 21/12): letto tutto il RTL contro ISA.md e isa.csv, campo per
  campo; rifatte le prove `test_caso.py --L 6` e `--L 8`, `test_dirette.py`, `test_n1.py`; 13 guasti nuovi provati
  contro le prove del commit; 6 prove nuove sul RTL vero; copertura ricontata sulle tracce del modello; campi usati
  dai programmi dei due chip.
- NON verificato: `test_caso.py --L 14` non l'ho rifatto (ho rifatto solo la parte del generatore: con 212 programmi la
  voce più bassa arriva a 1.000, come dice il documento); `test_guasti_rtl.py` intero non l'ho rifatto (ho rifatto un
  guasto, "coda del programma corta": preso); le corse dei chip le ho lette solo dai log `/tmp/p5_pico.log` e
  `/tmp/p5_rocket.log`.

## Risposte alle domande

**A. Il core segue l'ISA v2?** Sì, per quanto ho provato: nessun programma valido trovato su cui il core sbagli.
- Letti tutti i campi (rd, a, b, c, d, #v, #n, #k, #lo, #w, #f, #base, #core, #slot) e la semantica delle 26
  istruzioni: corrispondono a isa.csv. Tempi: lettura del banco a t (dato a t+1), scrittura alla fine di t+L−1
  (visibile da t+L), SEND nella rete a t+L, un salto per ciclo, arrivo scritto alla fine di t+L+h (visibile da
  t+L+h+1). `LLD` legge la memoria alla fine di t+1 e non al ciclo t: la differenza la vede solo un `LST` emesso fra
  t−L+1 e t−L+2, cioè un programma che il modello rifiuta (finestra in volo t0+1 ... t0+L−1, con L ≥ 3).
- Prove nuove sul RTL vero (`prove_rev.py`, valori attesi scritti a mano, tutte passate):
  `prova_campi_larghi` (W = 16.384, `LST`/`LLD` con #base 16.000, `XSEND` alla casella 40.000, `NOP #60000`);
  `prova_toro_8x8` (SEND dal core 0 al 63, 14 salti, letto proprio a t+L+15); `prova_prima_x_poi_y` (due SEND che
  prima-y si scontrerebbero e prima-x no); `prova_programma_lungo` (3.540 parole in un core); programmi a caso
  su 8 × 8, W 16.384 e 32.768, L 3, 4, 5, 7, 9; `prova_errori_della_rete` (sotto, BASSO 1).

**B. Il banco può lasciar passare un core sbagliato?** Per i guasti dentro le configurazioni provate, no: li ha presi
tutti, anche quelli che lasciano giusta la traccia. Fuori da quelle configurazioni sì (MEDIO 2).
Guasti nuovi (`guasti_rev.py`; G = prove di `test_guasti_rtl.py`, C = 81 programmi come `test_caso` su 9 tori e L 6, 8, 14,
D = `test_dirette`, X = le mie prove nuove):

| Guasto | Preso da |
| --- | --- |
| scrittura del banco ritardata di 1 ciclo, segnali della traccia giusti | G (al ciclo visibile 13) |
| scrittura della parte della rete ritardata di 1 ciclo, traccia giusta | G (ciclo visibile 20) |
| rete prima y poi x (stessi tempi d'arrivo) | G |
| prestito di SUBB senza C[c] | G |
| arrivo di un SEND con C = 1 | G |
| predicato di LST dal bit 1 | G |
| `im_ra` a 11 bit (programmi > 2.048 parole) | **non da G, C, D**; solo da X |
| `#base` a 6 bit | **non da G, C, D**; solo da X |
| `#slot` di XSEND a 6 bit | **non da G, C, D**; solo da X |
| `#core` di SEND a 4 bit | **non da G, C, D**; solo da X |
| `NOP #n` a 8 bit | **non da G, C, D**; solo da X |
| errori di scontro della rete spenti | **non da G, C, D**; solo da X (`prova_errori_della_rete`) |
| errore "coda vuota" spento | da nessuna prova (nemmeno X) |

Il confronto non si annulla: la traccia è ordinata e confrontata come lista intera (un effetto in più o in meno
si vede); lo stato si confronta su tutti i 2.048 registri delle 4 copie e su tutta la memoria, anche per i core
fuori dal programma; il numero di voci del buffer degli XSEND si controlla a ogni Vcycle.

**C. Il generatore fa programmi validi e densi? La copertura è vera?** Validi: sì (il modello li accetta tutti nelle
corse rifatte). Densi: in media il 73% dei cicli di ogni core emette un'istruzione (0,731 su 1 core, 0,747 su
3 × 3, 0,721 su 4 × 4 L 14, 0,737 su 2 × 2 × 2 F; 5 programmi ciascuno; il resto sono `NOP`, compresi gli ultimi L
cicli, che servono). Copertura: vera per quasi tutte le voci; per una no (MEDIO 1).

**D. I numeri e i comandi sono veri?** Sì, quelli che ho rifatto:
- `test_caso.py --L 6`: 258 programmi, 774 Vcycle, 9 tori, voce più bassa "LLD a t+L dopo LST" 1.001: uguale
  (71 s invece di 99 s, librerie già costruite). `--L 8`: 263 programmi, 789 Vcycle: uguale.
- `test_dirette.py`: 25 passate, 19 saltate (2 con L 1, 13 con L 2, 4 con isa 1 o R ≠ 2.048): uguale.
- `test_n1.py`: 5 prove passate. `GUASTI` di `test_guasti_rtl.py` ha 55 voci.
- Log dei chip: PicoRV32 621.533 Vcycle, 400.827.186 cicli RTL, 13 min 25 s, 126 letture N1; Rocket 24.000 Vcycle,
  35.436.627 cicli, 8 min 7 s, 3 letture da 7,4 s (22,2 s su 487 s = 4,6%): uguali al documento.
- `CL-bozza.md` descrive quello che fa il RTL (indirizzi, spazi, letture al ciclo dopo, errori che restano finché
  l'host non li spegne, comando in corsa senza effetto). Due punti nei BASSO sotto.

## Rilievi confermati (provati)

### MEDIO 1. La voce di copertura "LLD a t+L dopo LST stesso indirizzo" conta anche le LST che non scrivono
- Dove: `genera.py`, LST con predicato `c` preso da `scegli_sorgente` (un valore qualsiasi), e la voce contata in
  `_istruzione` senza sapere se il bit 0 del predicato è 1. `P3-P7-core-rtl.md` dice "ogni voce di copertura ≥ 1.000".
- Prova (`an/copertura.py`, che rifà gli stessi programmi di `test_caso` e legge la traccia del modello C++ a ogni Vcycle):
  L 6, 258 programmi: il generatore conta 1.001; nelle tracce le LLD proprio a t+L dopo una LST dello stesso indirizzo
  sono 3.078 (3 Vcycle), ma la LST scrive davvero (predicato 1) solo in 477; eventi distinti con almeno un Vcycle a
  predicato 1: **205**. L 14, 212 programmi: 1.000 contati, 527 su 3.081, **241** distinti. Con predicato 0 la LLD
  legge un valore che nessuno ha scritto in quel Vcycle: un guasto della memoria nei tempi non si vede.
- Peso: la voce che conta è circa 1/5 della soglia. Il comportamento è comunque provato più di 200 volte senza
  differenze, e i guasti della memoria del commit sono presi: per questo MEDIO e non ALTO.
- Come si sistema: predicato di LST da un registro costante dispari (come gli indirizzi, `COSTANTI`) per la
  maggior parte delle LST, oppure contare la voce dalla traccia del modello (effetto `m` al ciclo t) invece che dal
  programma. Le altre letture "proprio a t+L" sono a posto anche contate così: valore nuovo diverso dal vecchio
  56.156 volte (pipeline) e 10.339 (rete) in L 6.

### MEDIO 2. Campi e misure che nessuna prova del commit tocca (5 guasti non presi)
- Prova: i cinque guasti di larghezza della tabella sopra non li prende nessuna delle prove G, C e D (log
  `log-im_ra_11_bit.txt`, `log-base_6_bit.txt`, `log-casella_6_bit.txt`, `log-core_4_bit.txt`, `log-NOP_8_bit.txt`:
  "suite G/C/D: NON PRESO"; X li prende tutti). Campi usati dai chip (`an/campi_chip.py`, stesso compilatore e k
  delle corse P5): PicoRV32 8 core, programmi al più 341 parole, #base al più 1, `NOP` al più 116; Rocket 64 core,
  al più 414 parole, #base al più 4.097 (44 con #base ≥ 64), `NOP` al più 739 (25 con n ≥ 256); nessun XSEND (F = 1).
  Le prove a caso hanno #base ≤ 7, caselle < 64, `NOP` ≤ 9, al più 16 core, programmi di circa 200 parole.
- Quindi: programmi oltre 414 parole (il tetto è P = 4.096), caselle ≥ 64, #base ≥ 4.098, `NOP #n` ≥ 740, core ≥ 64,
  e L diversi da 3, 6, 8, 14 non li prova nessuna corsa del commit; #base ≥ 64, `NOP` ≥ 256 e core ≥ 16 li prova solo
  la corsa di Rocket, che non fa parte delle prove dei guasti.
- Il core vero li fa giusti: le mie prove X sul RTL vero passano (sopra, A). Il rilievo è sul banco e sul documento:
  la sezione "NON verificato" di `P3-P7-core-rtl.md` non dice questi limiti.
- Come si sistema: aggiungere a `test_caso`/`test_dirette` prove come quelle di `prove_rev.py` (programma lungo, campi
  larghi, toro 8 × 8, W 16.384, più L), e scrivere i limiti nella sezione in cima.

### BASSO 1. Gli errori della macchina 1-4 non li fa accendere nessuna prova del commit
- Prova: con gli errori di scontro spenti (`log-scontri_non_segnalati.txt`) e con l'errore "coda vuota" spento
  (`log-coda_vuota_non_segnalata.txt`) G, C e D passano tutte. Le prove generano solo programmi validi e il modello
  gira prima del RTL, quindi i bit 1-4 restano sempre a 0.
- Il RTL vero li accende: `prova_errori_della_rete` (programmi non validi fatti correre al solo RTL con
  `comando_in_corsa`) dà errori 5 (scontro y), 3 (scontro x), 9 (due arrivi); con il guasto "coda del programma
  corta" `vuota.py` dà 17 (coda vuota). Il rilievo è che `CL-bozza.md` scrive "Verificato: tutto quello che è
  scritto qui sotto come comportamento della porta, con le prove di `test_n1.py`", ma i bit 1-4 della tabella non li
  prova `test_n1.py`.
- Come si sistema: una prova come `prova_errori_della_rete` in `test_n1.py`.

### BASSO 2. `CL-bozza.md`, regola 2: manca la lettura delle uscite prima dello scambio
- Prova: ISA.md §6 dice che registri e uscite "si leggono a fine Vcycle (... prima dello scambio)", e il modello
  C++ fa così (`motore.cpp`, `fine()`: `foto` prima di scrivere le destinazioni degli scambi; c'è anche la prova
  `test_doppio.prova_uscita_su_un_arrivo_dello_scambio`). La regola 2 della bozza elenca: consegna degli XSEND,
  ingressi, avvio, senza la lettura delle uscite. Un host che segue la bozza alla lettera legge un'uscita che sta su
  un registro d'arrivo dello scambio dopo che lo scambio l'ha cambiata.
- Come si sistema: "legge registri e uscite per nome (ISA §6); poi legge i buffer degli XSEND e consegna ...".

## Rilievi corretti

Nessuno (primo giro).

## Aperti / note (non rilievi)

- `test_dirette.py` salta 15 prove dirette perché hanno L 1-2, fra cui le prove dei tempi della rete, della memoria
  e degli XSEND (`prova_rete_tempi`, `prova_rete_collisioni`, `prova_memoria`, `prova_latenza`,
  `prova_traccia_xsend`). Il documento lo dice; i tempi li coprono le prove a caso. Rifarle con L ≥ 3 le farebbe
  girare anche sul core.
- `test_guasti_rtl.py` conta come "preso" anche `ErroreModello` e `ValueError`: oggi non cambia niente (il modello
  gira prima del RTL), ma un guasto che rompe il banco in modo diverso da una differenza conterebbe come preso.
