Esito: PULITO. 0 / 0 / 0 / 3

Revisore esterno, giro 2, sul piano `../PIANO.md`. Ho ricevuto solo i file e la domanda. Il rapporto `02` dell'altra revisione non l'ho letto; `01` e `01b` sì.
**Risposta:** sì, dal piano si può scrivere codice giusto. Con le prove del §4 non ho trovato nessun modo di far passare un risultato sbagliato. Restano tre punti bassi: due fermano la compilazione, il terzo lascia un buco piccolo in P7.

## Cosa ho verificato
Letti: piano, CORSIA-v4, ISA-v4, `PIANO-v4.md` r. 475-540, e il codice riusato del §2 (di `corsia.cpp` grafo, calendario e ricerca, non la parte finale).
Le prove sono in `/tmp/rev02b`, ognuna sotto il minuto. **Non sono del tutto indipendenti:** partono da una copia del prototipo del giro 1 (`/tmp/rev01b/proto.py`), con semi e casi miei.
- **2.456 circuiti a caso** con la corsia (`f.py`, semi da 200.000, 300.001 e 400.000; tori, N, L, Lf, Sc a caso), 12 Vcycle: tutti accettati dai controlli, registri, memorie e uscite uguali all'interprete del FNX-IR.
  Ingressi letti dalla corsia in 2.097, `XSEND` dalla corsia in 1.708, istruzioni di riporto nella corsia in 1.327.
- **2.000 circuiti a caso senza corsia** (`c.py`, il caso `--no-lane`, che il giro 1 non aveva eseguito): documento `isa` = 4 con `XRCV` e `XSEND` nel calendario e la priorità corretta, accettato da `modello_v4.Programma` e `carica4.Caricatore`, 10 Vcycle uguali all'interprete. Nessun valore calcolato e mai letto.
- **PicoRV32**, toro 4 × 4, con i registri normali scelti togliendo la corsia come dice il §3.6: VCPL 206 (ricerca corta), 20 Vcycle con ingressi a caso uguali.
- **Le correzioni del giro 1 sono nel piano:** `scegli` senza corsia, ricerca sul grafo con ingressi e uscite, controlli v4 per `--no-lane`, prima le letture e poi le scritture, interprete in P7, 24.000 cicli, prove da metà corsa.
- **Contratto e piano d'accordo** su: ciclo 33, `XSEND` a t + L, K12, 16 banchi, scadenza al primo `XRCV`, costanti in `init`.
- **P5:** se `con_catene` aggiunge istruzioni, senza di lei almeno un legame resta spezzato, perché unisce solo istruzioni legate da un riporto. Il criterio è giusto.

## Cosa NON ho verificato
- Rocket piccolo: il suo FNX-IR non è su questa macchina. Quindi non so se tutti i suoi programmi stanno nei limiti.
- P7 con Verilator, P8 con `corsia.v`, il firmware intero: non lanciati.
- `schedule.cpp`, `verify_program.py`, `fast_run.py`: non esistono ancora. Le stime in ore e la memoria: non provate.

## Rilievi

### B1. BASSO: "il piano senza la corsia" non dice che cosa tenere (r. 26 e r. 47)
- `registri4.scegli` usa i nodi anche per sapere quando un valore viene letto l'ultima volta (`_vite`, r. 36-61). Un `SEND` verso la corsia è una lettura nel core normale; uno dalla corsia è un arrivo nel core normale.
- **Prova** (`a.py`, PicoRV32 4 × 4, seme 2):
  - tolti tutti i nodi che toccano la corsia: `KeyError (11, 192)`, l'arrivo dalla corsia non ha un registro;
  - tolti solo i nodi che stanno nella corsia: `KeyError (16, 205)`;
  - tolti i calcoli della corsia, tenuti gli `invio` che ne escono, e i `SEND` verso la corsia contati solo come letture: giusto, VCPL 206.
- **Le prove lo prendono** (`d.py`): tolti i `SEND` verso la corsia, il PicoRV32 si ferma con "K9: due scritture in volo su (0, 7)". Su 200 circuiti a caso 155 sono rifiutati, 45 accettati con valori giusti, 0 accettati con valori sbagliati.
- **Correzione**, da scrivere in §3.6: "si tolgono calcoli, `scrivi`, `copia` e `XSEND` della corsia; restano gli `invio` dalla corsia ai core; i `SEND` verso la corsia restano solo come letture. Le copie nei core normali di uno stato che sta nella corsia restano".

### B2. BASSO: in P7 "tutti i bit di registri" ne può saltare 17 sul Rocket (r. 66)
- `Interprete.stato()` lascia fuori i registri `interno` (`fase1/fnxir/interprete.py`, `stato`). `confronto.py` fa lo stesso (`Mappa`), e non li mette nella lista dei nomi mai confrontati.
- **Prova:** Rocket piccolo, 719 registri ma 702 confrontati (`fase1/risultati/rocket-piccolo-programma.txt`): 17 mancano e nessuna lista lo dice. Sul PicoRV32 sono 0 (nessun `interno` in `pico.fnx`).
- **Che cosa lo limita:** un errore lì di solito arriva a un altro registro, e il controllo §3.9 (b) guarda ogni posto di stato. Ma P7 serve a non fidarsi del controllo.
- **Correzione:** leggere i registri per numero, `rif.R[i]`, come fa già `compilatore-v4/esegui_grande.py` in `verita`. P7 scrive quanti ne ha confrontati e non passa se non sono 719 (Rocket) e 142 (PicoRV32, stato tenuto).

### B3. BASSO: `insieme_veloce` "com'è" si ferma se tutto il circuito può andare nella corsia (r. 28, §3.3)
- **Prova** (`e.py`, toro 2 × 1): 200 circuiti a caso senza uscite, 11 si fermano con `ValueError: max() iterable argument is empty` in `luce-giro4/corsia/corsia.py` r. 216. Gli stessi 200 con le uscite: 0.
- Visto solo senza uscite, quindi solo con `--keep-dead-state`: se lo stato morto si toglie, `morti.togli` rifiuta già questi circuiti (`g.py`). I due chip di C5a hanno uscite. Non esce nessun programma sbagliato.
- **Correzione:** in `search.py`, se non resta nessun nodo nei core normali si parte dall'insieme vuoto, o si dice il motivo. Un caso in P2.

## Nota sul voto
PULITO vuol dire zero critici e zero alti. Con soli bassi basta correggere il testo del piano. Il rischio che resta è il Rocket piccolo, che nessun revisore ha potuto compilare: conviene provarlo per primo, prima di P2 e P4.
