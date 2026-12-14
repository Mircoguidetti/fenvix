# Revisione gstack plan-ceo-review del memo `gvisor-ci-14-12.md` (14/12/2026)

Skill: gstack `plan-ceo-review`, modo **HOLD SCOPE**, profondità **solo strategia** (il memo è una decisione, non un
piano di codice). Punti di approvazione: deciso da Claude, da rivedere, tranne la spesa della prova A e il ritiro
della strada gVisor, che sono di Mirko (CLAUDE.md, "Autorizzazione" punti 1 e 3).

## Step 0

**0A Premessa.** Problema vero: un runner CI più economico grazie a un'architettura diversa (regola di Mirko: prezzo
da architettura vale). Il memo risponde alla domanda diretta (2× job per macchina), non a un sostituto. Costo del non
fare niente: nessuno, non c'è prodotto né cliente su questa strada.

**0B Cosa esiste già.** Schede Blacksmith (W4, W4006, W4009, W4017), dati di densità gVisor/Kata (G1041, usati in
`nicchia-gke-aks.md`), risorse gVisor (I1021). Il memo li riusa invece di riscaricarli.

**0C Stato ideale a 12 mesi.**
```
  OGGI                         QUESTO MEMO                        IDEALE 12 MESI
  ipotesi di Mirko:    --->    CPU e Docker contro gVisor,  --->  numero misurato su ferro vero
  gVisor = 2× job              memoria sotto carico aperta;       (prova A) o strada chiusa da Mirko
                               prova A da 57 € + IVA              con i dati in mano
```

**0D Alternative.** Nel memo, sezione 6: A (prova su ferro, 57 € + IVA, per la domanda nuova), B (fermare gVisor
ora, scartata per la regola di Mirko sul ritiro), C (costruire senza misurare, scartata). Nessuna scelta nuova
richiesta in questa revisione.

**0E Modo.** HOLD SCOPE: il memo risponde a una domanda; allargarlo (altre idee di "unità della CI") è un lavoro nuovo
e vuole il sì di Mirko.

**0I Interrogazione nel tempo (se Mirko dice sì alla prova A).** Ora 1: affitto AX42, KVM controllato con
`ls /dev/kvm`. Ore 2-6: immagine Firecracker con runner Actions e la stessa immagine per gVisor; decisione nascosta:
**gli stessi job devono girare offline o con la stessa cache**, altrimenti la rete pesa più dell'isolamento. Ore 6+:
per ciascun runtime si aumentano i job contemporanei fino alla fine della RAM o al tetto di tempo fissato prima
(memo, sezione 7), misurando la RAM dell'host, non dei guest.

## Righe di realtà

| Premessa | Affermazione | Prova (file:riga) | Esito |
|---|---|---|---|
| P1 | 13 / 54 MiB per sandbox ferma | `fonti/GV001-do-agent-isolation.txt:54` | verificata |
| P2 | numeri FC validi solo per guest minimo | `fonti/GV001-do-agent-isolation.txt:76` | verificata |
| P3 | 8 GB per job da 2 vCPU | `fonti/W4006-bs-instance-types.txt:46` | verificata |
| P4 | 2.500 vCPU → circa 80 macchine da 32 | `fonti/W4017-bs-economics.txt:61,64` | verificata |
| P5 | margini 35/70/85% a 10/20/35% di utilizzo | `fonti/W4017-bs-economics.txt:73-76` | verificata |
| P6 | Firecracker sovraccarica CPU e memoria | `fonti/GV014-firecracker-design.txt:21-23` | verificata |
| P7 | gVisor 80 pod, Kata 40 pod | `fonti/G1041-k8s-blog-node-swap.txt:866-875` | verificata |
| P8 | gVisor rende la memoria all'host | `fonti/I1021-gvisor-resources.txt:202-204` | verificata |
| P9 | Firecracker free page reporting | `fonti/GV015-firecracker-ballooning.txt:274-281` | verificata |
| P10 | Docker in gVisor: flag, tmpfs, porte | `fonti/GV007-gvisor-docker-in-gvisor.txt` (sezione Limitations) | verificata |
| P11 | i costi di Blacksmith sono quasi tutti macchine | nessuna | **non verificata** (scritto nel memo) |

`unverified=1`

REALITY: premise-table finding unverified=1 (P11, dichiarata nel memo) docs/memos/gvisor-ci-14-12.md:sezione 4
REALITY: already-done pass nessun memo su gVisor come unità della CI (`grep -il gvisor docs/memos/*.md`, 12 memo precedenti letti per titolo e righe) docs/memos/gvisor-ci-14-12.md:9
REALITY: surface-check pass comandi `runsc --rootless --network=none --platform=systrap do` eseguiti con successo lab/gv-ci/ambiente_prova.txt:1
REALITY: binding-decisions pass nessuna decisione registrata sul ramo; regola di Mirko "prezzo da architettura vale" rispettata docs/memos/gvisor-ci-14-12.md:sezione 4
REALITY: numbers pass ogni numero rifatto in awk (`calcoli_awk.out`, `medie_prova_awk.out`, `verifica_file.sh`) lab/gv-ci/calcoli_awk.out:1
REALITY: deferred-asks pass i 50 workflow completi non fatti: passo bloccato dal sistema di sicurezza della sessione, scritto nel memo docs/memos/gvisor-ci-14-12.md:sezione "NON verificato"
REALITY: pr-count n/a nessuna pull request (solo commit sul ramo claude/agenti)

## Sezioni 1-10 (livello strategia)

1. **Architettura.** Il memo confronta la cosa giusta (job completati per macchina, non sandbox ferme). Rilievo
   corretto dopo il revisore: la memoria sotto carico era trattata come irrilevante; ora è la sezione 1b.
2. **Errori e recupero.** Prova A, chi la fa deve dimostrare: stessi job, stessa cache, stesso sovraccarico di CPU;
   se un job fallisce su gVisor va contato come "riserva Firecracker", non tolto dal campione.
3. **Sicurezza.** Docker in gVisor chiede `--allow-packet-socket-write` (pacchetti arbitrari): scritto nel memo.
   Nessun dato privato usato nelle ricerche.
4. **Dati e casi limite.** Il campione conta job e file, non minuti: scritto nel memo come non verificato.
5. **Qualità.** Programmi corti, ognuno con il suo secondo modo.
6. **Test.** La prova locale ha un controllo (calcolo puro ≈1,0×) e la verifica che giri davvero in gVisor
   (`uname`, `dmesg`).
7. **Prestazioni.** È il cuore del memo (sezione 3).
8. **Osservabilità.** Dati grezzi salvati (`prova_locale.tsv`, `analisi_campione.tsv`, `quota_ricerca_codice.tsv`).
9. **Rilascio.** Niente da rilasciare.
10. **Traiettoria.** Rischio a 6 mesi: gVisor migliora ancora. Il KILL/CONTINUE della sezione 7 dice quando
    riaprire.

Rilievi propri: 0 critici, 0 alti, 1 medio (la memoria sotto carico, già corretto), 0 bassi.

## Esito

Pronto per Mirko, con due decisioni sue: (1) spendere circa 57 € + IVA per la prova A; (2) se fermare la strada
gVisor. Raccomandazione (dopo il giro 3 del revisore esterno): A.

## Secondo passaggio (dopo il giro 3 del revisore esterno)

Rifatto `plan-ceo-review` HOLD SCOPE sul memo corretto. 0A: la domanda ha due condizioni ("2× job" e "senza
rallentare") e ora il memo risponde a ciascuna con il suo livello di prova. 0D: alternative A, B, C riviste; B
scartata per la regola di Mirko sul ritiro delle idee. Sezione 10: il rischio a 6 mesi ora è spendere 57 € per una
prova che conferma il rallentamento; accettabile perché la densità è la parte non nota. Rilievi propri: 0 critici,
0 alti, 0 medi, 1 basso (la soglia 1,5× nel KILL/CONTINUE è sotto il 2× di Mirko: scritta come "vicina, da
discutere", regola "risultati vicini all'obiettivo").

## Terzo passaggio (dopo il giro 4 del revisore esterno)

Rifatto `plan-ceo-review` HOLD SCOPE. 0A: la soglia di Mirko (2× job, compatibilità, isolamento) più "senza
rallentare" ora ha una riga per condizione nella sezione 1; la risposta alla domanda completa è "No oggi", la prova A
risponde a una domanda nuova dichiarata. Sezione 2 (errori): il KILL/CONTINUE ora conta i workflow che falliscono (F).
Sezione 10: nessun buco nel criterio (J < 1,2 / 1,2-1,5 / ≥ 1,5). Rilievi propri: 0 critici, 0 alti, 0 medi, 0 bassi.
