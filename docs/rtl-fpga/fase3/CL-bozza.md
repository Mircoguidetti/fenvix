# Bozza del contratto `CL.md` (core ↔ host) e della regola N1 per l'ISA (fase 3, P6, 21/12/2026)

Stato: **bozza**, da passare ai padroni (il contratto `CL.md` non esiste ancora: `PIANO-v4.md` r. 139 lo dà alla
fase 3; la regola nell'ISA la decide il padrone dell'ISA, thread della fase 2). Il codice che la segue è
`lab/rtl-fpga/fase3/rtl/fnx_macchina.sv` e `fnx_core.sv`; le prove sono `lab/rtl-fpga/fase3/banco/test_n1.py`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, 21-22/12), riga per riga, con le prove di `test_n1.py` (10 prove) e le letture
  complete a ogni Vcycle delle prove a caso e dei chip veri (`P3-P7-core-rtl.md`); per ogni riga c'è anche almeno un
  guasto di `test_guasti_rtl.py` che la rompe ed è preso:

  | Riga | Prova |
  | --- | --- |
  | registri {C, V}, le due parti, il riporto | `prova_scrivi_e_rileggi`; lettura completa a ogni Vcycle |
  | memoria (anche un indirizzo ≥ W: legge 0, non scrive), programma (tutti i 64 bit), tabella, lunghezza | `prova_scrivi_e_rileggi`; caricamento e lettura completa a ogni Vcycle |
  | numero e voci del buffer degli XSEND, in ordine di emissione | scambi del banco a ogni Vcycle; `prova_buffer_xsend_pieno` (4.096 voci); `prova_porta_della_macchina` (ordine) |
  | VCPL, avvio, stato, ciclo, Vcycle fatti | `prova_scrivi_e_rileggi`, `prova_registri_della_macchina_in_corsa`, `prova_porta_della_macchina` (anche VCPL 0; ciclo dopo il reset, dopo un Vcycle con VCPL 0 e in preparazione) |
  | posti senza scrittura (—): una scrittura non fa niente, a motore fermo senza errore | `prova_porta_della_macchina` (stato, ciclo, Vcycle fatti, registri 6-15 della macchina; numero e voci del buffer degli XSEND, che non cambiano nemmeno lunghezza e tabella) |
  | errori: bit 0 | `prova_comando_in_corsa`, `prova_registri_della_macchina_in_corsa`, `prova_porta_della_macchina` |
  | errori: bit 1-3 | `prova_errori_della_rete` (programmi di scontro, solo RTL: il modello li rifiuta) |
  | errori: si spengono solo i bit scritti a 1 | `prova_porta_della_macchina` |
  | regola 1, in preparazione e in corsa: scritture con il bit 0 e senza effetto (stessa durata del Vcycle di una sola lettura, un Vcycle contato, valore giusto riletto dove il contratto lo dà) per stato, ciclo, Vcycle fatti, `avvio` e VCPL in preparazione e in corsa, per errori, registri 6-15 e un registro di un core in corsa, per il registro 15 e una parola del programma di un core in preparazione; lettura di un core con il bit 0, letture della macchina giuste (in preparazione: errori, Vcycle fatti, ciclo; in corsa: stato, ciclo, VCPL, errori, Vcycle fatti) | `prova_comando_in_corsa`, `prova_registri_della_macchina_in_corsa`, `prova_porta_della_macchina` |
  | regola 2 (ordine fra due Vcycle) | la fa il banco a ogni Vcycle (`banco.cpp`, `vcycle`); la lettura per nome è quella dei chip (`prova_v2.py`) |
  | regola 3 (caricamento) | `carica` del banco a ogni prova |
  | regola 4 (fotografia) | `prova_fotografia` |
  | regola 5 (core senza memoria) | `prova_core_senza_memoria` |
- NON provato da nessuna prova: "il core non azzera niente da solo" (regola 3) si vede per i registri (valori
  iniziali diversi da 0 uguali al modello a ogni prova), non per la memoria, che si carica a 0. Con la porta l'host
  scrive solo nei core che ci sono: un core che non c'è legge 0 (`prova_scrivi_e_rileggi`), una scrittura lì non è
  provata (il contratto non ne dice niente).
- Il bit 4 (coda del programma vuota) non si è acceso con nessun programma delle prove (il banco controlla che gli
  errori siano 0 a ogni Vcycle): la coda si riempie nei 4 cicli di preparazione e poi la memoria del programma dà una
  parola per ciclo, quanto ne prende il core al più. Che il bit funzioni si vede con il guasto "coda del programma
  corta": lo accende (errori 0b10000, `bit_coda_vuota` in `test_guasti_rtl.py`).
- NON verificato: che la porta stia nella VU47P e a quale frequenza (serve la sintesi, fase 3 a pagamento); il tempo
  della porta vista dal PCIe (qui un ciclo del core per parola: è il tempo del core, non quello dell'host vero, che
  passa da AXI e dal driver della F2).

## Voce proposta per `CL.md`

**Porta dell'host (una per FPGA).** Una richiesta per ciclo: `h_req`, `h_we`, `h_addr[31:0]`, `h_wd[63:0]`; risposta
al ciclo dopo: `h_ack`, `h_rd[63:0]`. Nei posti segnati "—" una scrittura non fa niente (a motore fermo senza
errore; a motore non fermo vale la regola 1).

| `h_addr` | Spazio | Lettura | Scrittura |
| --- | --- | --- | --- |
| bit 31 = 0, [30:20] core (y · NX + x), [19:18] = 0 | registri, [10:0] numero | {C, V} (17 bit) | {C, V}: 0-1.791 con la porta della pipeline, 1.792-2.047 con quella della rete |
| [19:18] = 1 | memoria locale, [14:0] indirizzo (< W) | 16 bit | 16 bit |
| [19:18] = 2 | programma, [11:0] parola | 64 bit | 64 bit |
| [19:18] = 3, [17:0] = 0-31 | tabella delle funzioni | 16 bit | 16 bit |
| [19:18] = 3, 32 | lunghezza del programma (parole) | sì | sì |
| [19:18] = 3, 33 | XSEND dell'ultimo Vcycle (numero) | sì | — |
| [19:18] = 3, 4.096 + i | voce i del buffer degli XSEND: {casella[15:0], valore[15:0]}, in ordine di emissione | sì | — |
| bit 31 = 1, [3:0] = 0 | VCPL | sì | sì |
| 1 | avvio di un Vcycle (con qualsiasi valore scritto) | 0 | sì |
| 2 | stato: 0 fermo, 1 preparazione, 2 corsa | sì | — |
| 3 | errori (bit 0 comando a motore in corsa, 1 scontro su un collegamento x, 2 su un collegamento y, 3 due arrivi nello stesso core, 4 coda del programma vuota) | sì | i bit scritti a 1 si spengono |
| 4, 5 | ciclo nel Vcycle (in preparazione e a motore fermo: l'ultimo del Vcycle prima, cioè il suo VCPL − 1, o 0 se quel VCPL era 0; 0 dopo il reset), Vcycle fatti | sì | — |
| 6-15 | nessun registro | 0 | — |

**Regole.**
1. Un comando su un core (bit 31 = 0) vale solo a motore fermo (stato 0). A motore non fermo (preparazione o corsa)
   una scrittura non fa niente e una lettura dà un valore senza senso; tutte e due accendono il bit 0 degli errori.
   Lo stesso per una scrittura nei registri della macchina (anche `avvio`). Una lettura dei registri della macchina
   vale sempre (serve ad aspettare la fine del Vcycle).
2. Fra due Vcycle l'host fa, nell'ordine: legge per nome i registri RTL, le memorie RTL e le uscite (ISA §6: a fine
   Vcycle, dai posti padroni, prima dello scambio); legge i buffer degli XSEND e consegna le caselle (ISA §5, C = 0);
   scrive gli ingressi (ISA §6, C = 0); scrive 1 in `avvio`.
3. Caricamento: programma, lunghezza, tabella, valori iniziali di tutti i registri (C = 0), memoria a 0, VCPL. Il
   core non azzera niente da solo, tranne il numero degli XSEND, che riparte da 0 a ogni Vcycle.
4. Fotografia: l'host legge tutti i registri {C, V} e la memoria di ogni core a motore fermo; il ripristino li scrive
   con la stessa porta. La corsa dopo un ripristino è uguale a quella dopo la fotografia (`prova_fotografia`).
5. Un core costruito senza memoria locale (O8) legge 0 e non scrive: un programma con `LLD`/`LST` su quel core non si
   carica (lo rifiuta il caricatore, `prova_core_senza_memoria`).

## Testo proposto per l'ISA (nuovo punto di §2, da dare al padrone)

> **Lettura e scrittura dello stato dall'host (N1).** Fra due Vcycle, a motore fermo, l'host può leggere e scrivere
> `V[r]` e `C[r]` di ogni registro, in una parte qualsiasi, e ogni parola della memoria locale, del programma e della
> tabella delle funzioni. Durante un Vcycle non può: il comando non ha effetto e la macchina lo segnala. Le regole
> dei posti dell'host (§6) valgono per gli ingressi e gli scambi, non per queste scritture, che servono al
> caricamento, alla fotografia e al suo ripristino.

Con l'ISA v4 (stato in doppia copia) questa regola va riscritta (`CONTROLLO.md` §N1, ultimo capoverso).
