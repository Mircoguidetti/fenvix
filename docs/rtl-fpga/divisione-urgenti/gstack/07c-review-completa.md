# Revisione gstack `review` dei risultati, giro 3 completato (23/12/2026)

**Esito: NON PULITO.** 0 critici / 0 alti / **1 medio** / 5 bassi. L'esito della regola ("non vale") resta giusto. È sbagliata una conclusione del §4: alzare X, come chiede il piano, **non** fa peggio. Con X = 2.770 l'RTL dà 4.418 cicli invece di 4.441.

Completa `07-review.md`: qui la skill è stata letta per intero (l'elenco di cosa resta fuori è in fondo). Un solo revisore, senza altri agenti, senza telemetria, senza rete. Nessuna correzione applicata. Script e uscite in `/tmp/rg7c`.
Sotto, R = `RISULTATI.md`, T = `lab/rtl-fpga/divisione-urgenti/tutto.sh`.

## Rilievi
**M1 (MEDIO). "Rifatto con X = 2.800 il calendario viene 4.501, peggio" porta a una conclusione sbagliata.** (R r. 94)
- Il piano (r. 43) dice: se l'RTL è più lungo di P, "X era troppo corto e si alza". R prova un valore solo, 2.800, e tiene 4.441.
- Prova: `insieme.py` e poi `rtl_quota.py` (trasporto 2.047) su `rc-a0`, seme 2, lento. I due calendari nuovi passano `controlla.py`: "CONTROLLO: OK", 0 in ritardo.

| X | Calendario | RTL |
| --- | --- | --- |
| 2.717 (R) | 4.360 | 4.441 |
| 2.740 | 4.396 | 4.465,2, non torna |
| **2.770** | **4.418** | **4.418,0, torna** |
| 2.800 (R) | 4.501 (rifatto: uguale) | non provato |

- Che cosa cambia: a0 lento, "il migliore di 4" 4.418 (−5,0 % contro oggi, non −4,5); in media −3,6 % (non −3,5); contro ieri 4.418-4.440 (non 4.437-4.441); media dei 9 semi 4.481 (non 4.483, sempre −4,3 %); contro la cieca 3 −4,0 % (non −3,5); limite di a0 con X = 2.770: 4.310.
- Che cosa non cambia: la regola del §4 usa il seme scelto FPGA per FPGA (4.487, dove l'RTL torna) e la mediana (4.445). Resta "non vale".
- Correzione: salvare le uscite di X = 2.740 e 2.770 e scrivere "alzando X a 2.770 il calendario e l'RTL danno 4.418", poi aggiornare quei numeri. Oppure tenere 4.441 e scrivere che con X = 2.770 si scende a 4.418.
  Togliere "peggio". Riscrivere anche "X non è stato alzato, come diceva il piano": sembra che il piano dicesse di non alzarlo.

**B1 (BASSO). Il limite di oggi è dato con un X diverso, senza dirlo.** (R r. 69)
- La frase dice "Vale con X = 2.717" e poi che oggi "ha un limite più basso (4.173 / 4.174 / 4.177)". Quei tre numeri sono con X = 2.666, seme 1 (`quota-scambio/risultati/limite-a*.txt`).
- Prova: `limite.py` su `oggi-a2`, seme 1: 4.177 con X = 2.666, **4.228** con X = 2.717. A parità di X, in a2 il limite di oggi è più alto di quello della nuova (4.209), non più basso.
- Correzione: aggiungere "(con il suo X, 2.666)" e "a parità di X, in a2 no: 4.228".

**B2 (BASSO). La testa di T non elenca due cose che non rifà.** (T r. 3-4; R r. 99 rimanda lì)
- `risultati/rc-a0/s2-X2800-prova.txt`: cercando "2800" in T, LEGGIMI e programmi non esce niente. Il comando non è scritto nemmeno nel file.
- Il controllo dei pesi su due divisioni non viste (`divisioni/pesi.txt`, righe `pg-a0` e `c2-a0`; PIANO r. 34): T r. 15 passa a `pesi.py` solo `a0`.
- Correzione: aggiungerle all'elenco, coi comandi. Quello di X = 2.800 è: `insieme.py CARTELLA/rc-a0 USCITA --div 'CARTELLA/rc-a0/s2-%.pkl' --X 2800`.

**B3 (BASSO). `limite.py` non è stato fatto su ogni caso, e R non lo dice fra i cambi.** (PIANO r. 44, §3.7: "Controlli finali su ogni caso: `controlla.py`, `limite.py`, `rtl_quota.py`")
- Prova: in `risultati/` ci sono 5 file `limite-*`, tutti di `rc`. Manca anche `rc-a1/limite-s2.txt`, che T r. 40 farebbe. L'RTL parziale (37 su 88) è dichiarato, questo no.
- Correzione: una riga nel §4 di R.

**B4 (BASSO). Il rimedio "esce dalla lista", ma nella lista c'è ancora.** (R r. 81; PIANO r. 51)
- Prova: `quota-scambio/RISULTATI.md` r. 88-90 lo dà ancora come primo rimedio da fare, con −9 % e −6 / −12 / −5 %, e il punto 2 dipende da lui ("e il punto 1 non basta"). Nessun rimando a questo lavoro.
- Correzione: scrivere lì "fatto il 23/12: non vale", col rimando, e togliere la condizione dal punto 2.

**B5 (BASSO). Se T si interrompe durante la prima strada, quando riparte la salta.** (T r. 13: `[ -s "$D/n1.log" ] ||`)
- Prova: la r. 13 vera, con un `n1.log` che ha solo la prima riga ("oggi: ..."): non rifà niente, uscita 0, il "giro 1" manca. È da lì che viene il 72.737 del §2. Gli altri passi guardano il file finito, non il log.
- Correzione: `grep -qs "^giro 1" "$D/n1.log" ||`.

## Le tre correzioni dopo il giro 3
| Correzione | Esito |
| --- | --- |
| `fuori_limiti` in T (r. 28-30) | **giusta.** Codice vero su `oggi-a2/s2-X2666` con 50 letture spostate apposta: 26 errori, 23 in ritardo, **si ferma, uscita 1**. Sui due file veri fuori limite prosegue. Si ferma anche con solo errori, solo ritardi (1, 10, 23), file vuoto o troncato |
| Frase su X = 2.717 nel §2 | giusta: da X 1.746 a 2.717 (971 cicli) il limite sale di 971 / 971 / 970. Ma vedi B1 |
| Riga su X = 2.800 nel §4 | il numero è giusto (file rifatto: uguale, tolti i secondi). La conclusione no: M1 |

## Piano contro fatto (`plan-completion.md`)
| Voce del piano | Stato |
| --- | --- |
| §3.1 grafo di oggi, contatori insieme | FATTO |
| §3.2 due passi, 3 giri | CAMBIATO: fermata dopo 1 giro, poi piano B; dichiarato |
| §3.2 pesi in istruzioni, controllo su 2 divisioni non viste | FATTO (`pesi.txt`), ma vedi B2 |
| §3.3 conto svelto | FATTO |
| §3.4 compilazione corta uguale a quella di oggi | FATTO: 8 FPGA su 8 |
| §3.5 tre cieche, tre corse finali, la migliore compilata, a0-a2, 3 semi | FATTO: passa `rc` (35.473 contro 37.025 e 38.705) e la cieca 2 (km1 113.373, il più basso) |
| §3.6 X rifatto, RTL che decide, X da alzare | **PARZIALE: X non alzato (M1)** |
| §3.7 tre controlli su ogni caso | PARZIALE: `controlla.py` 88 su 88, RTL 37 su 88 (dichiarato), `limite.py` solo 5 (B3) |
| §4 regola letta in ordine | FATTO, rifatta: "non vale" |
| §4 su a1 e a2 la cieca che vince su a0 | CAMBIATO: usata la 2 invece della 3; dichiarato |
| §4 il rimedio si toglie dalla lista | **NON FATTO (B4)** |
| §5 controlli e guasto apposta | FATTO (`prove.txt`, `uguale-a-prepara-a1.txt`) |

Conto: 7 fatte, 2 cambiate, 2 parziali, 1 non fatta. Niente fuori dal piano. La regola è nel commit `70d1698c` delle 01:05, prima dei risultati della divisione nuova, e `PIANO.md` non è cambiato dopo.

## Voci delle liste
| Lista e voce | Vale qui? | Esito |
| --- | --- | --- |
| **Controlli generali**: SQL, HTML, uscite di LLM, prompt, async, colonne, interfaccia, finestre di tempo | no | |
| corse fra processi | sì | niente: un file per processo |
| comandi di shell da testo esterno | sì | niente: percorsi dati da noi |
| valori e stati nuovi seguiti in ogni lettore ("NON STA", asterisco, `RTL:`) | sì | niente: `confronto.py`, `conto.awk` e T d'accordo |
| controlli allentati (gate) | sì | `gstack-gate-diff`: 1 elencato, 1 letto (`noqa: E402` in `prove.py`), non è un rilievo. `fuori_limiti` stringe, non allenta |
| soglie scritte insieme ai risultati | sì | niente: la regola è nel commit prima dei risultati della divisione nuova |
| classi di approvazione, parole vietate | no | nessuna lista nel repo; il controllo delle classi non è partito (vedi in fondo) |
| completezza | sì | M1, B3 |
| prove legate al tempo, tasti contati, CI e pacchetti | no | |
| tipi ai confini (testo e numeri) | sì | niente: 4441.0 letto uguale nei due conti |
| abitudini del repo, documenti rimasti vecchi | sì | B4 |
| valori vuoti, ordine delle chiamate, condizioni allargate | sì | B5; X vuoto si ferma (uscita 2) |
| ricerca dello stesso errore altrove | sì | M1: è l'unico caso su 37 con l'RTL più lungo; B5: gli altri passi sono a posto |
| **Prove (testing)**: casi negativi, bordi, semi fissati, isolamento | sì | niente: guasto apposta e 30 grafi con seme |
| **Affidabilità**: errori nascosti, lavori a metà, conti | sì | B5; 88 controlli, 704 "errori 0" |
| **Trasversale**: testo, piano e dati insieme | sì | M1, B1, B2, B3 |
| **Manutenzione**: codice morto, numeri, commenti vecchi | sì | B2; il resto solo stile |
| **Semplificazione, codice in comune** (solo consigli) | sì | `csr` è scritta due volte (`grafo.py`, `sposta_urgenti.py`), 4 righe: non conviene |
| **Prestazioni** | in parte | niente; database, pagine e async non ci sono |
| **Sicurezza, mirata** (soldi, accessi, segreti) | in parte | niente: 0 €, nessun ingresso da fuori; i pickle sono nostri |
| **Migrazione dati, contratto API, stati, grafica** | no | |
| **Casi limite** | sì | B5, e le prove su `fuori_limiti` |
| **Prove dal vivo (4.7)** | sì | `fuori_limiti`, X vuoto, r. 13, X = 2.740 / 2.770 / 2.800, 2 prove RTL |

## Rifatto qui
`confronto.txt` e `conto.txt`: uguali. Casi peggiori dei 24 (235 / 1.120 / 250 / 3.331 / 49): uguali. Percentuali di R (testa, §1, §3, §4): tornano. Core v4 uguale a `5ce5786d`; `fase2/compilatore` e `fase2/motore` uguali a `924dc4a9`.

## Non letto o non fatto
- **Skill:** non letti i file `.tmpl` (i modelli da cui nascono quelli letti) e le parti di `qa` per il browser e per il rapporto. Lette ma senza oggetto: grafica, commenti dei bot, formato dei TODO.
- **Non lanciati:** agenti specialisti e revisore dei casi limite separato (vietati dal compito: fatti in fila da un revisore solo), Codex (non installato), diario delle revisioni, lezioni passate, coda delle versioni, `slop:diff`. `gstack-approval-classes` non ha letto la base ("nothing was checked").
- **Codice usato da fuori:** letti `controlla.py`, `verifica.py`, `insieme.py`, `limite.py`, `rtl_quota.py`; non `scambio.py`, `rete.py`, `ridividi.py`, `lista.cpp`, `otto.py`, il core v4.
- **Non rifatti:** divisioni, compilazioni, `prove.py`, gli 88 controlli salvati, le 37 prove RTL salvate, `tutto.sh` da capo. L'RTL con X = 2.800 non è stato provato.
