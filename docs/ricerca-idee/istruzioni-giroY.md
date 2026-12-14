# Istruzioni per il giro Y (14/12/2026): Blacksmith per GitLab contro ScaleOps/DRS per Proxmox

## Il mandato

Mirco (14/12, 14:06 e 14:09, "Parti"): rifare il confronto con la sua regola. Un candidato passa se:
1. **il mercato paga**: il prodotto originale ha ricavi dimostrati;
2. **il prodotto vero richiede mesi o anni** per essere costruito (la versione base da pochi giorni non conta e non va
   proposta);
3. **il cliente non se lo fa in casa**: tanti clienti pagano pur potendolo fare da soli;
4. **c'è un angolo da cui partire**, servito male dal leader, con un modo diverso per quel cliente. Il motivo non è il
   prezzo. Un concorrente non chiude l'idea.

Questa regola **sostituisce** il "primo filtro" del giro W/X ("si copia in poche settimane → scarta").

Due candidati:
- **A) Blacksmith per GitLab:** runner CI veloci con cache accanto (come Blacksmith per GitHub Actions) per i team su
  GitLab. Materiale già letto: `docs/memos/copia-prodotto-angolo-14-12.md`, fonti `W4xxx`, `W5xxx`.
- **B) ScaleOps/DRS per Proxmox:** gestione automatica di memoria e carico (come VMware DRS, memory overcommit,
  ScaleOps) per le aziende medio-grandi che lasciano VMware per Proxmox dopo gli aumenti di Broadcom. Materiale già
  letto: `W1025` (bilanciatore Proxmox 9.2), `W1026` (ProxLB), `W1027`, `O2072`, `O2073`, `Q3001`, `W2001-W2050`,
  `W3001`, `W3027`, e le schede J1, O1, P1, R2 in `registro.md`.

## Registro di office-hours (gstack, modalità startup, lavoro autonomo)

Fatto da Claude il 14/12 alle 14:15 UTC; ogni scelta è "deciso da Claude, da rivedere".

- **Prova di realtà:** nessun cliente, nessun utente, nessun pagamento. Contatti con clienti esclusi (coordinatore). È
  un confronto di ricerca: le prove vengono solo da fonti pubbliche scaricate intere e salvate.
- **Q2 (come risolvono oggi):** A: runner ospitati da GitLab, runner propri, RocketRunner/Stackhero. B: DRS di VMware
  finché restano; dopo la migrazione: bilanciatore di Proxmox 9.x, ProxLB, Proxmox Datacenter Manager, script, o
  niente.
- **Q3 (chi esattamente):** A: team GitLab con pipeline lunghe che pagano minuti o mantengono runner. B: aziende con
  cluster Proxmox di decine-centinaia di host appena migrate da vSphere con DRS acceso.
- **Premesse (deciso da Claude, da rivedere):**
  1. Si applica la regola a 4 punti di Mirco, nell'ordine; non ci si ferma al primo punto che fallisce: si guardano
     tutti e quattro, per poter confrontare.
  2. **Punto 1** = ricavi dimostrati del prodotto originale (bilancio, numero dichiarato dall'azienda o da un giornale,
     prezzo di acquisto). I soldi raccolti da soli non bastano. Per B il "prodotto originale" è DRS/ScaleOps/Turbonomic:
     i ricavi di VMware intera non valgono come prova per DRS da solo.
  3. **Punto 2** = prove che il prodotto vero ha richiesto mesi o anni: anni dalla fondazione al lancio, dimensione della
     squadra, elenco delle funzioni che i clienti chiedono (sicurezza, affidabilità, casi limite), lamentele sulle
     versioni semplici. Stima nostra dichiarata come [stima].
  4. **Punto 3** = numero di clienti paganti pur esistendo alternative gratis o fai-da-te (open source, funzioni
     incluse), con fonte.
  5. **Punto 4** = l'angolo si prova dalle pagine del leader (cosa non supporta) e da quanto è grande e quanto spende
     quel cliente; il motivo per essere scelti non è lo sconto.
  6. **Fattibilità per noi** (non è un punto della regola, ma va scritta): prima versione vendibile in mesi, persone,
     costo dei server, rischi (servizio 24 ore su 24, codice di altri, accesso alla produzione del cliente), modello di
     pagamento del progetto (pilot a prezzo fisso, poi percentuale del risparmio).
  7. **La prova più piccola che dà un numero vero**, senza contattare clienti, con costo.
- **Alternative (azioni):**
  - A) due ricercatori in parallelo, uno per candidato, stesso schema; la sessione principale rilegge le frasi chiave,
    fa i calcoli, scrive il memo (scelta: confronto alla pari, tempi brevi);
  - B) un ricercatore solo per entrambi (più lento, rischio di sbilanciare);
  - C) solo la sessione principale (meno pagine lette).
  Scelta A. Deciso da Claude, da rivedere.

## Temi e prefissi

| Prefisso | Tema |
|---|---|
| Y1 | Blacksmith per GitLab |
| Y2 | DRS/ScaleOps per Proxmox dopo VMware |

## Regole per i ricercatori

Leggi per intero `istruzioni-ricercatori.md` (come si scaricano e si leggono le pagine: vale tutto tranne "Cosa
consegnare", sostituita sotto). Prima di cercare guarda `registro.md` e le fonti già salvate indicate sopra: non rifare
lavoro già fatto, riusa le fonti citando il loro ID. Pagine nuove: ID con il tuo prefisso (es. `Y2001-...`).

Solo WebSearch per cercare, al massimo 35 ricerche; poi solo indirizzi noti e link dentro le pagine. Niente WebFetch.
Nelle ricerche non mettere il nome del progetto né dati personali. Non contattare nessuno, non registrarti, non
spendere. Niente commit, niente scritture in `/mnt/project-files`.

## Cosa consegnare

`temi/<prefisso>-<nome>.md`, in cima: ID letti per intero, totale, bloccate. Poi:

1. **Cosa vendiamo e a chi** (una riga).
2. **Punto 1, il mercato paga:** ricavi del prodotto originale e dei concorrenti nello stesso angolo [fonte: ID r.<righe>].
3. **Punto 2, richiede mesi o anni:** prove (anni, squadra, funzioni, problemi delle versioni semplici).
4. **Punto 3, il cliente non se lo fa in casa:** clienti paganti nonostante le alternative gratis, con fonte.
5. **Punto 4, l'angolo:** chi è il cliente, prova che il leader lo serve male, quanti sono e quanto spendono oggi, e il
   modo diverso (non il prezzo). Chi c'è già nell'angolo e cosa fa davvero.
6. **Prima versione vendibile:** mesi, persone, costo dei server, rischi; come si adatta al modello "pilot a prezzo
   fisso, poi percentuale del risparmio".
7. **La prova più piccola che dà un numero vero** (senza clienti), con costo.
8. **Cosa lo chiude** e **Cosa non ho potuto verificare**.

Calcoli in `calcoli/` col tuo prefisso, in Python e rifatti in awk, con le uscite `.out`. Almeno 20 pagine nuove lette
per intero. Rispondi con al massimo 300 parole: esito di ciascuno dei 4 punti con le fonti chiave.
