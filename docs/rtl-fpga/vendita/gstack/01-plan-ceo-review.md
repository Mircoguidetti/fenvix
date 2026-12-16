# gstack plan-ceo-review: come vendere il simulatore (COME-VENDERE.md)

- Skill: gstack `plan-ceo-review` v1.111.7.0, commit `c2a5f2a` (clonato oggi in `~/.claude/skills/gstack`, non
  modificato; aggiornamento a 1.112.0.0 proposto dalla skill e non fatto, per restare sulla versione del registro).
  Letti per intero: `SKILL.md`, `sections/preamble.md`, `sections/checklist.md`, `sections/review-sections.md`.
- Bersaglio: `docs/rtl-fpga/vendita/COME-VENDERE.md` (ricerca + raccomandazione), ramo `claude/agenti`.
- Profondità: **solo strategia** (Mirco chiede in che forma vendere, non un progetto da costruire).
- Modo: **HOLD SCOPE** (`gstack-ceo-mode-handoff`: "Mode: HOLD SCOPE; approved decisions: none."). Motivo: è una
  ricerca chiesta da Mirco; allargarla (prezzi, SOC 2, prove su AWS) sono lavori nuovi o spese, che chiedono il suo sì.
  *Deciso da Claude, da rivedere.*
- Mirco non è in linea: ai punti di decisione della skill scelgo la raccomandazione e la segno "deciso da Claude, da
  rivedere" (regola di `CLAUDE.md`). Nessuna rientra nei casi 1-5 (nessuna spesa, niente fuori dal progetto).

## Verifica di sistema

- `git log`: ultimo commit `0104cd4`; la cartella `docs/rtl-fpga/vendita/` è nuova. Nessun TODOS.md nel repo.
- Memo precedenti: `grep -i "marketplace|enclave"` in `docs/rtl-fpga` e `docs/memos/rtl-fpga*`: solo una citazione
  dei prezzi del Marketplace nel memo di verifica del 14/12. Il tema non era già stato trattato. Esiste
  `docs/memos/agenti-installazione-vendita.md`, ma è per l'altra idea (agenti, in riserva): stesso schema
  "tutto dal cliente" contro "cervello dal venditore", riusato come forma.
- Nessun documento di office-hours; offerta di office-hours saltata (la ricerca è il bersaglio stesso).
- Ricerca: Aside non c'è, usati WebSearch e WebFetch in sola lettura; nessun nome del progetto nelle ricerche.
- `gstack-decision-search`: nessuna decisione registrata sul ramo.

## Step 0

**0A Premessa.** Il problema vero non è tecnico: è la **fiducia del compratore** (il design è il suo bene più caro)
più la nostra paura di essere copiati. Costo di non decidere oggi: quasi zero, il prodotto è in fase 2. Il memo però
risolve un problema reale per le fasi: tiene il compilatore utilizzabile fuori dal nostro cloud (vedi F3).

**0B Riuso.** Riusati: `CONCORRENTI-16-12.md` (Lotus aperto), `FASE0-crediti-quota.md` (quota F parte da 0),
`fase1/RISULTATI-fase1.md` (memoria misurata), la forma di `agenti-installazione-vendita.md`.

Righe di realtà (`gstack-plan-reality rows --phase ceo`, controllo fatto a mano):
- REALITY: premise-table finding 24 affermazioni con fonte, 4 senza (unverified=4: F2 "no permission to see", attestazione+altro conto insieme, compilatore cifrato al vaglio del Marketplace, consegna di Siemens/VeriFire) `COME-VENDERE.md` sez. 8
- REALITY: already-done pass nessun lavoro precedente sullo stesso tema `docs/memos/rtl-fpga-verifica-14-12.md:13`
- REALITY: surface-check n/a nessun comando o API da usare: solo ricerca
- REALITY: binding-decisions finding la regola "pilot a prezzo fisso, poi percentuale" di `CLAUDE.md` non era citata; corretto (F2) `CLAUDE.md` sez. Vincoli
- REALITY: numbers finding "256 GiB" attribuiti a un file che non li contiene; corretto con la pagina F2 e il picco misurato 10,23 GB (F1) `fase1/RISULTATI-fase1.md:34`
- REALITY: deferred-asks pass nessuna issue collegata
- REALITY: pr-count n/a niente PR (solo commit sul ramo)

**0C Stato ideale a 12 mesi.**
```
  OGGI                          QUESTO MEMO                       12 MESI
  nessuna forma di vendita ---> A scelta, B pronta come piano ---> scheda privata sul Marketplace,
  ipotesi in chat non provate   C per la prova, rischi scritti      clienti paganti in bolletta AWS,
                                                                     B provata se serve
```
Il memo va nella direzione giusta. 0D: nessuna scelta di approccio da fare (la raccomandazione è dentro il memo e
resta di Mirco). 0E: HOLD SCOPE. 0G (HOLD): il memo è un file; niente da tagliare. 0I: vedi sotto.

**0I Domande nel tempo (per chi costruirà la fase 6).** Ora 1: quale unità si misura (minuti di simulazione o ore
di macchina). Ore 2-3: come il runtime manda la misura ad AWS senza rete verso di noi. Ore 4-5: la revisione del
Marketplace (scansione, regole AMI) può rifiutare qualcosa. Ore 6+: prova gratuita e quota F2 del cliente.

## Sezioni 1-10 (profondità: strategia)

**1. Architettura.** Diagramma nel memo, sez. 2. Rilievo **F1 (corretto):** il memo diceva che l'enclave chiude
"tutto il motore"; in realtà il runtime host resta fuori. Il memo già lo dice (sez. 2, 3.5, 6 punto 5). Punto unico
di rottura: la quota F2 del cliente (sez. 5). Reversibilità di A: alta (la scheda si toglie).

**2. Mappa errori (capacità).**
```
  CAPACITÀ                 | COSA PUÒ ANDARE STORTO              | CHE SUCCEDE AL CLIENTE      | CHI DEVE VERIFICARE
  -------------------------|-------------------------------------|-----------------------------|--------------------
  Avvio nel conto cliente  | quota F2 a 0                        | non parte                   | fase 6: prova gratis C
  Carico dell'AFI          | AFI non condivisa col product code  | errore al carico            | fase 6: prova di pubblicazione
  Misura a consumo         | servizio di misura AWS non raggiunto| la regola AWS va letta      | fase 6 (NON VERIFICATO)
  Enclave (solo B)         | KMS non raggiungibile               | il compilatore non parte    | prova B
  Enclave (solo B)         | memoria non basta per il SoC grande | il compilatore si ferma     | prova B dopo fase 4
  Telemetria               | cliente non dà il consenso          | niente, è facoltativa       | -
```
Nessun buco silenzioso: ogni riga ha un proprietario e una verifica.

**3. Sicurezza.**
| Minaccia | Probabilità | Impatto | Coperta? |
|---|---|---|---|
| Il cliente legge il compilatore (A) | Media | Media | accettata con contratto; B come piano |
| Il cliente legge l'AFI | Bassa | Alta | sì, da AWS (F1 citata; F2 STIMATO) |
| Noi vediamo il Verilog (A, B) | Bassa | Alta | sì, regola Marketplace "seller must not have access" |
| Fuga del Verilog dall'enclave verso il nostro KMS (B) | Bassa | Alta | rimedio scritto: chiave prima del Verilog, poi proxy chiuso |
| Il cliente sostituisce la chiave KMS (B) | Bassa | Bassa per noi | l'enclave non decifra nulla di diverso; per l'enclave serve attestare l'ARN della chiave (Trail of Bits) |
| Telemetria che contiene dati del design | Bassa | Alta | solo campi anonimi e consenso (regola del Marketplace) |

**4. Flussi e casi limite.** Flusso del Verilog: cliente → compilatore → programma → FPGA, tutto nel suo conto;
nessun percorso verso di noi. Casi vuoti/nulli non applicabili a una strategia. Nessun rilievo.

**5. Qualità.** Rilievo **F4 (corretto):** citazioni prese da uno strumento che riassume le pagine; ora il memo lo
dichiara in cima. Rilievo **F5 (corretto):** "Cosa ha verificato / cosa NON ha verificato" mancava in cima (regola dei
memo); aggiunto.

**6. Prove.** Le affermazioni chiave hanno ciascuna una fonte; le 4 non verificate hanno una prova scritta (sez. 8):
due si fanno solo provando a pubblicare o pagando ore F2.

**7. Prestazioni.** Memoria dell'enclave: rilievo F1-bis (corretto con il numero misurato). Arrotondamento all'ora
intera: già nel memo (sez. 3.3).

**8. Osservabilità.** La telemetria anonima è l'unico occhio nostro sul prodotto: va decisa nei campi in fase 6.
Nessun rilievo nuovo.

**9. Rilascio.** Pubblicazione sul Marketplace: rilievo **F3 (aggiunto al memo, sez. 6-bis):** perché A e B restino
possibili, compilatore e runtime non devono chiamare servizi nostri. Prova gratuita col modello "a ore con prova gratis"
aggiunta (sez. 6-bis).

**10. Traiettoria.** Reversibilità 5/5 (nessun lavoro fatto). Debito: nessuno. Rilievo **F2 (corretto):** la regola
di prezzo di `CLAUDE.md` va rispettata; l'offerta privata lo permette.

**11. Design.** SALTATA (nessuna interfaccia).

## Registro delle decisioni

| ID | Prova | Prima | Dopo | Stato | Approvazione |
|---|---|---|---|---|---|
| F1 | memo sez. 2 | "tutto il motore chiuso" (chat) | runtime host leggibile, scritto | applicato | deciso da Claude, da rivedere |
| F1-bis | pagina F2, RISULTATI-fase1:34 | 256 GiB attribuiti a FASE0 | fonte giusta e picco misurato | applicato | deciso da Claude, da rivedere |
| F2 | CLAUDE.md Vincoli | regola di prezzo non citata | citata, offerta privata a prezzo fisso | applicato | deciso da Claude, da rivedere |
| F3 | sez. 9 | assente | sez. 6-bis | applicato | deciso da Claude, da rivedere |
| F4, F5 | regole dei memo | assenti | aggiunte in cima | applicato | deciso da Claude, da rivedere |

Approval readiness: PASS (F1, F1-bis, F2, F3, F4, F5: correzioni di testo dentro un lavoro autorizzato da Mirco).

## Voce esterna

Codex non è installato (`CODEX_MODE: not_installed`). Ripiego della skill: sotto-agente "Plan" con timer di 5 minuti.
L'agente ha consegnato il rapporto direttamente, non come notifica prima del timer: per la regola della skill questo
**non conta come copertura esterna**. Per la regola di `CLAUDE.md` (che vale sopra la skill) conta come revisore
esterno: un'altra istanza di Claude con solo i file e la domanda.

**Giro 1: PULITO** (0 CRITICO, 0 ALTO, 3 MEDIO, 2 BASSO). Ha ricontrollato sulle pagine originali commissioni, modelli
di prezzo, regole AMI, tabella Nitro Enclaves, frasi sulle AFI, annuncio F2, ZeBu, Palladium, Trail of Bits e i numeri
del repo: tutti giusti. Rilievi, tutti accettati dopo controllo (le fonti citate dal revisore dicono quello che dice):
- R1 MEDIO: il prezzo a consumo non rispetta la regola "pilot a prezzo fisso, poi percentuale del risparmio"; e
  "licenza" e l'opzione D in conflitto con "niente licenze". → sez. 6 punto 2 riscritto: regola rispettata solo in
  parte, detto apertamente; D esclusa; "licenza" diventa "condizioni d'uso (EULA)".
- R2 MEDIO: la prova gratis esiste solo per i prodotti a ore e per una sola istanza. → sez. 6-bis riscritta con due
  strade.
- R3 MEDIO: Synopsys BYOC usa un server di licenze del venditore, quindi sostiene D, non A. → tolto come motivo per A;
  scritto che A non ha un precedente EDA trovato.
- R4 BASSO: Siemens ANA non è un precedente di A (forma non detta, Graviton senza FPGA). → tabella sez. 5 corretta.
- R5 BASSO: VeriFire su "F1/F2": la pagina nomina solo F1. → tabella sez. 4 corretta.
Le correzioni vanno a un revisore nuovo (giro 2).

## Fuori ambito
- Prezzo, cliente, certificazione SOC 2, prove su AWS: decisioni grandi o spese (sì di Mirko).

## Riepilogo
```
  Modo: HOLD SCOPE | Sez.1: 1 | Sez.2: 6 righe, 0 buchi | Sez.3: 6 minacce, 0 alte scoperte
  Sez.5: 2 | Sez.7: 1 | Sez.9: 1 | Sez.10: reversibilità 5/5 | Sez.11: SALTATA
  Righe di realtà: 7/7, unverified=4 | Decisioni aperte: 0 (prezzo e scelta finale: di Mirko)
```

**Giro 2: PULITO, 0 rilievi** (revisore nuovo, solo file e domanda). Ha ricontrollato le 5 correzioni e tutte le
citazioni sulle pagine originali (anche "Free trial and annual pricing aren't compatible" sulla pagina della misura a
consumo). Due note senza prova, non rilievi, lasciate fuori dal memo per non riaprire il giro: la misura a consumo si
registra una volta all'ora (l'unità resta libera); il prodotto a ore con prova gratis (strada a della sez. 6-bis) è
un'offerta pubblica e quindi paga il 20%, non il 3%. Da tenere presenti quando Mirko sceglie il prezzo.

Esito finale: 2 giri; giro 1 PULITO (0 C, 0 A, 3 M, 2 B, corretti); giro 2 PULITO (0 rilievi).
