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
- Disassemblato: fscsr 1 (azzera fcsr), fadd.d 4, fadd.s 3, fsub.d 1, fsub.s 1, fmul.d 1, fmul.s 1, fdiv.d 1, fdiv.s 1,
  fsqrt.d 1, fsqrt.s 1, fcvt.s.w 1 e fmv.d.x 1 (passano da ifpu), fmv.x.d 1 e fmv.x.w 1 (da fpiu), fld 10, flw 9, fsw 3;
  nessun fmadd e nessuna istruzione di fpmu.
- Controllo atteso del tratto FPU calcolato in Python (`controllo_fpu`, 0xe7435036); il revisore l'ha ritrovato
  compilando lo stesso C sul computer.
- La FPU calcola (`idee-fable/fpu_calcola.py`, interprete, 19.000 cicli, oltre la fine del programma FPU al ciclo
  18.106; stesso Rocket, due ROM): registri che cambiano / registri del blocco.

  | blocco | ROM senza FPU | ROM con FPU |
  |---|---|---|
  | fpuOpt/dfma (FMA double) | 0 / 37 | 20 / 37 (2.240 cambi) |
  | fpuOpt/sfma (FMA float) | 0 / 34 | 18 / 34 (1.937 cambi) |
  | fpuOpt/divSqrt | 0 / 15 | 9 / 15 (3.981 cambi) |
  | fpuOpt/divSqrt_1 | 0 / 15 | 9 / 15 (8.130 cambi) |
  | fpuOpt/fpiu | 0 / 8 | 8 / 8 (497 cambi) |
  | fpuOpt/ifpu | 0 / 8 | 5 / 8 (149 cambi) |
  | fpuOpt/fpmu | 0 / 9 | 0 / 9 (il programma non converte tra float e double) |

- `start.S` azzera `fcsr` (frm = 0, arrotondamento al più vicino, e fflags = 0). Senza questa riga `frm`, registro
  senza reset, restava X in Verilator: i conti FPU e il valore di controllo non erano confrontati in modo stretto
  (revisore esterno giro 4, ALTO, provato: il Verilator con X = 1 non finiva il programma). La prova di prima della
  correzione (26.000 cicli, `fase1/risultati/lavoro-comune-L4-26000cicli.txt`) resta come storia: non vale come prova
  della FPU.
- Contro Verilator, 40.000 cicli (20.000 per metà; con il solo interprete il programma FPU finisce al ciclo 18.106,
  quello senza FPU all'11.869), `--controllo --fpu`: **stato e uscite uguali a ogni ciclo** (896 milioni di bit-ciclo
  stretti), **segno di fine 0xc0ffee01 e valore di controllo 0xe5926dde, uguale a quello atteso da Python**
  (0x2d13de8 della parte intera xor 0xe7435036 della parte FPU), mcycle 18.052, minstret 9.183, hash finale
  `0f77317820cf948f` (`fase1/risultati/lavoro-comune-L4-40000cicli.txt`). Anche i due Verilator da soli (X = 0 e
  X = 1) scrivono 0xe5926ddec0ffee01 in MMIO, con frm = 0.
- Nomi mai confrontati in modo stretto: 512, elenco nuovo `fase1/rocket/mai-stretti-grande-fpu.txt`, controllato con
  `rocket/verifica_mai_stretti.py`: 428 registri senza reset e 84 memorie. Della FPU restano solo 6 registri di
  `fpmu` (conversioni, che il programma non fa); `reg_frm`, `reg_fflags` e i registri di arrotondamento sono ora
  stretti. La prova è partita con l'elenco della prova precedente e ha segnalato 4 nomi fuori elenco (`reg_mepc`,
  `reg_mtval`, `btb/stack_5`, già nell'elenco del programma senza FPU, e `btb/stack_4`, nuovo; tutti registri senza
  reset); con
  l'elenco nuovo i non dichiarati sono 0.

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
  - giro 4: NON PULITO, 1 ALTO (`frm` mai scritto: la FPU non era confrontata in modo stretto) e 1 BASSO
    (intestazione dell'elenco incompleta) → `start.S` azzera `fcsr`, ROM, FIRRTL e prova rifatti, elenco rifatto con
    l'intestazione completa;
  - giro 5: PULITO, 3 BASSI (frase su `btb/stack_4`, disassemblato incompleto, tabella FPU su 13.000 cicli cioè
    prima della fine del tratto FPU) → corretti; tabella rifatta a 19.000 cicli;
  - giro 6: PULITO, 0 rilievi (disassemblato, tabella a 19.000 cicli e nomi fuori elenco ricontrollati).

In tutto: 6 giri del revisore esterno; ultimo giro PULITO senza rilievi.

## Tempo

Stima del piano: 16-21 ore. Tempo vero: circa 2 ore di lavoro più circa 3 ore di macchina (in parte in parallelo) per le prove contro
Verilator (MISURATO, 13:59-17:20 UTC). Per la regola del progetto il lavoro finito molto prima è da rivedere da capo: la
revisione completa (10 specialisti, audit dei casi limite, 6 giri del revisore esterno) l'ha confrontato punto per punto
con il piano. Mancavano due cose, aggiunte: il conteggio dei moduli fusi nel `.ist.json` e l'azzeramento di `frm`
nel programma FPU (senza, Verilator non controllava i conti FPU). La stima era in ore di una persona: nei prossimi
piani stimo anche le ore di Claude e di macchina.
