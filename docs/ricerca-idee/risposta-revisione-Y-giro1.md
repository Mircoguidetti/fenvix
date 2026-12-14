# Risposta alla revisione Y - giro 1 (Y1, Y2, Y3)

Data: 14/12/2026. Autore delle schede Y1-Y3. Nessun commit. Non ho toccato `lab/pool-misura/` né `.github/`.

**Cosa vendiamo e a chi:** software sugli host KVM/Proxmox di un provider VPS che sposta la memoria fredda delle VM su
NVMe locale o nella RAM libera di server vicini; lo compra il provider che paga i server. Pilot a prezzo fisso, poi 25%
del risparmio verificato. Numeri fuori da questa riga non contano.

**Cosa ho fatto:**
- Calcolo nuovo: `calcoli/Y_modello_unico.py` (formule) e `calcoli/Y_modello_unico.awk` (metodo indipendente: prezzo
  per modulo da 64 GB, somma mese per mese, bisezione server per server, mediana per ordinamento). Uscite
  `Y_modello_unico.out` (con `python3 -I`) e `Y_modello_unico_awk.out`: uguali in tutte le sezioni.
- Fonte nuova: RX001 = `mm/madvise.c` del kernel (raw GitHub, master), letta r.169-200 e r.248-275.
- Ricerca web: 2 ricerche (prezzo MEXT dopo AMD: nessun prezzo trovato; DAMOS willneed: solo conferma del meccanismo).
- Ho riletto le righe citate dal revisore: RW004 r.65 e r.81, RW006 r.63, Y1001 r.176, r.236-238, r.316-322, Y1008
  r.145 e r.147, RW005 r.711-719, Y3006 r.73-104, S3002 r.191-201 e r.1041, W4011 r.104-108. Tutte dicono quello che il
  revisore riporta.
- I vecchi calcoli `Y2_valore_c1.*` e `Y3_ram_vps_prezzo.*` restano come storia: i loro numeri sono superati.
- `lab/pool-misura/README.md` oggi non c'è ancora (la misura è in corso, di un altro agente): il segnaposto lo cita.

---

## Rilievi (una riga ciascuno)

| # | Esito | Prova e correzione |
|---|---|---|
| C1 | **Accettato** | Difesa cercata: nessuna, i due modelli erano davvero diversi (Y2 = 25% del listino annuo, 4,49 €/GB/anno; Y3 = 25% una tantum). Modello unico in Y1 (Domanda 4), Y2 sez. 3, Y3 sez. 3: **risparmio verificato all'anno = GB liberati in più rispetto alla configurazione gratuita × prezzo d'acquisto contrattuale / 5 anni** (acquisto di RAM evitato, per anno); a noi 25% dopo il pilot fisso. Fa **1,20-1,32 $/GB liberato/anno**. MEXT caso B costa **3,0-3,3 volte** noi, caso A **6,1-33 volte** (risparmio 50%-10%) [`Y_modello_unico` sez. 1-2]. Tutto in dollari: sparisce il cambio non verificato. |
| A1 | **Accettato** | Le quote Google (zswap) e Meta (Senpai + zswap) vengono da strumenti che Y1 chiama configurazione. Y2 sez. 3 ora dice "tetto (tiering intero)", "il nostro valore è solo il guadagno IN PIÙ rispetto a zswap/DAMON/Senpai gratuiti" e "Δ rispetto alla configurazione gratuita: vedi lab/pool-misura/README.md". Il modello unico fa pagare solo il Δ. |
| A2 | **Accettato** | Difesa cercata nella guida: nessun limite tecnico. Anzi, la prova va col revisore: il driver è un modulo del kernel "compiled at installation time to match the host operating system and kernel version" [Y1001 r.236-238]; kernel Proxmox basato su Ubuntu 24.04 [RW006 r.63], riga supportata [Y1001 r.176]. Y1 1b, 1c e tabella "Il modo diverso": "Dove gira", "Costo CPU", "Sistema" ora sono "regola di supporto, che AMD può cambiare". Restano come differenze scritte: solo AMD, niente rete, niente misura del risparmio, canale OEM. Se funzioni sull'host: non l'ho verificato. |
| A3 | **Accettato** | Verificato nel codice del kernel: `madvise_willneed` su memoria anonima e shmem chiama `swapin_walk_pmd_entry` → `read_swap_cache_async` [RX001 r.169-200, r.248-268], cioè rilegge dallo swap. Y1: "non dà prefetch predittivo"; aggiunta la riga DAMOS `willneed` alla tabella della Domanda 3; memtierd "and back into RAM". |
| A4 | **In parte** | Difeso: col modello unico il prezzo resta favorevole a noi nei due casi MEXT (C1), quindi "forte sul prezzo" ha ancora la prova. Accettato che l'esito dell'**idea** in Y3 non può essere "forte" senza i punti (2) e (4) e senza il Δ: Y3 ora dà "debole-medio, NON scartato", come Y1, con il prezzo favorevole scritto a parte. Non è un abbassamento dell'idea: è lo stesso esito di Y1. |
| A5 | **Accettato** | Indizi citati in Y1 1d e Y3 sez. 3: verso B `mextMemory` [Y1001 r.316-322], "per GB per year of managed memory" [RW004 r.65]; verso A ricavo uguale per 50% e 25% di DRAM [Y1014 r.328-342]. Base non verificata. Ricerca del 14/12: nessun prezzo AMD pubblico. |
| M1 | **Accettato** | 1.240 $ è di giugno [W1010 r.71]; con 3Q26 (+13-18%) e 4Q26 (+10-15%): **24,1-26,3 $/GB** [`Y_modello_unico` sez. 1, due modi]. Y3 corretta. La direzione del confronto non cambia. |
| M2 | **Accettato** | 9,7 TB è RAM delle VM [Y3047 r.308]. Ora R = 256-768 GB, con appoggi: Hetzner AX162 128-512 GB [Y2020 r.177, r.198], HorizonIQ ≥ ~511 GB [Y3047], Squark 15 GB per core [Y3045 r.297]. Risultati per 256, 512 e 768 GB in Y2 e Y3. |
| M3 | **Accettato** | Y3 sez. 2: "valore di rimpiazzo, non spesa vera" [RV002 r.44]. Il modello unico divide per 5 anni: in regime si rinnova 1/5 del parco, quindi conta solo rinnovi e crescita. |
| M4 | **Accettato** | Y2008 parla solo di Google; Y2003/Y2004 non nominano la cache. Y2: "per Alibaba non si sa". |
| M5 | **In parte** | Che sia la cache dell'host non è provato (un Gen5 veloce sta a ~30 µs [S5005]); ma 38 µs di media con 0,56 ms al p99,9 è sospetto. Tolto il VPS C dalla conferma: resta 89-119 µs (2 VPS su 3). |
| M6 | **Accettato come nota** | Memtrade usa la **stessa** traccia Alibaba 2018 [S3002 r.1041] su 36 ore, "at least 30% ... always remains unused" [S3002 r.199-201]; Y2 ha letto solo i primi 300 MB di `machine_usage` e un campo non definito. Causa non verificata. Nota in Y2; S3 non modificata. |
| M7 | **Accettato** | Y2 lo diceva in parte (r.75-78). Ora 22,9% è "scenario alto", non limite; la grandezza che conta (RAM usata ma fredda) non è nelle tracce. |
| M8 | **Accettato** | "by as much as 49%" sono **prezzi** VPS, massimo [Y3006 r.73-74]; aggiunti Giappone +7% e Canada +16%. Forbice calcolata: **+2% a +204%, mediana ~+37%** (quartili 16-87%), 14 voci solo server/VPS [`Y_modello_unico` sez. 5, due modi]. |
| M9 | **Accettato** | Y1 esito: "interesse validato da un acquisto; clienti paganti non pubblici; licenze in fase 2 [Y1008 r.147]; il nostro segmento ('second-tier clouds') è nel radar della stampa [RW004 r.81]: rischio, non esclusione". |
| B1 | **Accettato** | Y1 1c: "1-2 core per installazione". |
| B2 | **Accettato** | Rifatto: al 50% MEXT caso A su 5 anni = 1,5-1,7 volte la RAM liberata (non "ha senso"). La frase vecchia è tolta. |
| B3 | **Accettato** | Il "41 volte" non c'è più: il nuovo confronto usa solo il prezzo di dicembre. |
| B4 | **Accettato** | Y2: "18 letti da me + 3 ripresi da S3". |
| B5 | **Accettato** | Era già "Hetzner su di sé"; aggiunto "testo standard del comunicato, non usato come misura". |
| Contr. #3 | **Accettato** | Y1 1a: "annunciato solo AMD ('will be') e requisiti scritti solo EPYC; rifiuto su Intel non provato". |
| Contr. #6 | **Accettato** | Coperto da A2. |
| Contr. #18 | **Accettato** | Coperto da A3. |
| Contr. #22 | **Accettato come nota** | Y1: ramdisk remoto via NVMe/TCP come swap è possibile con la sola configurazione (idea del revisore); non l'ho verificato. |

---

## Valore finale unico

Modello: pilot a prezzo fisso, poi 25% dell'acquisto di RAM evitato per anno, contando solo i GB liberati in più rispetto
alla configurazione gratuita. RAM a contratto 24,1-26,3 $/GB, vita 5 anni.

- **Prezzo nostro: 1,20-1,32 $ per GB liberato per anno.** MEXT (listino prima di AMD) costa 3,0-3,3 volte (caso B) o
  6,1-33 volte (caso A). Al cliente resta il 75% del risparmio con noi, il 17-24% con MEXT caso B.
- **Tetto per 100 server (tiering intero, K 4,8-22,9%, R 256-768 GB): circa 1.400-27.000 $/anno** (con 512 GB:
  2.800-18.000 $/anno).
- **Valore a noi = tetto × (ΔK/K).** Δ rispetto alla configurazione gratuita: vedi lab/pool-misura/README.md (non
  ancora disponibile; non l'ho verificato).

## Verdetto

- **Y1, Y2, Y3: corretti su tutti i rilievi** (1 critico, 5 alti, 9 medi, 5 bassi: 17 accettati, 2 in parte, 1 come nota).
- Nessun rilievo prova che l'idea non funziona. Il prezzo contro MEXT, ora con un solo modello, resta a nostro favore in
  tutti e due i casi.
- **Esito dell'idea: candidato debole-medio, NON scartato** (uguale in Y1 e Y3; deciso da Claude, da rivedere).
- Il numero che manca è il Δ rispetto a zswap/DAMON/Senpai gratuiti: lo darà la misura in `lab/pool-misura`. Per ogni
  passo dopo serve il "sì" di Mirko.
