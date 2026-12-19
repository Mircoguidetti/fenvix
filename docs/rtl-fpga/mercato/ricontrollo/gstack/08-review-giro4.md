# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 4, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`, non
modificata). Letti: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
`references/specialist-dispatch.md`, `sections/preamble.md`, `sections/full-workflow.md`, `sections/review-army.md`,
`sections/edge-case-audit.md`, `sections/plan-completion.md`, `sections/shared-code-reuse.md` e i 12 file in
`specialists/`.

Bersaglio: i file nuovi del giro 3 in `lab/rtl-fpga/mercato/ricontrollo/` (`git diff 54a2e4d ffc61c0`):
`c1_dettagli.py`, `c1_dettagli.awk`, `conta_d1_github.awk`, `uscita_c1_dettagli.txt`, `uscita_c1_dettagli_awk.txt`,
`uscita_conta_d1_github_awk.txt` (49 righe), confrontati con le uscite salvate e con i numeri di `RICONTROLLO.md` e
`MERCATO.md` §10-bis. HEAD = `ffc61c0`, albero pulito.

Vincoli rispettati: cambiato solo questo file. Non lanciati telemetria, `gstack-skill-start`, `gstack-*-log`, Codex,
`git commit/push/fetch`, né gli altri programmi gstack (`gstack-gate-diff`, `gstack-review-precision`,
`gstack-diff-scope`): i loro passi li ho fatti a mano. Niente rete. Uscite di prova in `/tmp/g4/`.

## Scelte della skill (deciso da Claude, da rivedere)

- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: `CODEX_MODE: disabled` per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Specialisti: tutti forzati (`--all-specialists`, richiesto dal chiamante, anche se il diff è sotto le 50 righe). Questa
  istanza non ha lo strumento per lanciare sotto-agenti: li ho eseguiti io, uno dopo l'altro.
- Piano (Step 1.5): nessun piano legato al ramo; intento preso dai rapporti del giro 3 e dal messaggio del commit.
- Gate edits: `none`: il diff non tocca test, CI o soglie di controllo.
- Gravità come ai giri 1-3: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione; MEDIO =
  numero o affermazione sbagliata, senza effetto sui gruppi; BASSO = tracciabilità, riproducibilità o parole.

PR type: mixed (Python, awk, testo).

## Comandi lanciati (da `lab/rtl-fpga/mercato`, Python 3.13.18, mawk 1.3.4)

| Comando | Uscita | Confronto |
|---|---|---|
| `python3 -I ricontrollo/c1_dettagli.py` | 0 | `diff` con `uscita_c1_dettagli.txt`: uguale |
| `awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv` | 0 | `diff` con `uscita_c1_dettagli_awk.txt`: uguale; uguale anche con `LC_ALL` C, en_US.UTF-8, it_IT.UTF-8 |
| `awk -F';' -f ricontrollo/conta_d1_github.awk dati/gruppi-per-azienda.csv dati/github-org.csv dati/github-org-2.csv dati/github-codice.csv dati/github-codice-2.csv` | 0 | `diff` con `uscita_conta_d1_github_awk.txt`: uguale (stessi 3 `LC_ALL`) |
| `python3 -I ricontrollo/conta_d1_github.py` | 0 | `diff` con `uscita_conta_d1_github.txt`: uguale |

Controlli sugli ingressi: nessuna virgoletta in nessuno dei 6 CSV letti; tutte le righe hanno lo stesso numero di campi
(`gruppi-per-azienda.csv` 281 × 11, `prove.csv` 771 × 6, `github-org*.csv` 2, `github-codice*.csv` 5): `awk -F';'` legge le
colonne giuste. Numeri delle colonne usate nell'awk controllati sull'intestazione ($3 zona, $8 sim_comm, $9 emulatore,
$10 fpga, $11 gruppo; $5 fonte; $4 risultati).

## Numeri del documento contro le uscite

| Numero (riga di `RICONTROLLO.md`) | Uscita | Esito |
|---|---|---|
| 70 = 63 + 7 (71-73) | `uscita_conta_d1_github*.txt`: 70 e 7 | giusto, due modi |
| 36 senza emulatore né FPGA, 45 sì (96-97) | `uscita_c1_dettagli*.txt`: 36 (81 − 36 = 45) | giusto |
| 37 senza emulatore, FPGA ammessa; Olix (97-98) | riga 3: 37; Olix emulatore 0, fpga 1 | giusto |
| 34 delle 36 con una fonte; Quadric, EdgeCortix (99-100) | riga 2: 34; "EdgeCortix, Quadric" | giusto |
| 7 con VCS/Xcelium/Questa, 29 solo UVM (103-104) | riga 1: 7 e 29 | giusto |
| `MERCATO.md` §10-bis: 36 | come sopra | giusto |

Terzo controllo, scritto a parte: fonti divise su `|` (non solo `" | "`) e ripulite, 36 aziende, nessuna senza fonte,
34 con una, 2 con due (gli stessi indirizzi). I 7 con `sim_comm` 1: DeepX, EdgeCortix, Delos Data, SiPearl, Niobium,
Renesas, Novatek.

## Specialisti eseguiti

| Specialista | Esito |
|---|---|
| testing (+ testing-reliability) | NO FINDINGS: ogni numero nuovo ha due programmi indipendenti e le uscite si rifanno uguali |
| reliability | rilievo 1; note sotto |
| maintainability | NO FINDINGS (intestazioni giuste, comando d'uso scritto in ogni file) |
| security | NO FINDINGS (legge solo file locali; niente rete, comandi o segreti) |
| performance | NO FINDINGS (tre file piccoli, una lettura ciascuno) |
| simplification | NO FINDINGS: lean already, nothing to cut |
| cross-cutting (programmi contro documento) | NO FINDINGS sui numeri; le frasi sono in `07-plan-ceo-review-giro4.md` |
| targeted (money, gate, auth, secret) | NO FINDINGS: niente spese, controlli, accessi o segreti |
| data-migration, api-contract, design, state-machines | non applicabili: niente migrazioni, API, interfaccia, macchine a stati |
| edge-case audit inline ("defensive-security and chaos engineer") | note sotto, nessun rilievo bloccante |

## Rilievi

### 1. BASSO (skill: INFORMATIONAL, 6/10): `c1_dettagli.awk` stampa i nomi con "più fonti" nell'ordine del `for (a in ...)`

`lab/rtl-fpga/mercato/ricontrollo/c1_dettagli.awk:12`:
```
for (a in scelta) if (nf[a] == 1) una++; else piu = piu (piu ? ", " : "") a
```
L'ordine di `for (a in ...)` in awk non è fissato dalla norma POSIX (dipende dal programma awk). `c1_dettagli.py` invece
ordina (`sorted`). Con mawk l'ordine di giro sulle 36 non è alfabetico (ho stampato l'ordine: EdgeCortix è la 18ª,
Quadric la 24ª, dopo per esempio "Ethernovia, Renesas Electronics, Achronix"): che l'uscita awk dica "EdgeCortix,
Quadric", come Python, dipende da come mawk distribuisce i nomi, non dal programma. Con un altro awk (gawk, l'awk di macOS)
l'uscita salvata può non rifarsi uguale, anche se i numeri sono giusti. Non l'ho provato con un altro awk: su questa
macchina c'è solo mawk (`nawk` punta a mawk). È lo stesso tipo di rilievo del giro 1 su `c1_emulatore.awk`, corretto lì
con `| sort`.

Correzione: ordinare la lista nell'awk, oppure stampare un nome per riga e passare l'uscita per `sort`, e scriverlo nel
commento d'uso.

## Note senza rilievo (casi che oggi non succedono)

- Se una delle 36 non avesse nessuna fonte valida (solo "fondi:"), `c1_dettagli.py` si fermerebbe con `KeyError`
  (errore visibile), mentre `c1_dettagli.awk` la conterebbe in silenzio fra quelle "con più fonti" (`nf[a]` vuoto ≠ 1).
  Oggi nessuna delle 36 è senza fonte (controllato).
- Tutti e due gli awk contano i file con `FNR == 1 { f++; next }`: un file vuoto (0 righe) farebbe slittare i file
  successivi. Oggi nessun file è vuoto.
- `c1_dettagli.awk` non toglie gli spazi intorno agli indirizzi come fa Python (`strip()`); con i dati di oggi i separatori
  sono tutti `" | "` e i numeri escono uguali.
- `c1_dettagli.py` conta gli indirizzi, non il loro tipo; la frase "un solo annuncio di lavoro" l'ho controllata a mano:
  i 34 indirizzi sono annunci di lavoro (vedi `07-plan-ceo-review-giro4.md`, osservazioni).

## Esito

```
Pre-Landing Review: 1 issue (skill: 0 critical, 1 informational)
Gate edits: none: nessun test, CI o soglia di controllo nel diff
Codex: disabled (vincolo del chiamante) — copertura esterna mancante
EDGE-CASE AUDIT (inline): nessun rilievo bloccante (note sopra)
SPECIALIST REVIEW: 1 finding (0 critical, 1 informational) from 10 specialists eseguiti inline
PR Quality Score: 9.5/10
Simplification: lean already — nothing to cut.
```

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 0 / B 1**.
I tre programmi nuovi girano con uscita 0 e rifanno byte per byte le uscite salvate; i numeri (36, 45, 37, 34, 2, 7, 29,
70, 63, 7) sono quelli del documento e di `MERCATO.md` §10-bis, e un terzo conto scritto a parte dà gli stessi. Resta un
basso di riproducibilità: l'ordine dei nomi nell'uscita di `c1_dettagli.awk` dipende dal programma awk.
