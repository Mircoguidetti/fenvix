# plan-eng-review: la regola e il piano delle memorie riempite da file (24/12/2026)

gstack 1.114.1.0, commit a4051676e39b, skill `plan-eng-review`, seguita a mano (script e Codex non installati). Oggetto: `../PIANO.md`. Codice letto a c63cefc3, traduttore a 30076969.

## Scope Challenge
- Ambito: quello dell'incarico (`../../lavori-lanciabili/CONTROLLO-24-12-memorie.md`), accettato com'è. Più di 8 file: la complessità viene dalla catena, non dal disegno. Disposizione più piccola scelta: contenuto staccato all'ingresso del compilatore e riattaccato all'uscita, così `morti.py`, `catene_mux.py`, `dividi*.py`, `legalizza.py`, `bilancia.py`, `lut.py` non cambiano.
- Righe di realtà: REALITY: premise-table pass (lettori: `fase1/fnxir/fnx.py:223`, `fase2/motore/modello_rif.py:59`, `fase3/modello/modello_rif.py:64`, `isa-v4/modello_v4.py:85`, `runtime-host/src/program.c:564`, `docs/rtl-fpga/corsia-v4/prova/corsia_isa.py:162`); already-done pass (`git log` di claude/agenti: nessuna cartella memory-images); surface-check pass; binding-decisions pass (incarico, due cancelli); numbers pass (277 file: `git grep`); deferred-asks pass; pr-count n/a (nessuna PR).

## 1. Architecture
```
 .sv + file ──> traduttore ──> fnxir 102 ──> abbassa ──> fnxir 100
                                                            │ take_images()
                           circuito senza contenuti <───────┴──────> contenuti per nome
                                   │                                   │        │
                 morti, catene, divisione, LUT, core       anticipa (init di D) │
                                   └────────> documento <──────────────┴────────┘
                                              isa + 100: immagini, derivati
                                                   │
        modello fase 3 / fase 2 / v4 / v5 / host ──┴── load_image(nome, file): controllo, scrive, rifà i derivati
```
**Due forme confrontate.** (a) Ogni passo porta il contenuto dentro `f.mems`: 10 e più file cambiano, e un passo che lo dimentica lo perde in silenzio. (b) Stacca e riattacca, con `f.mems` che si ferma se ci sono immagini: 4 file del compilatore, e chi lo dimentica si ferma. Scelta (b).

Rilievi:
1. [ALTO, 9/10] `emit_v5.py` scrive sempre `derivati=[]`: un caricatore che guarda se la lista è vuota non distingue "non ce ne sono" da "non lo so". Corretto: campo `derivati_completi`.
2. [ALTO, 8/10] Le strade sono 277 file: una prova che esegue ognuna non si può fare, una che ne sceglie alcune lascia buchi. Corretto: porte, elenco, ricerca di chi le salta.
3. [MEDIO, 9/10] Due formati di `derivati` (`ISA-v4.md` §8 con operazioni FNX-IR, `modello_v4.py` `_valuta` con operazioni ISA). Corretto: da 100 in su solo quello del contratto.
4. [MEDIO, 9/10] `compila4.py` scrive `chip.fnx` e `pezzoP.fnx`, riletti da `esegui_grande.py` e `prove.py`: senza contenuto sarebbero un errore silenzioso. Corretto: si scrivono con il contenuto.

## 2. Code quality
Un modulo solo, `images.py`, tiene il formato, il lettore dei file, il modo e il ricalcolo dei derivati; traduttore, compilatore e modelli Python lo chiamano. In C resta una seconda copia del ricalcolo, che c'è già (`derived.c`). Bandierine rosse guardate: due modi di fare la stessa cosa (nessuno), elenco tenuto a mano (l'elenco delle strade: la prova fallisce se non torna).

## 3. Tests
| Ramo | Prova |
| --- | --- |
| lettore: ogni carattere, fine file, intervallo, ordine | A |
| traduttore: file, condizione, `generate`, parametro, contenuto letto dopo, contenuto non a 0 senza file | B, D |
| `loadable` contro `fixed` | B, D, circuiti a caso con due immagini |
| stacca e riattacca; valore iniziale di D; catene di letture anticipate | B, C, E, controllo a parte |
| caricatore: nome sbagliato, `fixed`, dopo il ciclo 0, programma di oggi, programma v4 senza dichiarazione | D, F |
| lettori di oggi | F |
| niente cambia senza immagini | G |
Buchi trovati e chiusi nel piano: catena di due letture anticipate su due memorie con immagine (aggiunta ai circuiti di B); indirizzo iniziale fuori dalla memoria (D deve valere 0).

## 4. Performance
Una memoria da 64 KiB sono al più 65.536 parole in esadecimale nel testo: pochi centesimi di secondo a leggerle. Nessun costo nel Vcycle: cambia solo il caricamento.

## NOT in scope
Memorie oltre 64 KiB divise fra core; file ELF; cambiare `converti.py`; applicare le modifiche ai file veri.

## What already exists
`init_array` del traduttore, `derived.c` e `fnxrt_deposit`, `_valuta` del modello v4, il formato `derivati`: si riusano. `fnxm_scrivi_v` fa da modello per `fnxm_scrivi_m`.

## Failure modes
| Guasto | Prova | Chi lo vede |
| --- | --- | --- |
| passo che perde il contenuto | E, controllo a parte | si ferma |
| D parte da 0 | B, C, E | confronto al ciclo 0 |
| valore calcolato dal contenuto e non segnato | D, due immagini a caso | confronto |
| programma di oggi e immagine per nome | F | si ferma |
| file diverso da come lo legge Verilator | A | confronto |
Nessun guasto senza prova.

## Corsie
In fila: 1 (contratto) → 7 (traduttore) e 2+3 (compilatore e modelli) → 5, 6, 4 → prova d'apertura. La prova A è indipendente e si fa subito.

## Completion summary
Scope: accepted as-is. Architettura 4 rilievi, codice 0, prove 2 buchi, velocità 0. Decisioni aperte: 0. Buchi critici: 0. Revisore esterno: `02-revisore-esterno.md`.

## GSTACK REVIEW REPORT
| Giro | Rilievi (critici / alti / medi / bassi) | Esito |
| --- | --- | --- |
| 1 | 0 / 2 / 4 / 0 | corretti tutti nel piano |
| 2 | dopo il revisore esterno (`02-revisore-esterno.md`): 0 / 2 / 2 / 0. La regola del circuito vale anche per il programma (`images=True`, `p.memorie`); `derivati_completi` diventa `loadable`, un elenco di nomi, uguale per immagini e depositi | corretti tutti nel piano |
| 3 | dopo il secondo giro esterno: 0 / 1 / 0 / 2. I caricatori sono di due tipi, deposito e stato intero, cercati con `git grep` e non a memoria | corretti tutti nel piano |
| 4 | dopo il terzo giro esterno: 0 / 1 / 1 / 1. Terza volta con lo stesso tipo di problema (un pezzo dimenticato): cambiato metodo, la ricerca automatica delle strade si scrive per prima | corretti tutti nel piano |
| 5 | dopo il quarto giro esterno: 0 / 1 / 0 / 0. I file di lavoro del compilatore hanno solo immagini `fixed` | corretto nel piano |
| 6 | dopo il quinto giro esterno: 0 / 1 / 1 / 1. Depositi sui registri dalla strada di UVM; `loadable` definito per il circuito e per il programma | corretti nel piano |
| 7 | dopo il sesto giro esterno: 0 / 1 / 1 / 1. Stato rimesso: invece di aggiungere casi, una regola sola (fotografia vera, con impronta) | corretti nel piano |
| 8 | dopo il settimo giro esterno, pulito: 0 / 0 / 1 / 2 | corretti nel piano |
