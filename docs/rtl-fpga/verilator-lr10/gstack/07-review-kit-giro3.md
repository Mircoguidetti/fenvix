**Esito: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.**

# Giro 3 sul kit: `review` di gstack (24/12/2026)

**Skill:** `review` di gstack, tutto il contenuto ("full review"), con tutti gli specialisti (`--all-specialists`). La cartella ne contiene uno solo, `cross-cutting.md`: l'ho passato io, senza altri agenti.
**Non fatto, come da incarico:** registro gstack, telemetria, GitHub, correzioni. Il secondo modello è il revisore esterno, lanciato a parte.
**Oggetto:** `lab/rtl-fpga/verilator-lr10/` e `../PIANO.md`. `RISULTATI-KIT.md` escluso: è una bozza.

**In breve:** i quattro rilievi del giro 2 sono chiusi e le correzioni non hanno rotto niente. La regola nuova (`UNSTEADY`) fa quello che dice il piano, ma vede il disturbo in una direzione sola.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le prove del kit, due guasti messi apposta in una copia, la regola di scelta su file fatti da me e sulle corse vere del 3×3.
- **NON verificato:** niente è girato su AWS. Il caso `stopped` di `test_machine.sh` non è stato lanciato, come da incarico. La corsa lunga su lr10 era ancora accesa: il §6 punto 1 del piano resta aperto.

## I rilievi del giro 2
| Rilievo | Stato | Prova |
| --- | --- | --- |
| 1 (e revisore esterno): `MISSING` tagliata | **Chiuso** | Riga di 356 caratteri: dopo il taglio a 300 `the number is "at least"` c'è. Si perdono solo gli ultimi nomi dell'elenco |
| 2: "blocco" nel §3 punto 6 | **Chiuso** | Ora il testo dice quello che fa il codice |
| 3: `VERILATOR_NUMA_STRATEGY` senza prova | **Chiuso** | Tolta la variabile da una copia: il caso `good` ora fallisce |
| 4: "lasciar fare a Linux" nel §2 | **Chiuso** | Il piano dice che con 64 thread su 64 core "fissato" è proprio questo |

## Rilievi nuovi
| N | Voto | Dove | Che cosa e prova | Correzione |
| --- | --- | --- | --- | --- |
| 1 | MEDIO | `choose.py` (`report`), `choose.awk`, PIANO §3 punto 9 | **Se il disturbo cade solo sulle corse delle opzioni, il kit non lo dice.** `UNSTEADY` esce solo se le finali sono più lente. Prova: guida 10 kHz, opzioni a metà velocità (profilo-tutto 6,5 invece di 13). Il resoconto dà 10 kHz, 5,5× = 55, `MISSING\|nothing`, nessun avviso; il valore giusto era 71,5. Stesso silenzio con finali più veloci del 27% (11 contro 14). Con le corse vere del 3×3 e finali a 30,5 l'avviso sparisce, anche se `guide-gcc` va da 3,35 a 8,31 kHz nelle sue tre corse. L'errore è a nostro favore. Non è più grave perché le singole corse restano sulla console e perché non ho prove che un server così grande abbia questi disturbi | Avviso anche quando le finali sono più veloci di oltre il 5%, e quando le 3 corse di una configurazione sono molto distanti fra loro. Per il disturbo uguale su tutte le opzioni serve una corsa di controllo di "guida" dopo le opzioni |
| 2 | BASSO | PIANO §3 punto 10 | **Con più macchine il piano dimentica il punto 9.** Dice "il più alto dei loro numeri del punto 4". Esempio: una macchina fa 10,5 ma era 11,1 quando è stata scelta, l'altra fa 10,8. Il testo dà 10,8; il punto 9 da solo dava 11,1 | Scrivere "del punto 4 (o del punto 9)" |
| 3 | BASSO | `results/3x3-five-configurations.txt` | **Il resoconto salvato è della regola vecchia, senza dirlo.** Il file dice riferimento 21,5071 e 5,5× = 118,29. Le stesse corse, con il kit di oggi, danno `UNSTEADY`, 30,7249 e 168,99 | Rifare le righe finali con `bench.sh report`, o scriverlo in testa al file |
| 4 | BASSO | `test_bench.sh` | **Il modo dei thread nella corsa di prova non è controllato.** In una copia ho messo sempre "automatico" in `train`: `good` e `trial` passano lo stesso. Il codice vero è giusto | Far scrivere al modello finto il modo usato e controllarlo |

## Controlli senza rilievi
- **Prove del kit:** `test_choose.py 60`, `test_bench.sh` (17 casi), `test_fake_aws.py`, `test_machine.sh` (7 casi su 8): passano.
- **Regola nuova:** 250 file vicino alla soglia del 5%, 139 con `UNSTEADY`: i due programmi danno sempre la stessa risposta. L'awk provato è `mawk`.
- **Una sola funzione `placement`:** corse a tempo e corse di prova usano lo stesso comando.
- **Soldi e macchina accesa:** `cost.py` e `cost.awk` uguali. I file di `aws/` hanno date precedenti al rapporto del giro 2.
- **Conto delle corse:** 16 + 12 + 12 + 5 + 2 = 47 (49 su c8a), giusto.
- **Segreti:** ricerca di chiavi e token: niente.
- **Prove allentate** (`gate-integrity.md`): nessuna.

`Pre-Landing Review: 4 issues (0 critical, 4 informational)`. `Gate edits: none: sola lettura`.

PULITO
