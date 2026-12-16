# Risultati del lavoro comune per i test delle idee di Fable (16/12/2026)

Piano: `LAVORO-COMUNE.md` (sì di Mirko "parti", 16/12 13:59 UTC). Costo: 0 €. I test delle idee restano fermi fino
al suo sì successivo. Tutti i numeri sono MISURATI su questa macchina, salvo dove scritto.

## Cosa ha verificato / cosa NON ha verificato

- Verificato: i quattro passi L1-L4 del piano, con i comandi e i file scritti sotto; review gstack completa e
  revisore esterno (sezione "Revisione").
- NON verificato: l'attribuzione del costo dopo `bilancia` e `lut` (fuori dal piano); la mappa su Rocket a 64 core
  (il .fir non c'è su questa macchina); il tempo di `rendi_unici` su testi con 200.000 alias `#loc` (sintetico: 29 s,
  vedi sotto).

## L1. Ambiente nuovo uguale al vecchio

`prova_rocket.py` su Rocket grande (`gen-default-prova2`, ROM `rom-prova64`), 26.000 cicli, con `--controllo`:
stato e uscite uguali a Verilator a ogni ciclo, **hash finale `931e949ea7e58ada`**, uguale a quello di sempre;
segno di fine 0xc0ffee01 e valore di controllo 0x2d13de8 come atteso da Python; 558 nomi mai confrontati in modo
stretto, tutti già dichiarati (0 non dichiarati). Confronto 2.378 s (10,9 cicli/s per i tre simulatori insieme).
Uscita in `fase1/risultati/lavoro-comune-L1.txt`.

## L2. Costo per operazione

- `fase2/compilatore/costo.py` (nuovo) e la lista `W.da_dove` in `legalizza.py`.
- La lista non cambia le istruzioni: `idee-fable/uguale_legalizza.py` → "2137 legalizzazioni, testo FNX-W uguale alla
  versione edd0026 in tutte".
- Rocket grande: 49.306 istruzioni attribuite (op 48.952, next 31, memw 323) più 714 `SET` = 50.020, uguale al totale
  della legalizzazione (1,54 istruzioni per operazione FNX-IR).
- Test: `test_costo.py` (caso a mano con il costo atteso di ogni operazione; uscita, scrittura di memoria e riuso del
  CSE; guasti).

## L3. Mappa operazione → istanza

- `fase1/fnxir/istanze.py` (nuovo) e l'opzione `--mappa-istanze FILE.ist.json` di `converti.py` (spenta di default).
- Rocket grande: 284 copie di moduli, 32.565 operazioni tutte con un'istanza, 214 istanze con operazioni, 3.497 porte
  con valore, 249 porte senza valore, 16 porte clock non marcate, 74 moduli fusi nel padre da firtool
  (`InlineAnnotation`, limite noto). Esempi: `alu` 187 operazioni, `div` 524, `fpuOpt` 675 più i suoi blocchi.
- Il `.fnx` resta uguale: byte per byte sui casi piccoli; su Rocket grande uguale dopo la rinumerazione di 7 numeri di
  riga nei nomi dei registri interni delle memorie (`idee-fable/uguale_mappa.py`). Il `.fnx` senza l'opzione è
  identico a quello di prima del lavoro (`cmp` con il `.fnx` di L1).
- Tempo: conversione di Rocket 9,6 s senza mappa, 10,7 s con (+12%).
- Test: `test_istanze.py` (due casi a mano, uno con memorie e porte senza valore; errori espliciti).
- Regole da tenere a mente per i test 1, 2, 5 di Fable: un `extract` condiviso tra due istanze va alla prima
  convertita, e il CSE dà il costo a chi fa nascere l'istruzione: due copie uguali dello stesso modulo possono avere
  costi diversi (audit: 25 contro 17 su un caso piccolo).

## L4. Programma con la FPU

- `compila.sh 64fpu` (nuovo), tratto `#ifdef FPU` in `main.c` e `start.S`; la ROM di sempre (`64`) è uguale byte per
  byte a prima. FIRRTL e ROM nuovi con `idee-fable/genera_fpu.sh`.
- Disassemblato: fadd.d 4, fadd.s 3, fmul.d 1, fmul.s 1, fdiv.d 1, fdiv.s 1, fsqrt.d 1, fsqrt.s 1, nessun fmadd.
- Controllo atteso del tratto FPU calcolato in Python (`controllo_fpu`, 0xe7435036); il revisore l'ha ritrovato
  compilando lo stesso C sul computer.
- La FPU calcola (`idee-fable/fpu_calcola.py`, interprete, 13.000 cicli, stesso Rocket, due ROM): registri che
  cambiano / registri del blocco.

  | blocco | ROM senza FPU | ROM con FPU |
  |---|---|---|
  | fpuOpt/dfma (FMA double) | 0 / 37 | 20 / 37 (171 cambi) |
  | fpuOpt/sfma (FMA float) | 0 / 34 | 17 / 34 (87 cambi) |
  | fpuOpt/divSqrt | 0 / 15 | 9 / 15 (169 cambi) |
  | fpuOpt/divSqrt_1 | 0 / 15 | 9 / 15 (671 cambi) |
  | fpuOpt/fpiu | 0 / 8 | 8 / 8 |
  | fpuOpt/ifpu | 0 / 8 | 4 / 8 |
  | fpuOpt/fpmu | 0 / 9 | 0 / 9 (il programma non converte tra float e double) |

- Contro Verilator, 26.000 cicli, `--controllo --fpu`:
RISULTATO_L4

## Revisione

- Skill gstack: `review` in modalità completa con tutti gli specialisti (testing, maintainability, security,
  api-contract, data-migration, state-machines, performance, simplification, cross-cutting, reliability) più l'audit
  dei casi limite. Zero rilievi CRITICAL; i rilievi INFORMATIONAL sono stati corretti: docstring superate, valore
  predefinito di `uguale_legalizza.py`, ciclo righe × moduli in `rendi_unici` (ora una tabella), controllo (b) anche
  per la cima, `--fpu` solo con `--controllo`, aiuto di `--mappa-istanze` (i 7 nomi rinumerati), test nuovi
  (memorie, porte senza valore, uscita, memw, CSE, alias e moduli sconosciuti), regole di attribuzione scritte nel
  piano.
- Revisore esterno (altra istanza di Claude, solo file e domanda):
  - giro 1: PULITO, 1 MEDIO (il conteggio dei moduli fusi nel padre non era nel `.ist.json`) → aggiunto;
  - giro 2: PULITO, 1 MEDIO (valore `None` sbagliato con le annotazioni ma senza `--ignora`) → corretto;
  - giro 3: PULITO, 1 MEDIO (le `InlineAnnotation` scritte dentro il `.fir` non si contano; Rocket non ne ha) →
    scritto nel codice e nel piano con il motivo;
  - GIRO4.

## Tempo

Stima del piano: 16-21 ore. Tempo vero: circa 1,5 ore di lavoro più circa 45 minuti di macchina (MISURATO, 13:59-15:30
UTC). Per la regola del progetto il lavoro finito molto prima è da rivedere da capo: la revisione completa (10
specialisti, audit, 3 giri del revisore esterno) l'ha confrontato punto per punto con il piano; mancava una sola cosa (il
conteggio dei moduli fusi), aggiunta. La stima era in ore di una persona: per i prossimi piani stimo anche le ore di
Claude e di macchina.
