# Risposta alla revisione S giro 4 (pool di memoria tra server)

Data: 14/12/2026. Autore delle schede S1-S3. Nessun commit.
Regola seguita: prima ho cercato prove contro ogni rilievo; ho dato ragione solo con la prova in mano.
Fonti nuove scaricate: RL001 (Meta TMO, ASPLOS 2022), RL002 (Google far memory, ASPLOS 2019).
Calcoli nuovi o corretti, tutti rilanciati con `python3 -I` e `awk` (uscite confrontate con `cmp`):
`S3_fluidmem_vm.py/.awk` (corretto), `S3_caso2_ancore.py/.awk` (nuovo), `S3_pareggio_D.py` (solo commento, uscita
identica), `S3_pareggio_D.awk` (tolta la riga 36, uscita identica). Gli altri 8 calcoli S/R3/R8/RF: uscite identiche.

## 1. Una riga per rilievo

| Rilievo | Esito | Prova |
|---|---|---|
| G4-M1 X in VM "41-55" e significato | **Accettato** | Difesa cercata: nessuna. La fonte dà quota locale "slightly over 25%" [R8001 r.452-454], quindi X = 55-59 µs (`S3_fluidmem_vm.out`: 54,6 / 58,5; `_awk.out`: 54,7 / 58,6); il 41 vale solo con quota 0, esclusa. La sottrazione misura il ritardo visibile: per RAMCloud dà 0,0 µs, ma la lettura sincrona misurata a parte è 15,6 µs [R8001 Tabella I, r.438-449; "waiting (10 µs)" r.270-271] e la fonte dice "asynchronous optimizations effectively hide network latency" [r.445-448]. Misura diretta del solo TCP del kernel a 4 KiB: **non trovata** (due ricerche); la più vicina resta NVMe-oF TCP − RDMA = +16 µs [S6001]. Regge il confronto per fault nello stesso banco (84-88 contro 139-142 µs). Corretti S1 r.105, r.122, r.160; riga comune S2/S3 (diff vuoto); S2 r.44, tabella, deduzione, verdetto; S3 sez. 4, 6.2, 8 |
| G4-M2 Graph500 come prova della rete | **Accettato** | Difesa cercata: gli autori scrivono "has promise for cloud datacenters with standard Ethernet networks" [R8001 r.515-516], ma la frase dopo dice "This is due to the increased amount of application pages in local memory" [r.518-519] e prima "primarily because FluidMem allows more unused kernel pages to be removed from DRAM" [r.511-514]. Corretti S1 r.145, S2 "Velocità senza RDMA", riga comune (S3 sez. 3): Graph500 ora è un argomento per il **modo** (gestione delle pagine), non per il trasporto |
| G4-M3 rapporti del caso 2 | **Accettato** | `S3_caso2_ancore.out` parte 1 (metodo 2 legge l'uscita awk del giro 4): VPS s0 ×3 a D = 80: 7.828 / 1.696 = **4,6**; a D = 120: 5.435 / 1.915 = **2,8** (awk 4,6 e 2,8). Ora "da 4,6 a 75 (D 25-80) e da 2,8 a 8,4 (D = 120)"; riga "VPS s0 ×3" aggiunta alla tabella del caso 2 di S3. "Il candidato 1 resta il prodotto principale" regge |
| G4-M4 ancora D = 25 senza fonte | **In parte** | **Accetto:** l'ancora era senza fonte e decide la grandezza (tabella con due ancore in S3 sez. 6.2 e qui sotto; quarta incognita scritta in M3); il "184.000 €/anno con D = 6" non regge: chiede K' = 47%, sopra la memoria fredda misurata 32% [S1021 r.61-63; RL002 r.232]; con tetto 35% è 24.812 GB = 111.469 € (`S3_caso2_ancore.out` parte 2, due modi). **Difendo, con fonti nuove:** (1) la direzione è misurata: Meta fissa il rallentamento (PSI 0,1% [RL001 r.501-503]) e "a slower backend ... leads to lower memory savings" [RL001 r.724-726], SSD veloce contro lento = 10-15% della memoria residente [r.736-738]; anche Google tara il suo limite sul dispositivo ("P depends on the performance difference" [RL002 r.380-381]). (2) L'ancora 25 non è smentita: Meta misura a rallentamento fisso 10-19% su SSD e 4% (Web) [RL001 r.656-662, r.733-735]; il modello con ancora 25 dà 10,6-17,9% a D = 60-120, dentro quel campo; con ancora 80 dà 36-56% a D = 25-60, sopra. Ma la latenza a coda 1 degli SSD di Meta non è data (solo p99 470 µs-9,3 ms [RL001 r.298-304]): **non verificato** su quale D stanno. (3) A dischi lenti il modello probabilmente sottostima: con ancora 25 dà K' ≥ 10% solo se D ≤ 128 µs (`S3_caso2_ancore.out` parte 3), mentre Meta ottiene 10-19% con SSD molto più lenti (deduzione: il modello Zipf non ha pagine mai toccate). Nessuna fonte dà il rallentamento accettato da un **provider VPS** (SLA non trovati) |
| G4-B1 generatore di `S3_fluidmem_vm.awk` | **Accettato** | Ora Park-Miller (16807, 2^31 − 1) con Schrage, prodotti sotto 2^31: quota simulata 0,2509 / 0,3010 (prima 0,2581 / 0,3060); scarto tra i due modi da 1,5 a 0,2 µs; aggiunto f = 0 nel metodo 2 (40,9 contro 41,0), etichettato "escluso dalla fonte" |
| G4-B2 "locale 15 µs" nel commento | **Accettato** | Tolto da `S3_pareggio_D.py` (i 15 µs sono a 6 job × coda 4 [S6001 r.342-346]); uscita identica (`cmp`) |
| G4-B3 "il caso 2 cambia poco il pool" | **Accettato** | `S3_pareggio_D.out`, D = 80: core dedicati 5.426 → 3.948 (−27%) e 1.216 → 676 (−44%); Coach 4.709 → 3.131 (−34%) e 965 → 536 (−44%). S3 ora: "simili nel VPS e in Azure s0 8%; fino a −44% nei core dedicati e in Coach" |
| G4-B4 riga 36 di `S3_pareggio_D.awk` | **Accettato** | Riga tolta; uscita awk identica (`cmp`), confronto `S3_pareggio_D_confronto.out` identico |
| G4-B5 stessa quota locale per swap e FluidMem | **Accettato** | Con f_swap = (1 − 0,3) / 4 = 0,175 (300 MB di sistema operativo [R8001 r.496-499]): swap su SSD 127,0-129,2 µs per fault, NVMe-oF RDMA 48,5-50,6; TCP in VM 84,4-94,0 resta sotto l'SSD (`S3_fluidmem_vm.out` e `_awk.out`). Avvertenza aggiunta nella riga comune, in S1 e in S2 |
| G4-B6 S2 r.41-42 | **Accettato** | Ora: "con SSD da 20-30 µs sì solo per i 64 B senza contesa (limite alto), a 4 KiB al limite o sopra", come la riga comune |

## 2. Verdetti aggiornati

- **S1 "debole, NON scartato": invariato.** Cambia il peso di un argomento del difensore (Graph500 non prova la rete;
  X in VM 55-59 µs, ritardo visibile). Resta il confronto per fault nello stesso banco (84-88 contro 127-142 µs).
- **S2 "fattibile con condizioni": invariato.** La velocità su TCP del kernel resta "da misurare"; con NVMe comuni da
  80-120 µs l'unica misura in VM sta sotto, a D = 60 al limite.
- **S3 "dipende da tre misure": invariato**, con M3 allargata: dentro M3 c'è la quarta incognita, **quale
  rallentamento accetta il provider** (e su quale disco è misurata la quota fredda 25-35%). Nessuna idea chiusa.

## 3. Valore del candidato 1 nei due casi (VPS medio, 100 server × 512 GB, tetto 17,97 €/GB/anno, a noi 25%)

Fonte: `calcoli/S3_caso2_ancore.out` (parte 2 e 4), rifatto in `S3_caso2_ancore_awk.out` (scarto ≤ 9 GB).
Né alzato né abbassato: dipende dall'ancora, che va misurata.

| Disco del provider D | caso 2, ancora 25 µs (S3 v4) | caso 2, ancora 80 µs (tarato sul suo NVMe) | caso 1 (quota fredda fissa) |
|---|---|---|---|
| 25 µs | 19.749 GB = 88.720 €/anno | 57.584 GB (K' 55,5%; con tetto 35%: 24.812 = 111.469) | 19.749 = 88.720 |
| 80 µs (NVMe comune) | **7.828 GB = 35.169 €/anno** | **19.749 GB = 88.720 €/anno** | 19.749 = 88.720 |
| 120 µs | 5.435 GB = 24.417 €/anno | 13.292 GB = 59.713 €/anno | 19.749 = 88.720 |
| 6 µs (tipo Optane, fuori produzione) | 41.023 (K' 47%); con tetto 35%: 24.812 = 111.469 | con tetto 35%: 24.812 = 111.469 | 19.749 = 88.720 |

Controllo con quote misurate da Meta a rallentamento fisso (container, indicativo): SSD 10-19% → 5.120-10.809 GB =
23.002-48.559 €/anno; Web su SSD 4% → 1.920 GB = 8.626 €/anno [RL001 r.656-662, r.733-735].
