# plan-eng-review, giro 1: modifica del 23/12 a PIANO-v4.md (D4, corsia, margine di lr10)

**Bersaglio:** `docs/rtl-fpga/PIANO-v4.md`, modifica non salvata in git sopra il commit `e4584ddb` (uguale a `/tmp/rev/modifica.diff`, controllato con `cmp`). Le righe citate come "PIANO r." sono del file con la modifica.
**Esito: NON PULITO. Critici 0, alti 2, medi 7, bassi 6.**

I numeri copiati dalle fonti sono giusti (elenco in fondo). I problemi sono nelle dipendenze e in lavori che mancano.

## Come è stata fatta
- Skill gstack `plan-eng-review` letta da `/tmp/gs/gstack` (SKILL, preamble, review-sections, checklist). Fatte a mano: Scope Challenge, architettura, qualità, prove, prestazioni, uscite richieste.
- Non fatti, per ordine di chi ha chiesto il lavoro: setup, telemetria, registri di gstack, voce esterna (niente altri agenti). Il piano intero non è ricopiato qui dentro.
- Nessun file del repository è cambiato.
- **Non verificato:** le frasi e l'ora delle due schede di Mirco (07:28 UTC), prese da chi ha chiesto la revisione; la nota sui riporti spezzati, che non è sul ramo.

## Rilievi

### ALTO 1. Manca il circuito della corsia: nessun lavoro e nessun giorno (fiducia 9/10)
- **Piano:** PIANO r. 482-490, C1-C6, copre contratto, compilatore, interprete, controllo, prove e revisione: 13 g. Poi r. 503-504: "la corsia, gli incroci e i core normali nella stessa sintesi. È la sintesi alla taglia di lr10 (passo 4) con la corsia dentro, non una in più".
- **Prova:** quel circuito non esiste.
  - `corsia-calendario/registri/RISULTATI.md` r. 30-31: "i due incroci fra la corsia e i core normali (non nel Verilog)"; r. 208: "Codifica dei core veloci (NON scritta)".
  - `lab/rtl-fpga/corsia-calendario/registri/corsia.v` r. 2: "Prova, non il core vero"; r. 15: le istruzioni arrivano da una memoria di programma "fuori di qui".
  - `grep -n -i incroc PIANO-v4.md` dà solo le r. 503, 506 e 509: nessuna è un lavoro.
- **Effetto:** dopo il sì di Mirco la sintesi con la corsia non può partire, e la domanda gli arriva con i giorni sbagliati.
- **Correzione:** aggiungere C7, dopo il sì: corsia nella macchina v4 (memorie di programma, incroci, `rd` dei `SEND`, caricamento, pausa), prove in Verilator contro l'interprete e guasti, revisione. Stimarla, e scrivere i giorni nella domanda a Mirco (r. 504 e §9 voce 12).

### ALTO 2. Dipendenza in cerchio: le 30 sintesi aspettano lr10 compilato, che nel piano aspetta le 30 sintesi (fiducia 9/10)
- **Piano:** r. 125 e r. 465: le 30 partono solo se "lr10 compilato per la strada scelta ci sta". r. 127, non toccata: "Fase 4, SoC grande su r7i.8xlarge | fine fase 2 e **fine delle sintesi della fase 3**".
- **Prova che è lo stesso lavoro:** `core-v4/CONFRONTO-D4-stime.md` r. 238-240: "lr10 vero passato nel compilatore [...] È già nella fase 4 del piano (r7i.8xlarge, 60 ore, [...] circa 143 €)" (quel file è superato per i numeri di lr10, ma non su quale lavoro è). L'obiettivo 1 (PIANO r. 44) chiama lr10 "SoC Rocket grande".
- **In più, il motivo è superato:** PIANO r. 549 dice "questa macchina ha 15 GB, ne servono 256". `lr10-fnxir/RISULTATI-LR10.md` r. 181-184 (MISURATO): lr10 si divide e si compila sotto 10,7 GB, "0 € e nessuna macchina più grande", 32-47 minuti.
- **Correzione:** nelle r. 127 e 549 separare lr10 (compilato qui, 0 €, prima della sintesi del passo 4) da eventuali chip più grandi, e dire che la r7i (60 h, circa 143 €) per lr10 non serve più, salvo che il compilatore nuovo superi la memoria. La spesa in §7 si può lasciare come tetto, dichiarandolo.

### MEDIO 1. La prova gratis della corsia aspetta due cose che la tabella non dice (fiducia 9/10)
- **Piano:** r. 123: aspetta solo la "prima parte del compilatore v4" e "Non aspetta la sintesi di prova: i suoi due chip stanno in una FPGA". Ma C5 (r. 488) comprende "il calendario di lr10 rifatto con la v4 e la corsia", e da quel numero dipende la domanda a Mirco (r. 504-505).
- **Prova:** lr10 sta su 8 FPGA (r. 47). Per più FPGA serve il compilatore v4 intero: `core-v4/PROGETTO-core-v4.md` §4, 10 g; `compila_v2.py` "fa solo F = 1" (r. 182). "Prima parte del compilatore v4" non è definita in nessun file: `grep` su `docs` e `lab` trova solo questa riga del piano.
- **Correzione:** dividere C5. C5a, i due chip su una FPGA: aspetta la prima parte, da definire (per esempio "compila PicoRV32 e Rocket piccolo su 1 FPGA"). C5b, lr10 con la v4: aspetta il compilatore per 8 FPGA del passo 3 e la scelta fra v4 e B. Mettere anche questo compilatore in r. 124.

### MEDIO 2. Non è scritto cosa succede alla corsia se vince la strada B (fiducia 8/10)
- **Piano:** r. 124: "la corsia cambia il circuito in ogni strada". Ma C1 la mette nell'ISA v4, C2 nel compilatore v4, e la soglia è "su lr10 **con la v4** il guadagno resta almeno del 5 %" (r. 505).
- **Prova:** se il clock della v4 è sotto il 95 % si fa la B (r. 462), che è il core di oggi con l'ISA v2 (`core-v4/CONFRONTO-D4.md`, titolo e §1). In quel caso la soglia non si può misurare e il contratto è quello sbagliato. Un file v2 non gira come v4 (`isa-v4/ISA-v4.md` §8). Il piano B della corsia (r. 509-511) non tratta il caso.
- **Correzione:** scrivere "con la strada scelta" nella soglia e in C5; aggiungere: "se vince la B, C1 e C2 si portano sull'ISA v2: quanto costa si stima lì". Oppure fare C1 dopo la sintesi di prova. *Deciso da Claude, da rivedere: la prima.*

### MEDIO 3. La sintesi alla taglia di lr10 parte prima di sapere se lr10 ci sta (fiducia 9/10)
- **Piano:** r. 464-465: prima la sintesi (9-20 €), poi il controllo che lr10 ci stia. Il rischio dei 256 registri della rete non è scritto: `grep` di "256 reg", "registri della rete" e "253" dà zero righe.
- **Prova:** `core-v4/CONFRONTO-D4.md` r. 112: deve stare "anche nei 256 registri della rete"; se no banco da 512, "+1 giorno, si torna a 266 core [...] e si rifà questa sintesi". Il margine è minimo: 253 su 256 a 315 core con la corsia (`corsia-lr10/RISULTATI.md` r. 102), e sono programmi senza le istruzioni della v4.
- **Correzione:** nel passo 4: "prima della sintesi si compila lr10 (0 €) e si guarda se sta in tutti i limiti, anche i 256 registri della rete. Se no: altri semi, poi banco da 512, +1 g e 266 core". Così non si paga una sintesi da rifare.

### MEDIO 4. La soglia di 140 MHz è fissa, la fonte dice di rifarla (fiducia 9/10)
- **Piano:** r. 125 e 465: "almeno **140 MHz**", senza altro.
- **Prova:** `CONFRONTO-D4.md` r. 113-114: "Con il compilatore finito la soglia si rifà: MHz = (VCPL + 707) / 29,6"; r. 49: se il VCPL sale "la soglia di §5 si ricalcola". Conto: 140 MHz bastano fino a VCPL 140 × 29,6 − 707 = 3.437, l'8,6 % sopra 3.164. Il VCPL con il banco diviso non è misurato (lo dice PIANO r. 58). Al contrario, con 2.200 cicli bastano circa 98 MHz (STIMATO, stessa formula): la soglia fissa fermerebbe un circuito buono.
- **Correzione:** aggiungere nel passo 5: "con il compilatore finito la soglia si rifà: (VCPL + 707) / 29,6 MHz".

### MEDIO 5. La prima condizione dell'obiettivo 1 non ha un lavoro (fiducia 8/10)
- **Piano:** r. 50-52: senza togliere lo stato morto il margine è 0,19-0,25. `grep -i "stato morto"` trova solo la r. 50. Il passo 3 (r. 463) dice soltanto "compilatore per 8 FPGA", senza giorni.
- **Prova:** `CONFRONTO-D4.md` r. 86 ha una riga a parte, "Divisione in due passi, stato morto, parole non lette", 2 g. È dentro i 35,5 g di PIANO r. 467, ma chi legge i passi non la vede. `RISULTATI-LR10.md` §6 punto 4: il convertitore di oggi rifiuta lr10; anche questo manca nel piano.
- **Correzione:** passo 3: "compilatore per 8 FPGA 10 g (v4) o 6 g (B); togliere lo stato morto e le parole non lette, divisione in due passi, 2 g"; più una riga: lr10 si converte con il convertitore fissato (8581e1fc) finché il controllo Q5 non è deciso.

### MEDIO 6. Il runtime host aspetta un'interfaccia che ora cambia (fiducia 8/10)
- **Piano:** r. 126, non toccata: il runtime aspetta la "fine simulazione della CL (fase 3, giorno 32,5)", perché l'interfaccia "lì è fissata".
- **Prova:** la CL simulata non ha il PCIM (`contratti/CL.md` r. 145 e 156) e con la v4 "cambiano la mappa e i registri della corsa" (`CONFRONTO-D4-stime.md` r. 139). Tutte e due arrivano dopo, nei passi 1 e 3. Anche i giorni del runtime dipendono dalla strada: 14,5 contro 11,5.
- **Correzione:** r. 126: la parte che parla con la CL aspetta la scelta fra v4 e B e l'interfaccia del PCIM scritta in `CL.md` con versione nuova; la parte sul modello software può partire prima.

### MEDIO 7. La sezione 4 rimanda a un effetto sul calendario che la fase 3 non dà (fiducia 9/10)
- **Piano:** r. 181-182: core v4 e corsia non sono nel calendario, "il loro effetto è nella fase 3". Nella fase 3 c'è solo "Contro la B la fine si sposta di circa 4,5 g" (r. 467-468). La B però non è il calendario della sezione 4, che ha il core di oggi. Per la corsia non c'è nessun effetto, solo 13 g di lavoro.
- **Prova:** la decisione sulla corsia sta prima della sintesi del passo 4, che sta prima delle 30, che sono sul cammino critico (r. 172-173). Quindi può spostare la fine. Intanto r. 14 e r. 820 danno ancora il numero vero il 26/02/2027 senza avviso.
- **Correzione:** scrivere nella fase 3 lo spostamento rispetto al calendario della sezione 4 per v4 e corsia, STIMATO; oppure "non calcolato", in r. 181 e accanto alle date di r. 14 e r. 820.

### BASSO 1. La regola del 5 % è copiata a metà (9/10)
PIANO r. 505: "almeno del 5 % (la soglia già usata nella misura)". La fonte (`corsia-lr10/RISULTATI.md` r. 26) dice "almeno 5% di velocità come mediana, **e più veloce in tutti e tre i semi**". Correzione: aggiungere la seconda parte e "3 semi" in C5.

### BASSO 2. Il motivo della riga 122 non è quello della fonte (8/10)
PIANO r. 122: "senza la shell il clock esce troppo bello". `CONFRONTO-D4.md` r. 99-100: succede "con le porte ferme a zero" di raccolta e consegna, che il sintetizzatore toglie. Il passo 1 (r. 461) lo dice giusto. Correzione: usare lo stesso motivo.

### BASSO 3. ISA v4: manca che non è ancora adottata (9/10)
PIANO r. 391: "il contratto ISA v4 è scritto". `isa-v4/ISA-v4.md` r. 3: "**non ancora adottata**". Con la scelta di Mirco va adottata o lasciata in prova fino alla sintesi, dicendo chi è il padrone (regola di r. 197-201). Correzione: una frase in r. 391 e l'avviso nel contratto.

### BASSO 4. "Corri da solo" parte 2: lavoro già fatto nella v4 (8/10)
PIANO r. 535 e 540-541 chiedono ancora 6-10 h nel core e, come piano B, 1-2 sintesi da 14,50-29 €. `isa-v4/ISA-v4.md` r. 463: la corsa della v4 "sostituisce il 'corri da solo' parte 1 e parte 2"; il core costruito ha già N e maschera (`PROGETTO-core-v4.md` r. 104). Correzione: "con la v4 la parte 2 è già nel core; queste righe valgono solo con la B".

### BASSO 5. Giorni del runtime vecchi nella tabella della fase 4 (9/10)
PIANO r. 548: "Runtime host per 8 FPGA | 10,5 g". Con la v4 sono 14,5, compreso 1 g di "corri da solo" (`CONFRONTO-D4.md` §4). L'aumento è scritto solo in r. 468. Correzione: rimando nella r. 548. Lo stesso per r. 355-356 e 367 ("da stimare con l'ISA v4"): ora la stima c'è.

### BASSO 6. Il riassunto dei costi in cima non cita le voci nuove (9/10)
PIANO r. 21-22: fuori dal tetto ci sono "le aggiunte del 17/12 e del 19/12". La sezione 7 (r. 802-804) ora mette fuori anche quelle del 22/12 e del 23/12, fino a circa 75 € già approvati. Correzione: aggiungerle in r. 21.

## Controllato e giusto
| Cosa | Fonte |
| --- | --- |
| 4,9-8,6×; 131-138 MHz; VCPL 3.074 e 3.164 | `lr10_vero.txt`, `CONFRONTO-D4.md` §1 e §3 |
| margini 0,19-0,25; 2,34-2,70; 2,84-3,19 | `RISULTATI-LR10.md` §4 |
| 1,33-1,57 e 1,06-1,09; 2.009 casi, 0 errori; 29 giri | `CONFRONTO-D4.md` §3 e §6, `RISULTATI-core-v4.md` |
| 35,5 / 31 / 28 g: per la v4 3 + 5 + 1 + 12 + 14,5 = 35,5 | `CONFRONTO-D4.md` §4 |
| 14 g per i due cicli in volo; 299 € e 14 g; 9-20 €; 5 sintesi e circa 75 € | `CONFRONTO-D4-stime.md` §4, P10 §4 |
| 1.743 BRAM: 331 × 5 + 88 | `RISULTATI-O8.md` §3 |
| 2.570 → 2.200; 1,10-1,13: rifatto, 1,098 e 1,128; 314 / 309 core | `corsia-lr10/RISULTATI.md` |
| corsia C1-C6: 2 + 5 + 2 + 0,5 + 1,5 + 2 = 13 g | somma rifatta |
| `SEND` azzera il riporto | `contratti/ISA.md` §4 |
| `divisione_con_corsia` può spezzare la catena; `verifica` e `verifica_banchi` non guardano i riporti | `calendario_corsia.py` r. 98-114 e 432; `calendario_vincolato.py` r. 247 |
| `assegna_separati` divide una a una, ed è usata dai due gruppi da 4 | `calendario_corsia.py` r. 117; `vincolo.py` r. 7 e 55 |
| la voce `riporto` c'è e prende il suo guasto | `ricontrolla.py`, `risultati/guasti.txt` r. 7 |
| il margine vecchio 0,56-1,63 resta solo come nota storica; nessun numero della nota sui riporti è riportato | PIANO r. 84-85 e 499-501 |

## Uscite della skill
**Scope Challenge:** modifica accettata com'è (un file di testo, nessuna classe).

**Realtà:**
- REALITY: premise-table finding condizioni e motivi copiati in parte (MEDIO 3, MEDIO 4, BASSO 1-3) PIANO-v4.md:465
- REALITY: already-done finding lr10 già compilato a 0 €, "corri da solo" già nella v4 (ALTO 2, BASSO 4) PIANO-v4.md:127
- REALITY: surface-check pass funzioni e file citati esistono PIANO-v4.md:485
- REALITY: binding-decisions pass le due scelte di Mirco sono riportate come nella richiesta PIANO-v4.md:922
- REALITY: numbers pass numeri uguali alle fonti, tranne la soglia fissa (MEDIO 4) PIANO-v4.md:476
- REALITY: deferred-asks pass i tre cambi chiesti ci sono PIANO-v4.md:47
- REALITY: pr-count pass una modifica sola PIANO-v4.md:1

**1. Architettura:** ALTO 1, ALTO 2, MEDIO 1, 2, 3, 6, 7. Ordine corretto proposto:
```
attacco v4 alla shell (3 g) -> sintesi di prova -> v4 o B --+
compilatore v4, prima parte -> C1-C5a (1 FPGA) -------------+-> C5b: lr10 con la corsia -> domanda a Mirco
compilatore per 8 FPGA + stato morto -----------------------+          |  sì -> C7: circuito della corsia
PCIM, URAM, O8 ------------------------------> lr10 ci sta? (0 €) -> sintesi taglia lr10 -> 30 sintesi
```
Due forme: corsia dentro l'ISA v4 (scelta del piano) o contratto a parte valido per v2 e v4. La seconda risolve anche MEDIO 2; da valutare in C1. *Deciso da Claude, da rivedere: resta quella del piano.*

**2. Qualità del testo:** MEDIO 4, MEDIO 5, BASSO 1-6.

**3. Prove:** il controllo dei riporti ha regola, guasti e valori che accendono il riporto: va bene. Manca la prova del circuito della corsia contro l'interprete (ALTO 1). Nessuna prova diventa inutile.

**4. Prestazioni:** nessun rilievo in più.

**Modi di fallire:** riporto spezzato: coperto. lr10 oltre i 256 registri: non coperto (MEDIO 3). Vince la B: non coperto (MEDIO 2). Corsia sotto i 250 MHz: coperto.

**Cosa c'è già:** `togli_morti.py`, `con_catene`, `ricontrolla.py`, `corsia.v`, core v4 e `chip4.py`: il piano riusa i pezzi giusti.

**Fuori da questo giro:** scelta fra v4 e B, forma della corsia, prezzo: già decisi o di Mirco.

**Lavori:** T1 (P1) ALTO 1 · T2 (P1) ALTO 2 · T3 (P2) MEDIO 1, 2, 3, 6, 7, dipendenze · T4 (P2) MEDIO 4 e 5, passi 3 e 5 · T5 (P3) i 6 bassi. Tutti nello stesso file: una corsia sola, in ordine.

**Voce esterna:** non eseguita (niente altri agenti); la copertura manca.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scopo e strategia | 0 | non eseguita | - |
| Outside Review | - | Secondo parere | 0 | unavailable | esclusa dalla richiesta |
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN (non registrata) | 15 rilievi: 0 critici, 2 alti, 7 medi, 6 bassi |
| Design Review | `/plan-design-review` | Interfaccia | 0 | non serve | - |
| DX Review | `/plan-devex-review` | Uso da sviluppatori | 0 | non serve | - |

- **VERDICT:** NON PULITO, eng review required.

**UNRESOLVED DECISIONS:**
- MEDIO 2: portare la corsia sull'ISA v2 se vince la B, o aspettare la sintesi di prova (deciso da Claude, da rivedere: la prima)
- ALTO 2: togliere o lasciare come tetto i circa 143 € della r7i per lr10 (deciso da Claude, da rivedere: lasciarli come tetto)
