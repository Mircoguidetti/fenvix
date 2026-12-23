# Review del codice e dei risultati del compilatore v4, prima parte (giro 4, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists` (specialisti fatti uno dopo l'altro da chi scrive), su tutti i file di `lab/rtl-fpga/compilatore-v4/`
e su `RISULTATI-compilatore-v4.md` contro `risultati/`. Piano: `PIANO-compilatore-v4.md`. PR type: application. `13b` e `14b` non li ho letti.

**Esito: 0 critici, 1 alto, 2 medi, 5 bassi. NON PULITO.**

In breve: **nessun programma sbagliato trovato, e nessuna regola del piano violata dal codice di oggi**. L'alto riguarda le prove: due regole scritte nel §3 si possono
rompere e resta tutto verde. L'effetto sarebbe un chip rifiutato con un motivo, non un programma sbagliato. È alto perché la definizione dei voti nomina proprio questo caso
("una prova non si accorge che una regola del piano non è rispettata"); guardando solo l'effetto sarebbe un medio, come M2 del giro 3.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (al più 2 processi miei, `ulimit -v 4000000`):** `prove.py` mano, comando, uguale, divisione, riparto, disco, morti (con PicoRV32 e 3x3), caso (gli stessi 2.400
  semi: stessi numeri del documento), i 56 guasti su semi nuovi (`--da 5000`): 56 presi su 56.
- **Prove mie** (`/tmp/rv-c4gs/`): 1.500 circuiti con parametri che `prove.py` non usa (L 1, 2, 5, 30; N fino a 9; F fino a 8; tori 1 x 5, 5 x 3): 1.018 eseguiti, 0 sbagliati;
  6.895 guasti a caso nel programma finito: nessuno visto dal modello severo e non dal controllo a parte (803 innocui per tutti e due); 19 guasti nel codice;
  `esegui_grande.py` su 12 circuiti (11 uguali, 1 rifiutato perché non cambia niente), con un `XSEND` guastato (12 su 12 presi) e con un registro vivo messo fra i tolti (12 su 12 presi).
- **Riletto contro i file:** le tabelle di P1-P8, i registri e i programmi scelti (dai rapporti JSON), i due passi, le citazioni di `o8-memorie` e `divisione-urgenti`, la scelta di D4 in
  `PIANO-v4.md`. Tornano, tranne M2, B1, B2 e B4. Il compilatore è lo stesso che ha fatto lr10 (`sha256` uguali a `/tmp/v4/p8/codice.sha`).
- **NON verificato:** il 64 core e lr10 non ricompilati né rieseguiti (letti log e rapporti); quante uscite di lr10 cambiano nella corsa intera; il voto di `13b` nella tabella del §4.
- Il codice non è cambiato durante la revisione (`cmp` con la copia dell'inizio).

## ALTO

### A1. Due regole del piano si possono rompere e tutte le prove restano verdi (`dividi4.py:108`, `:30`; `prove.py:107-112`, `:294-328`)
Guasti miei; per ognuno mano, comando, uguale, riparto, divisione, morti, disco e caso (2.000): **TUTTO BENE**.
- **§3.4 "Senza memorie N non conta".** Con `if N > 1:` al posto di `if N > 1 and W.memorie:` un chip senza memorie su 2 core, con N 4 (il valore di serie), viene rifiutato: "2 core con le
  memorie in 1 su 4: nessun core con memoria". Oggi compila (VCPL 8, uguale all'interprete). Le prove non lo vedono perché nessun caso ha meno di N core: 0 semi di `caso` su 4.000.
- **§3.7 "W = 32.768 parole per core con memoria se N > 1".** Con `parole_per_core(W)` al posto di `o8.W_MEM`, 2 memorie da 10.000 parole su 2 core con N 2 sono rifiutate ("memoria locale
  oltre 16384 parole"). Oggi compila (VCPL 35, uguale).
- Per questo "almeno uno per ogni regola del §3" (`RISULTATI:32`) vale per i capitoli 3.1-3.9, non per ogni regola che c'è dentro.
- **Correzione:** i due chip di `/tmp/rv-c4gs/regole.py` in `limiti()` (compilano e girano), con le memorie e meno di N core rifiutate, più i due guasti in P6.

## MEDI

### M1. La correzione di M2 (giro 3) è a metà: ingressi e arrivi dalle altre FPGA si possono contare nella parte sbagliata (`registri4.py:141`, `prove.py:352-359`)
`veri` guarda parole di stato, copie e `SEND`, non ingressi e costanti.
- Guasto mio: `{c: (0, 1) ...}` → `{c: (1, 1) ...}` a riga 141. `riparto` e tutte le altre: TUTTO BENE, ma 769 riparti su 822 contano male; i rifiuti "dopo 8 giri" salgono da 13 a 17 su 2.000.
- "Conti uguali ai registri veri (642 riparti)" (`RISULTATI:28`) è quindi più di quello che la prova guarda. Nel codice di oggi, su 799 riparti, 473 posti di ingressi e 100 di costanti
  sono veri ma non contati (servono solo a scrivere un padrone). Non fa danni: il controllo dei tetti dopo i tempi usa i registri veri.
- **Correzione, provata (`ingressi.py`):** in `veri` guardare che ogni posto contato per ingressi e costanti ci sia in `Q.ingr` e `Q.cost`: oggi 0 sbagliati, col guasto 769 riparti. Più il guasto in P6,
  e nel documento "conti di stato, copie e arrivi dei `SEND`".

### M2. P4, "con e senza, le uscite sono quelle del chip": nella corsa citata le uscite non cambiano mai (`RISULTATI-compilatore-v4.md:30`)
Il 3x3 ha 20 uscite; in 100 cicli dal reset **ne cambiano 0** (`uscite.py`). Il confronto delle uscite, che è quello che il piano chiede a P4, lì non prova niente; provano qualcosa solo registri e memorie.
- L'ho rifatto sui programmi in `/tmp/v4/p3` e `/tmp/v4/p4`, 60 cicli, ingressi e registri a caso ogni 10 (`uscite2.py`): tutti e due uguali all'interprete; cambiano 17 uscite su 20 senza
  stato morto e 12 su 20 con. Quindi **P4 passa**: manca la prova giusta nel documento.
- **Correzione:** citare una corsa a caso anche per il 3x3 con lo stato morto; far scrivere a `esegui.py` e `esegui_grande.py` quante uscite cambiano.

## BASSI

- **B1. "Con chip così piccoli più FPGA non accorciano il Vcycle" è falso** (`RISULTATI:45`): nella tabella sopra il Rocket piccolo passa da 1.517 (1 FPGA) a 1.220 (4 FPGA), −20 %.
  **Correzione:** "non sempre: 1.220 con 4 FPGA, 1.731 con 8".
- **B2. "3.399 (un seme) invece di 1.996" confronta due cose diverse** (`RISULTATI:30`): 1.996 è con 3 semi e `--sposta`. Con un seme e senza spostamento il 3x3 senza stato morto fa 2.094
  (`p3-3x3-f8.txt`, FPGA 0 seme 1). **Correzione:** scrivere 2.094.
- **B3. Il file scritto prima del controllo non si vedrebbe** (`compila4.py:315-317`, `prove.py:462-497`). Guasto mio: `scrivi_file` prima di `ferma_se_sbagliato`. Tutto verde, e 29 programmi guasti
  su 29 restano su disco (oggi 0 su 29). `disco_ferma` dice "un programma guasto non esce mai", ma guarda solo l'errore. **Correzione:** guardare anche che `x.fnxp.json` non ci sia.
- **B4. "Modello e interprete insieme non stanno in 14 GB"** (`RISULTATI:83`): nessun file di `risultati/` lo mostra (già detto nel giro 3). **Correzione:** salvare il log o scrivere "non salvato".
- **B5. `prove.py` "circa 5 minuti con 4 processi"** (`LEGGIMI.md:58`): i soli guasti sono 320 s (`prove-guasti.txt`), e con gli altri log si arriva a circa 460 s. **Correzione:** "circa 8 minuti".

## Le correzioni del giro 3, rilette
| Rilievo | Esito |
| --- | --- |
| A1 "3 processi" in P7 | fatto |
| M1 3x3 con lo stato morto | compilato, eseguito e salvato; il confronto delle uscite è vuoto: M2 |
| M2 conti del riparto | fatto per copie e `SEND` (due guasti presi), non per gli ingressi: M1 |
| B1 spostamento fermato presto | fatto: guasto preso (2 semi su 300) |
| B2 prova appesa | fatto: il giro finisce a fine file |
| B3 parametri del controllo su disco | fatto: due guasti presi |
| B4 documento | fatto: 57 circuiti, log del Rocket e di PicoRV32 |
| Nuovo: chip che stanno solo con un rimedio | vero: tolto il rimedio (b), o il solo gruppo "chi scrive con chi legge", tutti e 4 i semi sono rifiutati |

## Il piano §3 e gli specialisti
- **3.1-3.9:** tutti fatti e giusti in tutte le prove. Regole senza una prova: A1. **Prove:** A1, M1, M2, B3. **Affidabilità, contratto ISA v2, prestazioni, sicurezza, manutenzione,
  semplificazione, trasversale:** niente di serio. **Migrazioni, macchine a stati, interfaccia:** non c'entrano. **Gate edits:** none.

`Pre-Landing Review: 8 issues (1 alto, 7 informativi)`
