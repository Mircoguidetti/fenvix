# plan-eng-review: la forma e il piano delle memorie oltre 64 KiB (25/12/2026)

gstack 1.114.1.0, commit c06a105, skill `plan-eng-review`, seguita a mano (script e Codex non installati). Oggetto: `../PIANO.md`. Codice letto: ramo comune 57d59a27 e l'albero di `lab/rtl-fpga/memory-images/build_tree.py`.

## Scope Challenge
- Ambito: quello dell'incarico (`../../lavori-lanciabili/CONTROLLO-25-12-memorie.md`, paragrafo 2), accettato com'è. Più di 8 file: li chiede la catena (compilatore, due modelli, UVM, core v4, host), non il disegno. Taglio in un punto solo, prima di `legalizza.py`, così `legalizza.py`, `bilancia.py`, `lut.py`, `dividi*.py`, `calendario.py`, `registri*.py`, `anticipa.py`, `derived.py`, `images.py` non cambiano.
- REALITY: premise-table pass (`legalizza.py` rifiuta oltre 32.768 parole; `in_fila.py` pure, su tutte le memorie insieme); already-done pass (nessuna cartella `big-memories`, nessun taglio in `git grep`); surface-check pass (chi legge `memorie`: due `modello_rif.py`, due `esporta.py`, `controlla4.py`, `verify_program.py`, `modello_v4.py`, `carica4.py`, `chip4.py`, `fast_run.py`, `program.c`); binding-decisions pass (incarico, `CLAUDE.md`, regole 1-6).

## 1. Architecture
```
 circuito ─ take_images ─ morti ─ catene ─ letture anticipate ─ divisione fra FPGA
                                                                      │  una memoria, un vertice
                                                              split_memories.split     <── si chiede (split=True)
                                                                      │  pezzi: memorie normali da ≤ 32.768 x 16
                                    legalizza ─ bilancia ─ LUT ─ divisione fra core ─ calendario ─ registri
                                                                      │
                                                              split_memories.join ─ attach(immagini) ─ check
                                                                      │  una memoria, lista di pezzi
                                    modelli / UVM / core v4 / host ───┘
```
Forme confrontate: `../PIANO.md` paragrafo 2, con i numeri di `shapes.py`.

Rilievi:
1. [ALTO, 9/10] Il taglio dentro `prepara`, sempre acceso, toglie la sicura a chi oggi si ferma: i pezzi hanno altri nomi e l'immagine si perde. Trovato dal revisore esterno, giro 1. Corretto: il taglio si chiede; `attach` e `check` si fermano sui pezzi sciolti.
2. [MEDIO, 9/10] `documento.da_sola` si affida ai nomi delle memorie del programma. Corretto: nomi presi prima del taglio.
3. [MEDIO, 8/10] Un programma C++ che include `motore.cpp` userebbe `core` e `base`. Corretto: quei campi spariscono, quindi non si compila finché non conosce i pezzi.
4. [BASSO, 8/10] `dividi_fpga` pesa le operazioni, non sa quanti core con memoria ci sono: con 2 FPGA può mettere due memorie grandi nella stessa e non starci. Si ferma con il messaggio di `dividi4`/`o8`; accettato, scritto nei risultati.

## 2. Code quality
Una funzione sola dice dove sta la parola q della voce i, per lingua (Python `split_memories`, C++ `motore.cpp`, C `program.c`). Bandierine guardate: elenchi tenuti a mano (chi chiama `prepara`: la prova 2c li trova con `git grep`), due strade per lo stesso lavoro (nessuna: le memorie piccole restano come oggi, e nel C++ sono una lista di un pezzo).

## 3. Tests
| Ramo | Prova |
| --- | --- |
| `split`: sotto soglia, sola larghezza, soli banchi, tutti e due; ultimo banco non pieno; bit di `alto` in più; indirizzo stretto | 2, 2b |
| `join`: pezzi mancanti, doppi, scambiati; forma stretta | 2c, 7 |
| `prepara` con e senza `split` | 2c, 6 |
| immagine nei pezzi, nei due modelli, nel v4, nell'host | 1, 3, 4, 7 |
| letture anticipate della memoria divisa | 1 (2 FPGA, obbligatoria), 4 |
| lettori di ieri | 3 |
| nessuna memoria grande | 6 |
Buchi trovati e chiusi: nessuna prova chiedeva una lettura anticipata vera sulla memoria grande (prova 1); `same.py` non passa da tre strade (prova 6).

## 4. Performance
Il costo è nel circuito: 40 messaggi e 15 scelte per una lettura da 131.072 × 76. Si misura (prova 5). `fine()` dei modelli C++ guarda ogni voce a ogni Vcycle: con 655.360 parole il modello rallenta, il chip no. Accettato.

## NOT in scope
Memorie più grandi di una FPGA; HBM; corsia con più FPGA; core in Verilog; `in_fila.py`; applicare le modifiche ai file veri.

## What already exists
`images.py`, `derived.py`, `program_images.py`, `build_tree.py`, le prove di `memory-images/proofs`: si riusano.

## Failure modes
| Guasto | Prova | Chi lo vede |
| --- | --- | --- |
| bit alto perso | 1, 2b, 7 | confronto |
| pezzo sbagliato nella lista | 7 | `controlla4` sui pezzi, confronto |
| immagine nel pezzo accanto | 1, 7 | confronto dal ciclo 0 |
| programma nuovo in un lettore di ieri | 3 | si ferma |
| pezzi non rimessi insieme | 2c | si ferma |
Nessun guasto senza prova.

## Corsie
In fila: 1 (regola) → 2 e 3 (compilatore e modelli) → 5, 4, 6 → prova 1 e misure.

## Completion summary
Scope: accepted as-is. Architettura 4 rilievi, codice 0, prove 2 buchi, velocità 0. Decisioni aperte: 0. Buchi critici: 0. Revisore esterno: `02-revisore-esterno.md`. Scelte ai punti di approvazione: deciso da Claude, da rivedere.

## GSTACK REVIEW REPORT
| Giro | Rilievi (critici / alti / medi / bassi) | Esito |
| --- | --- | --- |
| 1 | con il revisore esterno (`02-revisore-esterno.md`): 0 / 1 / 2 / 4 | corretti nel piano (uno basso accettato) |
| 2 | con il revisore esterno, pulito: 0 / 0 / 3 / 0 | corretti nel piano |
