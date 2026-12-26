# gstack `review` completa, giro 1 (25/12/2026)

gstack 1.111.7.0 (`c2a5f2a`), skill `review` seguita per intero da un'altra istanza di Claude (avvio con `gstack-skill-start --skill review`; passi 0-5.8; i 10 specialisti passati in fila: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting; passo esterno Codex saltato: il revisore esterno è a parte, `04-revisore-esterno-giro1.md`). Sola lettura. Bersaglio: `lab/rtl-fpga/speed-ideas/` e `docs/rtl-fpga/speed-ideas/` come erano prima delle correzioni.
**Un incidente:** un aiuto della skill (`gstack-state-matrix`) ha creato un file vuoto in `.gstack/tmp/` del repository e una riga in `.git/info/exclude`; il revisore li ha tolti subito, e `git status` è tornato com'era. Niente di questo è nei commit.

**Esito: 0 critici, 1 alto, 5 medi, 11 bassi.** Script e numeri giusti e rifacibili; il foglio diceva più di quello che era misurato sull'idea 1.

| # | Voto | Rilievo (con la prova del revisore) | Che cosa ho fatto |
| --- | --- | --- | --- |
| 1 | ALTO | Il guadagno in cicli dell'idea 1 era scritto come misurato. Misurato era solo il bilanciamento delle istruzioni; a 14 stadi, stesso seme, 2.922 contro 2.862; il 2.622 è "ultimo dato + 1.919 + 5", non lavoro; il −6,5 % confronta con un numero di un messaggio | **Fatta la corsa che mancava** (divisione di oggi, 5 stadi, semi 1-3, scambio 1.919) e riscritta l'idea 1 con quel confronto |
| 2 | MEDIO | "2.266 sotto i 2.277" vale solo a 250 MHz e prima delle parole ricevute | apertura riscritta, con 229,9 MHz e le parole ricevute accanto |
| 3 | MEDIO | "danno le stesse righe" falso per `read_reports`: l'awk rifaceva solo 3 righe | `read_reports.awk` ora rifà dal log anche il calcolo migliore per FPGA, la mediana, gli ultimi invii e le urgenti; `make_results.sh` li confronta |
| 4 | MEDIO | La stima con la corsia supponeva il ciclo proporzionale al lavoro; nei file della corsia, da 315 a 420 core, l'elasticità è 0,48 | `balance_gain` ora dà i due estremi |
| 5 | MEDIO | Il risparmio dell'idea 2 era scritto come misurato: misurata è la lettura, il risparmio è un modello e un massimo; il caso 288 (2.334) era solo in fondo | riscritto, con 2.334 accanto a 2.265 in apertura |
| 6 | MEDIO | Segnaposto `@REVISIONI@` rimasto | tolto |
| 7 | BASSO | "ultimo dato permesso" senza i 5 cicli dell'attesa; 2.453 invece di 2.458 | `no_bell` conta l'attesa; numeri corretti |
| 8 | BASSO | Riga 4 della tabella: 520.295 invece di 520.544 | corretto |
| 9 | BASSO | "si passa con `--divisione`" mai provato | scritto "non provato" |
| 10 | BASSO | `run.sh`: una copia del compilatore estratta a metà verrebbe usata | estratta a parte e spostata intera |
| 11 | BASSO | Ordine dei blocchi di `reports.txt` dipendeva dal locale | `make_results.sh` con ordine fisso e `LC_ALL=C` |
| 12 | BASSO | Nel README mancavano i comandi dei conti | `make_results.sh` e README |
| 13 | BASSO | `weighted_split.py` senza argomenti dava un errore nudo | messaggio d'uso |
| 14 | BASSO | Un candidato fallito farebbe cadere `read_reports.py` | saltato se non ha il ciclo |
| 15 | BASSO | Costanti riscritte negli script invece che lette da `numbers.csv` | lasciato: sono le stesse in tutti e due i modi, e i file sono piccoli; scritto qui |
| 16 | BASSO | "3.546 non trovato": la cifra c'è in `fase2/REGISTRI.md` con un altro senso; in office-hours "tutti i 2.399" | corretti |
| 17 | BASSO | Mediane e due somme fatte a mano | ora escono dagli script |

Nota del revisore sui "due modi": per i conti piccoli il secondo modo è la stessa formula in un'altra lingua: prende un errore di battitura, non un modello sbagliato. Vero: lo scrivo nel foglio.

**La corsa che mancava (rilievo 1), fatta dopo questo giro:** divisione di oggi, 5 stadi, tentativi 1-3, scambio 1.919: ciclo 2.890 e calcolo 2.322, contro 2.622 e 2.266 della divisione pesata (`results/reports.txt`). Il foglio è stato riscritto su questo confronto. Le correzioni tornano a revisori nuovi nel giro 2.
