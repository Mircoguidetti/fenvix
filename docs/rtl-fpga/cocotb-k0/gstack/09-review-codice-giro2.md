# 09: review sul codice e sui risultati di K0 (cocotb), giro 2 (23/12/2026)

- **Skill:** gstack `review` 1.113.3.0, non modificata. Revisore nuovo, sola lettura (scritto solo questo file). **Bersaglio:** commit `8d13fa82`, base `HEAD~2` (`8db71281`), con attenzione a `HEAD~1..HEAD`. Nessuna PR.

## Esito: PULITO. Critici 0, alti 0, medi 0, bassi 5

Pre-Landing Review: 5 issues (0 critical, 5 informational). Gate edits: none (`gstack-gate-diff`: 1 elencato, 0 da leggere).
Il numero di K0 (36,6 e 36,3 µs) e le prove P1-P10 reggono. Quattro bassi su cinque sono frasi di `RISULTATI.md`.

## Rilievi
**B1. BASSO (10/10): "46,6 e 56,3 µs, cioè 11,5 e 23,3 in più" non torna con la tabella della stessa pagina.** `RISULTATI.md` r. 69.
- Chi legge fa 46,6 − 36,6 = **10,0** e 56,3 − 36,3 = **20,0**. I numeri 11,5 e 23,3 sono giusti, ma sono contati contro le
  sole prime 3 ripetizioni del chip, che danno 35,0 e 33,0 µs (conto mio dai due csv). La pagina non lo dice.
- Nasce dalla correzione del giro 1 (medie per ripetizione). Correzione: aggiungere "sulle stesse 3 ripetizioni".

**B2. BASSO (9/10): il "circa 10%" del motore è riferito alla cosa sbagliata.** `RISULTATI.md` r. 70-71.
- "Il di più non è spiegato [...] ne viene in media circa il 10%": si legge 10% **del di più**.
- Nel rapporto 08 (M2) è il 10% di **tutta** la differenza davanti al guscio: 2,7 s su 26,7, cioè 4,4 µs su 42,9.
  Messi contro il di più di questa pagina (11,5-23,3 µs), 4,4 µs sarebbero dal 19 al 38%.
- Correzione: "il motore pesa in media circa il 10% di quei 46-56 µs". La causa resta non dimostrata, come è scritto.

**B3. BASSO (8/10): "al massimo 4 µs" è smentito dalla tabella.** `RISULTATI.md` r. 83 e 93.
- 4,0 e 3,8 sono medie. Le singole corse arrivano a 4,6 (r. 55) e la mediana della serie 1 è 4,30 (`analisi_awk-serie1.txt`).
- "Tetto" vuol dire un'altra cosa: dentro c'è anche il chip in reset. Con 4,6 µs lr10 fa 2,77 invece di 2,80: effetto piccolo.
- Correzione: "circa 4 µs, chip in reset compreso".

**B4. BASSO (10/10): la serie incompleta è rifiutata solo da `analisi.py`, non da `analisi.awk`.** `analisi.awk` r. 5-8.
- Prova: con la sola prima ripetizione della serie 1, `analisi.py` esce con 1 ("serie incompleta"); `analisi.awk` esce con 0
  e scrive "cocotb, banco (modo 1) 48.50". `RISULTATI.md` r. 111 dice "serie incomplete rifiutate", senza eccezioni.
- Con `rifai.sh` non succede: `analisi.py` viene prima e ferma tutto. Le due serie nel ramo sono complete.
- Correzione: stesso controllo sulle corse in awk, oppure scrivere che lo fa solo `analisi.py`.

**B5. BASSO (9/10): il `prove.txt` di adesso non viene da `rifai.sh` da zero.** `RISULTATI.md` r. 18.
- Le corse sono delle 14:51-14:55, su eseguibili costruiti alle 14:28-14:29; `macchina.txt` è delle 14:34. `rifai.sh` r. 10
  rifiuta una cartella che esiste e r. 24 riscrive `macchina.txt`: quindi è stato lanciato `k0.py prove` da solo.
- La corsa da zero c'è stata, ma con il codice prima delle correzioni: il nuovo P3 e i due nuovi P9 non ne facevano parte.
  Nessun effetto sull'esito: `costruisci` non è cambiato. Correzione: dirlo in una riga.

## Domanda 1: i rilievi del giro 1 sono corretti davvero? Sì

| Rilievo | Controllo |
| --- | --- |
| gstack B1, esterno M1 ("solo clock") | corretto: si toglie solo l'avvio, dentro c'è il chip in reset (0,7 µs). Resta la parola "al massimo": B3 |
| gstack B2 (scambio chip/guscio) | corretto. Rifatto lo scambio con collegamenti a `obj-vpi-*`: i due nuovi P9 non passano; con quelli veri passano |
| gstack B3, esterno B2 (media fuori intervallo) e B3 (parentesi) | corretti: ogni media sta fra il suo minimo e il suo massimo, nelle due serie |
| gstack B4 (serie interrotta) | corretto in `analisi.py`: rifiuta 11 corse, 46 corse e file vuoto. Manca in awk: B4 |
| esterno M2 (motore) | corretto: dice che il motore è già tolto e che la causa non è dimostrata. Frase da sistemare: B2 |
| esterno B1 (P3 con chip morto) | corretto: con uscite sempre a 0 dà 0 accessi e impronta `86a788c90e22c4a5`, e P3 non lo accetta. I tre valori attesi sono quelli di `rotto-uvm17` in G0 |

## Domanda 2: errori nuovi nel codice? Nessuno trovato

`corsa_base` senza `+FNXM` è usata solo da P9. Il numero principale non cambia con le medie nuove.
`CORSE` in `analisi.py` è uguale alle ripetizioni di `MISURE` in `k0.py`.

## Domanda 3: `RISULTATI.md` dice il vero? Sì, tranne B1-B5

- `analisi.py` e `analisi.awk` rilanciati: 4 uscite su 4 identiche a quelle nel ramo. Rifatto anche con un conto mio.
- Tornano: tutte le righe delle due tabelle, gli intervalli, 17,2-31,6 s, il 5%, "2-3 volte" (2,3 e 2,8), l'1% dei due
  orologi, 38,2 e 34,2, lr10, 1,85-2,16. `prove.txt` e `macchina.txt` sono uguali a quelli di `k0-rifatto/lav/`.
- Nota, non un rilievo: "un risveglio per ciclo (28-30 µs)" porta solo la velocità della serie 1; la 2 dà 2,12 / 2,06 / 1,83.

## Come ho seguito la skill
- **Lettura trasversale: fatta da me**, non posso lanciare agenti. È più debole del lettore separato che la skill chiede.
- **Voce esterna della skill: non disponibile** (Codex non installato). Sezioni lette: tutte quelle indicate, meno
  `shared-code-reuse` (nessun rilievo saltato in passato).
- **Non fatto:** avvio, registro, telemetria, correzioni, commit, push, GitHub. **Scope Check: CLEAN**, diff letto tutto.
- **NON verificato:** P1-P10 per intero (riletto `prove.txt`, rifatti solo i due P9 nuovi), nessuna corsa di cocotb, nessuna
  misura di tempo rifatta; gli 0,7 µs e il 10% del motore li ho presi dai rapporti 07 e 08. Prove in `/tmp/rev-cod2-gstack/`.
