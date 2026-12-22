# Revisore esterno, U5 banchi, giro 11 (22/12/2026)

Bersaglio: `git diff 5921b194 83ce592e -- lab/rtl-fpga/g0-u0/u5` (correzione del MEDIO del giro 10). Revisore: istanza
di Claude indipendente, senza skill. Prove in `/home/claude/agw/rev-u5-est11/`.

## Cosa ho verificato / cosa NON ho verificato
- Verificato: l'ora di 47210950 (`git show -s --format=%ci 47210950` → `2026-12-22 13:28:59 +0000`, quindi "13:28
  UTC" è giusto); che le tre correzioni del diff fanno quello che chiedeva il giro 10; `prove-d6/rifai.sh` rifatto a
  HEAD (uscita 0, `esito: 0`, `fpga_ram_varianti3 ... 3 memorie`, `filo` e `v95` ancora fermi su D6); che le regole
  S8c-bis (`converti2.py` r. 306-309), S3 (`converti.py` r. 1923) e Q1 (r. 1953-1997) ci sono ancora; che 5b6af70b
  (l'altro commit di N5 sul convertitore dopo 47210950) sta dentro 5921b194 e lascia la regola D6 sulla porta di
  ingresso; `grep` nei due file di frasi che dicono ancora "due ostacoli", "sera" o il conteggio da fare.
- NON verificato: la conversione della MMU intera con il convertitore di oggi (non rifatta, 150-180 s e 4-5 GiB).

## Le correzioni
- "restano almeno tre ostacoli noti (i due casi D6 ... e il reset non costante S8c-bis), poi le fermate Q1/S3":
  giusto, coerente con r. 52-54, 152-155, 172-181.
- "servivano almeno quattro cose ... (sopra; corretto da N5 nel commit 47210950, quindi ne restano tre)": giusto
  (quattro meno il conteggio = clock della cella, uscita su due righe, S8c-bis).
- Ora 13:28 UTC in `RISULTATI.md` r. 53 e 130 e in `RICOGNIZIONE.md` r. 34: giusta. Nessun "sera" rimasto (`grep`).
- Riga 10 della tabella "Revisioni": coerente con il rapporto 49.

## Rilievi
- **BASSO 1** — `banchi/RISULTATI.md` r. 135-136: subito dopo "il conteggio è corretto, restano tre ostacoli" il testo
  propone ancora come "Strada concreta" la copia della MMU con `initial` a 0, che serviva a superare proprio il
  conteggio; r. 196 dello stesso file dice "con il conteggio del punto 1 corretto la copia con lo 0 non serve più".
  Prova: `grep -n "non serve più\|Strada concreta che non tocca" banchi/RISULTATI.md` → r. 135 e 196. Testo di prima
  del diff, ma ora è nel paragrafo corretto e dice il contrario di r. 196. Basta una parola: "Strada di prima (non serve
  più dopo 47210950)".
- **BASSO 2** — `banchi/RISULTATI.md` r. 61, colonna "Convertitore di N5" della MMU: "si ferma: memoria `fpga_ram.mem`
  ... è un errore di conteggio" senza dire che è stato corretto in 47210950 (lo dice solo la frase sopra, r. 53). È la
  misura col convertitore di allora; una nota "(corretto in 47210950)" evita di leggerla come stato di oggi.
- **BASSO 3** — r. 135: "le fermate Q1/S3 delle SRAM (revisori del giro 10, MEDIO)". Le fermate le hanno viste i
  revisori dei giri 5 e 6 (r. 178); il giro 10 ha solo chiesto di scriverle qui (rapporto 49: "c'è la fermata Q1
  (r. 177)", nessuna conversione). Meglio "(revisori dei giri 5 e 6; aggiunto dopo il giro 10)".
- Nessun CRITICO, nessun ALTO, nessun MEDIO.

## Esito
**PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO).
