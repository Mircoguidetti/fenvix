# 03 — `plan-eng-review`, giro 2, su `PIANO.md` e i programmi (23/12/2026)

**Come è stata eseguita:** letti `SKILL.md`, `preamble.md`, `review-sections.md`; fatti preambolo, Scope Challenge, righe di realtà (`PLAN_REALITY` 7 su 7), le 4 sezioni, uscite. Nessuna domanda: ogni scelta è
"deciso da Claude, da rivedere". Non fatti: revisore esterno (a parte, come chiesto), griglie delle domande, aggiornamento di gstack e scelta sulla telemetria (sono di Mirco), ricerca sul web (il metodo è nel repo).
Commit 1335f0cc, bersagli non ancora nel git. Prove in `/tmp/g2` (al più 1 processo mio, sotto 80 s l'uno). Calendari usati: quello vero della FPGA 5 a 315 core finito alle 01:39 (413.523 nodi, VCPL 2.029), quello vecchio (2.211, con la chiave `banco` rifatta da me) per i guasti miei,
e 4 piccoli fatti con `corsia_lr10.py` su 3 pezzi di lr10 da 11-14 mila istruzioni (24 core, N 4, `--affina 8`), scelti apposta con molti riporti.

**Risposte.** La regola per decidere è giusta e completa. `ricontrolla.py` non dà falsi allarmi, ma ha **un buco serio (rilievo 1)**, e il buco nasconde un errore vero della corsia. I suoi guasti non provano tutte le voci (2).

## Confermati
- **Giro 1, tutti i rilievi corretti davvero:** regola con mediana e 3 semi; attesa 1,3 e 1,23 (2.570/1.970; 3.255/2.655); memoria a 420 una alla volta; `--nf 16` (provato: finisce, 386 cicli, ricontrollo 0 errori); banchi nel ricontrollo;
  registri delle due parti; 2.446-2.460 LUT a 420; confronto con il 331 corretto; controllo contro O8 anche a 331; nomi dei file con le opzioni; `esegui.sh`.
- **Rumore rifatto dai JSON di O8:** macchina da 331 a 420, t_x 2,74: 0,959 / 1,050 / 0,995 per i semi 1, 2, 3. I tre esiti (serve, non serve, non deciso) non si sovrappongono e coprono tutto.
- **`ricontrolla.py` riga per riga contro `calendario.py`, `calendario_corsia.py`, `calendario_vincolato.py`:** latenze, invii, ordine `LLD`/`LST`, stato e copie, toro, arrivi, posti, porte, banchi e VCPL uguali. FPGA 5: 0 errori, 2.029 = 2.029, 170 registri nel banco più pieno, come nel JSON.
- **Registri uguali ad `alloca_v2`** su un pezzo: 310 e 25 in tutti e due. FPGA 5: 594 e 125. (Non conta i 27 ingressi che nessuno legge nella FPGA 0: lontano da 1.792, non cambia niente.)
- **Le due cause possibili di falso allarme che ho trovato non esistono su lr10:** in tutte le 8 FPGA nessuna `LLD` dopo la prima `LST` della sua memoria, nessun `next` che è un'altra parola di stato.
- **16 guasti miei, uno per regola** (tolti `scrivi`, `xinvio`, `copia`, `invio`; casella sbagliata; un ciclo prima dell'arrivo; copia prima dell'ultima lettura; due `LST` scambiate; nono posto; arrivo doppio; un posto, una porta; altro core...): tutti presi.
- Memorie della FPGA 5 solo nei core ammessi (1 su 4): sì.

## Da correggere
1. **ALTO (10/10) — la corsia spezza le catene di riporto e `ricontrolla.py` non lo vede: il VCPL misurato è di un calendario che fa conti sbagliati.** Un `SEND` scrive C = 0 all'arrivo (`contratti/ISA.md` §4), quindi `ADDC`/`SUBB`/`GETC` devono stare nel core di
   chi fa il riporto (legame L14, `fase2/COMPILATORE.md` r. 155-157, `dividi.py` r. 50-53). `calendario_corsia.divisione_con_corsia` (r. 98-114) sposta invece le istruzioni una a una; `ricontrolla.py` r. 93 legge `c` come un valore qualsiasi.
   *Prova, calendario vero della FPGA 5 (2.029):* 2 riporti su 879 passano con un `SEND`: `ADD` %301086 nel core 35 → `ADDC` %301087 nella corsia; `ADDC` %393526 nel core 239 → `ADDC` %393527 nella corsia. Con 0xFFFF + 1 la parola alta esce 0 invece di 1.
   Sui 4 calendari piccoli: 57, 53, 54, 45 riporti persi, e `ricontrolla.py` dice **0 errori**.
   *Correzione a:* in `corsia_lr10.py`, da fuori, `CC.divisione_con_corsia` avvolta: se un'istruzione va nella corsia ci va tutta la sua catena (unione di `k` e `prod[c]` per `ADDC`/`SUBB`, `prod[a]` per `GETC`). Provata: 0 riporti persi su 4, VCPL 447, 413,
   497, 457 contro 449, 419, 499, 459 (non costa). Codice pronto in `/tmp/g2/fix/corsia_lr10.py` (`con_catene`). Le istruzioni della corsia si leggono allora da `corsia_tipi['op']`, non da `istruzioni_corsia` (2.762 contro 2.668).
   *Correzione b:* in `ricontrolla.py` voce `riporto`: segnare `fatto[rd] = core`, poi `err['riporto'] += rip in fatto and fatto[rip] != c`, con il suo guasto. Provata: trova i 2 della FPGA 5. Codice in `/tmp/g2/fix/ricontrolla.py` (le due copie hanno `QUI` fisso: riportare solo le aggiunte).
   *Correzione c:* aggiungere la voce all'elenco di `PIANO.md` r. 73. **Le corse di stanotte (FPGA 5 finita, FPGA 6 in corso) usano il codice vecchio: valgono per tempo e memoria, il loro VCPL va rifatto.** Mi aspetto un numero vicino (2 riporti su 879), ma è STIMATO.
2. **MEDIO (10/10) — `ricontrolla.py` r. 223 e 227: il guasto `stato` non viene preso sul calendario vero**, contro `PIANO.md` r. 76 ("ognuno deve essere trovato"). *Prova:* calendario vero della FPGA 5: `guasto stato: NON PRESO {'dati': 2, 'posti': 1}`, quindi il programma esce con "errori" anche se il calendario è buono.
   Motivo: prende la prima `scrivi` dopo il ciclo 100 senza guardare se nel suo core qualcuno legge il valore vecchio.
   *Correzione:* `letti = {(I[z[3]][f], z[1]) for z in nodi if z[0] == 'op' for f in CAMPI if f in I[z[3]]}` e in `lento` aggiungere `and (z[4], z[1]) in letti`. Provata: 13 guasti presi su 13.
3. **BASSO — `esegui.sh` r. 7 e 12:** guarda solo il `.json`; il calendario sta in `/tmp/corsia-lr10`. Se `/tmp` si perde la corsa non si rifà e non si può ricontrollare. *Correzione:* senza `SENZA`, saltare solo se c'è anche `"$DISEGNI/p$p-k$k-N$N-s$s.pkl"`.
4. **BASSO — `PIANO.md` r. 81: il tempo non torna.** 24 × 25-45 min = 10-18 ore, più 12 × 2-4 min: non "10-12". (La FPGA 5, la più piccola, a 315 core ha preso 18 minuti e 4,6 GB: MISURATO.) Mancano i semi 4-6 se resta "non deciso": almeno 12 corse con la corsia, 5-9 ore. *Correzione:* scrivere questi numeri.
5. **BASSO — `PIANO.md` r. 75: manca cosa si fa se un core supera 1.792 o 256.** Un programma così non gira sull'ISA v2, ma per il ricontrollo "non è un errore". *Correzione:* "se succede si scrive accanto al VCPL, con quanti core, e la risposta vale solo con il riparto".
6. **BASSO — regola "1 core su 4" non controllata a 315 core:** `misura.numeri` di O8 la controlla, `corsia_lr10.py` e `ricontrolla.py` no. *Correzione:* `err['memorie'] += not set(d['mem_core'].values()) <= set(o8.posti_memoria(k, NX, NY, N))`, con k e N dal nome (e `import o8`). Le correzioni 3 e 6 non le ho provate.

## Aperti
- Quanti riporti persi ci sono nei numeri già scritti della corsia (`corsia-calendario/`, Rocket e PicoRV32): stesso codice, non misurato. `prova_da_capo.py` non poteva vederlo: dà valori a caso a tutto quello che arriva da fuori.
- I semi 2 e 3 cambiano solo le FPGA 5, 6 e quella che comanda; a 331 le altre sono entro il 2,4% (2.510-2.570). La macchina dei tre semi varia quindi meno del vero: da scrivere accanto alla risposta.
- Sulla FPGA 5 il VCPL scendeva ancora quando la corsa si è fermata al tetto di 30 passi (2.086 all'inizio, 2.029 al penultimo passo): è un limite alto. Da scrivere accanto alla risposta, perché il confronto fra 315 e 420 può risentirne.
- VCPL delle altre 7 FPGA, picco della FPGA 6 a 315, frequenza con incroci e core insieme.

## Uscite della skill
- Scope: accettato com'è (2 programmi, niente moduli nuovi). Architettura 1 (1), codice 2 (3, 6), prove 1 (2), prestazioni 1 (4), regola 1 (5). Flusso: `W → divisione O8 → corsia [spezza i riporti] → calendario → .pkl → ricontrolla [non lo vede] → tabelle`.
- Guasti muti: 1 (riporti). Compiti in fila: 1a, 1b, 2, poi rifare FPGA 5 e 6, poi il resto. Fuori: correggere `calendario_corsia.py` (file di altri), Vivado, AWS. TODO: nessuno. Voce esterna: a parte.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|---|---|---|---|---|---|
| Eng Review | `/plan-eng-review` | Architettura e prove | 2 | ISSUES OPEN | 6 rilievi, 1 guasto muto |

**VERDICT: NON PULITO** — CRITICO 0, ALTO 1, MEDIO 1, BASSO 4.

NO UNRESOLVED DECISIONS
