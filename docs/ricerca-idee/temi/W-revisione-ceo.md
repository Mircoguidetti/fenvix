# Revisione gstack plan-ceo-review del memo `docs/memos/copia-prodotto-angolo-14-12.md` (14/12/2026)

Modo: HOLD SCOPE (dagli argomenti del passo: si rivede il verdetto, non si allarga). Profondità: solo strategia (il
memo non progetta codice). Ai punti di approvazione: raccomandazione scelta, "deciso da Claude, da rivedere".
Telemetria di gstack: spenta (nessun dato esce). Codex non installato: revisore esterno = istanza nuova di Claude.

## Verifica del sistema
- Ramo `claude/agenti`; nessuna pull request; nessun design doc di gstack per il ramo (office-hours registrato in
  `istruzioni-giroW.md`). Memo vicini letti: `piattaforma-costi-alla-bumble.md` (verdetto No alla piattaforma costi
  Kubernetes), `ricerca-prodotto-14-12.md` (memoria a livelli per hosting KVM). Il nuovo memo non li contraddice: li
  usa come candidate (sezione 3).

## 0A. Premesse (tabella: affermazione, ricevuta, esito)
| Affermazione | Ricevuta | Esito |
|---|---|---|
| Blacksmith: ARR "tens of millions", 17x da gennaio | W4012 r.54, W4020 r.48 | verificata |
| 50 M$ a luglio 2026 | W4001 r.80 ("Sacra estimates") | stima di terzi, dichiarata |
| Blacksmith solo GitHub | W4004 r.104 + nessuna pagina Blacksmith nomina GitLab | verificata |
| GitLab 10 $/1.000 min, fattori 1-12, small = 2 vCPU | W4033 r.426-428, W4034 r.164-200, W4038 r.104-107 | verificata |
| Runner propri GitLab non consumano minuti | W4033 r.626 | verificata |
| Namespace GitLab in anteprima dal 1/12/2025, oggi non in vetrina | W5005 r.735-736, W5001, W5004 | verificata |
| AX102 259 €/mese | W4042 r.204 | verificata |
| Clienti GitLab spendono molto sui runner ospitati | nessuna | **non verificata** (unverified=1) |
| La differenza "picchi + cache" conta per i clienti GitLab | nessuna | **non verificata** (unverified=2) |

## 0B. Cosa esiste già
Le fonti e i calcoli W1-W4 coprono tutto il memo; nessun lavoro rifatto. Righe di realtà:
- REALITY: premise-table finding unverified=2 (spesa GitLab; valore dei picchi) memo sezione 2
- REALITY: already-done pass nessun memo precedente su Blacksmith o CI (`grep -il blacksmith docs/memos`: solo questo)
- REALITY: surface-check n/a nessun comando o interfaccia nuova
- REALITY: binding-decisions finding cambiare idea è decisione di Mirko (CLAUDE.md, Autorizzazione 3): scritto nel memo
- REALITY: numbers pass numeri da W4_calcoli rifatti in awk; 5,5% aggiunto con il conto scritto
- REALITY: deferred-asks pass nessuna issue collegata
- REALITY: pr-count n/a nessuna pull request (solo commit sul ramo)

## 0C. Dove porta
```
  OGGI                         QUESTO MEMO                      FRA 12 MESI (se le prove reggono)
  idee RAM senza prodotto  ->  una coppia scelta + 2 prove  ->  runner GitLab con cache e picchi, primi clienti
  da milioni come modello      che danno numeri veri            paganti (pilot), margine misurato
```

## 0E/0G/0I
Modo HOLD SCOPE dagli argomenti; nessuna nuova scelta di approccio. Interrogazione temporale (chi farebbe le prove):
ora 1, scegliere i progetti GitLab pubblici (criterio scritto prima); ore 2-3, API pubblica con limiti di frequenza;
ore 4-5, la correzione per i minuti gratis dei progetti open source; ore 6+, soglie decise prima di guardare i numeri.

## Sezioni 1-10 (a livello di strategia)
1. Architettura: il prodotto è un servizio di calcolo condiviso. **MEDIO**: rischio operativo (24/7, codice di altri,
   isolamento) non scritto nella prima bozza. Corretto (sezione 2, "Due debolezze").
2. Errori e recupero: chi fa le prove deve dimostrare che i numeri dell'API non confondono runner condivisi di gruppo
   e runner di GitLab. Nota nella prova A del memo (correzione per i minuti gratis); il resto va scritto nel piano
   della prova, se Mirko dice sì.
3. Sicurezza: eseguire codice di clienti diversi sulla stessa macchina richiede microVM (come W4009). Incluso nel MEDIO 1.
4. Flussi e casi limite: progetti senza pipeline, pipeline fallite, cache vuota al primo giro (W5002: "the first run is
   comparable"). La prova B deve contare il primo giro a parte. Da scrivere nel piano della prova.
5. Qualità: nessun codice. Nessun problema.
6. Test: le prove A e B sono il test del verdetto; soglie da fissare prima (KILL/CONTINUE nel memo).
7. Prestazioni: margine con macchine noleggiate al 4,1-10,3% di pareggio; cache, banda e persone non contate: scritto.
8. Osservabilità: nessuna. Nessun problema.
9. Rilascio: nessuno; servono i sì di Mirko (prova A lavoro nuovo, prova B spesa). Scritto.
10. Traiettoria: **MEDIO**: il "modo diverso" è quello di Blacksmith, che può aprire a GitLab. Corretto (sezione 2).
11. Design: SALTATA (nessuna interfaccia).

## Esito della skill
Rilievi propri: 2 medi, corretti nel memo. Revisore esterno: giri nel memo, sezione "Revisione".
