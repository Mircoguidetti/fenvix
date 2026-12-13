# fenvixd versione 1 (Go): piano

Bozza del 13/12, deciso da Claude, da rivedere. Va passata da gstack `plan-eng-review` con voce esterna prima di
scrivere codice. La variante da costruire la sceglie la prova 6 (`lab/exp9-densita-vera`).

## Cosa vendiamo e a chi
Liberare la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'umano), ad aziende che fanno girare
quelle sandbox sui propri server (Kubernetes o Docker).

## Cosa dice la prova 6 finora (parziale: mancano rifinitura, 1x e ripetizioni)
A parità di RAM (1 GiB), carico rigiocato da sessioni vere:

| Condizione | Sandbox che reggono |
|---|---|
| Niente (senza swap) | 0 |
| Swap del kernel (gratis, oggi in Kubernetes) | 16 |
| **S**: segnali + swap + svuotamento, senza congelare | **28** |
| F: come S più congelamento | 16 (a 20 sandbox compaiono ritardi di 2-3 s) |

Se le ripetizioni confermano, la versione 1 parte da **S**: il congelamento diventa un'opzione da studiare a parte,
non il cuore del prodotto.

## Cosa costruire (in ordine)
1. **Il demone sul nodo** (Go, un binario; DaemonSet o servizio systemd):
   - comandi `dormi(sandbox)` e `sveglia(sandbox)` su socket unix e gRPC locale;
   - dormi: 1 s di attesa, poi uscita in swap della memoria anonima (process_madvise), poi svuotamento
     (cgroup v2 `memory.reclaim`; v1 `force_empty`), interrompibile dalla sveglia;
   - sveglia: rilettura delle pagine in swap a pezzi da 1 MiB, al massimo N riletture insieme;
   - cane da guardia: se il demone muore, niente resta congelato (con S non si congela, quindi il rischio
     principale sparisce);
   - metriche Prometheus: RAM liberata, tempi di sveglia, CPU del demone (serve per la fattura).
2. **I segnali dagli agenti** (dove sta la difendibilità):
   - aggancio per l'SDK di Claude e per OpenHands come primi due; poi SWE-agent e l'SDK di OpenAI;
   - risveglio anticipato leggendo lo stream del modello (inizio di una chiamata a strumento) e il messaggio
     dell'utente (preavviso mediano 9,5 s, prova 5).
3. **Prova che l'agente non cambia**: stesso compito su app vere prima e dopo, stesso risultato (file, test,
   uscita). Senza questa prova nessun cliente lo installa.
4. **Il risparmio vero in Kubernetes**: abbassare la memoria prenotata (requests) delle sandbox che dormono, sennò
   Kubernetes non mette più sandbox per nodo e il cliente non risparmia (revisione del memo di installazione, F11).
   ScaleOps lo fa già per le sandbox ferme: va misurato contro di loro.

## Cosa non è nella versione 1
- microVM (Firecracker, Kata) e gVisor;
- il cloud Fenvix con le regole imparate (solo la misura del risparmio, se serve per la fattura);
- air-gapped.

## Rischi da provare prima del pilot
- cgroup v2 `memory.reclaim` non è provabile su questa macchina: serve una macchina con v2;
- risvegli in massa e disco (lo swap della variante S legge e scrive molto di più dello swap del kernel);
- `force_empty` / `reclaim` tolgono anche page cache condivisa;
- swap cifrato, permessi del DaemonSet, sonde di salute.
