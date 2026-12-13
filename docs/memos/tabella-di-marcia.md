# Tabella di marcia Fenvix (13/12/2026, versione 4)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Quello che è stato fatto il 13/12: prova A (34 prove su 34), congelamento v2, costo della macchina, con i rimandi ai `lab/`.
- La stima dei tempi e le spese: calcolate da programmi in due modi (vedi il piano v1).

**NON verificato (o non trattato):**
- Le durate delle tappe sono stime, da rifare dopo T0.
- Il numero di S della prova 6: arriva dal giro 2, in corso.
- Niente è ancora provato su Kubernetes vero (T0 aspetta il sì alla spesa).

Versione 4, sera del 13/12: corregge la versione 3 dopo il revisore esterno (strada per swap e memoria riservata
insieme, stima rifatta a 6,5-10,5 settimane al pilot e 9,5-15,5 al prodotto finito, prova delle microVM anticipata, pari a ScaleOps su picchi e guasti).
La versione 3 sostituiva la versione 2 della mattina (commit 6c485a6), superata da due cose: i lavori
fatti in giornata (prova A, congelamento v2, costo della macchina, microVM, primo giro della prova 6) e la direzione di
Mirco delle 17:56: **il concorrente di riferimento è ScaleOps sugli agenti; la v1 fa almeno quello che fa ScaleOps e
va oltre; le microVM sono un obiettivo; ogni rischio arriva con la strada per superarlo.**
Le durate sono **stime mie** [stima]. Pagina per Mirco: https://claude.ai/artifact/La1ZDY87GVCEysyXqYSuAs.
Piano tecnico: `docs/memos/fenvixd-v1-piano.md`. ScaleOps: `docs/memos/scaleops-agenti.md`.

**Cosa vendiamo e a chi:** `fenvixd`, programma su ogni server che libera la RAM delle sandbox degli agenti AI mentre
aspettano (il modello o l'utente), ad aziende che fanno girare o ospitano quelle sandbox, su Kubernetes o su server
propri. Pilot a prezzo fisso, poi percentuale del risparmio verificato.

## Fatto il 13/12
- Prova 6: il primo giro (S 28 contro 19 dello swap del kernel) è **superato** dopo una revisione con 6 errori
  critici (`lab/exp14-fatta-in-casa/PIANO.md`, riga 15). Il secondo giro (3 semi) è in corso e finisce nella notte:
  solo quei numeri contano.
- Prova A: aggancio all'SDK di Claude scritto e provato, 34 prove su 34 (`lab/exp12-aggancio-sdk`).
- Congelamento cgroup v2: funziona, sotto il millisecondo (`lab/exp13-freeze-v2`).
- Costo della macchina per la prova B: Hetzner circa 20 € a settimana (`lab/exp11-costo-macchina`).
- Ricerche: microVM (`microvm-fenvixd.md`), concorrenti sulle microVM (`concorrenti-microvm.md`), ScaleOps sugli agenti
  (`scaleops-agenti.md`).

## Tappe

| Tappa | Cosa | Stato | Stima |
|---|---|---|---|
| 0 | Prova 6 giro 2 (3 semi) e prova 14 "fatta in casa" (un team con Claude rifà S da solo?) | in corso | 1-2 giorni |
| 1 | Piano v1 versione 2 (ScaleOps + oltre): `plan-ceo-review` fatta due volte, revisore esterno giro 1 applicato; `plan-eng-review` da fare, poi **sì di Mirco** | in corso | 1 giorno |
| T0 | Prova B: nodo con cgroup v2, swap e Kubernetes. Prima prova: swap e memoria riservata più bassa insieme (strada nel piano, sezione 2). **Serve il sì alla spesa** (due server Hetzner, circa 20 € a settimana ciascuno, fino al pilot: 259-418 € + IVA) | aspetta il sì | 1-2 settimane |
| T1-T5 | fenvixd v1 in Go: demone sul nodo, chi è fermo senza codice + segnali, controller che abbassa la memoria riservata, posizionamento dei picchi, guasti legati alle risorse, chart Helm, misure M1-M8 (anche contro un'imitazione di ScaleOps), prova delle microVM su Kata (M7a) su GKE. **Spesa per T5: cluster GKE con un nodo n2 per le microVM, 85-203 $ + IVA** | dopo il sì al piano | **6,5-10,5 settimane** con due macchine, Demo compresa; si rifà dopo T0 |
| Pilot | primo cliente su Kubernetes, in sola lettura e poi attivo; risparmio in nodi-ora | dopo T5 | da decidere con Mirco |
| T6 | v1.1: gVisor | dopo il pilot o in parallelo | 1-2 settimane |
| T7 | **v2: microVM** (Firecracker, Kata, Cloud Hypervisor): strada A dall'host, B dentro l'ospite, C pausa guidata. La prima prova (M7a) è già dentro T5, su GKE con virtualizzazione annidata. Per il prodotto: server dedicato Hetzner con KVM, 129-182 € + IVA; T6 e T8 in parallelo su una seconda macchina, 60-100 € + IVA | obiettivo | 3-5 settimane |
| T8 | v1.1: scelta automatica tra swap, congelamento e pausa per attesa prevista | dopo M3 | 1-2 settimane |
| Demo | sandbox per nodo con e senza fenvixd, risparmio in dollari, ripetibile in 10 minuti | con T5 | 1-2 settimane |
| Investitori | dopo la demo; decide Mirco | | |

## Pari a ScaleOps, poi oltre (dettaglio nel piano, sezione 1)
- **Pari:** Helm senza toccare gli agenti; swap degli agenti fermi; memoria riservata più bassa; capire chi è fermo
  senza codice; picchi senza OOM, anche mettendo i pod a picchi sui nodi giusti; guasti legati alle risorse; partenza
  in sola lettura; tutto nel cluster del cliente.
- **Oltre:** segnali dell'agente e risveglio anticipato; svuotamento della cache; congelamento opzionale; qualsiasi
  Kubernetes, non solo EKS (GKE Standard ha lo swap dei nodi ufficiale, AKS ha l'impostazione per il file di swap);
  pod Guaranteed compresi; gVisor; microVM.

## Rischi principali, con la strada
- Con lo swap di Kubernetes acceso (LimitedSwap) il kubelet non lascia abbassare la memoria riservata senza
  riavvio (documentazione e codice di Kubernetes, verificati). Strada: sui nodi delle sandbox lo swap lo gestisce
  fenvixd, con il kubelet in modo NoSwap, e il ridimensionamento passa (piano, sezione 2). È la prima cosa da provare
  in T0.
- Una sandbox appena svegliata con la memoria riservata ancora bassa sarebbe la prima a essere sfrattata: la
  memoria si rialza prima della sveglia, e se il nodo è pieno la sandbox aspetta in coda.
- Senza segnali saremmo solo pari a ScaleOps: M3 misura quanto vale il segnale; se vale poco, la differenza è
  svuotamento, cluster non EKS e microVM.
- La prova 14 può dire che un team con Claude rifà S da solo: allora il valore sta nelle righe "oltre", e lo si scrive.

## Cosa chiedo a Mirco, uno alla volta
1. Sì al piano v1 (dopo il secondo giro del revisore esterno e la `plan-eng-review`).
2. Sì alla spesa di T0-T5: due server Hetzner fino al pilot, 259-418 € + IVA.
3. Sì alla spesa di T5: cluster GKE con un nodo per le microVM, 85-203 $ + IVA per 1-2 settimane.
4. Sì alla spesa di T7: server dedicato con KVM, 129-182 € + IVA, più 60-100 € + IVA per la macchina di T6 e T8.
   Totale delle macchine fino al prodotto finito: 447-700 € più 85-203 $, IVA esclusa (`lab/exp16-costo-cluster`).
5. Più avanti: eventuale prova gratuita di ScaleOps per misurarlo davvero.

## Giri di revisione

Questa tabella riprende i numeri del piano v1 (`fenvixd-v1-piano.md`, sezione "Giri di revisione"): giri 1-3 del
revisore esterno, l'ultimo pulito (zero critici, zero alti). Dopo il giro 3 sono cambiate le spese (447-700 € più
85-203 $): serve il giro 4 di rilettura prima di dire finito.
