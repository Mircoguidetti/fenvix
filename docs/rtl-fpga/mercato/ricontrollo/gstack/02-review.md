# Revisione gstack `review` (modalità full, tutti gli specialisti) del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`,
non modificata). Letti per intero: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`,
`references/secondary-flows.md`, `references/specialist-dispatch.md`, `sections/preamble.md`, `full-workflow.md`,
`review-army.md`, `edge-case-audit.md`, `plan-completion.md`, `shared-code-reuse.md` e tutti i file in `specialists/`.

Bersaglio: commit `6835746` (ramo `claude/agenti`) più il `git diff` non committato di `docs/rtl-fpga/mercato/MERCATO.md`:
`lab/rtl-fpga/mercato/ricontrollo/` (`terzo_modo.py`, `campione.py`, `estrapola.py`, `estrapola.awk`,
`c1_emulatore.awk`, `fonti-verificate.csv`, 6 file di uscita) e `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md`.

Vincoli rispettati: nessun file del repo cambiato tranne questo rapporto; non lanciati telemetria, `gstack-skill-start`,
`gstack-*-log`, Codex, `git commit/push/fetch`. Per questo non ho lanciato neanche gli altri programmi gstack
(`gstack-gate-diff`, `gstack-review-precision`, `gstack-learnings-search`): i loro passi li ho fatti a mano, scritto sotto. Rete usata solo per due letture: `git ls-remote` di Verilator e la pagina di Microchip (rilievo 2).
Tutte le prove le ho fatte su copie in `/tmp/rev02/` (fuori dal repo).

## Scelte della skill (deciso da Claude, da rivedere)

- Domanda della skill sui "learnings" fra progetti: non posta, nessun programma lanciato (vincoli).
- Fix-First: solo rapporto, nessuna correzione (il compito dice di non modificare file).
- Codex / voce esterna: `CODEX_MODE: disabled` per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Gate edits: `none`: il diff non tocca test, CI, soglie o configurazioni (controllato con `git show --stat 6835746`).
- Scala di gravità: la skill ha solo CRITICAL/INFORMATIONAL. Qui CRITICO/ALTO = cambia un gruppo, un numero che regge la
  conclusione o la conclusione; MEDIO = numero o affermazione sbagliata o non provata nel documento, senza effetto sui
  gruppi; BASSO = tracciabilità o riproducibilità. Per ogni rilievo scrivo anche l'etichetta della skill.

PR type: mixed (programmi Python e awk, dati CSV, documenti Markdown).

## Specialisti eseguiti (in sequenza, da me)

| Specialista | Pertinente | Esito |
|---|---|---|
| testing | sì | rilievo 1 (il controllo delle citazioni non ha un caso con `;` nel campo) |
| maintainability | sì | rilievi 3 (alias morto) e 8 (ordine dell'uscita awk) |
| security | sì (letto e scritto solo file locali, niente rete né comandi) | NO FINDINGS |
| performance | sì (programmi piccoli, 280 aziende) | NO FINDINGS |
| simplification | sì | NO FINDINGS |
| reliability / edge-case audit (inline, "defensive-security and chaos engineer") | sì | rilievi 1, 2 |
| cross-cutting | sì (diff > 200 righe) | causa comune del rilievo 1 nei file di dati del 18/12 |
| data-migration, api-contract, design, state-machines | no: niente migrazioni, API, interfaccia o macchine a stati | non applicabile |

## Cosa ho verificato e regge (con i comandi)

1. **Tutte le uscite salvate si rifanno uguali** (da `lab/rtl-fpga/mercato`, `python3 -I`):
   `terzo_modo.py`, `terzo_modo.py --senza-sponsor`, `campione.py`, `estrapola.py`, `estrapola.awk`: `cmp` uguale ai
   file `ricontrollo/uscita_*.txt`. `c1_emulatore.awk`: stessi numeri (36, 45, 1), ordine diverso (rilievo 8).
   `campione.py` è riproducibile (seme fisso, lista ordinata prima del `sample`; rifatto con Python 3.13.18).
2. **`terzo_modo.py` è davvero indipendente da `prove.py` / `prove.csv`.** Apre solo `aziende-tutte.csv`, i tre file
   nuovi e `emulatore-*.csv` (righe 18, 48, 75). Prova per mutazione su una copia: tolto `'si'`, `'desiderabile'`,
   `'preferito'` dalla regola UVM di `prove.py` e rifatto `prove.csv`, `gruppi.py` dà C1 58 / C2 30 fuori dalla Cina,
   mentre `terzo_modo.py` resta a C1 81 / C2 15. Quindi un errore in `prove.py` si vede, come dice `RICONTROLLO.md` §1.
3. **Stesso risultato per ogni azienda, non solo nei totali**: i valori dei 6 strumenti e il gruppo di tutte le 280
   aziende di `terzo_modo.py` (dump su copia) sono identici a `dati/gruppi-per-azienda.csv` (`diff` vuoto).
4. **Gli 11 comandi di `MERCATO.md` §9** rifatti su una copia in `/tmp/rev02/w`: `diff -r` di `dati/` e `calcoli/`
   vuoto. Confermato.
5. **Estrapolazione** (`estrapola.py` = `estrapola.awk`): 16 + 99·16/118 = 29,4; 81 + 99·81/118 = 149,0;
   4 + 99·4/118 = 7,4; 36 + 99·36/118 = 66,2; rapporti 5,06 e 9,00. Colonne dell'awk giuste (`$3` zona, `$9` emulatore,
   `$10` fpga, `$11` gruppo). Corrisponde a quello che dice `RICONTROLLO.md` §4.
6. **Senza sponsor** A 6, B 11, C1 83, C2 18: uguale a `calcoli/uscita_gruppi_senza_sponsor.txt`.
7. **"70 delle 156 D1 cercate su GitHub"**: rifatto da me (D1 presenti in `github-org.csv` + `github-org-2.csv` e in
   `github-codice*.csv`): 70 (44 fuori dalla Cina). Giusto, ma senza programma salvato (rilievo 7).
8. **Prova UVM**: i riassunti del rifacimento stanno solo in `/tmp/ric/uvmlog/` (fuori dal repo). Tolti i percorsi
   (`uvmprova` / `uvmprova2`) e i secondi, i 5 file sono uguali a `uvm/log/`; "Exiting due to 29 / 26 / 3 error(s)".
   Confermato, ma non salvato (rilievo 7).
9. **Casi limite di `terzo_modo.py`**: nome non trovato → `sys.exit` (codice 1); classe sconosciuta → `sys.exit`;
   valori diversi da `0`/`1` (`n`) ignorati da `metti()` (nei file nuovi ci sono solo `0`, `1`, `n`); classe X saltata
   prima di cercare il nome (come in `prove.py`); `--senza-sponsor` filtra `contributors.html` su tutti e tre i file,
   ma oggi l'indirizzo compare solo nelle 5 righe sponsor di `strumenti-altre-fonti.csv` (`grep`), quindi stesso effetto
   di `tipo_fonte == 'sponsor'` in `gruppi.py`.

## Rilievi

### 1. MEDIO (skill: CRITICAL, confidenza 9/10): 3 dei 13 "1 senza la parola" sono falsi

`lab/rtl-fpga/mercato/ricontrollo/terzo_modo.py:81` cerca la parola solo in `r['citazione']`. In 9 righe dei file
(8 di `github-esito.csv`, 1 di `strumenti-annunci-nuovi.csv`) la citazione contiene un `;` senza virgolette, quindi
`csv.DictReader` mette il resto della citazione nella chiave `None`, che il controllo non legge. Per Intel (cocotb) e
Beijing Institute of Open Source Chip (cocotb e UVM) la parola sta proprio nella parte persa:

```
github-esito.csv Intel (Gaudi/Habana) | cit: tool/gh_actions/install_verilator.sh (ROHD, ...) | extra: [' intel/rohd-cosim per cocotb', ...]
github-esito.csv Beijing Institute of Open Source Chip | ... | extra: [' ChiselAIA/test/axi/main.py (cocotb)', ' Penglai-SagittaVerificationPlatform (UVM)']
```

Rifatto il controllo su una copia unendo `citazione` e `r[None]`: **10, non 13** (spariscono Intel cocotb, BIOSC
cocotb, BIOSC uvm). Quindi `RICONTROLLO.md` riga 43 ("I 13 \"1\"") e R2 (riga 82, "13 citazioni") sono sbagliati;
nessun gruppo cambia. La causa prima sta nei file di dati del 18/12 (`;` dentro l'ultimo campo); `prove.py` non legge
`citazione`, quindi i gruppi non ne risentono.
Correzione proposta: nel controllo usare `';'.join([r['citazione']] + (r.get(None) or []))` e scrivere 10.

### 2. BASSO (skill: INFORMATIONAL, 7/10): "almeno 35 prototipi FPGA" giusto, ma la prova non è nel repo

Diff di `docs/rtl-fpga/mercato/MERCATO.md` (§2) e `RICONTROLLO.md` R1 (riga 81): "i prototipi FPGA fuori dalla Cina
sono quindi almeno 35, non 34". Fra i 34 c'è Microchip Technology (colonna fpga = 1 in `gruppi-per-azienda.csv`), il cui
1 viene da `strumenti-annunci-nuovi.csv` con la citazione "emulation and hardware prototyping teams", senza la parola
FPGA; `terzo_modo.py` stesso lo segnala, e `fonti-verificate.csv` riga 28 rilegge solo UVM. Quindi, con le prove nel
repo, "almeno 35" non era dimostrato.
**Verificato da me il 19/12** (pagina `https://builtin.com/job/technical-staff-engineer-verification/8266726`, letta con
WebFetch; `curl` è bloccato dal proxy con 403): l'annuncio è della "FPGA Business Unit of Microchip" e dice
"Experience with FPGA-based acceleration platforms and simulation/emulation flows". Il 1 regge, quindi **35 è giusto**.
Resta da sistemare: la frase di `RICONTROLLO.md` righe 45-46 ("gli altri 9 ... hanno anche VCS, Xcelium o Questa, o
sono di GitHub") non vale per Microchip (sim_comm 0, non GitHub), e la conferma non è in `fonti-verificate.csv`.
Correzione proposta: aggiungere la riga di Microchip (fpga) a `fonti-verificate.csv` e correggere la frase.

### 3. MEDIO (skill: INFORMATIONAL, confidenza 8/10): la tabella dei nomi non è indipendente da `prove.py`

L'intestazione di `terzo_modo.py` (righe 3-4) dice "Scritto da zero senza leggere il codice di prove.py". Ma
`ALTRI` (righe 25-27) ha le stesse 10 voci, nello stesso ordine, di `ALIAS` in `calcoli/prove.py:23-26`, più `sapeon`.
La tabella non è scritta in nessun documento (`grep -rn metamtiainfra` trova solo i due programmi e una citazione di 2
voci in `docs/rtl-fpga/mercato/gstack/01-plan-ceo-review.md`). In più la voce `'biren'` in `terzo_modo.py` non serve mai:
l'unica riga Biren è di classe X, che `terzo_modo.py` salta prima di `trova()`; tolta `'biren'` da una copia, le due
uscite restano identiche (`cmp`). Quindi la tabella viene da `prove.py`, non dal bisogno del programma nuovo.
Effetto: per l'abbinamento dei nomi i tre modi non sono indipendenti (un alias sbagliato passerebbe in tutti e tre).
Oggi le 11 voci puntano all'azienda giusta (controllate una per una: es. `awsannapurna` → Amazon AWS
(Trainium/Inferentia)), quindi nessun numero cambia.
Correzione proposta: togliere "senza leggere il codice di prove.py" o dire che la tabella degli alias è presa da lì.

### 4. BASSO (skill: INFORMATIONAL, 9/10): "16 file su GitHub" sono 15

`RICONTROLLO.md` riga 37: "i 16 file su GitHub esistono e nominano Verilator". `github-esito.csv` ha 16 righe, ma solo
15 con verilator = 1 (la riga di Morse Micro è solo cocotb); `fonti-verificate.csv` ha 15 righe da
raw.githubusercontent.com (righe 7-21). Tutte le 19 aziende A e B hanno comunque almeno una prova riletta.

### 5. BASSO (skill: INFORMATIONAL, 8/10): conto del costo "a mano" non salvato e un file citato sbagliato

`RICONTROLLO.md` riga 25: "rifatto a mano ... tutti uguali a `uscita_costo.txt`". 46,84, 5,55, 1,58, 2,43, 5,22 e 11,46
sono in `calcoli/uscita_costo.txt`, ma 2,203 no: sta in `calcoli/uscita_piccoli.txt` riga 8. Il conto "a mano" non ha
un programma né un'uscita salvata (`CLAUDE.md`: "fatto da un programma salvato"), quindi il terzo modo del costo non è
rifacibile da chi legge.

### 6. BASSO (skill: INFORMATIONAL, 7/10): il campione D1 non è registrato

`RICONTROLLO.md` §4 (righe 54-57): 15 aziende D1, "16 ricerche web", 1 trovata, Cadence venditore, 13 senza annuncio
leggibile. In `fonti-verificate.csv` c'è solo Neuchips (riga 35): per le altre 14 non sono scritte né le ricerche né le
pagine provate. Questi numeri non escono da una fonte che chi legge può rifare. Effetto piccolo: il documento stesso dice
che il campione non basta a concludere.

### 7. BASSO (skill: INFORMATIONAL, 7/10): prove del ricontrollo fuori dal repo

Non sono nel repo: i riassunti della prova UVM rifatta (solo in `/tmp/ric/uvmlog/`, che si perde a fine sessione; li ho
confrontati io: uguali, vedi sopra), il tempo "92 s" (`/tmp/ric/esegui.out` è vuoto: non verificabile), le uscite degli
11 comandi rifatti (li ho rifatti io: uguali), il conto "70 su 156" (rifatto da me: giusto). La versione "Verilator 5.054
è l'ultima" invece l'ho verificata (`git ls-remote --tags`: ultimo tag `v5.054`).
Correzione proposta: salvare in `lab/rtl-fpga/mercato/ricontrollo/` i 5 riassunti UVM e un programma per il 70.

### 8. BASSO (skill: INFORMATIONAL, 9/10): il comando scritto non rifà `uscita_c1_emulatore.txt`

`ricontrollo/c1_emulatore.awk:4` stampa con `for (k in n)`, ordine non fissato. Il comando dell'intestazione (riga 2) dà
`fuori senza...;36`, `fuori con...;45`, `Cina senza...;1` (mawk 1.3.4); il file salvato è in ordine alfabetico, quindi
`cmp` fallisce. Numeri uguali. Correzione: `| sort` nel comando scritto, o ordinare nell'awk.

## Note senza rilievo (differenze provate ma senza effetto oggi)

- `calcoli/prove.py:63-64` mette verilator 1 se `simulatori_nominati` contiene "verilator": regola non scritta
  nell'intestazione e non presente in `terzo_modo.py`. Oggi non scatta (le due righe, Fractile e Tenstorrent, hanno
  già verilator 1), quindi il terzo modo non la mette alla prova.
- Sapeon: `prove.py` la scarta, `terzo_modo.py` la unisce a Rebellions. La riga è di classe X: nessun effetto.
- `terzo_modo.py` legge ogni file che comincia con `emulatore-` (oggi i 3 giusti) e non controlla i nomi delle righe X.
- `--per-azienda` senza nome di file dà un errore Python (IndexError), non un messaggio.
- `estrapola.awk` rifà l'aritmetica di `estrapola.py` ma dallo stesso file d'ingresso (`gruppi-per-azienda.csv`), che
  però coincide azienda per azienda con quello di `terzo_modo.py` (punto 3 sopra).

## Esito

```
Pre-Landing Review: 8 issues (skill: 1 critical, 7 informational)
Gate edits: none: nessun test, CI o soglia nel diff
Codex: disabled (vincolo del chiamante) — copertura esterna mancante
```

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 2 / B 6**.
Le conclusioni di `RICONTROLLO.md` (gruppi A 7, B 12, C1 82, C2 17, D1 156, D2 6; 36 C1 senza emulatore fuori dalla
Cina; estrapolazione 5-9 volte) reggono: i rilievi toccano numeri di contorno (13 → 10, 16 → 15; "almeno 35" giusto ma provato solo ora), la
frase sull'indipendenza della tabella dei nomi e la tracciabilità.
