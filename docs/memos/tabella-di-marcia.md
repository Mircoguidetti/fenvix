# Tabella di marcia Fenvix (13/12/2026, versione 3)

Versione 3, sera del 13/12. Sostituisce la versione 2 della mattina (commit 6c485a6), superata da due cose: i lavori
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
| 1 | Piano v1 versione 2 (ScaleOps + oltre): `plan-ceo-review` fatto, revisore esterno e `plan-eng-review` da fare, poi **sì di Mirco** | in corso | 1 giorno |
| T0 | Prova B: nodo con cgroup v2, swap e Kubernetes. **Serve il sì alla spesa** (circa 20 € a settimana) | aspetta il sì | 1-2 settimane |
| T1-T5 | fenvixd v1 in Go: demone sul nodo, chi è fermo senza codice + segnali, controller che abbassa la memoria riservata, chart Helm, misure M1-M8 (anche contro un'imitazione di ScaleOps) | dopo il sì al piano | 8-12 settimane |
| Pilot | primo cliente su Kubernetes, in sola lettura e poi attivo; risparmio in nodi-ora | dopo T5 | da decidere con Mirco |
| T6 | v1.1: gVisor | dopo il pilot o in parallelo | 1-2 settimane |
| T7 | **v2: microVM** (Firecracker, Kata): strada A dall'host, B dentro l'ospite, C pausa guidata. Serve una macchina con KVM (sì a parte) | obiettivo | 3-5 settimane |
| T8 | v1.1: scelta automatica tra swap, congelamento e pausa per attesa prevista | dopo M3 | 1-2 settimane |
| Demo | sandbox per nodo con e senza fenvixd, risparmio in dollari, ripetibile in 10 minuti | con T5 | 1-2 settimane |
| Investitori | dopo la demo; decide Mirco | | |

## Pari a ScaleOps, poi oltre (dettaglio nel piano, sezione 1)
- **Pari:** Helm senza toccare gli agenti; swap degli agenti fermi; memoria riservata più bassa; capire chi è fermo
  senza codice; picchi senza OOM; partenza in sola lettura; tutto nel cluster del cliente.
- **Oltre:** segnali dell'agente e risveglio anticipato; svuotamento della cache; congelamento opzionale; qualsiasi
  Kubernetes, non solo EKS (da verificare per cloud in T0); gVisor; microVM.

## Rischi principali, con la strada
- Abbassare la memoria riservata e lo swap per pod di Kubernetes potrebbero non andare d'accordo: si prova in T0;
  strade di ripiego nel piano (sezione 5).
- Senza segnali saremmo solo pari a ScaleOps: M3 misura quanto vale il segnale; se vale poco, la differenza è
  svuotamento, cluster non EKS e microVM.
- La prova 14 può dire che un team con Claude rifà S da solo: allora il valore sta nelle righe "oltre", e lo si scrive.

## Cosa chiedo a Mirco, uno alla volta
1. Sì al piano v1 (dopo il revisore esterno e la `plan-eng-review`).
2. Sì alla spesa di T0 (circa 20 € a settimana).
3. Più avanti: macchina con KVM per le microVM; eventuale prova gratuita di ScaleOps per misurarlo davvero.
