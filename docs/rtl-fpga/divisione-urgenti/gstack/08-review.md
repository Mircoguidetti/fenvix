# Revisione gstack `review` dei risultati, giro 4 (23/12/2026)

**Esito: PULITO.** 0 critici / 0 alti / 0 medi / **3 bassi**. I numeri e l'esito della regola ("non vale") tornano. I rilievi dei giri 07, 07b e 07c sono corretti davvero.

Full review con `--all-specialists`, specialisti fatti in fila da un revisore solo: senza agenti, telemetria, rete o domande. Nessuna correzione applicata. Il revisore esterno è a parte. Script e uscite in `/tmp/rg8`.
Sotto, R = `RISULTATI.md`, T = `tutto.sh`.

## Rilievi
**B1 (BASSO). R r. 94 fa pensare che lo scambio vero superi X in un caso solo. Succede in 15 prove su 24.**
- Testo: "In a0, seme 2, lento, lo scambio vero è più lungo di X = 2.717".
- Prova: nei `risultati/rc-*/*-rtl.txt`, "scambio più lungo" supera X in 15 casi su 24 (4 lenti, 11 veloci). Il più grande: a0, seme 1, veloce, 2.128 contro 1.746 (+382). Nelle divisioni di confronto 8 su 13.
  Il periodo si allunga in uno solo: negli altri i lotti lunghi avevano margine. Nessun numero cambia.
- Correzione: "lo scambio vero supera X in 15 prove su 24, ma allunga il periodo solo in a0, seme 2, lento: ...".

**B2 (BASSO). Il limite con X = 2.770 è salvato ma R non lo dice.** (R r. 68-69 e 96)
- R dà per a0 il limite 4.257 e "resta al più il 4,1 %", cioè contro 4.441. Con l'X che regge sull'RTL i numeri sono 4.310 e 4.418: resta il 2,4 %.
- Prova: `limite.py` rifatto su `rc-a0`, seme 2: 4.257 con X = 2.717 e 4.310 con X = 2.770, uguale a `x-a0/limite-s2-X2770.txt`. 1 − 4.310 / 4.418 = 2,4 %. "4.310" in R non c'è. Il file non è nemmeno nell'elenco di R r. 96 né in testa a T (r. 5).
- Correzione: in R §4 "con X = 2.770 il limite è 4.310: resta il 2,4 %"; in T r. 5 "limite.py su oggi-a2 e con X = 2.770".

**B3 (BASSO). `prova_x.sh` e T vogliono percorsi assoluti e non lo dicono.** (`prova_x.sh` r. 10, `ln -sf "$p" "$U/"`; T r. 11, `cd "$QUI"`)
- Prova: `prova_x.sh` vero (con `insieme.py` e l'RTL finti) e cartelle relative, come nell'esempio della r. 4: collegamenti rotti, `FileNotFoundError: 'lav/x-rel/fpga1.pkl'`, uscita 1. Coi percorsi assoluti: uscita 0, controllo uguale a quello salvato.
  T con percorsi relativi: `FileNotFoundError: 'r.fnx'`, uscita 1. Si fermano, non danno numeri sbagliati; ma `prova_x.sh` si ferma dopo circa 3 minuti di calendario.
- Correzione: "percorsi assoluti" nelle due righe d'uso, oppure `D=$(readlink -f "$1")`.

## Punti
**Corretti, controllati qui:**

| Rilievo | Esito |
| --- | --- |
| 07c M1, X alzato | giusto. Su X = 2.770 rifatti RTL (4.418,0; scambio più lungo 2.771) e `controlla.py` (OK, file uguale). X = 2.740 → 4.465,2 e X = 2.800 → 4.501,0: letti nei file. −5,0 % e media −3,6 %: giusti. "Peggio" è sparito |
| 07c B1 e 07b 1, limite col suo X | giusto: 4.228 è in `oggi-a2/limite-s1.txt`; resta vero che in a0 e a1 il limite di oggi è più basso anche a parità di X (circa 4.224 e 4.225, contati aggiungendo 51) |
| 07c B2, elenco in testa a T | giusto, salvo B2 qui sopra |
| 07c B3, `limite.py` non su ogni caso | giusto: scritto in §4, e `rc-a1/limite-s2.txt` ora c'è |
| 07c B4, lista dei rimedi | giusto: §3 lo dice e dichiara che quel file non è stato toccato |
| 07c B5, ripartenza della prima strada | giusto: con un `n1.log` a metà la rifà, con quello intero la salta |
| 07 B1, `fuori_limiti` | giusto: prosegue sui 2 file veri fuori limite, si ferma con errori o ritardi messi apposta |
| 07b 2, X = 2.800 salvato | giusto: periodo, controllo e RTL in `x-a0/` |

**Confermati:**
- `confronto.txt` e `conto.txt` rifatti: uguali, anche con `x-a0/` nella cartella. Le percentuali di testa, §1, §3 e §4 ricontate a parte: tornano.
- Regola: contro oggi −3,5 / −0,8 / −2,4 % e −5,7 / +2,1 / −1,1 %; contro la cieca −3,2 / −6,9 / −1,6 % e −1,7 / +1,1 / −7,5 %. I primi tre esiti cadono: "non vale".
- 88 controlli, 2 fuori limite; 24 + 13 prove RTL, una sola diversa dal calendario; casi peggiori 235 / 1.120 / 250 / 3.331 / 49; parole 20.165 e 20.607, al più 2.666 e 2.787 in arrivo; 15 corse.
- `PIANO.md`, `quota-scambio` e core v4 non sono cambiati dal commit del piano; core uguale a `5ce5786d`, compilatore a `924dc4a9`.

**Aperti:** B1, B2, B3.

## Piano contro fatto
Fatte: §3.1, §3.3, §3.4, §3.5, §3.6 (ora X è alzato), §4, §5. Cambiate e dichiarate: §3.2 (prima strada fermata, piano B), cieca su a1 e a2, `limite.py` e RTL non su ogni caso (§3.7). Il rimedio tolto dalla lista: dichiarato in R, il file di `quota-scambio` è fuori da questo lavoro. Niente fuori dal piano.

## Liste
| Lista | Esito |
| --- | --- |
| Controlli generali | valori seguiti in ogni lettore, condizioni allargate, ordine, comandi di shell: niente. SQL, HTML, LLM, async, interfaccia, CI: non si applicano |
| Controlli allentati | `gstack-gate-diff`: 1 elencato, 1 letto (`noqa: E402` in `prove.py`), non è un rilievo. Parole vietate: nessuna lista. `gstack-approval-classes` non ha letto la base: non controllato |
| Prove, affidabilità, casi limite, prove dal vivo | B3; `prova_x.sh` si ferma se un passo fallisce |
| Trasversale (testo, piano e dati) | B1, B2 |
| Manutenzione, semplificazione, codice in comune, prestazioni | niente |
| Sicurezza, mirata | nessun segreto nei file; 0 € |
| Contratto API, migrazione dati, stati, grafica, commenti dei bot | non si applicano |

## Non letto o non fatto
- **Skill:** letti `SKILL.md`, `full-workflow.md`, `plan-completion.md`, casi limite, controlli generali, tutte le liste degli specialisti e i riferimenti. Non letti i `.tmpl` e le parti di `qa` per browser, rapporto e correzioni. Non lanciati: agenti, Codex, diario, lezioni passate, `slop:diff`.
- **Codice usato da fuori:** non letti `scambio.py`, `rete.py`, `verifica.py`, `ridividi.py`, `lista.cpp`, `otto.py`, il core v4.
- **Non rifatti:** divisioni, compilazioni, calendari (nemmeno i tre di `x-a0`: superano i 2 minuti a comando), `prove.py`, gli 88 controlli, le altre prove RTL (comprese X = 2.740 e 2.800), T da capo.
