# Revisione esterna dei temi S1, S2, S3 (pool di memoria tra server) - giro 3

Data: 14/12/2026. Revisore esterno nuovo. Non ho scritto le schede. Non ho modificato le schede, non ho fatto commit.
Ho letto: le tre schede (versione 3), `revisione-S-giro1.md`, `revisione-S-giro2.md`, le due risposte, i calcoli
S1_*, S2_*, S3_*, R3_sensibilita_D.*, e le fonti citate (S1*-S5*, R1*, R3*).

Legenda: **critico** = ribalta un verdetto; **alto** = un pilastro del ragionamento è sbagliato o non provato;
**medio** = errore o omissione che cambia il peso di un argomento; **basso** = imprecisione che non cambia nulla.

## 0. Cosa ho fatto

- **Controlli sulle fonti: 45** (sezione 6, con file e riga). 40 confermati, 5 con problemi.
- **Calcoli rilanciati, uscita identica ai file salvati (`cmp`, nessuna differenza):** `python3 -I` su
  S1_blocchi_rete_vs_nvme, S2_costo_gb_mese, S3_latenza_tcp, S3_pool_vs_tiering, S3_pareggio_D, R3_sensibilita_D;
  `awk -f ... < /dev/null` su S1_blocchi_rete_vs_nvme, S2_costo_gb_mese, S2_costo_gb_mese_hetzner, S3_latenza_tcp,
  S3_pool_vs_tiering, S3_pareggio_D, R3_sensibilita_D; `S3_pareggio_D_confronto.py`: 28 pareggi (scarto 0,05 µs),
  660 celle (scarto 4 GB), 0 celle "0 contro non 0". Tutto come scritto.
- **Numeri delle schede contro le uscite:** tutte le celle delle tabelle D = 25 e D = 80 di S3 sez. 6.2 (70 celle),
  la riga D = 6, le percentuali di (A) (1,3 / 3,9 / 11,5 / 12,2 / 26; 2,9 / 8,6 / 26 / 44 / 85), i valori in euro
  (1.191; 2.579-24.376; 1.860-14.394), i rapporti "da 12 a 75" e "da 2 a 75". Tutti giusti, salvo arrotondamenti (G3-B3).
- **Fonte nuova scaricata (prefisso R8):** `fonti/R8001-fluidmem-icdcs.txt`, FluidMem nella versione pubblicata
  (ICDCS 2020, stessi autori di S3015). Cambia la lettura del "percorso intero misurato" (rilievo G3-A1).
- **Calcolo nuovo mio, due modi:** `calcoli/R8_budget_fisso.py` (formula + bisezione) e `calcoli/R8_budget_fisso.awk`
  (blocchi discreti, un blocco alla volta); uscite `R8_budget_fisso.out` e `_awk.out`; scarto massimo 12 GB
  (l'awk usa 4.000 blocchi). Con D = 25 ridà esattamente S3 (265 / 1.237 / 1.650 GB). Rilievo G3-M2.

---

## 1. Le correzioni del giro 2: fatte?

| Rilievo giro 2 | Stato | Controllo |
|---|---|---|
| R-A1 D del cliente come parametro (5-120 µs) | **Fatto** | Riga comune S2 r.50-60 = S3 r.151-161; `S3_pareggio_D.py` r.43-44 (D da 5 a 120); fonti S5004 r.49, r.70; S5005 r.228; R3007 r.169, r.222 verificate. Ma vedi G3-M1 (frase "5-30 µs: solo RDMA") |
| R-A1 TCP del kernel 12,9 µs senza contesa, 1.139 µs con contesa; tolto "≥ 51 µs" | **Fatto** | S5002 r.324-326 (12,9 / 19 / ~11 / ~14 µs), r.326 e r.343 (1.139 µs a 48 thread); limiti (64 B, 400 Gbit/s, niente VM) scritti |
| R-M1 FluidMem 35-86 µs; "stesso software + X" = limite alto | **Fatto nei numeri**, sbagliato nel trasporto | S3015 r.528-538: 34,94 / 48,325 / 86,205 µs, giusti. Ma FluidMem con RAMCloud girava su InfiniBand nativo (R8001 r.321-327): vedi **G3-A1** |
| R-M2 pareggio per costruzione | **Fatto** | Scorciatoia tolta: `S3_latenza_tcp.py` (commit 8d0448b, diff letto) e `.awk` r.19; uscite uguali. Scritto "segue dall'ipotesi" (S3 r.290-292). Ma lo stesso vale per il pareggio P2 (G3-B4) |
| Nuovi S3_pareggio_D.py e .awk, indipendenti? | **Sì nel conto, no nel modello** | Metodo 1 integrale + bisezione; metodo 2 blocchi discreti, server per server, scansione; nessuna formula comune. Stesso modello (Zipf, budget, pagine più calde nel pool): è un controllo dei conti, non delle ipotesi. Va bene così, ed è dichiarato |
| R-B1 tetto RDMA 13.060 €/anno | **Fatto** (S3 r.325, r.349) | 2.907 × 17,97 × 25% = 13.059,7. Il programma nuovo stampa 13.062 (G3-B3). Promessa non mantenuta: "con D = 80 fino a circa 27.400" non è in sez. 7 (G3-B2) |
| R-B2, R-B3 | Fatti | 2.447 / 2.180 = +12,2% (`S3_latenza_tcp.out` r.57); 31-44% dichiarato; "da 2 a 75" con condizione (S3 r.390) |
| R-B4 Hetzner | Fatto | awk rilanciato, uscita identica; S4018 r.209-211 switch 68 € |
| R-B5 brevetti zero-copy | Fatto | S1 r.127; S4012 r.757-775, r.796-812 verificati |
| R-B6 REMON = TCP del kernel | Fatto | S3 r.123-129; S3016 r.505-508, r.960 |
| Riga comune identica S2/S3 | **Fatto** | `diff` tra S2 r.46-95 e S3 r.147-196: identiche |

---

## 2. Rilievi nuovi

### G3-A1 (ALTO) Il "percorso intero misurato su KVM" (FluidMem, 35-86 µs) è su **InfiniBand nativo**, non "senza RDMA"; e una misura su KVM con TCP del kernel esiste e non è citata

- **Schede:** riga comune S2 r.75-77 = S3 r.176-178 ("trasporti kernel-bypass; quale trasporto in quella tabella: non
  indicato"); S2 r.295-300 (sotto il titolo "**Velocità senza RDMA**": "l'unico percorso intero misurato su KVM
  (FluidMem, 35-86 µs) sta sotto lo swap su un NVMe da 80 µs ... dice che 'senza RDMA' non vuol dire per forza più
  lento"); S2 r.323; S1 r.155 (FluidMem messo tra i percorsi che "passano l'asticella" accanto al TCP);
  S3 r.204-206, r.333-334; S2 r.39-40, r.94, S3 r.195, S3 r.405 ("nessuna misura diretta su KVM").
- **Fonte:** R8001 (FluidMem, ICDCS 2020, stessi autori e stesso sistema di S3015):
  - r.321-327: "All tests were run between two servers connected by **FDR Infiniband (56 Gb/s)**. For tests involving
    **RAMCloud** [14], Infiniswap [22], and NVMeoF, we used the **native Infiniband transport**, while tests with
    **Memcached** [34] relied on the **IP over IB transport at 40 Gb/s**".
  - r.402: media di accesso alle pagine **dentro la VM**: FluidMem RAMCloud 24,87 µs, **FluidMem Memcached 65,79 µs**;
    r.434: Swap DRAM 26,34 µs, Swap NVMeoF 41,73 µs. Circa il 25% degli accessi è servito dalla DRAM locale (r.452-454),
    quindi la media dei soli fault remoti è più alta [deduzione mia, non calcolata dalla fonte].
  - r.514-517: con Graph500 "the **Memcached backend** for FluidMem performs better than swap backed by NVMeoF and SSD",
    detto proprio "for cloud datacenters with standard Ethernet networks".
  - Limite: S3015 (arXiv 2017) non dice il trasporto della sua tabella (cercato: niente). Che sia InfiniBand anche lì
    **non l'ho verificato**; ma usa lo stesso backend (RAMCloud) e R8001 lo misura solo su InfiniBand nativo.
- **Problema:** il percorso P2 usato in tutto il giro 3 come prova che "senza RDMA" si può battere un NVMe comune è
  quasi certamente un percorso su hardware InfiniBand con trasporto kernel-bypass, cioè proprio quello che il
  provider medio non ha. Al contrario, la frase "nessuna misura diretta su KVM" del TCP è sbagliata: c'è un TCP del
  kernel (IP su InfiniBand, 40 Gb/s) misurato dentro una VM KVM, a 65,79 µs di media con circa un quarto di accessi
  locali, e in un'applicazione (Graph500) migliore dello swap su SSD. Il dato va in **due direzioni**: è più lento
  dello swap su NVMeoF (41,73 µs) nello stesso banco, ma batte lo swap su SSD nell'applicazione.
- **Correzione:** nella riga comune e in S2 r.295-300, S1 r.155: scrivere "FluidMem con RAMCloud = InfiniBand nativo
  (R8001 r.321-327): non è una prova 'senza RDMA'"; togliere FluidMem dal paragrafo "Velocità senza RDMA". Aggiungere
  il dato Memcached/IP-su-InfiniBand (65,79 µs medi in VM; meglio dello swap su SSD in Graph500, peggio dello swap
  NVMeoF in latenza) come **unica misura in VM con TCP del kernel** (rete 40 Gb/s, kernel 4.10/4.20, CPU del
  2013-2016). Cambiare "nessuna misura diretta su KVM" in "una sola misura, vecchia e su IP-su-InfiniBand". Nel
  calcolo, P2 resta utile ma con l'etichetta "kernel-bypass su InfiniBand". Nessun verdetto si ribalta: M1 resta
  la misura che decide, ma oggi pesa di più (il dato TCP in VM che c'è sta vicino a un NVMe comune, non molto sotto).

### G3-M1 (MEDIO) "Con SSD a bassa latenza (5-30 µs) neanche il TCP in user space basta, solo RDMA": contraddetto dalle tabelle delle schede stesse

- **Schede:** riga comune S2 r.92-93 = S3 r.193-194; S2 r.323-324; S1 r.118 ("con un SSD a bassa latenza (5-30 µs)
  il TCP del kernel non ce la fa in nessuna misura che ho"); S1 r.155 e S3 r.373 ("con SSD a bassa latenza solo RDMA").
- **Prova:** S3 r.306-310 (D = 25): X = 10,9 dà +265 ... +1.650 GB; X = 12,9 (TCP del kernel senza contesa,
  S5002) dà +227 ... +1.347 GB. `S3_pareggio_D.out`, D = 30: X = 10,9 dà +322 ... +2.169. Anche il P2 (FluidMem
  34,9 µs) aggiunge a D = 25-30. E S2 r.37 dice giusto: "no con SSD sotto ~11 µs".
- **Correzione:** "con SSD tipo Optane (5-6 µs) solo RDMA; con SSD da 20-30 µs passano, come limite alto, anche il TCP
  in user space e il TCP del kernel senza contesa". In S1 r.118 togliere "5-30 µs ... in nessuna misura che ho": S5002
  (12,9 µs) è sotto 25-30 µs.

### G3-M2 (MEDIO) Con K = 30% fisso per ogni D, il modello ammette un rallentamento che cresce con D: ipotesi non dichiarata che cambia il confronto pool / (A)

- **Schede:** S3 r.269-271 ("Il candidato 1 sposta su NVMe il 30% più freddo: questo fissa il rallentamento
  ammesso"); `S3_pareggio_D.py` r.15-16 (B = L_nvme × somma delle frequenze spostate); S3 r.388-393 ("(A) da 12 a 75
  volte"; "con NVMe da 80 µs e core dedicati il pool arriva vicino ad (A)").
- **Problema:** il budget B è proporzionale a L_nvme. Da D = 25 (43,2 µs) a D = 80 (98,2 µs) il provider accetta un
  rallentamento **2,3 volte più grande** a parità di pagine fredde. È una scelta possibile, ma non è scritta, e la
  colonna (A) resta 19.749 / 10.752 / 6.363 GB per ogni D.
- **Calcolo mio (due modi, `calcoli/R8_budget_fisso.*`):** stesso modello, a = 1, S_n = 18,2, ma rallentamento ammesso
  **fisso** = quello del caso D = 25. Allora la quota su NVMe da solo diventa K' = 47% (D = 6), 30% (D = 25),
  14,5% (D = 80), 10,6% (D = 120). Con X = 10,9 µs (limite alto):

  | Scenario | D = 80: (A) | pool | pool / (A) | D = 120: (A) | pool | pool / (A) |
  |---|---|---|---|---|---|---|
  | VPS medio (ipotesi) | 7.828 | +575 | 7,3% | 5.435 | +645 | 11,9% |
  | Azure CPU condivisa 8% | 4.262 | +2.796 | 66% | 2.959 | +3.167 | 107% |
  | Azure core dedicati | 2.522 | +3.948 | 157% | 1.751 | +4.537 | 259% |

  (metodo 2, blocchi discreti: 7.815 / 576; 4.255 / 2.797; 2.518 / 3.950; scarto ≤ 13 GB.)
- **Cosa cambia:** (1) anche il valore del **candidato 1** dipende dalla D del provider (con un NVMe da 80 µs (A) può
  scendere di circa il 60%): la misura M3 serve anche al candidato 1, non solo al pool; (2) con core dedicati e NVMe
  comuni il pool può **superare** (A), non solo "arrivare vicino"; (3) nel VPS il candidato 1 resta più grande
  (da 8 a 13 volte invece che da 12 a 75). Nessun verdetto si ribalta.
- **Correzione:** dichiarare in S3 sez. 6.2 che "K = 30% per ogni D" vuol dire rallentamento ammesso proporzionale a
  L_nvme; aggiungere la variante "rallentamento assoluto fisso" (o citare `R8_budget_fisso.out`); in S3 sez. 8
  scrivere che M3 decide anche quanto vale il candidato 1.

### G3-B1 (BASSO) S2 dice ancora "dipende da una misura"
- S2 r.44: "la velocità su TCP **dipende da una misura**"; S2 r.40 e r.321: "dipende da tre misure". Uniformare.

### G3-B2 (BASSO) Tetto "circa 24.000 €/anno" troppo basso; correzione promessa non fatta
- S3 r.377: "A noi da 0 ... a circa 24.000 €/anno ... secondo disco, rete e scenario". Ma `S3_pareggio_D.out` (ultime
  righe) dà con RDMA 27.387 (D = 80), 28.389 (D = 90), 30.633 (D = 120); con TCP in user space e D = 120 core dedicati
  6.291 GB × 4,49 = 28.262. La risposta al giro 2 (sez. 4, R-B1) prometteva in S3 sez. 7 "con D = 80 fino a circa
  27.400": in S3 r.347-351 non c'è. Scrivere "fino a circa 30.600 (RDMA, D = 120)".

### G3-B3 (BASSO) Arrotondamenti diversi dal programma
- S3 r.325 e r.349 "7.413": `S3_latenza_tcp.out` r.87 stampa 7.411. S3 r.325 "13.060": `S3_pareggio_D.out` stampa
  13.062. S3 r.351 "1.240": il programma stampa 1.242. La scheda moltiplica i GB arrotondati. Scrivere il numero del
  programma.

### G3-B4 (BASSO) Anche il pareggio P2 è una sottrazione, non un risultato dei due modi
- S3 r.293-295, S2 r.86-88: "D > 16,7 / 30,1 / 68,0 µs" presentato da "`S3_pareggio_D.out`, tabella 1, due modi". Ma
  16,7 = 34,9 − 18,2; 30,1 = 48,3 − 18,2; 68,0 = 86,2 − 18,2; 25,9 / 39,3 / 77,2 = F − 9. È L_pool < L_nvme, come per
  P1. La scheda lo dice solo per P1 (S3 r.290-292). Scrivere "D* = F − S_n (aritmetica; i programmi lo ritrovano)".

### G3-B5 (BASSO) Possibile doppio conto del software di I/O nel lato NVMe
- `S3_pareggio_D.py` r.20-21: L_nvme = S_n + D, con S_n = 43,2 − 25 = 18,2 µs, dove i 25 µs sono letti con driver
  SPDK in user space (S2015 r.602-603, r.699). Ma le D nuove sono misurate con FIO (R3007 r.222 "using FIO"; S5005
  r.228 prove FIO), di solito attraverso il driver del kernel: una parte del software di I/O del kernel sta già in D
  e viene contata due volte. Direzione: a favore del pool; ordine di grandezza: pochi µs (motore di FIO **non
  verificato**). La variante S_n = 9 µs copre in parte il caso. Aggiungere una riga di avvertenza.

### G3-B6 (BASSO) Kioxia CM6/CD6: la fonte non dice né 4 KiB né mediana
- S2 r.56, S3 r.157, S2 r.103: "D = lettura di 4 KiB ... (coda 1, mediana o media) ... Kioxia CM6/CD6 90 µs".
  S5004 r.49, r.70, r.137 dice solo "Read Latency (@QD=1) 90 µs"; nelle note (r.180-201) non c'è la dimensione del
  blocco né se è media o mediana. Scrivere "blocco non indicato".

### G3-B7 (BASSO) Riga sbagliata in una citazione
- S3 r.127: REMON "outperforms disk-based spilling across all workloads" [S3016 r.890-892]: la frase è a
  **r.894-895**. (Nel giro 2 il revisore l'aveva data per buona.)

---

## 3. Verdetti per scheda

- **S1 "debole, non scartato": SOSTENUTO.** Le fonti su Kove, TidalScale/HPE, brevetti, Swap Tiers reggono (giro 2 e
  controlli 36-41). Da correggere: G3-A1 (FluidMem non è una prova "senza RDMA"; c'è invece una misura TCP in VM,
  65,79 µs medi, da usare nel test proposto come riferimento) e G3-M1 (r.118). Nessuna prova che faccia cadere l'idea;
  il dato R8001 r.514-517 (Memcached su TCP meglio dello swap su SSD in Graph500) è anzi un argomento in più per il
  difensore.
- **S2 "fattibile con condizioni": SOSTENUTO.** Costo: due metodi rilanciati e uguali. Velocità: "dipende da tre
  misure" è giusto, ma il paragrafo "Velocità senza RDMA" (r.295-300) usa una prova su InfiniBand (G3-A1), r.92-93 e
  r.323-324 contraddicono r.37 (G3-M1), r.44 dice ancora "una misura" (G3-B1).
- **S3 "dipende da tre misure (latenza per pagina su KVM, RAM bloccata in un provider medio, latenza NVMe del
  provider)": SOSTENUTO.** I numeri sono riprodotti esattamente. Ma: il P2 "FluidMem" va rietichettato come
  InfiniBand (G3-A1); la M3 conta anche per il candidato 1, e con rallentamento assoluto fisso il pool può superare
  (A) nei core dedicati (G3-M2); tetto in euro da alzare (G3-B2).
- **Coerenza tra le tre schede:** riga comune identica (diff vuoto); verdetti coerenti tra loro. Incoerenze: la
  frase "5-30 µs: solo RDMA" (S1, S2, S3) contro le tabelle di S3 e contro S2 r.37 (G3-M1); "una misura" in S2 r.44
  (G3-B1). Regola rispettata: nessuna idea chiusa senza prove; nessuna correzione proposta chiude qualcosa.

## 4. Verdetto finale

**NON PULITO.** 0 critici; **1 alto** (G3-A1); **2 medi** (G3-M1, G3-M2); 7 bassi (G3-B1 ... G3-B7).
Nessun rilievo ribalta un verdetto. G3-A1 toglie forza a una prova a favore (FluidMem "senza RDMA") ma ne aggiunge
una nuova in due direzioni (TCP in VM a 65,79 µs, meglio dello swap su SSD in un'applicazione). G3-M2 rende il pool
**più** importante rispetto al candidato 1 con NVMe comuni e core dedicati.

---

## 5. Calcoli: dettaglio dei controlli

| Cosa | Scheda | Uscita | Esito |
|---|---|---|---|
| Tabella D = 25 (5 righe × 8 colonne) | S3 r.306-310 | `S3_pareggio_D.out` S_n = 18,2, riga 25 | uguale |
| Tabella D = 80 (5 × 8) | S3 r.316-320 | idem, riga 80 | uguale |
| D = 6: +57/+161/+260/+219/+276 | S3 r.322 | idem, riga 6 | uguale |
| Pareggi P1 X* = D; P2 16,7/30,1/68,0 e 25,9/39,3/77,2 | S3 r.290-295 | tabella 1 | uguale (vedi G3-B4) |
| S_n = 9: FluidMem 34,9 a D = 25 dà 0 | S3 r.327-328 | S_n = 9, riga 25 | uguale |
| % di (A): 2,9 / 8,6 / 26 / 44 / 85 | S3 r.316-320 | 574/19.749 ... 5.426/6.363 | uguale |
| +2,1% ... +50% con FluidMem 48,3 | S3 r.376 | 414/19.749; 3.204/6.363 | uguale |
| € 2.579-24.376; 1.860-14.394; 1.191-7.413; 13.060; 1.240 | S3 r.325-326, r.349-351 | × 4,4925 | uguali salvo ±2 € (G3-B3) |
| "da 12 a 75 volte" (VPS, D 25-80, X 10,9) | S3 r.389-390 | 19.749/1.689 = 11,7; 19.749/265 = 74,5 | uguale |
| a fino al 12%: 2.447 / 2.180 | S3 r.296 | `S3_latenza_tcp.out` r.57 | uguale |
| w 11-20% / 7-11% | S3 r.329 | `S3_latenza_tcp.out` r.89-107: 10,6-20,8 / 6,5-11,7 | uguale (arrotondato) |
| S2 costo 0,057-0,080; 351-491 GB; 644-1.073 GB; 28x / 37x | S2 r.272-282 | `S2_costo_gb_mese*.out` | uguale |

## 6. Elenco dei controlli sulle fonti (45)

OK = la scheda dice quello che dice la fonte. ✗ = problema (rilievo indicato).

| # | Affermazione nella scheda | Fonte, riga | Esito |
|---|---|---|---|
| 1 | banco 2 server, 400 Gbit/s, ConnectX-7, kernel 5.10 | S5002 r.125-131 | OK |
| 2 | ping-pong di RPC da 64 B, una connessione TCP per coppia | S5002 r.204-207 | OK |
| 3 | media 12,9 µs, p99,9 19 µs; busy polling ~11 / ~14 µs | S5002 r.324-326 | OK |
| 4 | 48 thread su un core: p99,9 1.139 µs | S5002 r.326, r.343 | OK |
| 5 | "could be its last", "the deceased Optane division" | S5003 r.571-574 | OK |
| 6 | P5810X "five µs" | S5003 r.576 | OK (dato del venditore, riferito alle IOPS) |
| 7 | XL-Flash 3 µs, letto solo il titolo | S5003 r.589 | OK (il titolo dice proprio questo) |
| 8 | CM6 90 µs, CM5 110 µs a QD1 | S5004 r.49 | OK; blocco non indicato (G3-B6) |
| 9 | CD6 90 µs, CD5 120 µs a QD1 | S5004 r.70, r.137 | OK; blocco non indicato (G3-B6) |
| 10 | CD9P-R ~30 µs; "most competing drives ... 60-90 µs" a QD1, 4K | S5005 r.228 | OK |
| 11 | Micron 7450 80 µs, mediana, 4 KB, QD1, FIO | R3007 r.169, r.222 | OK (FIO: vedi G3-B5) |
| 12 | ublk "generic framework ... from userspace"; I/O "forwarded to ublk userspace program" | S5007 r.63, r.80-81 | OK |
| 13 | AIFM: dispositivo "about 6µs", "Linux takes over 15µs" | S4017 r.219-222 | OK |
| 14 | AIFM: CloudLab, 25 Gbit/s ConnectX-4 Lx | S4017 r.579-584 | OK |
| 15 | AIFM: backend "DPDK-based TCP stack" | S4017 r.609-610 | OK |
| 16 | 10,9 µs = 26.055 cicli p90; RDMA 16.521 cicli = 6,9 µs | S4017 r.877-887 | OK |
| 17 | RAMCloud con trasporti kernel-bypass (IB, DPDK) | S3015 r.416-418 | OK |
| 18 | FluidMem 34,94 / 48,325 (migliore), 86,205 (peggiore), 75,535 | S3015 r.528-538 | OK |
| 19 | "quale trasporto in quella tabella: non indicato" | S3015 (cercati IB, DPDK, Ethernet, testbed) | OK per S3015; ✗ G3-A1 (R8001 dice IB nativo) |
| 20 | FluidMem RAMCloud su InfiniBand nativo; Memcached su IP-su-IB 40 Gb/s | R8001 r.321-327 | fonte nuova (G3-A1) |
| 21 | FluidMem Memcached 65,79 µs, RAMCloud 24,87 µs, swap NVMeoF 41,73 µs in VM | R8001 r.402, r.434 | fonte nuova (G3-A1) |
| 22 | Memcached backend meglio dello swap su NVMeoF e SSD (Graph500) | R8001 r.514-517 | fonte nuova (G3-A1) |
| 23 | "state-of-art NVMe SSD with our SPDK-based user-space NVMe driver" | S2015 r.602-603 | OK |
| 24 | swap Linux 43,2-63,2 µs | S2015 r.642-643 | OK |
| 25 | RDMA 5 µs, SSD 25 µs "in our environment" | S2015 r.699 | OK |
| 26 | userfaultfd 6 µs (1 thread), 607 µs (128 thread) | S2015 r.550, r.645 | OK |
| 27 | SSD 20 µs, RDMA 4,3 µs | S2003 r.86-87 | OK |
| 28 | SSD 10-40 µs | S2004 r.145 | OK |
| 29 | memcached GET 22 / 31 / 62 / 73 µs, p99 115 | S1020 r.500-504 | OK |
| 30 | salto memcached in più nel caso TCP | S1020 r.508-511 | OK |
| 31 | "+10 µs" TCP/IP, rif. [26, 30] | S2009 r.367-368 | OK |
| 32 | "hundreds of microseconds ... often exceeding SSD" | S3016 r.33-34 | OK |
| 33 | SSD NAND ~0,53 GB/s ~100 µs; TCP ~500 µs | S3016 r.76-77 | OK |
| 34 | REMON: user space, scheda comune, RTT 0,155 ms, E5-2650 v2, 10 GbE | S3016 r.505-508 | OK |
| 35 | "TCP-based user-space remote memory" | S3016 r.887 | OK |
| 36 | REMON "outperforms disk-based spilling across all workloads" | citato r.890-892; è a r.894-895 | ✗ G3-B7 |
| 37 | Infiniswap "can trail REMON and even local disk spilling" | S3016 r.944-947 | OK |
| 38 | "without kernel modifications" | S3016 r.960 | OK |
| 39 | SSD di S3016 = Seagate Nytro 1370 SATA | S3016 r.1073-1076 | OK |
| 40 | Hydra "hundreds-of-µs latency of the TCP/IP stack" | S1005 r.248 | OK |
| 41 | Kove "millisecond-scale" su TCP/IP (detto delle cache) | S4005 r.95 | OK |
| 42 | VM da 512 GiB su host da 64 GiB | S4005 r.36 | OK |
| 43 | brevetto: RDMA "for example", "any other protocol"; DMA "independent of the processor" | S4012 r.755-775, r.796-812 | OK |
| 44 | Pond: "significant overhead, jitter" | S3001 r.910-913 | OK |
| 45 | Hetzner: DDR4 64, DDR5 119, NVMe 153/254/438, NIC 12, porta 7,50, switch 68 | S4018 r.89-91, r.110-112, r.61-69, r.162-164, r.178-180, r.209-211 | OK |

Altri controlli fatti e OK, non contati: S1003 r.317-318 (3-27%, 36%); S3010 r.300-311 (8% → 24%, 49% → 23%);
R1005 r.80-81 (NVMe, HDD, Network); S2008 r.958-961 (0,95-2,1x, 1,1-3,9x); S2014 r.583-585 (60/57 µs);
S1026 r.660-663 (4,2%, 7,8%, 11x, 512x); S4017 r.877-879 (Fastswap totale 23.712 cicli = 9,9 µs: un page fault del
kernel su RDMA con 3 µs di software; le schede non lo usano, non è un errore).

## 7. File creati da questa revisione

- `docs/ricerca-idee/revisione-S-giro3.md` (questo file).
- `docs/ricerca-idee/calcoli/R8_budget_fisso.py`, `.awk`, `.out`, `_awk.out` (rilievo G3-M2).
- `docs/ricerca-idee/fonti/R8001-fluidmem-icdcs.txt` (FluidMem, ICDCS 2020, da par.nsf.gov; rilievo G3-A1).
