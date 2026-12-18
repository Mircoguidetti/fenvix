# N4-memoria, giro 1: gstack `review` (full, --all-specialists) (18/12/2026)

Oggetto: commit `ca32cfd` contro `95f13e0` (ramo `claude/agenti`): `docs/rtl-fpga/n4-memoria/N4-MEMORIA.md` e
`lab/rtl-fpga/n4-memoria/` (programmi e risultati). Skill gstack `review` 1.113.0.0, letta da
`/root/.claude/skills/gstack/review/SKILL.md` e dalle sue sezioni, non modificata. Nessun file del lavoro corretto: solo
rapporto. Programmi rilanciati in `/tmp/rev01` (fuori dal repo).

## Come è stata fatta

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `BRANCH: claude/agenti`. `DIFF_LINES: 4277`, `PR_TYPE: mixed`.
- `gstack-review-precision select --all-specialists`: `Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.`
  **Non posso lanciare sotto-agenti** (nessuno strumento Agent qui): i 10 specialisti sono fatti **in linea** da me,
  uno dopo l'altro, con le loro liste (`specialists/*.md`). Esito per specialista in fondo.
- Codex: **non installato** (`which codex`: assente; `gstack-codex-probe`: `CODEX_MODE: not_installed`). Nessuna
  voce esterna (Step 4.8): l'audit dei casi limite è fatto in linea.
- Gate scan (`gstack-gate-diff 95f13e0`): `GATE_SUMMARY: listed=2 eligible=2 inspected=2 unread=0 tagged={RH-13:2}`.
  Le due parti segnate sono i `# noqa: E402` di `compila_e_misura.py` e `quota_ripetuta.py`: gli import vengono dopo
  `sys.path.insert`, quindi la soppressione è giustificata. **Gate edits: none** (nessuna soglia o prova rilassata).
- Ai punti di approvazione della skill (impostazione dei learnings fra progetti, Fix-First) ho scelto la
  raccomandazione: rapporto senza correzioni, **deciso da Claude, da rivedere**.

## Cosa ho rifatto (comando e risultato)

| Controllo | Comando (in `/tmp/rev01`) | Risultato |
| --- | --- | --- |
| O7, primo modo | `python3 -I memorie_verilog.py $V --quante 15` con `N4_LISTA` | uguale a `o7-lr10.txt` (diff vuoto); lista uguale byte per byte a `o7-lr10-lista.tsv.gz` |
| O7, secondo modo | `bash memorie_verilog.sh $V` | uguale a `o7-lr10-awk.txt` |
| O7, controlli miei | script `chk_split.py` | 490 memorie spezzate, 0 con profondità diverse; 0 percorsi doppi; 0 moduli con memorie non raggiunti dalla cima |
| O7, numeri del §1 | awk sulla lista | 5.508 memorie, 1.864.681 parole (113,8 URAM; 109,8 senza il banco), 4.423 sotto 64 parole: come il documento |
| File di prova | `mt-mm_32.hex` | 8.192 righe da 64 bit, ultima non zero la 2.368: come il documento |
| O8 e O5, Python | `conti_n4.py` con gli stessi s, G, `--bram 4` e `2` | uguale a `o8-o5-conti.txt` (righe senza `#`) |
| O8 e O5, awk | `conti_n4.awk` con gli stessi parametri | stesse righe di `o8-o5-conti-awk.txt` (cambia solo l'ordine delle FPGA, dovuto all'awk) |
| O5, quota | `quota_ripetuta.py` su Gemmini (PE e corsie) e sul 64 core (con `legalizza`, 2.280.813 istruzioni) | uguale a `o5-quota.txt` |
| O5, jq | `quota_ripetuta.sh` sui due `.ist.json` | uguale a `o5-quota-jq.txt` |
| FNX-IR | `sha256sum` | `8c776d27000c6f7c` e `028ab908a756c89e`, come in `*.info.txt` |
| Programmi rifatti | somme di `*.core.tsv` | Gemmini 80 core, 217.064 parole, massimo 2.951, 62 core con memorie; 64 core 518 core con memorie |
| Fonte Parendi | `git log` nella copia | commit `46cb8a77…` del 15/02/2024; `workloads/large/rocket/Makefile`: `DIMS ?= 10x10`, `ROCKET_SIZE ?= Big` |

Righe di altri file citate e controllate, giuste: `legalizza.py` r. 449-452 (parole, limite 32.768), `compila.py`
r. 27 (costanti) e r. 81-83 (`parole_per_core`), `costo.py` r. 6, `catene-mux.txt` r. 74 (131.072 bit), `PIANO-v4.md`
r. 36-38, `ISA.md` r. 39 e r. 168 e §7 (in `isa.csv`: `LLD` usa 58-37 e 14-0, liberi 36-15; `LST` usa 47-15 e 14-0,
liberi 58-48), `CAPACITA.md` r. 279 (O5), r. 281 (O8), §2 (800/960 URAM, 420/504 BRAM), §6 (10-326 URAM, 99,3%),
`CONTROLLO.md` N4 (stime e piano B 3-5 g), `sposta-64core-cpp.txt` (VCPL 2.927), `compilatore-corsa.txt` (serie 80:
3.969, 217.064, 2.951), `SimTLRAM.sv` r. 318 (`SIZE(16384)`).

Tutti i numeri delle tabelle §3 e §4 e del riassunto corrispondono ai file di risultati.

## Errori trovati

Nessun CRITICO e nessun ALTO. Le conclusioni O7 (128 KiB, non sta), O8 (Sì, 420/504 con 4 BRAM) e O5 (No per ora)
reggono con i numeri rifatti.

### M1. MEDIO: il confronto per riaprire O5 mescola due ipotesi sui BRAM (`N4-MEMORIA.md` r. 191-193)

Testo: "Si riapre se la sintesi della fase 3 (O1) mostra 2 BRAM per core o meno: allora O5 + O8 danno 840-1.008 core
per FPGA contro 420-504 di O8 da solo."

Prova: 420/504 è O8 da solo **con 4 BRAM per core**. Con 2 BRAM per core la tabella del documento stesso (r. 145-150,
colonna "2 BRAM per core") e `o8-o5-conti.txt` (sezione "2 BRAM per core") danno per O8 da solo: forma proposta
**533 / 640**, 64 core insieme **769 / 923**, Gemmini insieme **680 / 817**. Rifatto:
`2 BRAM, O8 da solo: proposta 1 su 4 [533, 640] 64c insieme [769, 923] Gem insieme [680, 817]`;
`O5+O8 proposta 64c s 0.9452 G 4 [840, 1008]`. Quindi O5 in più vale +58% sulla forma proposta (840 contro 533) e +9%
sul 64 core con le memorie insieme (840 contro 769), non +100% (840 contro 420) come si legge. Non cambia la
raccomandazione di oggi (No), ma esagera il guadagno nella condizione per riaprirla, che è una decisione di Mirco.

### M2. MEDIO: un orario futuro etichettato MISURATO (`N4-MEMORIA.md` r. 222-224)

Testo: "**Durata vera (MISURATA dagli orari):** … conti e documento fino alle 10:40 circa: circa 1,2 h prima della
revisione."

Prova: `ls --full-time`: `N4-MEMORIA.md` scritto alle 10:19:49 UTC; `git log`: commit `ca32cfd` alle 10:19:55 UTC;
`date -u` durante questa revisione: 10:24:56 UTC. Le 10:40 non erano ancora arrivate quando il documento è stato
scritto: è una previsione, non una misura. Dagli orari veri (09:26 → 10:20) la durata è circa 0,9 h, non 1,2 h. La
conclusione ("molto prima della stima, quindi si rivede da capo") resta vera, anzi più forte; l'errore è l'etichetta.

### M3. MEDIO: le quote in istruzioni di O5 sono contate in un modo solo (`N4-MEMORIA.md` r. 163-170, r. 17)

Regola del progetto (`CLAUDE.md`, "Calcoli e mercato"): ogni calcolo rifatto in un secondo modo indipendente. Il
documento dice a r. 17 "quanta parte dei due chip sta in copie uguali (mappa delle istanze, due programmi)".

Prova: `o5-quota-jq.txt` (il secondo modo) ha solo due controlli, e solo sulle **operazioni**: 64 core (1.390.272) e
PE di Gemmini (29.440). Non rifanno: le quote in **istruzioni** 95,83%, 38,51% e 9,09% (solo `quota_ripetuta.py`,
che passa da `legalizza`); le operazioni delle 16 corsie dell'unità di scala (10,93%); le somme 34,8% e 47,6% (fatte a
mano: nessun file di risultati le stampa; 0,4760 entra poi come `--s` nei conti). Proprio questi numeri danno
l'estremo alto delle colonne O5 (`s 94,5-95,8%`, `s 23,9-47,6%`). Rilanciando lo stesso programma ottengo gli stessi
valori, ma questo è lo stesso modo, non un secondo. Il testo a r. 163-164 ("stesse operazioni") è onesto sul limite;
la riga 17 no.

### B1. BASSO: tutti e due i programmi di O7 perdono 97 memorie (la tabella dei salti di ogni core)

Prova: `table_combMem.sv` dichiara `reg Memory[0:511];` (memoria da 512 × 1 bit, `BTB.scala:117`), senza larghezza
"packed". `RE_MEM` di `memorie_verilog.py` (r. 22) e la regex del passo 3 di `memorie_verilog.sh` (r. 155) chiedono
`[a:b]` prima del nome, quindi non la vedono. Con le funzioni del programma: `{'RocketTile': 97, 'BTB': 97,
'table_combMem': 97}`. Sono 97 memorie da 512 parole: in tutto 5.605 memorie, non 5.508 ("le altre 5.507" diventano
5.604), circa 1,91 M parole e 117 URAM, non 1,86 M e 114 (113 e non 110 senza il banco). La memoria più grande e la
risposta di O7 non cambiano. Il secondo modo ha lo stesso punto cieco del primo, quindi l'uguaglianza fra i due non
lo poteva vedere.

### B2. BASSO: la premessa di G = 16 per Gemmini non può essere vera (`N4-MEMORIA.md` r. 178)

Testo: "una PE pesa 332 istruzioni: un core ne tiene circa una riga (16 PE), quindi G = 16."

Prova: 16 × 332 = 5.312 istruzioni, più di P = 4.096 (`ISA.md` r. 37); il core più pieno di Gemmini ne ha 2.951
(`gemmini16-k80.core.tsv`). Un core tiene circa 8 PE (2.713 / 332), quindi i core uguali sarebbero circa 32, non 16.
Effetto sui numeri: trascurabile (s 0,2391: programma per core 0,7758 con G 16, 0,7684 con G 32; core per FPGA 288 in
tutti e due i casi). Va corretto il ragionamento, non la tabella.

### B3. BASSO: `risultati/rigenera.txt` cita come uguale un file che non lo è

Testo (r. 6-7): "FNX-IR: 1470854 operazioni, 78173 registri, 945 memorie (uguale a
fase1/risultati/rocket-64core-300cicli.txt e a fase2/risultati/sposta-64core-cpp.txt)".

Prova: `fase1/risultati/rocket-64core-300cicli.txt` r. 2: "FNX-IR: 1517711 operazioni, 78173 registri, 945 memorie".
Registri e memorie uguali, operazioni no (è il file di prima di C0). `sposta-64core-cpp.txt` r. 2 invece ha
"operazioni 1470854": quel riscontro è giusto. Il documento (r. 113) cita solo quello giusto.

### B4. BASSO: "Tutto MISURATO" su colonne che sono calcoli (`N4-MEMORIA.md` r. 136)

Le colonne "Insieme" (first-fit decrescente) e "Una a testa" della tabella r. 130-134 sono posti ipotetici calcolati
dal programma, non misure del compilatore; per la definizione delle etichette a r. 12 ("STIMATO (calcolo o giudizio
nostro)") sono STIMATE sui dati MISURATI. La parentesi "(posto delle memorie dato dal compilatore)" attenua, ma
l'etichetta della riga è sbagliata. I numeri sono giusti.

### B5. BASSO: l'uso scritto di `conti_n4.py` dà errore (`conti_n4.py` r. 16)

Testo: `Uso: python3 -I conti_n4.py PREFISSO --s 0.993 --G 64 [--s2 ... --G2 ...] [--nome NOME]`.

Prova: `python3 -I conti_n4.py risultati/gemmini16-k80 --s 0.9 --G 4 --s2 0.5 --G2 8` →
`conti_n4.py: error: unrecognized arguments: --s2 0.5 --G2 8`. Il programma vuole `--s` e `--G` ripetuti (`append`).

### B6. BASSO: numeri del §1 senza un programma salvato che li stampi (`N4-MEMORIA.md` r. 93-97)

1,86 M parole, 114 e 110 URAM, 4.423 code sotto 64 parole, e "2.368 righe da 64 bit su 8.192 (18,5 KiB)" di
`mt-mm_32.hex`: `grep` in `lab/rtl-fpga/n4-memoria/` non li trova in nessun file di risultati, e nessun programma
salvato li stampa (si ricavano dalla lista `.tsv.gz` e dal file `.hex`). Li ho rifatti e sono giusti (a parte B1),
ma la regola del progetto chiede il programma salvato e il secondo modo.

## Specialisti (in linea, non sotto-agenti)

| Specialista | Esito |
| --- | --- |
| testing | NO FINDINGS (nessun codice di prodotto; il secondo modo è la prova: vedi M3 per dove manca) |
| maintainability | B5 |
| security | NO FINDINGS: `eval` in `memorie_verilog.py` r. 33 ha `__builtins__` vuoto e accetta solo `[0-9a-z_()+\-*/ ]`, senza `.`, `[`, `:` né stringhe: niente accesso ad attributi |
| performance | NO FINDINGS (ordinamento per inserzione in awk su poche centinaia di voci) |
| data-migration | NO FINDINGS (niente schemi né dati persistenti) |
| api-contract | NO FINDINGS (nessuna interfaccia pubblica) |
| design | NO FINDINGS (niente interfaccia grafica) |
| state-machines | NO FINDINGS (nessuna macchina a stati) |
| simplification | NO FINDINGS |
| cross-cutting | M1, M2, B1 (incroci fra tabelle, orari e fonte) |

EDGE-CASE AUDIT (inline): B1 (forma di dichiarazione non coperta da nessuno dei due programmi), B5 (argomenti del
programma). Controllati senza errori: parti spezzate con profondità diverse (0), percorsi doppi (0), moduli con
memorie fuori dalla gerarchia (0), `lib[]` dell'awk non azzerato fra FPGA (non è un errore: si legge solo fino a
`nb`, che riparte da 0), memoria di prova `SimTLRAM_1` (`SIZE(128)`, non raggiunta da `TestHarness`).

Outside voice (Step 4.8): `CODEX_MODE: not_installed`, non fatta.
Revisore esterno (regola di `CLAUDE.md`, sezione gstack): **non lanciato da questo giro**, perché qui non ho lo
strumento per lanciare un'altra istanza di Claude. Va lanciato dalla sessione principale (solo i file e la domanda)
prima di considerare il passo finito.

## Pre-Landing Review

Pre-Landing Review: 9 issues (0 critical, 9 informational)

- [INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:192 — M1, confronto con 2 BRAM contro O8 a 4 BRAM
- [INFORMATIONAL] (10/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:222 — M2, ora futura (10:40) etichettata MISURATA
- [INFORMATIONAL] (9/10) lab/rtl-fpga/n4-memoria/risultati/o5-quota-jq.txt:1 — M3, quote in istruzioni senza secondo modo
- [INFORMATIONAL] (10/10) lab/rtl-fpga/n4-memoria/memorie_verilog.py:22 — B1, 97 memorie `reg Memory[0:511]` non contate
- [INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:178 — B2, 16 PE × 332 = 5.312 > 4.096
- [INFORMATIONAL] (10/10) lab/rtl-fpga/n4-memoria/risultati/rigenera.txt:6 — B3, riferimento a fase1 con 1.517.711 operazioni
- [INFORMATIONAL] (8/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:136 — B4, "Tutto MISURATO" su colonne calcolate
- [INFORMATIONAL] (10/10) lab/rtl-fpga/n4-memoria/conti_n4.py:16 — B5, uso con `--s2`/`--G2` inesistenti
- [INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:93 — B6, numeri del §1 senza programma salvato

Gate edits: none (2 soppressioni RH-13 `# noqa: E402` lette: giustificate dagli import dopo `sys.path.insert`).
Scope: le tre misure chieste da N4 (O7, O8, O5) ci sono tutte.

## Verdetto

**PULITO** (zero CRITICO e zero ALTO provati). Conteggio: CRITICO 0, ALTO 0, MEDIO 3 (M1, M2, M3), BASSO 6 (B1-B6).
Le tre conclusioni del documento reggono; da correggere: il confronto di M1, l'orario di M2, il secondo modo per le
quote in istruzioni (M3) e i bassi.
