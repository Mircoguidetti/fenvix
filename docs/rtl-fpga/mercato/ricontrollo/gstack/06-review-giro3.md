# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 3, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`,
non modificata). Letti per intero: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`,
`references/secondary-flows.md`, `references/specialist-dispatch.md`, `sections/preamble.md`, `sections/full-workflow.md`,
`sections/review-army.md`, `sections/edge-case-audit.md`, `sections/plan-completion.md`, `sections/shared-code-reuse.md`
e tutti i 12 file in `specialists/`.

Bersaglio: `git diff 8304d44 54a2e4d -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato` (correzioni del giro 2): programmi,
dati e uscite in `lab/rtl-fpga/mercato/ricontrollo/`, `RICONTROLLO.md` e il §10-bis di `MERCATO.md`. Rapporti del giro 2:
`gstack/03-plan-ceo-review-giro2.md`, `gstack/04-review-giro2.md`, `gstack/revisore-esterno.md`. HEAD = `54a2e4d`,
albero pulito.

Vincoli rispettati: cambiato solo questo file. Non lanciati telemetria, `gstack-skill-start`, `gstack-*-log`, Codex,
`git commit/push/fetch`; come ai giri 1 e 2 non ho lanciato neanche gli altri programmi gstack (`gstack-gate-diff`,
`gstack-review-precision`, `gstack-diff-scope`): i loro passi li ho fatti a mano. Niente rete. Uscite di prova in
`/tmp/rev06.fdzL/`.

## Scelte della skill (deciso da Claude, da rivedere)

- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: `CODEX_MODE: disabled` per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Specialisti: questa istanza non ha lo strumento per lanciare sotto-agenti; li ho eseguiti io, uno dopo l'altro.
- Piano (Step 1.5): nessun piano legato al ramo; intento preso dai tre rapporti del giro 2 e dal messaggio del commit.
- Gate edits: `none`: il diff non tocca test, CI o soglie di controllo (solo programmi di analisi, dati e documenti).
- Gravità come ai giri 1 e 2: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione;
  MEDIO = numero o affermazione sbagliata nel documento, senza effetto sui gruppi; BASSO = tracciabilità o parole.

PR type: mixed (Python, awk, CSV, Markdown).

## Specialisti eseguiti

| Specialista | Pertinente | Esito |
|---|---|---|
| testing (+ testing-reliability) | sì | rilievo 5 (il 70 ha un solo programma); tutte le uscite salvate si rifanno uguali |
| maintainability | sì | NO FINDINGS (intestazione di `costo_terzo.py` ora giusta) |
| security | sì (solo file locali, niente rete né comandi) | NO FINDINGS |
| performance | sì | NO FINDINGS |
| simplification | sì | NO FINDINGS |
| reliability + edge-case audit inline ("defensive-security and chaos engineer") | sì | rilievo 2; note senza rilievo sotto |
| cross-cutting (documenti contro dati) | sì | rilievi 1, 3, 4 |
| targeted (money, gate, auth, secret) | no: niente spese, controlli, accessi o segreti | NO FINDINGS |
| data-migration, api-contract, design, state-machines | no: niente migrazioni, API, interfaccia, macchine a stati | non applicabile |

## Correzioni del giro 2: verificate

Tutto lanciato da `lab/rtl-fpga/mercato` con `python3 -I` (Python 3.13.18) e mawk 1.3.4, poi `cmp` con le uscite salvate:

| Programma | Uscita salvata | Esito |
|---|---|---|
| `terzo_modo.py` / `--senza-sponsor` | `uscita_terzo_modo.txt` / `_senza_sponsor.txt` | uguali |
| `estrapola.py` | `uscita_estrapola.txt` | uguale |
| `awk -F';' -f ricontrollo/estrapola.awk dati/gruppi-per-azienda.csv` | `uscita_estrapola_awk.txt` | uguale |
| `costo_terzo.py` | `uscita_costo_terzo.txt` | uguale (7 righe, come dice ora l'intestazione) |
| `intervalli.py` | `uscita_intervalli.txt` | uguale; la riga awk del commento dà `73.5` |
| `campione.py` | `uscita_campione.txt` | uguale |
| `conta_d1_github.py` | `uscita_conta_d1_github.txt` | uguale: 70 e 7 |
| `c1_emulatore.awk ... \| sort` | `uscita_c1_emulatore.txt` | uguale con `LC_ALL` C, en_US.UTF-8, it_IT.UTF-8 |

1. **Soglie `2x − y > 49` e `x − y > 65`: giuste.** (81 + y)/(16 + x) < 2 ⇔ 2x − y > 49; 81 + y < 16 + x ⇔ x − y > 65.
   Provato su tutte le 5.050 coppie con x + y ≤ 99, in Python e in awk: 0 casi diversi in tutti e due i modi. Minimi
   (con y = 0): **25** e **66**, uguali alle stampe. A+B sono proprio le aziende con verilator 1 (`terzo_modo.py:90-91`;
   le 16 di `gruppi-per-azienda.csv` hanno tutte verilator 1), quindi "x = D1 con Verilator va in A+B" è giusto.
2. **`intervalli.py` e la riga awk: giusti.** 0,025^(1/12) = 73,5% è il limite basso dell'intervallo di Clopper-Pearson
   al 95% a due code per 12 su 12; l'etichetta ora lo dice. Il limite sulle D1 è tolto da programma, uscita e
   documento (nessun "28,5" rimasto fuori dai rapporti in `gstack/`).
3. **`conta_d1_github.py`: giusto.** Rifatto in awk, indipendente dal programma: 70 D1 cercate, 7 con risultati non
   zero (Ainekko, ByteDance, Canaan, ESWIN Computing, Espressif Systems, Lightelligence, u-blox), 0 risultati vuoti.
   Controlli in più: tutti i nomi di `github-org*.csv` e `github-codice*.csv` esistono in `gruppi-per-azienda.csv`
   (nessuna D1 persa per un nome scritto diverso); ogni azienda di `github-org*.csv` ha righe in `github-codice*.csv` e
   viceversa (175 aziende, 420 + 174 = 594 ricerche, come dice `github-controllo.md`); tutte e 7 stanno nella tabella di
   `github-controllo.md` con esito "no" (Lightelligence, ByteDance, Ainekko, ESWIN; Canaan ed Espressif "copie di
   newlib"; u-blox "documenti di Zephyr o newlib copiati").
4. **CSV: ora tutti con lo stesso numero di campi.** `campione-d1.csv` 16 righe da 4 campi, `fonti-verificate.csv` 37
   righe da 6, sia con il modulo `csv` sia con `awk -F';'`. Le ricerche contate in `campione-d1.csv` sono 16 (11
   aziende cercate) come scrive il documento; il contenuto delle righe è lo stesso di prima (cambiati solo i separatori).
5. **"34 su 36":** giusto. Fonti di `dati/prove.csv` divise sul `|`, tolte le "fondi:": 2 aziende con due fonti, Quadric
   (due annunci) ed EdgeCortix (un annuncio e il comunicato Cadence del 2021); le altre 34 ne hanno una.
6. **GreenWave e gli altri:** Velaura e Celero hanno sim_comm 0, Morse Micro è in A, GreenWave Radios ha sim_comm 1;
   Delos, OXMIQ, Niobium, Neurophos hanno sim_comm 1 e AMD è in B: 4 + Microchip + 5 = 10. Le parole: rilievo 4.
7. **`costo_terzo.py`**: "7 numeri", stampa 7 righe. **`MERCATO.md` §10-bis**: "tre modi" e "D1 rilette" corretti; il
   numero no: rilievo 1.

## Ogni numero nuovo di RICONTROLLO.md: da dove esce

| Numero (riga) | Da dove | Esito |
|---|---|---|
| 73,5%, "95% a due code" (51-52) | `uscita_intervalli.txt`, riga awk | giusto |
| Velaura, Celero, Morse Micro, GreenWave, 5 (54-58) | `uscita_terzo_modo.txt`, `gruppi-per-azienda.csv` | numeri giusti; parole: rilievo 4 |
| 70 = 63 + 7 (65-66) | `uscita_conta_d1_github.txt` | giusto; un solo modo salvato: rilievo 5 |
| 1 sola azienda con dati (70) | `campione-d1.csv` (solo Neuchips ha un esito diverso da "nessun dato") | giusto |
| 2x − y > 49, 25; x − y > 65, 66 (75-77) | `uscita_estrapola*.txt` | giusti |
| 13,6% (77) | `uscita_estrapola.txt` (16/118) | giusto |
| "13,5 delle 99" (77) | nessun programma | **sbagliato, è 13,4**: rilievo 2 |
| "chi ha una fonte pubblica è di solito più grande" (78) | nessun dato nel repo | rilievo 3 |
| 34 delle 36, Quadric 2, EdgeCortix 2 (89-90) | `dati/prove.csv` (rifatto) | giusto |
| Giro 2: 0/0/2/3, 0/0/2/6, 0/0/1/4 (113) | `gstack/03-…`, `gstack/04-…`, `gstack/revisore-esterno.md` | uguali |
| Elenco dei rilievi del giro 2 corretti (123-128) | i tre rapporti del giro 2 | tutti i rilievi dei tre rapporti sono nell'elenco e corretti nei file |

## Rilievi

### 1. MEDIO (skill: INFORMATIONAL, 9/10): `MERCATO.md` §10-bis dice "al massimo 36 non nominano un emulatore", ma sono 37

`MERCATO.md:416-417`: "numeri nuovi (fuori dalla Cina, al massimo 36 aziende C1 non nominano un emulatore)". Il 36 di
`RICONTROLLO.md:88` conta le C1 che non nominano **né un emulatore né prototipi FPGA**. Le C1 fuori dalla Cina che non
nominano un emulatore sono **37**: awk su `dati/gruppi-per-azienda.csv` (`$3=="fuori" && $11=="C1" && $9!="1"`) dà 37,
di cui 36 senza FPGA e 1 con FPGA, Olix. Rifatto dai dati grezzi: `dati/prove.csv` per Olix ha `emulatore;0` e `fpga;1`
(annuncio olix.com). Quindi "al massimo 36" è falso: il numero misurato di chi non nomina un emulatore è 37, e il "massimo"
vale per "senza emulatore", non per "non nomina". La frase è nata dalla correzione proposta al giro 2
(`gstack/03-plan-ceo-review-giro2.md:126`, che diceva già "36 ... che non nominano un emulatore"). Nessun gruppo
cambia e la conclusione non cambia; ma è il documento principale per Mirco.
Correzione: "numeri nuovi (fuori dalla Cina, 36 aziende C1 non nominano né un emulatore né prototipi FPGA: è un
massimo, alcune ne usano uno senza scriverlo)".

### 2. BASSO (skill: INFORMATIONAL, 9/10): "sarebbero 13,5 delle 99" è 13,4

`RICONTROLLO.md:77`. Il 13,6% applicato alle 99 D1 dà 99 × 16 / 118 = **13,42** (Python e awk). Lo dice anche
l'uscita salvata: A+B passa da 16 a 29,4 (`uscita_estrapola.txt` riga 2), cioè 13,4 D1 in più. Il 13,5 viene da
99 × 0,136 = 13,46, con il tasso già arrotondato. Nessuna conclusione cambia (la soglia è 25), ma il numero non esce
da nessun programma e non torna con l'uscita.
Correzione: "sarebbero 13,4 delle 99", o stamparlo da `estrapola.py`/`.awk`.

### 3. BASSO (skill: INFORMATIONAL, 7/10): "chi ha una fonte pubblica è di solito più grande" senza etichetta

`RICONTROLLO.md:78`, dentro il punto marcato "MISURATO sui dati di oggi". Nel repo non c'è nessun dato sulla grandezza
delle aziende (le colonne di `dati/aziende-tutte.csv` e `dati/censimento-nuovo.csv` sono nome, paese, Cina, segmento,
IA, fonte); `estrapola.py:4` la stessa frase la segna STIMATO. `CLAUDE.md` chiede di scrivere quando una cosa non è
verificata. La frase è prudente ("possono essere diversi") e non cambia nulla.
Correzione: "(STIMATO, non verificato: chi ha una fonte pubblica è forse più grande)".

### 4. BASSO (skill: INFORMATIONAL, 7/10): "le 4 pagine che potevano cambiare un gruppo" sono 3

`RICONTROLLO.md:54-56`: "Ho letto le 4 pagine che potevano cambiare un gruppo o la riga di A (Velaura e Celero ...;
Morse Micro, in A) e GreenWave (che ha anche VCS, quindi non cambiava gruppo)". La frase stessa, e i dati (GreenWave
Radios sim_comm 1), dicono che GreenWave non poteva cambiare gruppo: le pagine che potevano erano 3, le pagine lette 4.
Il rilievo 8 del giro 2 è corretto nei fatti, non nel numero della frase.
Correzione: "Ho letto 4 pagine: le 3 che potevano cambiare un gruppo o la riga di A (...) e GreenWave (...)".

### 5. BASSO (skill: INFORMATIONAL, 7/10): il 70 = 63 + 7 ha un programma ma non un secondo modo

`RICONTROLLO.md:65-66` ("MISURATO, `ricontrollo/conta_d1_github.py`"). `CLAUDE.md`, "Calcoli e mercato": ogni calcolo
"rifatto in un secondo modo indipendente". Per questo conto c'è solo il programma Python (`grep` nei `.py`/`.awk` di
`ricontrollo/` e `calcoli/`: nessun altro legge `github-codice*.csv` per le D1). Il numero è giusto: il mio awk
indipendente (punto 3 sopra) dà 70 e 7, stesse aziende.
Correzione: salvare la riga awk come commento in fondo a `conta_d1_github.py`, come in `intervalli.py`.

## Note senza rilievo (casi che oggi non succedono)

- `estrapola.py:21-22` usa `next(...)`: se la soglia non si raggiungesse con 99 D1, il programma si fermerebbe con
  `StopIteration`, mentre `estrapola.awk:17-18` stamperebbe "il minimo è x = 100". I due modi si separerebbero solo lì;
  con i dati di oggi (25 e 66) non succede.
- `conta_d1_github.py:12` conta un `risultati` vuoto (ricerca fallita) come "nessun risultato". Oggi nessuna riga è
  vuota (controllato) e `github-controllo.md` dice "nessuna fallita".
- `conta_d1_github.py` non legge `github-controllo.md`: "scartati a mano" vale perché una D1 per definizione non ha un
  "sì" in `github-esito.csv`. Controllato a parte: tutte e 7 sono "no" nella tabella.
- `MERCATO.md` §10-bis dice "i gruppi in tre modi" e non nomina i 7 numeri del costo, che hanno anche loro tre modi:
  dice meno di quello che c'è, non di più.

## Esito

```
Pre-Landing Review: 5 issues (skill: 0 critical, 5 informational)
Gate edits: none: nessun test, CI o soglia di controllo nel diff
Codex: disabled (vincolo del chiamante) — copertura esterna mancante
EDGE-CASE AUDIT (inline): nessun rilievo bloccante (note sopra)
```

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 1 / B 4**.
Le correzioni del giro 2 sono giuste: soglie (25 e 66) provate su tutte le coppie in due modi, intervallo, conteggio
GitHub (70 e 7 rifatti in awk), CSV tutti con lo stesso numero di campi, tutte le uscite rifatte uguali. Il medio è nella
frase nuova di `MERCATO.md` §10-bis (37 C1 non nominano un emulatore, non "al massimo 36"); i bassi sono un 13,5 che è
13,4, un'affermazione senza etichetta, un "4" che è "3" e un secondo modo non salvato. Nessuno tocca i gruppi o la
conclusione.
