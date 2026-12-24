# K1: cocotb su PicoRV32 dietro il guscio generato (23/12/2026)

Compito: `PIANO-v4.md`, fase 5b, riga K1. Piano e revisioni: `docs/rtl-fpga/cocotb-k1/`. Costo: 0 €. Modello software del
motore, non FPGA. cocotb 2.0.1, Verilator 5.054, Python 3.13.18, nessuno modificato.

## Risposta in breve

**Un test cocotb normale gira sul guscio generato e dà gli stessi valori del chip? Sì, su 13 uscite su 18.** Lo stesso test,
senza una riga diversa, dà sul chip in Verilator e sul guscio 621.533 cicli, testo `"ok\n"`, impronta `68aff4b0567ced7e`, e
tutti i bit delle 13 uscite uguali a ogni ciclo, reset compreso (MISURATO).

- **Che cosa pesa di quelle 13:** 8 si muovono davvero. Le altre 5 (`pcpi_insn`, `eoi`, `trace_data`, `pcpi_valid`,
  `trace_valid`) con i parametri di serie di PicoRV32 valgono sempre 0 anche sul chip (letto nel codice del chip): lì la prova
  dimostra solo lo 0.
- **Le altre 5 uscite (`mem_la_*`) non ci sono ancora:** un test che le legge vede 0, senza nessun avviso da cocotb. Le dà
  G3. Oggi la protezione è a monte: `genera.py` si ferma, le elenca e va avanti solo se gli si dice di lasciarle fuori.
- **Il guscio cambia?** Un comando solo rifà tutto con il commit nuovo e risponde sì o no: `bash rerun.sh CARTELLA COMMIT`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** le prove qui sotto, da zero con `rerun.sh`, con il guscio di tre commit: 6db27969, quello fissato
  per K1, poi c1ad3fd4 e fe96b0c3, i due seguenti che toccano `g1-g2/`. 23 corse su 23 a tutti e tre, con gli stessi valori.
  Fra i tre il generatore cambia, ma per PicoRV32 il programma del motore è identico, e fra gli ultimi due anche tutto il
  guscio.
- **Cercata e trovata la causa** della differenza senza reset (sotto).
- **NON verificato:** uscite che dipendono da ingressi dello stesso ciclo (G3, poi K2); altri chip, più clock, reset
  asincroni; valori X; altri simulatori; FPGA; banchi cocotb di altri. La velocità non è stata misurata: quella di cocotb è in
  K0 (circa 36 µs per ciclo), quella del guscio in `g1-g2/risultati/velocita.txt`.

## Prove (MISURATO, `risultati/`)

| Prova | Esito |
| --- | --- |
| Q1, Q2 lo stesso test su chip e guscio | passano, tutti i valori uguali |
| Q3 guscio con il chip diviso su 2 FPGA (91 scambi per ciclo) | passa, stessi valori |
| Q4 scritture come negli altri simulatori (`COCOTB_TRUST_INERTIAL_WRITES=0`) | passa, stessi valori |
| Q5 clock avviato come fa cocotb di serie, alto al tempo 0 | chip e guscio uguali; il guscio vede anche il fronte al tempo 0: 621.534 |
| Q5b guscio rotto che perde quel fronte | preso: 621.533 |
| Q6 lo stesso test dal Makefile di cocotb | passa, stessi valori |
| Q7 guscio rotto, uscite in ritardo di un ciclo | preso: il test fallisce, con gli stessi numeri visti in K0 |
| Q8 guscio rotto, un bit sbagliato in un ciclo solo | preso: il firmware passa, l'impronta dei bit cambia |
| Q9 un test che scrive dentro un'uscita del chip | sul chip va avanti; il guscio si ferma e dice quale uscita |
| Q10 un test che legge un registro interno (`reg_pc`) | sul chip vale 144; sul guscio errore che lo nomina, "contains no child object named reg_pc" |
| Q11 le 5 `mem_la_*` | sempre 0 sul guscio, come dichiarato a `genera.py`: il limite di oggi |
| Q12 test che non esiste | segnato come errore |
| Q13 due test in fila nella stessa simulazione | passano, chip e guscio uguali in tutti e due |
| Q14 i test di K0 `bench_falling` e `probe`, senza cambiarli | passano; subito dopo il fronte si legge il valore vecchio 307.385 volte su 307.385, come sul chip |
| Q15 nessun reset | diverso, vedi sotto |

**Controprove:** dopo le prove, il programma prende gli esiti veri, ne sbaglia apposta un campo alla volta e li ridà al
giudizio, che deve dire "non torna". Le ha viste tutte: 1.201 su
1.201 a 6db27969, 1.198 su 1.198 agli altri due commit (lì le impronte di Q8 si provano insieme e non una per una). In più, un bit
sbagliato in un ciclo solo, su ognuna delle 18 uscite, cambia l'impronta che la contiene e nessun'altra.

## Senza reset il guscio parte e il chip in Verilator no

- **Che cosa si vede:** con `resetn` a 1 dal tempo 0, senza mai dare il reset, `mem_valid` sul chip resta 0 per 24 cicli; sul
  guscio diventa 1 al terzo.
- **Perché (dimostrato):** `cpu_state` parte da 0, che non è nessuna delle 8 voci del suo `case`, marcato `full_case`. Il
  simulatore in quel caso non fa niente; il nostro convertitore prende l'ultima voce. La prova: nel chip, in
  Verilator, con quell'ultima voce scritta `default`, la sequenza è identica a quella del guscio.
- **Quanto conta:** poco. Un test che dà il reset, come tutti quelli normali, non lo vede. È il limite che `genera.py` scrive
  già nel suo resoconto ("dove nessuna voce di quei case vale, il motore fa come la sintesi e il simulatore no").
- **Che cosa manca:** niente per G3. Il limite è già scritto in `g1-g2/RISULTATI.md` (r. 260-263 a 6db27969), con lo stesso
  `cpu_state` a 0; K1 aggiunge la prova della causa. Per toglierlo, il convertitore dovrebbe trattare i 10 `full_case` di
  PicoRV32 come il simulatore. Chi lo usa intanto fa la cosa normale: dà il reset.

## Che cosa deve fare chi ha un test cocotb

Niente nel test. Nella costruzione, al posto del file del chip mette `guscio_picorv32.sv` e aggiunge le opzioni che stampa
`k1.py shell-args` (tre file C++, la cartella degli header, la libreria del motore). Vale per il runner Python e per il
Makefile, dove vanno in `COMPILE_ARGS`: `EXTRA_ARGS` cocotb lo passa anche al simulatore.

## Come si rifà

```
bash lab/rtl-fpga/installa.sh
bash lab/rtl-fpga/cocotb-k1/rerun.sh CARTELLA_NUOVA [COMMIT]       # 14 minuti su 4 core; esce con 0 solo se torna tutto
OMIT= bash lab/rtl-fpga/cocotb-k1/rerun.sh CARTELLA_NUOVA COMMIT   # dopo G3, quando il guscio darà le mem_la_*
```

**Da rilanciare** se il guscio cambia, e in ogni caso dopo G4. Il numero di Vcycle deve restare "fronti visti dal guscio":
se G3 ci conterà anche le sue anteprime, `rerun.sh` lo segnala e il conto va tenuto a parte.

File: `test_k1.py` i test, `fingerprints.py` i bit controllati, `k1.py` costruzione, corse, giudizio e controprove, `on_top.sv`
per Q9, `Makefile` per Q6, `risultati/` esiti e versioni. Il codice di K1 è in inglese; `bench.py` e `test_pico.py` di K0 sono
usati così come sono. K0 è stato tradotto in inglese dopo queste corse: nei risultati salvati i suoi valori hanno ancora i nomi di
prima (`cicli`, `testo`, `banco_discesa`, ...), la tabella è in `docs/rtl-fpga/cocotb-k0/PIANO-traduzione.md`.

## Revisioni

| Che cosa | Giri | gstack (critici/alti/medi/bassi) | Revisore esterno |
| --- | --- | --- | --- |
| Piano | 4 | 0/1/3/4, 0/0/1/1, 0/0/1/2, 0/0/0/3 | 0/2/1/3, 0/0/1/6, 0/0/3/1, 0/0/2/2 |
| Codice e risultati | 1 | 0/0/0/4 | 0/0/0/5 |

- **Piano:** due prove erano scritte male (Q9 non poteva tornare neanche con un guscio sano, Q5 passava con un guscio che perde
  il fronte al tempo 0). Dal secondo giro i rilievi erano sempre dello stesso tipo, sulle controprove scritte a mano: cambiato
  metodo, ora le genera e le prova il programma, e non si è fatto un quinto giro sulla carta.
- **Codice e risultati:** nessun caso trovato in cui un guscio sbagliato esce come giusto. I bassi (tre errori di testo, un
  limite già scritto altrove, il comando a mano del Makefile, una costruzione fallita che fermava tutto senza nome) sono
  corretti, e le prove rifatte con il codice finale.
- gstack 1.113.3.0, `plan-eng-review` e `review`, non modificate; Codex non è installato. Rapporti: `docs/rtl-fpga/cocotb-k1/gstack/`.
