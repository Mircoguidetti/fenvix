# Compilatore v4, prima parte: revisore esterno, giro 13 (commit 06a689a6)
**Esito: NON PULITO. Critici 0, alti 1, medi 1, bassi 3.**

Nessun programma sbagliato trovato. L'alto è un chip valido rifiutato con le memorie piene a metà, mentre il LEGGIMI dice che fino all'88 % una divisione si è sempre trovata.

## Cosa ha verificato / cosa NON ha verificato
**Verificato**
- **Circuiti miei contro l'interprete** (`/tmp/x13-w/a/fz.py`): 1.778 programmi eseguiti, **0 diversi**.
  - Forme: tutte le operazioni tranne divisione e resto, larghezze da 1 a 200 bit, spostamenti con quantità larghe, memorie fino a 129 bit e 3.000 voci con 0-4 scritture, nomi strani, 1-8 FPGA, tori da 1 × 1 a 12 × 1, N da 1 a 8, L da 1 a 20, R e Rn piccoli.
  - 75 rifiutati per registri o memoria, 60 senza stato vivo. I rifiuti per registri li ho solo contati: non ho provato che fossero inevitabili.
- `golden` (563 su 563), `mano` e `coverage_check.py rules` passano sul commit.
- PicoRV32 si compila su 2 FPGA con Rn 32 (0 errori del controllo; non l'ho eseguito).
- **10 cambiamenti miei al codice, in copia** (`/tmp/x13-w/mut/run.py`).
  - 5 presi da `golden`, 1 da `mano`.
  - 1 (spostamento di alberi su al più 3 FPGA) resta verde con `golden`, `mano`, `caso`, `disco` e `uguale`. In circa 360 circuiti con 6 e 8 FPGA non ho trovato un caso dove cambi qualcosa, quindi **non è un rilievo**.
  - 3 li ho provati solo con `golden`, che resta verde: non dicono niente, le altre prove non le ho lanciate.
- Numeri di RISULTATI contro i log di `caso`, `disco`, `room`, `uguale`, `riparto`, `guasti` (224 su 224) e `memory-limits.txt`.

**NON verificato**
- P3, P7 e P8 non rifatti (Rocket, 3x3, lr10): letti solo i documenti.
- Le prove `guasti`, `mutants` e `reasons` non lanciate, come chiesto. `room`, `riparto`, `comando` e `divisione` non rilanciate: letti i log.
- `controlla4.py` letto, non attaccato con programmi rovinati miei.

## Rilievi

### 1. ALTO: chip validi rifiutati con le memorie piene al 52-65 %; il LEGGIMI dice "fino all'88 % l'ha sempre trovata"
**Dove:** `fronte.py`, `memory_groups` (ordine dei gruppi, r. 126) e `_spread`; LEGGIMI, voce "le memorie non stanno"; §3.2 del piano.

**Il chip** (`/tmp/x13-w/a/tied4.py`): F blocchi, ognuno con le sue memorie da 1.000 parole, più un banco di 32 memorie da 900 lette insieme a un indirizzo che dipende da un ingresso (quindi devono stare nella stessa FPGA). Semi 1 2 3, N 4.

| Chip | Memorie piene | Esito | Spostate a mano |
| --- | --- | --- | --- |
| 8 FPGA, toro 2 × 2, 14 memorie per blocco | 54 % | RIFIUTATO | **2 memorie su 144**: compila, uguale all'interprete |
| 4 FPGA, toro 2 × 2, 10 per blocco | 52 % | RIFIUTATO | 3 su 72: compila, uguale |
| 4 FPGA, toro 2 × 2, 14 per blocco | 65 % | RIFIUTATO | non provato |
| 8 FPGA, toro 4 × 2, 14 da 2.000 e banco da 32 × 1.900 | 54 % | RIFIUTATO | 3 su 144: compila, uguale |

Dalla riga di comando, secondo caso (`compila4.py /tmp/x13-w/a/bank4.fnx --F 4 --toro 2x2 --memorie-ogni 4`):
```
the memories do not fit in an FPGA (words [13000, 9000, 34800, 12000]): looking for another partition
no partition found with 1000 changed choices, there may be one: ...
NON COMPILATO: FPGA 2: ... le memorie (34800 parole) non stanno in 1 core da 32768 parole
```
Mancano 2.032 parole in una FPGA, e le altre tre ne hanno circa 20.000 libere l'una.

**Perché:** i gruppi vanno in ordine di memoria più grande, non di parole in tutto. Il banco (28.800 parole, ma memorie da 900) si mette per ultimo, quando le memorie da 1.000 sono già tutte a casa loro. Tornando indietro si cambiano solo le ultime scelte, e 1.000 non bastano.

**Perché alto:** il LEGGIMI avverte che la ricerca può non trovare, ma il solo numero che dà è l'88 % ("36 chip su 36"). Chi è al 52 % conclude che una divisione non c'è e compra un toro più grande. I semi non aiutano: questa divisione non ne dipende. Di quei 36 chip non ho trovato né programma né log nel repo (`memory-limits.txt` non li ha).

**Correzione proposta:**
- Provare anche l'ordine per parole in tutto. In una copia, con `-sum(x[0])` al posto di `-max(x[0])`, compilano tutti e 4 i chip rifiutati, uguali all'interprete. L'ordine di oggi va tenuto come secondo tentativo: serve per N 1. Non ho rifatto le altre prove con questo cambiamento.
- Aggiungere questa forma a `room` o a `split_memories`.
- Togliere l'88 % dal LEGGIMI, o rimisurarlo con un programma salvato e chip con gruppi grandi.

### 2. MEDIO: una memoria sola oltre 32.768 parole si rifiuta sempre, e il LEGGIMI non lo scrive
**Prova:** un chip con una memoria da 40.000 × 16 bit, `--F 1 --toro 2x2`: traccia di Python, poi `ErroreLegalizza: memoria m0: 40000 × 1 parole, più di 32.768`.

Il LEGGIMI elenca come limite della fase 2 solo divisione e resto. Per le memorie dice di rimediare con più core o `--divisione`: qui non serve a niente, perché una memoria sta in un core solo. Una RAM da 128 KB (65.536 parole) è comune.
Medio e non alto: il messaggio è esatto, e il limite di 32.768 parole per core è nel piano (§3.7).

**Correzione:** una riga nel LEGGIMI accanto a divisione e resto.

### 3. BASSO: LEGGIMI, "più di 2.048 registri nella pipeline o 256 nella rete"
Il tetto della pipeline è 1.792 (R − Rn), come dicono il piano (§3.6) e RISULTATI.
**Prova** (`/tmp/x13-w/a/pipe.py`, un core, R e Rn di serie): 1.761 registri compila; con 1.801 e con 1.901 si rifiuta (`nessun rimedio per i core [(0, (1801, 0, 0))]`).
**Correzione:** scrivere 1.792.

### 4. BASSO: la riga P2 "circuiti a caso" di RISULTATI non è quella del log nel repo
`risultati/prove-caso.txt` è stato rifatto in questo commit, RISULTATI no.

| | RISULTATI | Log |
| --- | --- | --- |
| Eseguiti / rifiutati | 2.059 / 341 | 2.061 / 339 |
| Rifiutati per i registri | 292 | 290 |
| Rimedio (a) provato / indispensabile | 138 / 70 | 139 / 67 |
| Rimedio (b) | 113 | 114 |
| Parole tolte | 509 | 510 |
| `SEND` ritardati controllati | 19.504 | 30.133 |

**Correzione:** aggiornare i numeri e scrivere perché sono cambiati: i circuiti sono gli stessi 2.400. Il motivo non l'ho cercato.

### 5. BASSO: PIANO §4 dice che le prove girano "su questa macchina, … non su GitHub"
Falso da questo commit: `.github/workflows/compiler-v4.yml` lancia le prove lunghe su GitHub Actions, e RISULTATI lo dice. Il LEGGIMI non nomina né la cartella `github/` né come si fa partire (`run.txt`).
**Correzione:** aggiornare la frase del piano e aggiungere una riga al LEGGIMI.
