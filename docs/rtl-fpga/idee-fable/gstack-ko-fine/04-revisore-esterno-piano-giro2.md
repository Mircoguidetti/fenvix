# Revisore esterno del piano `PIANO-KO-FINE.md`, giro 2 (21/12/2026)

Domanda: il piano è corretto e completo per misurare in modo onesto ed equo se il knock-out più fine porta il
guadagno da 1,095 a 1,15 con 266 core?

Cosa ho fatto: ho letto il piano (versione con le correzioni del giro 1), `RISULTATI-RISVEGLIO.md`,
`gstack-ko-fine/02-revisore-esterno-piano.md`, `knockout.py`, `risveglio.py`, `due_rocket.py`,
`base_stesso_compilatore.py`, `banda_host.py`. Ho letto `risultati/risveglio.json` e `test3-knockout.json` con
piccoli script Python e ho fatto girare `knockout.knockout` su un FNX-IR piccolo, fuori dal repo (`/tmp/rev2/`).
Nessuna misura sul chip: i `.fnx` non ci sono. Nessun file del repo modificato, tranne questo rapporto.

## Rilievi

### 1. ALTO: la regola del lascia-uno-fuori non può vedere le costanti dove deve nascere la maggior parte del guadagno

Regola (r. 85-88): VIVA solo se, nel lascia-uno-fuori, i carichi con almeno una rottura non sono più di quelli del
metodo di oggi a grana di istanza.

Prova, da `risveglio.json` (chi sveglia ogni istanza delle 16 di W; A e B non svegliano niente per come è fatto S):

- 5 istanze sono svegliate da **un solo** carico su 10: `wrapped_error_device` (C5), `intsource` (C2),
  `TLBroadcastTracker_1` (C7), `fpmu` (C1), `ptw` (C3).
- Metodo di oggi, lascia-uno-fuori: un carico rompe se sveglia un'istanza che nessuno degli altri 9 sveglia.
  Risultato dello script: **rompono C1, C2, C3, C5, C7 (5 su 10)**.
- Metodo fine: lasciando fuori C3, le costanti di `ptw` si imparano da 9 carichi in cui `ptw` dorme; le porte di
  `ptw` che C3 cambia sono valori nati in `ptw`, quindi costanti anche nel metodo fine, e C3 le rompe. Lo stesso
  per C1, C2, C5, C7. Quindi questi 5 carichi rompono **per forza** in tutti e due i metodi: sui 5 il confronto
  finisce sempre pari, qualunque cosa faccia il metodo fine.
- Le costanti che entrano nel guadagno finale per `ptw` si imparano **con** C3 (passo 2). Il lascia-uno-fuori su C3
  prova un altro insieme (quello senza C3); nessun altro carico fa lavorare `ptw`. Quindi le costanti finali dentro
  queste 5 istanze non sono mai provate su un carico tenuto fuori che le faccia lavorare, e la regola non lo può
  vedere.

Quanto pesano (costo L2 su A, `test3-knockout.json` `AB_misura.top20`; fuori dalla top20 preso 0 come minimo e 44
come massimo): le 5 istanze valgono 2.001-2.045 su 2.796-3.060 di W, cioè **65-73%**. Per 1,15 serve togliere
circa il 60% delle istruzioni di W (r. 13); le altre 11 istanze valgono al più il 27-35%. Quindi un VIVA poggerebbe
per almeno metà su costanti mai provate fuori campione, e la regola lo darebbe VIVA lo stesso (basta che A, B, C0,
C4, C6, C8 non rompano niente). La divisione del guadagno in due parti del passo 5b (r. 76-77) c'è, ma non entra
nella regola di decisione. È lo stesso rilievo ALTO del giro 1, solo spostato: ora è riportato, non deciso.

Correzione possibile (da decidere): VIVA contato solo con le costanti delle istanze provate fuori campione da
almeno un carico (le 11 svegliate da 2 o più carichi); il guadagno con le 5 istanze a un solo carico vale come
tetto, oppure serve un secondo carico per ognuna di quelle funzioni.

### 2. MEDIO: una `memr` messa a costante passata in `radici_in_piu` non resta nel chip e non va all'host

Il piano (r. 45-46 e 56-57) dice che una `memr` messa a costante si passa in `radici_in_piu`, "resta calcolata nel
chip e diventa uscita", usando `knockout.knockout` "così com'è" (r. 47). Il codice fa il contrario:
`knockout.py` r. 211 (`if v in costanti or v in ingr: continue`) salta una radice che è anche costante, e r. 258
crea l'uscita `__ingresso_host` solo per `x not in costanti`.

Prova (`/tmp/rev2/memr.py`, FNX-IR con una memoria `w/ram`, un puntatore e una `memr` %6 messa a costante e passata
in `radici_in_piu`): il risultato non ha nessuna `memr` e nessuna uscita `__ingresso_host`; al posto di %6 c'è
`const 8 #0`. Quindi la `memr` sparisce dal chip e l'host non la riceve: non si potrebbe controllare quel valore,
i bit per ciclo risultano più bassi e il guadagno conta come tolta logica che il piano stesso dice di tenere. Il
passo 4 non lo vede: `confronta` guarda solo le uscite dell'originale (r. 284). Quante `memr` di W sono costanti
non l'ho verificato (servono i `.fnx`): l'effetto può essere da zero in su.

Correzione: le `memr` non vanno messe fra le costanti date a `knockout` (restano normali nel chip, e il loro valore
si conta come ingresso per l'host), oppure il codice nuovo le gestisce a parte, con una prova piccola.

## Controllati e giusti

- `knockout.py` r. 21-22 e `due_rocket.py` r. 20 caricano compilatore e convertitore dalla propria cartella: il piano B
  con `ko_fine.py` copiato nella copia a parte è corretto; `base_stesso_compilatore.py`, `knockout.py`,
  `risveglio.py` esistono al commit `559e3dca` (aggiunti lì o prima, `git log`).
- Registri di W messi a costante: non sono più radici (`knockout.py` r. 206 li mette in pila, r. 211 li salta).
- Stessa pulizia per intero, S' e varianti F2, e base S'-F2 contro intero-F2: corretto ed equo.
- Bit per l'host: con S erano 1.892 bit per ciclo, quota PCIe 2-5% stretti, 20-50% a parole da 64
  (`banda-host.txt`); c'è margine, e il piano li conta. Che con il metodo fine restino nel margine non l'ho
  verificato.

## Esito

**NON PULITO**: 0 CRITICO, 1 ALTO (rilievo 1), 1 MEDIO (rilievo 2).
