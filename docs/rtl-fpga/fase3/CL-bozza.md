# Bozza del contratto `CL.md` (core ↔ host) e della regola N1 per l'ISA (fase 3, P6, 21/12/2026)

Stato: **bozza**, da passare ai padroni (il contratto `CL.md` non esiste ancora: `PIANO-v4.md` r. 139 lo dà alla
fase 3; la regola nell'ISA la decide il padrone dell'ISA, thread della fase 2). Il codice che la segue è
`lab/rtl-fpga/fase3/rtl/fnx_macchina.sv` e `fnx_core.sv`; le prove sono `lab/rtl-fpga/fase3/banco/test_n1.py`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, 21/12): tutto quello che è scritto qui sotto come comportamento della porta,
  con le prove di `test_n1.py` (9 prove; i registri della macchina a motore in corsa con
  `prova_registri_della_macchina_in_corsa`) e le letture complete a ogni Vcycle delle prove a caso e dei chip veri
  (`P3-P7-core-rtl.md`). I bit 1-3 degli errori si accendono con tre programmi di scontro (`prova_errori_della_rete`,
  solo RTL: sono programmi non validi, il modello li rifiuta); i guasti che li spengono sono presi
  (`test_guasti_rtl.py`).
- Il bit 4 (coda del programma vuota) non si è acceso con nessun programma delle prove (il banco controlla che gli
  errori siano 0 a ogni Vcycle): la coda si riempie nei 4 cicli di preparazione e poi la memoria del programma dà una
  parola per ciclo, quanto ne prende il core al più. Che il bit funzioni si vede con il guasto "coda del programma
  corta": lo accende (errori 0b10000, `bit_coda_vuota` in `test_guasti_rtl.py`).
- NON verificato: che la porta stia nella VU47P e a quale frequenza (serve la sintesi, fase 3 a pagamento); il tempo
  della porta vista dal PCIe (qui un ciclo del core per parola: è il tempo del core, non quello dell'host vero, che
  passa da AXI e dal driver della F2).

## Voce proposta per `CL.md`

**Porta dell'host (una per FPGA).** Una richiesta per ciclo: `h_req`, `h_we`, `h_addr[31:0]`, `h_wd[63:0]`; risposta
al ciclo dopo: `h_ack`, `h_rd[63:0]`.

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
| 1 | avvio di un Vcycle | — | sì |
| 2 | stato: 0 fermo, 1 preparazione, 2 corsa | sì | — |
| 3 | errori (bit 0 comando a motore in corsa, 1 scontro su un collegamento x, 2 su un collegamento y, 3 due arrivi nello stesso core, 4 coda del programma vuota) | sì | i bit scritti a 1 si spengono |
| 4, 5 | ciclo nel Vcycle, Vcycle fatti | sì | — |

**Regole.**
1. Un comando su un core (bit 31 = 0) vale solo a motore fermo (stato 0). A motore in corsa una scrittura non fa
   niente e una lettura dà un valore senza senso; tutte e due accendono il bit 0 degli errori. Lo stesso per una
   scrittura nei registri della macchina. Una
   lettura dei registri della macchina vale sempre (serve ad aspettare la fine del Vcycle).
2. Fra due Vcycle l'host fa, nell'ordine: legge per nome i registri RTL, le memorie RTL e le uscite (ISA §6: a fine
   Vcycle, dai posti padroni, prima dello scambio); legge i buffer degli XSEND e consegna le caselle (ISA §5, C = 0);
   scrive gli ingressi (ISA §6, C = 0); scrive 1 in `avvio`.
3. Caricamento: programma, lunghezza, tabella, valori iniziali di tutti i registri (C = 0), memoria a 0, VCPL. Il
   core non azzera niente da solo.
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
