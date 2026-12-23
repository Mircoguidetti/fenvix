# Review del codice del compilatore v4, prima parte (giro 1 del codice, 23/12/2026)

Skill gstack `review`, "full review" con `--all-specialists`, su tutti i file di `lab/rtl-fpga/compilatore-v4/` (non ancora in git: il diff sono i
file interi) contro `PIANO-compilatore-v4.md` §3 e §4. PR type: application. Il revisore esterno è un altro rapporto, qui non c'è.

**Esito: 0 critici, 1 alto, 2 medi, 2 bassi. NON PULITO.**

In breve: **non ho trovato nessun programma sbagliato**, e il compilatore fa quello che dice il §3. L'alto riguarda le prove: quattro regole che
decidono la velocità si possono rompere e `prove.py` dice ancora che va tutto bene.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato, eseguendo (1 processo):** `prove.py` mano, morti, caso (150), uguale (300); i 25 guasti su 60 semi l'uno; 937 circuiti strani eseguiti sul
  modello Python e C++; circa 7.600 programmi guastati a caso per provare `controlla4.py`; 11 guasti miei nel compilatore; PicoRV32 da riga di
  comando con F 2 (due volte con `PYTHONHASHSEED` diverso e una con `--divisione`: stessi file); confronto con la fase 2 a 5 × 5, 6 × 6 e 10 × 10; limiti di memoria.
- **NON verificato:** 3x3 di lr10, Rocket, P7 e P8 (troppo lunghi per il limite di 1 minuto; P7 e P8 non erano finite); il firmware intero di
  PicoRV32; un programma oltre 4.096 parole; i numeri di VCPL dei risultati (il documento non c'è ancora).
- File di prova in `/tmp/rv-c1gs/` (`fuzz.py`, `fuzz2.py`, `mutanti.py`, `altri.py`, `lim.py`, `loop.py`, `appeso.py`, `dieci.py`, `unpasso.py`). Il codice non è cambiato (`cmp` con la copia presa all'inizio).
- **Successo durante la prova:** la prima corsa di `fuzz.py` è arrivata a 8,4 GB per il rilievo M1 e il sistema l'ha fermata (`dmesg`, processo 25566). La
  misura in corso (`misura_c64.py`, processo 24618) è rimasta viva. Da lì in poi ho lavorato con un tetto di 1,8 GB (`ulimit -v`).

## ALTO

### A1. Le regole di velocità del piano si possono rompere e nessuna prova se ne accorge (`prove.py:325-351`, `439-440`)
Il piano (P6) vuole "almeno uno [guasto] per ogni regola del §3, tutti presi". I guasti scritti coprono 3.1-3.6 e 3.9: **per 3.7 (scelta) e 3.8
(spostamento di alberi) non ce n'è nessuno** (`grep "'3\.7'\|'3\.8'" prove.py`: niente). La scelta del più corto è guardata in `caso_uno` (r. 139-142), il resto no.

Ho messo i guasti io (`mutanti.py`: 400 semi di P2 e 60 di P1; senza guasto 346 eseguiti, 0 sbagliati):

| Guasto | Dove | SBAGLIATO in P2 / P1 | Contatori richiesti |
| --- | --- | --- | --- |
| primo passo spento (`if not urg:` → `if True:`, con `len(urg)` ancora scritto): la divisione torna in un passo | `dividi4.py`, `_pezzi` | 0 / 0 | tutti sopra zero (`due passi con lavoro urgente` 162) |
| seme ignorato, sempre 1 | `dividi4.py`, `dividi` | 0 / 0 | tutti sopra zero |
| a parità di VCPL vince l'ultimo `XSEND` più **tardi** | `compila4.py:91` | 0 / 0 | tutti sopra zero |
| si sposta la FPGA più **svelta** | `compila4.py:166` | 0 / 0 | tutti sopra zero (`alberi spostati` 6) |
| controprova: scelto il VCPL più lungo | `compila4.py:102` | **149** / 0 | preso |

Perché conta: i programmi restano giusti, ma P7 e P8 misurano proprio queste regole. Col primo passo spento (`unpasso.py`, PicoRV32, F 2, 4 × 3) il
rapporto scrive ancora "urgenti 897" e "urgenti 795", i candidati a uno e due passi sono gli stessi seme per seme, e `confronto_passi.py` dice
"576 contro 576, +0.0 %: NON COSTANO" senza aver misurato niente. Nel codice di oggi il primo passo c'è e funziona: manca la prova che lo difende.

**Correzione:** in `prove.py` controllare le regole sul risultato, e aggiungere i guasti 3.4, 3.7 e 3.8:
1. due passi: con istruzioni urgenti in più di k vertici, il carico urgente per core sta entro la tolleranza (o la parte dei vertici urgenti è quella del primo passo);
2. semi: su un circuito abbastanza grande semi diversi danno divisioni diverse;
3. scelta: lo scelto è il minimo di (VCPL, ultimo `XSEND`) fra i candidati, non solo del VCPL;
4. spostamento: la FPGA spostata per prima è quella col VCPL più alto prima dello spostamento.

Stesso buco, più piccolo: `--osserva` che ignora le memorie (`morti.py:22`) passa P4 e 300 semi di P2; P4 osserva solo un registro.

## MEDI

### M1. Il controllo del programma finito non finisce mai con un `SEND` verso un core che non esiste (`controlla4.py:224-235`)
Il ciclo `while (x, y) != (xd, yd)` segue i salti con `% NX`, `% NY`: se il numero del core è ≥ NX·NY, `yd` non si raggiunge mai e l'insieme `fili`
cresce senza fine. Il controllo giusto ("SEND verso un core non dichiarato") c'è, ma alla riga 234, **dopo** il ciclo.
- Prova (`loop.py`): seme 3, primo `SEND` cambiato verso il core 12 su un toro da 12. Dopo 5 secondi non ha risposto (fermato dall'allarme). Senza tetto: 8,4 GB in circa 30 secondi.
- Non esce un programma sbagliato, ma un errore del compilatore diventa una macchina senza memoria, che può fermare anche le altre misure.
- **Correzione:** guardare `v['core'] not in cores` prima del ciclo, scrivere l'errore e saltare l'istruzione. Aggiungere questo guasto a P6.

### M2. Se un processo muore, il compilatore resta appeso per sempre (`compila4.py:217-218`, anche `232-233`, `249-250`; `fronte.py:117-118`)
`multiprocessing.Pool` rimette un processo nuovo al posto di quello morto ma perde il suo lavoro: `imap_unordered` aspetta per sempre, senza errore.
- Prova (`appeso.py`): PicoRV32, F 2, 3 semi; il processo del seme 2 riceve SIGKILL, come fa il sistema quando finisce la memoria. Escono i 4
  candidati dei semi 1 e 3, poi niente: fermo dopo 30 secondi, contro 1-2 secondi di una compilazione intera.
- È un caso vero: ogni processo del 64 core usa circa 3,6 GB su 16 (`/tmp/log/p7-n4.log`), e KaHyPar 1.3.7 in certi casi si ferma con un errore di memoria (`dividi.py`, commento r. 195).
- **Correzione:** `concurrent.futures.ProcessPoolExecutor` (dà `BrokenProcessPool` se un processo muore), con un messaggio che dice FPGA e seme.

## BASSI

### B1. Se la compilazione fallisce resta il programma della corsa prima (`compila4.py:185-187`)
Si puliscono i candidati in `NOME.lavoro/`, non `NOME.fnxp.json`, `.bin` e `.rapporto.json`; `NOME.tolti.txt` invece si riscrive.
- Prova: `a1` compilato bene, poi di nuovo `--uscita a1` con `--R 64 --Rn 16`: "NON COMPILATO", uscita 1, ma `a1.fnxp.json` è quello di prima; `esegui.py ... a1`
  risponde "UGUALE all'interprete". Uno script che non guarda l'uscita (come `/tmp/v4/catena.sh`) proverebbe il programma vecchio.
- **Correzione:** togliere i tre file all'inizio di `compila_su_disco`.

### B2. Il controllo a parte non guarda le larghezze (`w`) di ingressi, registri e uscite (`controlla4.py:108-140`, `292-297`)
- Prova (`fuzz.py`): 550 larghezze cambiate di 1 nel documento, 550 volte "0 errori"; in 260 casi il modello poi si ferma o dà un valore diverso. È l'unico
  campo del documento che sfugge spesso. Restano 3 casi con il core di una memoria mai usata spostato in un core che non c'è.
- Pesa poco: il modello se ne accorge quando il programma gira. Su un chip che non si esegue intero (P8) non lo vede nessuno.
- **Correzione:** confrontare `w` con il FNX-W (`W.stato`, `W.ingressi`, `W.uscite`) e il core delle memorie con i core dichiarati.

## La correzione del piano dopo il giro 6 (§3.6, P5, P6): giusta
- §3.6 "gruppi interi di `dividi.Grafo` (una catena di riporto, tutte le `LLD`/`LST` di una memoria)": è quello che fa `dividi.Grafo` (r. 49-58), e
  `registri4.py:225` e `:238` spostano gruppi interi e mai quelli con una memoria.
- P5 punto 2 (riporto): `controlla4.py:200-201` lo pretende da un registro scritto nello stesso core; un `SEND` lo azzera (r. 238).
- P6: "catena di riporto spezzata" e "una `LLD` in un altro core" presi dal controllo a parte da solo, 22 e 29 programmi su 60 semi (114 e 144 nel registro dell'autore su 300).

## Il piano §3, passo per passo
| Passo | Esito |
| --- | --- |
| 3.1 stato morto, `--osserva`, nomi tolti, chip senza uscite vere | fatto; uguale a `togli_morti.py` |
| 3.2 fronte comune | fatto; stesse istruzioni della fase 2 su 300 circuiti e a 5 × 5, 6 × 6, 10 × 10. Una divisione rifatta libera la prende P1 (68 su 100) |
| 3.3 parole non lette, numero fisso | fatto; il guasto "numero dalla posizione" lo prende P5 da solo |
| 3.4 due passi, memorie in 1 su N, toro pieno | fatto; N 1-8 e tori strani (1 × 7, 5 × 3) giusti; 32.769 parole in un core rifiutate. Prova mancante: A1 |
| 3.5 tempi | fatto |
| 3.6 registri in due parti, due rimedi, 8 giri | fatto |
| 3.7 scelta | fatto; prova mancante sulla parità: A1 |
| 3.8 spostamento | fatto; prova mancante: A1 |
| 3.9 documento, controllo a ogni compilazione | fatto; M1 e B2 |

## Gli "specialist", uno dopo l'altro
- **Prove:** A1. **Affidabilità e trasversale:** M1, M2, B1. **Contratto (ISA v2, documento):** B2; nessuna regola dell'ISA violata nei programmi usciti.
- **Correttezza del controllo a parte:** con istruzioni, valori iniziali, posti, caselle o tabelle guastati, nessun programma diverso è passato pulito, tranne i casi di B2.
- **Prestazioni:** niente. **Sicurezza:** niente (programma locale; `pickle` solo su file propri). **Manutenzione, semplificazione:** niente di serio.
- **Migrazioni, macchine a stati, interfaccia:** non c'entrano. **Gate edits:** none, i file sono tutti nuovi.

`Pre-Landing Review: 5 issues (1 alto, 4 informativi)`
