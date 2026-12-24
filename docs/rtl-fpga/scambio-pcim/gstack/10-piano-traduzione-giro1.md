# Piano della traduzione, giro 1 (24/12/2026)

**Esito: PULITO. 0 critici, 0 alti, 0 medi, 3 bassi.** Piano: [PIANO-traduzione.md](../PIANO-traduzione.md). Voti e prove del revisore esterno sono i suoi.

**Skill gstack:** in questo giro non c'è un rapporto della skill `plan-eng-review`: la traduzione è partita con il solo revisore esterno pulito. La skill intera è stata fatta dopo, nel giro 2 (`gstack/12`), sul piano corretto.
**Revisore esterno:** un'altra istanza di Claude, nuova, con solo i file e la domanda (Codex non è installato).

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| L1 | la tabella dei nomi unisce due nomi in uno in qualche file (in `dirette.h` `camp` e `campanello`; `exchange_platform.c` ha già una sua funzione `wait_us`): il confronto automatico deve saperlo | `bell_address` e `bell_at`; `wait_us` nell'elenco `exceptions.py`, con gli altri casi, ognuno guardato a mano |
| L2 | il criterio "parole italiane rimaste" dimentica le parole delle trappole 1, 2 e 8-11 e i nomi del core | aggiunte al criterio; la lista intera dei nomi che restano è in `09-traduzione/unchanged.txt` e un nome fuori lista è un errore |
| L3 | le pagine grandi vere su GitHub possono girare solo dopo il push su `claude/agenti`: il lavoro non è riuscito finché non passano, e il piano non dice che cosa si fa se falliscono | scritto nel piano |

**Verificato da lui:** nessun nome nuovo è una parola riservata fra quelli della tabella; i 137 testi dei guasti ci sono una volta sola; i programmi non dipendono da `PYTHONHASHSEED`; i 13 metodi della trappola 8 sono giusti; `_parte` non ridefinisce niente.
**Sfuggito a lui e a noi, trovato dal compilatore:** `dentro` tradotto `inside`, che in SystemVerilog è riservata. È diventato `midway`.
