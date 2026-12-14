# Revisione gstack plan-ceo-review del memo `docs/memos/confronto-blacksmith-proxmox-14-12.md` (14/12/2026)

Modo: HOLD SCOPE (dagli argomenti del passo: si rivede il verdetto tra due candidati, non si allarga). Profondità: solo
strategia (il memo non progetta codice; la skill la ammette quando la richiesta è di strategia). Ai punti di
approvazione: raccomandazione scelta, "deciso da Claude, da rivedere". Telemetria gstack spenta. Codex non
installato: la voce esterna è un'istanza nuova di Claude (registro in fondo al memo).

## Verifica del sistema
- Ramo `claude/agenti`; nessuna pull request; nessun design doc gstack per il ramo (office-hours registrato in
  `istruzioni-giroY.md`). Memo vicini letti: `copia-prodotto-angolo-14-12.md` (coppia 4 "Turbonomic + Proxmox" scartata
  con il vecchio filtro), registro J1/O1/P1/R2 (memoria a livelli su KVM).
- Learnings gstack: nessuno (LEARNINGS: 0).

## 0A. Premesse (affermazione, ricevuta, esito)
| Affermazione | Ricevuta | Esito |
|---|---|---|
| Blacksmith "tens of millions" di ARR | W4012 r.54 | verificata |
| 12.000+ team Blacksmith | W4002 r.39 (pagina del venditore) | verificata come dichiarazione |
| 70% dei ricavi GitLab da self-managed | Y1032 r.147, r.307 | verificata |
| Runner ospitati GitLab solo per GitLab.com e Dedicated | Y1024 r.75-76 | verificata |
| Turbonomic non supporta KVM | W1023 r.67-84 | verificata (commento 2024; nel 2025 aggiunta OpenShift Virtualization, non KVM generico) |
| Licenza Turbonomic 135 $/VM, clienti da centinaia di migliaia a >1 M$ | Y2046 r.1051, r.157-161 | verificata (studio Forrester pagato da IBM) |
| Proxmox bilancia solo VM in HA, in sequenza | Y2021 r.1501-1502 | verificata |
| Proxmox: non-HA in programma | Y2021 r.1576-1577; O1005 r.744 | verificata |
| DRS tre anni di prove, 2.000 $ per server nel 2006 | Y2051 r.127, r.137 | verificata |
| ProxLB nessun reddito | Y2004 r.60-63 | verificata |
| RunsOn 1.200+ aziende; solo AWS, non senza internet | Y3009 r.250, r.210-217 | verificata |
| 10-33% di host liberabili su Proxmox | casi VMware (Y2045) | **non verificata** (unverified=1) |
| Le aziende Proxmox medio-grandi pagano per questo | nessuna | **non verificata** (unverified=2) |

## 0B. Cosa esiste già / righe di realtà
- REALITY: premise-table finding unverified=2 (host liberabili; disponibilità a pagare su Proxmox) memo §1, §6
- REALITY: already-done finding la coppia 4 del memo `copia-prodotto-angolo-14-12.md` r.46 e r.93 aveva scartato
  "Turbonomic + Proxmox" ("Proxmox 9.2 dà gratis il bilanciamento"); il nuovo memo non spiegava cosa cambia
- REALITY: surface-check pass nessun comando o interfaccia nuova; `pve-ha-simulator` citato da Y2021 (sezione "HA Simulator")
- REALITY: binding-decisions finding CLAUDE.md "Autorizzazione" punto 3: cambiare idea è decisione di Mirko; l'idea attiva
  è `fenvixd` (CLAUDE.md "Posizioni"); il memo non lo diceva
- REALITY: numbers pass `Y_confronto.py` e `.awk` danno gli stessi numeri; i numeri di valore sono [ipotesi] dichiarate
- REALITY: deferred-asks pass nessuna issue collegata; richiesta del coordinatore (angolo GitHub) coperta da Y3
- REALITY: pr-count n/a nessuna pull request (solo commit sul ramo)

## 0C. Dove porta
```
  OGGI                              QUESTO MEMO                        FRA 12 MESI (se B0/B1 reggono)
  due candidati con regola a 4  ->  B scelto + prova B0 a 0 €     ->   rapporto "host liberabili" su cluster
  punti, nessuna prova pratica      (simulatore + tracce pubbliche)    Proxmox, pilot a prezzo fisso
```

## 0E/0G/0I
Modo HOLD SCOPE dagli argomenti. Interrogazione temporale di chi farà B0: ora 1, cercare tracce pubbliche di VM con
CPU e RAM per VM nel tempo (decidere il criterio prima); ore 2-3, portarle nel formato del simulatore; ore 4-5, la
regola di confronto (stesso p99 o stessa soglia di memoria libera) scritta prima di guardare i numeri; ore 6+, il
bilanciatore "con memoria" deve essere confrontato anche con un semplice "riempi gli host" (bin packing), non solo con
Proxmox 9.3, sennò il guadagno può venire dal confronto debole. Aggiunto alla sezione 5 del memo.

## Sezioni 1-10 (a livello di strategia)
1. **Architettura** (del prodotto B): software installato nel cluster del cliente, che legge le metriche e poi muove
   VM. Rischio: migrazioni live sbagliate in produzione. Il memo lo dice (§4). Nessun nuovo rilievo.
2. **Errori e recupero**: chi costruisce deve provare che, se il prodotto si ferma, il cluster resta come Proxmox lo
   lascia (nessuna VM bloccata a metà migrazione). Scritto come "implementation owner must prove" qui; non è materia del memo.
3. **Sicurezza**: credenziali API di Proxmox con permessi di migrazione presso il cliente. Partire in sola lettura
   (già nel memo) riduce il rischio. Nessun nuovo rilievo.
4. **Flussi e casi limite**: cluster misti VMware+Proxmox durante la migrazione (86% riduce VMware "pezzo per pezzo"
   [Y2009 r.134]): il rapporto deve funzionare anche su cluster piccoli appena nati. Nota, non rilievo.
5. **Qualità**: nessun codice.
6. **Test**: B0 è il test del verdetto. **MEDIO**: confronto solo contro Proxmox 9.3 è debole (vedi 0I). Corretto nel memo.
7. **Prestazioni**: overcommit di memoria può peggiorare la latenza (OOM [Y2034]); B0 deve misurare anche la memoria
   negata, non solo gli host. Aggiunto al memo.
8. **Osservabilità**: il rapporto in sola lettura è esso stesso osservabilità. Nessun rilievo.
9. **Rilascio**: pilot su un cluster per volta; nessun rilievo.
10. **Traiettoria**: **MEDIO**: il memo non diceva perché B ora passa mentre la coppia 4 del memo precedente era
    stata scartata. Motivo: la regola è cambiata (il filtro "si copia in settimane" è sostituito dalla regola a 4 punti)
    e il prodotto non è il bilanciamento (gratis in Proxmox) ma memoria e numero di host, che Proxmox non fa e non ha in
    programma. Corretto nel memo. **ALTO**: il memo non diceva che cambiare idea (da `fenvixd` a B) è una decisione di
    Mirko. Corretto. **BASSO**: punto 3 su Proxmox: il memo non citava che 60.000 aziende pagano il supporto Proxmox
    per un software gratis [O2072 r.219], unica prova (indiretta) di disponibilità a pagare in quel mondo; e non citava
    il segnale contrario Granulate. Aggiunti.

## Esito
Rilievi propri: 1 alto, 2 medi, 2 bassi (memoria negata in B0; punto 3 indiretto + Granulate). Tutti corretti nel memo.
Nessuna domanda aperta per Mirko oltre a quelle già nel memo (scelta del candidato, soglie, spesa per B1).

## Secondo passaggio (correzioni del giro 1 del revisore esterno), stesso modo HOLD SCOPE
- 0A, premesse cambiate: "Turbonomic comprato pur avendo DRS" ora ha ricevuta [Y4005 r.123, r.140, r.442, r.446]
  (recensioni PeerSpot: dichiarazioni di utenti, dette come tali); "Proxmox non fa overcommit" sostituita da "overcommit
  solo per host, non coordinato col bilanciamento" [J1006 r.49; Y2021 r.1501-1502]; "12.000 pagano" sostituita da
  "12.000 la usano" [W4002 r.39, r.181; W4012 r.52].
- REALITY: numbers pass `Y_confronto.py`/`.awk` rifatti: 1,9-45,1 volte, 257-1.821 clienti A, 40-133 clienti B; stessi numeri nei due modi.
- Sezione 10 (traiettoria): il verdetto regge con il multiplo più basso (1,9 volte nel caso peggiore per B); il
  memo ora lo dice. Il punto 4 di B si restringe (overcommit coordinato sul cluster + calcolo degli host): è più stretto
  ma è proprio quello che B0 misura. Nessun nuovo rilievo alto; **BASSO**: Y4001 e Y4002 sono la stessa pagina (IBM
  ha reindirizzato); scritto nel memo che Y4005 è la fonte usata.

## Terzo passaggio (correzioni del giro 2), stesso modo
- 0A: "Turbonomic non supporta KVM" ristretta a "non supporta Proxmox" [W1023 r.75-77, r.84; W3042 r.49];
  "RunsOn 1.200+ paganti" → "lo usano" [Y3009 r.250; Y3013 r.89]; ProxCenter vende un DRS a pagamento [Y2028 r.190-206].
- REALITY: numbers pass `Y_confronto` rifatto con 4.200 $ [Y3013 r.78]: 1,8-45,1 volte; 238-1.821 clienti A; i due modi coincidono.
- Sezione 10: nuovo fatto strategico, chi lascia VMware per OpenShift o Nutanix ha già Turbonomic; l'angolo B vale solo per
  chi va su Proxmox. È scritto nel memo. Nessun rilievo nuovo.

## Quarto passaggio (correzioni del giro 3)
- 0A: airCloset aveva solo valutato i runner propri [Y1006 r.47-49, r.86-87]; Proxmox almeno 4 anni per il bilanciatore
  [Y2015 r.40, r.104; W1025 r.78-81]. Il primo rafforza A al punto 3, il secondo rafforza B al punto 2; il verdetto
  non cambia. Nessun rilievo nuovo.

## Quinto passaggio (correzioni del giro 4)
- REALITY: numbers pass `Y_confronto` con il caso 20 host: 0,71-18 volte; i due modi coincidono.
- Sezione 10: il vantaggio di B per cliente regge da qualche decina di host in su; sotto, A (livello Enterprise RunsOn)
  può valere di più. Scritto nel memo. Sezione 6 (test): B0 deve confrontarsi con un bilanciatore che conta già la
  memoria reale (9.3). Scritto. Nessun rilievo nuovo.

## Sesto passaggio (correzioni del giro 5)
- 0A: "pubblico sbagliato" tolta: un servizio ospitato raggiunge GitLab self-managed [Y1027 r.18, r.25; Y1015 r.25-29].
  Sezione 10: il verdetto si indebolisce a "B di misura"; restano a favore di B modello di pagamento, niente flotta
  24/7, prova a 0 €, valore per cliente più alto da qualche decina di host [ipotesi]. Scritto nel memo.
- Revisore esterno: 5 giri fatti, l'ultimo non pulito; le correzioni del giro 5 non sono state rilette (regola di
  CLAUDE.md: dopo 5 giri ci si ferma e si chiede a Mirko).
