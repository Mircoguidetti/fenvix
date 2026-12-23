# Giro 2: `review` completa sul codice e sui risultati (test RISC-V del PicoRV32)

Bersaglio: `lab/rtl-fpga/fase5/riscv-tests-pico/` e `docs/rtl-fpga/fase5/riscv-tests-pico/`, non ancora in git, contro HEAD
`83607f9c` (925 righe). Skill gstack `review`, "full review" con `--all-specialists`, 23/12/2026. Sessione senza persona:
ogni scelta è "deciso da Claude, da rivedere". Sola lettura: nessuna correzione fatta, qui ci sono quelle proposte.

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI. Nessun modo provato in cui un programma sbagliato esce come passato.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, corse mie in `/tmp/rev3-codice`):** `prova.py` rifatta da capo: uscita 0, uguale a `risultati/prova.txt`
  riga per riga, tranne i tempi. `guasti.py`: letto il risultato finito alle 16:20, non rifatto; rifatti da me i 40 guasti con il solo testo.
- **NON verificato:** il codice di `fase1/` e `fase2/` (fuori dalla revisione, solo letto); i chip Rocket; il revisore
  esterno (lo lancia un altro).

## Rilievi

### R1. MEDIO: i limiti non dicono che `sltu` non viene mai eseguita
`[INFORMATIONAL] (confidence: 10/10) RISULTATI.md:25` "È la raccolta che sta nel repository di PicoRV32 (RV32I e M), non tutta
riscv-tests: niente interruzioni, istruzioni compresse, accessi non allineati o CSR."
- **Prova:** decodificate le istruzioni dei 45 programmi compilati. Mai presenti: `sltu`, `fence`, `ecall`. `sltiu` c'è una
  volta sola, dentro `slti.S:44`. `grep -nwE "sltu|sltiu|fence|ecall" tests/*.S` dà solo quella riga. Nel firmware della fase 1
  `sltu` e `sltiu` compaiono 0 volte. Chi legge "RV32I" crede coperta anche `sltu`, che è un'istruzione di calcolo di base.
- **Il motore non sbaglia:** ho scritto un programma con 64 controlli di `sltu` e l'ho passato a `prova_uno`: passato su `base` e
  su `muldiv`, 1.963 cicli, nessuna differenza con Verilator.
- **Correzione:** aggiungere ai limiti "`sltu`, `fence` ed `ecall` non sono in nessun programma, `sltiu` una volta sola". Se si
  vuole anche la prova, un programma nostro `sltu.S`, contato a parte dai 45.

### R2. BASSO: "il solo testo `OK` ne vede 22" è 19 più 3 fermate del modello
`[INFORMATIONAL] (confidence: 10/10) RISULTATI.md:20`; `guasti.py:80-81` e `:105` contano come "vista dal testo" anche `ErroreModello`.
- **Prova:** rifatti i 40 guasti con `solo_testo`: 19 con il testo sbagliato, 3 solo con l'errore del modello, 18 non visti. Sono le
  stesse 3 già contate come "fermano il modello". Con i numeri scritti (23 differenze, 22 dal testo) il "4 in più" non torna a chi legge.
- **Correzione:** "Il solo testo ne vede 19, più le 3 in cui il modello si ferma da solo: 22 su 26. Il confronto le vede tutte e 26."

### R3. BASSO: se la prova si ferma con un errore, il file dei risultati vecchio resta e dice "TUTTO PASSATO"
`[INFORMATIONAL] (confidence: 9/10) prova.py:238-240` e `guasti.py:200-202`: `--scrivi` scrive solo alla fine.
- **Prova:** copiato `prova.txt` in un file, lanciato `main()` con `--scrivi` su quel file e un `ErroreVerilator` finto in
  `prepara_chip`: la prova si ferma con l'eccezione, l'ultima riga del file resta `esito: TUTTO PASSATO (...)`.
- **Perché è basso:** il codice di uscita non è 0; il risultato di oggi è della corsa giusta (rifatta uguale).
- **Correzione:** all'inizio di `main()`, con `--scrivi`, scrivere nel file "corsa non finita".

### R4. BASSO: la seconda corsa non è "indipendente"
`[INFORMATIONAL] (confidence: 9/10) PIANO.md:39` "S5. Seconda corsa indipendente, senza Verilator".
- **Prova (dal codice):** `confronto.py:150-158` ferma la prima corsa se un'uscita è diversa su un bit stretto o se il banco usa un bit
  che dipende da X. `BancoPico.osserva` legge solo i bit di `usate`. Quindi, se la prima corsa passa, il banco dà al modello gli
  stessi ingressi nella seconda, e il modello, che non ha niente di casuale, dà le stesse uscite. Nelle 40 istruzioni cambiate di
  `guasti.txt` e nelle mie 80 su `muldiv` la seconda corsa non ha mai visto un errore da sola.
- **Correzione:** "Seconda corsa senza Verilator, come nel prodotto": conferma che il modello gira da solo, non è una prova in più.

### R5. BASSO: "seconda conversione" non è vero
`[INFORMATIONAL] (confidence: 8/10) RISULTATI.md:12` "Il chip `muldiv` è nuovo per il motore: seconda conversione".
- **Prova:** `fase2/risultati/confronto-verilator-oggi.txt` ha già tre chip convertiti e corsi sul modello: `pico`, `piccolo`, `grande`.
- **Correzione:** "seconda forma del PicoRV32 convertita, quarto chip sul modello".

## Un risultato sbagliato può uscire come passato? Cosa ho provato
| Domanda | Risultato |
|---|---|
| I controlli dentro i programmi ci sono dopo la compilazione? | Sì: etichette `test_N` nel compilato uguali ai controlli del sorgente in 44 programmi; 0 in `simple`, come scritto |
| Registri saltati dal confronto? | No: 0 registri `interno`, 0 mancanti in tutti e due i chip; i registri di `mul` e `div` sono confrontati. I nomi solo in Verilator (elenco letto) sono fili, parametri, segnali di debug e registri costanti, sempre X o non usati |
| Guasti nel programma di `muldiv` (il piano li prova solo su `base`) | 80 istruzioni a caso (seme 77), programmi `mul`, `div`, `rem`: 35 differenze, 6 errori del modello, 39 nessuna; 0 viste dal testo e perse dal confronto |
| Il controllo del commit guarda davvero `isa.csv`? | Sì, `git ls-files` trova quel percorso |
| Un programma o un nome in meno | Fermati, `guasti.txt` |

## Numeri e frasi controllati
- **`RISULTATI.md`:** 37 e 45 programmi, 54.380 e 66.699 cicli (somme rifatte), 1.987 / 142 / 635 e 2.360 / 168 / 792, 23 / 3 / 14, righe
  2264-2265, H6-bis e limite di `FNX-IR.md` §5: tornano. Il tempo di 4 minuti e mezzo torna con le ore dei file (16:16-16:20), ma non è scritto nei risultati.
- **`PIANO.md`:** 45 programmi, da 236 (`simple`) a 1.748 byte (`srl`), clang 18.1.3, istruzioni M solo in 8 programmi, commit `ef203c2` come in
  `installa.sh`, 621.533 cicli, 872 cicli/s: tornano. Rifatti: `ENABLE_MUL=1` si ferma su H6-bis; con `CARRY_CHAIN=0` si ferma Verilator;
  `ENABLE_FAST_MUL` + `ENABLE_DIV` si converte e il banco si ferma per copertura. S1-S6 e §2 punti 1-6 corrispondono al codice.
- **Il collegamento di `chip_muldiv.v`:** stesse porte del core; stessa precedenza (prima `mul`, poi `div`) di `picorv32.v:331-345`; stessi
  66.699 cicli misurati nel giro 1 con i moduli dentro il core.

## Correzioni del giro 1
| Rilievo | C'è? |
|---|---|
| 01-R1 e 02 (alto): `generate` | Sì, per un'altra strada: `chip_muldiv.v`; S3 e S4 riscritte |
| 01-R2: `ENABLE_MUL` | Sì, `PIANO.md:17-21` e limiti di `RISULTATI.md` |
| 01-R3 e 02: `ErroreModello` | Sì, `prova.py:153-156`, `guasti.py:110-113` |
| 01-R4: guasti su `mul` e `div` | Sì, `guasti.py:150-164`, con il nome inventato |
| 01-R5 e 02: `timescale` | Sì, `chip_muldiv.v:1` |
| 01-R6: comando | Sì, `PIANO.md` §5 |
| 01-R7: nomi mai stretti | Sì, 2 e 1, confronto esatto (`prova.py:178`) |
| 01-R8 e 02: soglia | Sì, 16 |
| 02: `simple` | Sì, `RISULTATI.md:24` |

## Specialisti (fatti da me uno per uno, non da agenti separati, per consegna)
Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
simplification, cross-cutting.

| Specialista | Esito |
|---|---|
| testing | R1, R4 |
| maintainability | R2, R5 |
| cross-cutting | R3 |
| security | nessun rilievo: niente `shell=True`, niente segreti, ingressi solo dal repo fissato |
| performance | nessun rilievo: `prova.py` 17 s di preparazione e 52 s di corse |
| simplification | nessun rilievo: niente da togliere |
| state-machines, data-migration, api-contract, design | non si applicano: nessuna di queste cose nel diff |

EDGE-CASE AUDIT (inline): R3, nient'altro. Codex: `CODEX_MODE: not_installed`, copertura esterna mancante qui.

Pre-Landing Review: 5 issues (0 critical, 5 informational). PR type: mixed.
Gate edits: 2 listed, 2 read, 0 findings (RH-13: i `noqa: E402` servono perché gli import vengono dopo il cambio di `sys.path`).

**Piano e risultati nello stesso diff** (`prereg-with-results`): la soglia 16 è scritta dopo aver visto le 23 differenze del giro 1, con lo stesso
seme. Il piano lo dice. Vale come guardia contro i passi indietro, non come previsione. Lasciato così: deciso da Claude, da rivedere.

Scope Check: CLEAN. Piano: `PIANO.md`, tutti i punti fatti. Diff read: full (9 file, più `guasti.txt` arrivato durante la revisione).

## Passi saltati, con il motivo
- `git fetch`, correzioni automatiche, domande, commit: vietati dalla consegna. Base usata: HEAD locale.
- Agenti separati per gli specialisti e per l'edge-case audit: vietati dalla consegna. Per questo il registro di gstack ha `completed: false`.
- Exploratory QA: letti `exploratory.md` (in parte) e `scope.md`; prove fatte a mano, senza il registratore di prove di gstack.
- Commenti dei bot: non controllati, `gh pr view` risponde 403 in questa sessione (non so se c'è una PR). Classi di approvazione: controllo non
  disponibile (manca `origin/<base>`). Coda delle versioni, slop scan e ricerca web: non servono qui.
- Aggiornamento di gstack (1.111.7.0, c'è 1.113.3.0) e avvisi di primo uso: serve una persona.
