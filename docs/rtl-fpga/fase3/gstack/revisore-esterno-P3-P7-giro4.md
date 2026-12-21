# Revisore esterno, P3-P7 (core RTL, porta dell'host, prove, documenti), giro 4 (21/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

Commit rivisto: b83e8d1e (ramo `claude/agenti`; su `lab/rtl-fpga/fase3`, `lab/rtl-fpga/n4-memoria`,
`docs/rtl-fpga/fase3` e `docs/rtl-fpga/contratti`, `git diff b83e8d1e HEAD` è vuoto). Ho ricevuto solo i file e la
domanda. Nessun file del repo cambiato tranne questo rapporto; niente commit né push. Copia del commit, programmi e log
miei in `/tmp/rev-est-p8-giro4/` (fuori dal repo): `wt/` (`git archive b83e8d1e`), `costruito/` (copia delle librerie
di `banco/costruito/`: l'etichetta è lo sha dei sorgenti, quindi sono quelle del codice rivisto), `prog/guasti_rev.py`,
`prog/guasti_autore6.py`, `prog/prova_porta_rev.py`, e i log `n1.log`, `dirette.log`, `caso6.log`, `caso8.log`,
`caso14.log`, `guasti_rev_0.log`, `guasti_rev_1.log`, `autore6_0.log`, `autore6_1.log`, `prova_porta_rev.log`,
`prova_porta_rev_guasti.log`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 di questa macchina, 21/12, sulla copia del commit):
  - letti `fnx_macchina.sv`, `fnx_core.sv`, `fnx_nodo.sv`, `fnx.vlt`, `banco.cpp`, `rtl.py`, `test_n1.py`,
    `test_guasti_rtl.py`, la parte di `genera.py` che fa i programmi, il diff di b83e8d1e, `CL-bozza.md`,
    `P3-P7-core-rtl.md`, i due rapporti del giro 3, ISA.md §2-§5 e `isa.csv`;
  - rifatte: `test_n1.py` (**9 prove passate**), `test_dirette.py` (**25 passate, 19 saltate**),
    `test_caso.py --L 6`, `--L 8`, `--L 14` (riga del risultato **identica** a `/tmp/giro4/caso_L*.log` dell'autore,
    tolto il tempo);
  - i 6 guasti nuovi dell'autore, rifatti sulla copia con lo stesso meccanismo di `test_guasti_rtl.py`: **6/6 presi**,
    per il motivo giusto (sotto);
  - 9 guasti nuovi miei sulla porta dell'host, contro `prove()` intera di `test_guasti_rtl.py` (40 programmi 3 × 3,
    i 4 larghi, tutte le 9 prove di `test_n1.py`): **9/9 NON presi** (rilievo BASSO 1);
  - una prova diretta mia (`prog/prova_porta_rev.py`) di quei 9 comportamenti: passa sul codice del commit (il RTL è
    giusto) e prende tutti e 9 i guasti;
  - numeri dei documenti contro i log `/tmp/giro3/`, `/tmp/giro4/` e i miei (conti sotto); numero dei guasti
    nell'elenco (75, contati con `ast`) e righe "preso" nei log dell'autore (75, 0 "NON PRESO").
- NON verificato: `test_guasti_rtl.py` intero non l'ho rifatto (letti `/tmp/giro4/guasti_0/1/2.log`; un altro
  revisore lavora sulla stessa macchina e i 6 guasti nuovi li ho rifatti io); PicoRV32 e Rocket non li ho rifatti
  (letti `/tmp/giro3/` e `/tmp/giro4/pico.log`, `rocket.log`; i giri prima li hanno rifatti due revisori con gli
  stessi cicli RTL); sintesi e frequenza (fuori da questo lavoro, lo dice il documento). Le istruzioni e i tempi del
  core li ho riletti contro `isa.csv` senza trovare differenze, ma non li ho rifatti istruzione per istruzione come i
  giri prima: il commit non tocca il RTL (`git show --stat b83e8d1e`: nessun file in `rtl/`).

## Risposte alle domande

**Il core e la porta fanno quello che dicono ISA.md e CL-bozza.md?** Sì, su tutto quello che ho provato. Il commit non
cambia il RTL. Ogni riga della tabella della porta e delle regole 1-5 di `CL-bozza.md` corrisponde al codice
(`fnx_macchina.sv` r. 53-58, 85-87, 131-147; `fnx_core.sv` r. 95-96, 136, 260-276, 305-331), e i 9 comportamenti che
nessuna prova controlla li ho provati io con `prova_porta_rev.py`: sul codice del commit passano tutti
(`prova_porta_rev.log`: "9 controlli passati").

**Le prove dimostrano quello che dicono i documenti?**
- Registri della macchina a motore in corsa: i 6 comportamenti del rilievo del giro 3 sì (sotto). Altri 9
  comportamenti della porta, che `CL-bozza.md` dice verificati, non li prova niente: BASSO 1.
- Confronto ciclo per ciclo, stato intero, durata del Vcycle: sì (`banco.cpp` r. 176-218, 226-255, 288-331; il conto
  della durata l'ho rifatto: avvio, 4 giri di preparazione, VCPL giri di corsa con l'ultimo che esce prima di
  `++guardia`, quindi `guardia + 1` = VCPL + 4). Le prove a caso danno righe identiche a quelle dell'autore.
- Campi: veri come scritti (programmi a caso fino ai valori in cima a `P3-P7-core-rtl.md`, `NOP #n` fino a 65.535 e
  buffer pieno nelle prove dirette).
- Bit di errore: bit 0 da un comando su un core (in preparazione e in corsa) e da una scrittura di VCPL o degli errori
  in corsa; bit 1-3 dai tre programmi di scontro; bit 4 dal guasto "coda del programma corta" (`/tmp/giro4/guasti_0.log`:
  0b10000).
- Guasti presi: 75 voci in `GUASTI`; i log `/tmp/giro4/guasti_*.log` dicono 25 + 25 + 25 presi, 0 non presi, in 1.100,
  1.205 e 1.299 s, come il documento; nessuno preso per un `RuntimeError` o per un errore del modello.

**Il rilievo del giro precedente è chiuso?** Sì per i 6 comportamenti che elencava: `prova_registri_della_macchina_in_corsa`
li controlla e i 6 guasti sono presi anche nella mia corsa, ognuno dalla riga giusta della prova:

| Guasto dell'autore | Messaggio nella mia corsa (`autore6_*.log`) |
| --- | --- |
| registri della macchina scritti in corsa senza errore | `('VCPL in corsa', 32, 32, 0, 32)`: VCPL invariato, bit 0 spento |
| lettura di un core in corsa senza errore | `('lettura di un core in corsa', 0)` |
| VCPL scritto anche in corsa | `('VCPL in corsa', 39, 39, 1, 32)`: VCPL diventato V + 7 |
| errori spenti anche in corsa | `errori dopo lo spegnimento in corsa: 0b00001, attesi 0b00011` |
| ciclo letto male | `('ciclo in corsa', [(3, 32, 0), (6, 32, 0), (17, 32, 0)])` (attesi 2, 5, 16) |
| stato 1 anche in corsa | `('stato in corsa', 1, 0, 0)` |

La frase di `CL-bozza.md` che il rilievo contestava ("verificato tutto") però è ancora più larga delle prove: vedi
BASSO 1.

**I numeri dei documenti sono veri?** Sì, quelli che ho rifatto o rifatto dai log:

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_caso --L 6 / 8 / 14` | 209 / 180 / 167 programmi, 627 / 540 / 501 Vcycle, 12 configurazioni, LLD dopo LST 1.004 / 1.002 / 1.005, "NOP n ≥ 256" 24, "programma > 2.048" 17; 237 / 250 / 251 s | righe identiche tolto il tempo; 78 / 72 / 78 s nella mia corsa con le librerie già costruite (i tempi dell'autore sono quelli dei suoi log `/tmp/giro4/`) |
| `test_dirette` | 25 passate, 19 saltate (15 con L 1-2, 4 con isa 1 o R ≠ 2.048) | uguale (fra i 4: uno ha anche L 1 e uno L 2; il conto 15 + 4 = 19 è giusto) |
| `test_n1` | 9 prove | 9 prove passate |
| guasti | 75, 75 presi, 1.100 + 1.205 + 1.299 s | 75 voci; log uguali al documento; i 6 nuovi presi anche da me |
| PicoRV32 | 406.420.983 cicli RTL, 814 Vcycle/s, 126 letture, ultima 0,1 s, circa il 2% | `/tmp/giro3/pico.log` e `/tmp/giro4/pico.log`: stessi cicli; 814 nel giro 3; 126 × 0,1 / (621.533 / 814) = 1,6% |
| Rocket | 36.972.627 cicli RTL, 73 Vcycle/s, 3 letture, ultima 7,0 s, circa il 6-7% | `/tmp/giro3/rocket.log`: uguale; `/tmp/giro4/rocket.log`: stessi cicli (49 Vcycle/s, 10,2 s, macchina più carica, come dice il documento); 3 × 7,0 / (24.000 / 73) = 6,4% |
| giri della revisione | giro 3: 0/0/0/0 e 0/0/0/1, PULITO | uguale ai due rapporti del giro 3 |

## Rilievi (provati)

### BASSO 1. `CL-bozza.md` dice ancora verificato "tutto" il comportamento della porta, ma 9 comportamenti scritti lì non li prova nessuna prova: 9 guasti non presi

- Dove: `docs/rtl-fpga/fase3/CL-bozza.md` r. 9-11: "Verificato (MISURATO ...): tutto quello che è scritto qui sotto
  come comportamento della porta, con le prove di `test_n1.py` (9 prove ...)". Sotto: la tabella (riga "[19:18] = 3,
  4.096 + i ... in ordine di emissione"; riga 3 "errori ... i bit scritti a 1 si spengono"; riga "4, 5 ... Vcycle
  fatti") e la regola 1 ("Un comando su un core vale solo a motore fermo (stato 0). A motore in corsa una scrittura non
  fa niente e una lettura ...; tutte e due accendono il bit 0 ... Lo stesso per una scrittura nei registri della
  macchina. Una lettura dei registri della macchina vale sempre"). "Motore in corsa" vuol dire stato ≠ 0, quindi anche
  la preparazione: lo dice la regola stessa ("solo a motore fermo (stato 0)") e il RTL (`occupato = stato != FERMO`).
- Prova 1, guasti non presi: 9 guasti miei, una riga cambiata ciascuno, contro `prove()` di `test_guasti_rtl.py` del
  commit (stesso meccanismo: copie in una cartella temporanea, librerie costruite da capo; prima riga "senza guasti:
  tutte le prove passano" in tutti e due i log). Programma `/tmp/rev-est-p8-giro4/prog/guasti_rev.py`, log
  `guasti_rev_0.log` e `guasti_rev_1.log`: **tutti NON PRESI** (la `KeyError` in fondo a `guasti_rev_0.log` viene dal
  mio programma, che non ha la voce "coda del programma corta" chiesta da `bit_coda_vuota` dopo i guasti; non tocca i
  risultati).

  | Guasto (riga cambiata) | Comportamento scritto in `CL-bozza.md` | Esito con le prove del commit |
  | --- | --- | --- |
  | `fnx_macchina.sv` r. 57: `cmd_vietato = h_req && occupato && (!macch \|\| (h_we && h_addr[3:0] != 4'd1))` | scrittura di `avvio` in corsa: bit 0 | NON PRESO |
  | r. 85: `!occupato` → `stato != CORSA` (VCPL scritto in preparazione) | scrittura dei registri della macchina in preparazione: niente | NON PRESO |
  | r. 86: `!occupato` → `stato != CORSA` (errori spenti in preparazione) | idem, registro degli errori | NON PRESO |
  | r. 57: `cmd_vietato = h_req && occupato && (h_we \|\| (!macch && corre))` | lettura di un core in preparazione: bit 0 | NON PRESO |
  | `fnx_core.sv` r. 321: `xb[xn[XB-1:0] - 1'b1 - h_off[XB-1:0]]` (buffer letto al contrario) | voci del buffer "in ordine di emissione" | NON PRESO |
  | r. 138: `{59'b0, corre ? 5'b0 : err}` | lettura degli errori in corsa "vale sempre" | NON PRESO |
  | r. 140: `{32'b0, corre ? 32'b0 : nvc}` | lettura dei Vcycle fatti in corsa "vale sempre" | NON PRESO |
  | r. 86: `? h_wd[4:0] : 5'b0` → `? 5'b11111 : 5'b0` (una scrittura spegne tutti i bit) | "i bit scritti a 1 si spengono" (gli altri restano) | NON PRESO |
  | r. 75: con VCPL 0 `nvc <= nvc` | registro 5 = Vcycle fatti (anche con VCPL 0, che l'ISA permette a un programma vuoto: "durata ≤ VCPL") | NON PRESO |

  Lo conferma il codice: nessuna prova scrive `A_AVVIO` a motore in corsa, né un registro della macchina con `quando` < 4 (in preparazione); la sola lettura
  di un core è a `quando` 8; `A_ERR` e `A_NVC` si leggono solo a motore fermo (in `prova_registri_della_macchina_in_corsa`
  la lettura in corsa `x` degli errori non è controllata, r. 227-228); lo spegnimento degli errori scrive sempre
  esattamente i bit accesi (r. 112, 153, 215, 219, 229); `banco.cpp` legge le voci del buffer in una mappa per casella
  (r. 273-276), quindi l'ordine non conta; nessuna prova usa VCPL 0.
- Prova 2, il RTL è giusto e la prova si può fare: `/tmp/rev-est-p8-giro4/prog/prova_porta_rev.py` controlla i 9
  comportamenti. Sul codice del commit passa (`prova_porta_rev.log`: per esempio "errori letti in corsa: 0b00010",
  "errori scritti in preparazione: letti subito 0b00011", "fermo: spento solo il bit scritto", "buffer degli XSEND in
  ordine: [7, 3, 4000, 0, 255, 1024]"). Con ognuno dei 9 guasti fallisce (`prova_porta_rev_guasti.log`: **9/9 presi**,
  per esempio "('ordine del buffer', [1024, 255, 0, 4000, 3, 7], [7, 3, 4000, 0, 255, 1024])", "('errori spenti in
  preparazione', 1, 3, 3)", "('spegnimento di un solo bit', 0)").
- Perché solo BASSO: è la stessa cosa del rilievo del giro 3 (BASSO) e di B1/B3 del giro 1: il RTL è giusto, manca la
  prova e il testo dice che c'è. Nessun programma valido dà un risultato diverso: il banco usa per i confronti i pin
  `o_corre`, `o_stato`, `o_ciclo` (provati dalla traccia e dalla durata), non questi registri, e le caselle sono
  uniche per Vcycle (ISA §5: "ogni casella si scrive esattamente una volta"), quindi l'ordine del buffer non cambia lo
  scambio. Conta per l'host vero, che leggerà gli errori e il numero dei Vcycle mentre aspetta.
- Come si sistema: mettere in `test_n1.py` i controlli di `prova_porta_rev.py` (o simili) e i 9 guasti nella lista di
  `test_guasti_rtl.py`; oppure scrivere in `CL-bozza.md` quali righe non sono provate. Il rilievo del giro 3 ha chiuso
  i 6 casi che elencava, ma la frase "tutto" resta più larga: conviene controllare riga per riga la tabella e le
  regole contro le prove, non solo i casi segnalati.

## Note (non rilievi)

- `prova_registri_della_macchina_in_corsa` riusa la stessa macchina per sei Vcycle del solo RTL (il modello non li
  vede). Va bene perché dopo non si confronta niente col modello (`banco.cpp` r. 456-458 lo dice), ma una prova
  aggiunta in coda a quella funzione che chiami `m.vcycle()` sulla stessa macchina fallirebbe per lo stato diverso.
- Le prove a caso finiscono ogni programma con dei `NOP` (in `genera.py`, quando t + L > VCPL si mette solo l'attesa):
  un core che salta l'ultima parola del programma lo vedono solo le prove dirette e `prova_scrivi_e_rileggi` (il
  guasto "lunghezza del programma" infatti è preso da un `assert` di `test_n1.py`, `/tmp/giro4/guasti_*.log`). È
  preso, quindi non è un buco.
- I tempi di `test_caso` del documento (237 / 250 / 251 s) sono quelli dei log dell'autore; nella mia corsa, con le
  librerie già costruite, 72-78 s. Non è un errore: il tempo dipende dal carico e dalla costruzione.

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 1 | BASSO 1: `CL-bozza.md` "verificato tutto", ma 9 comportamenti della porta non provati (9 guasti non presi; il RTL è giusto) |

Divisione dei punti: **confermati** il core e la porta contro ISA e `CL-bozza.md`, il confronto ciclo per ciclo, lo
stato intero, la durata del Vcycle, i campi, i bit 0-4 degli errori come scritti in `P3-P7-core-rtl.md`, i 75 guasti
presi dai log, i 6 guasti nuovi presi nella mia corsa, tutti i numeri della tabella sopra, il rilievo del giro 3 chiuso
per i suoi 6 casi; **corretti**: nessuno (nessuna affermazione dei documenti ribaltata tranne la frase "tutto" di
`CL-bozza.md`, BASSO 1); **aperti**: BASSO 1, e quello che è nella sezione "NON verificato".
