# Revisione gstack `review` dei risultati "quanto scambio si nasconde con V = 1", giro 2 (22/12/2026)

**Esito: NON PULITO.** 0 critici, 0 alti, 2 medi, 3 bassi, tutti con la prova. Nessun file del lavoro cambiato da me.

I periodi scritti sono giusti e raggiungibili, e la risposta "sì, si recupera" resta. I due medi vanno a favore: **lo sfasamento fra le FPGA non serve**, e **le parole che nessuno legge non costano niente** se vanno in un lotto a parte.

- **Skill:** gstack `review`, "full review" con `--all-specialists`, commit `2f06fd95` (lavoro intero: `HEAD~1` e `HEAD`).
- **Specialisti fatti da me, uno dopo l'altro**, senza altri agenti: prove, manutenzione, prestazioni, semplificazione, stati, affidabilità, sicurezza, controllo incrociato, casi limite. Contratti API, dati e grafica: niente da guardare.
- **Diverso dalla skill:** script `gstack-*`, registro e telemetria non eseguiti; delle liste degli specialisti ho usato i temi, senza rileggerle voce per voce. Il revisore esterno (`04b`) è un lavoro a parte: non l'ho letto.

## Cosa ho verificato / cosa NON ho verificato
**Verificato (eseguito qui, script in `/tmp/rev-gs2`):**
| Controllo | Risultato |
| --- | --- |
| Limite sulle parole rifatto in un altro modo (`limite_mio.py`: tutti i cammini `XRCV` → `XSEND`, poi punto fisso), X 2.666 | uguale: 4.173 / 4.174 / 4.177; un ciclo sotto, il conto non si ferma più |
| `XRCV` fuori dai 96 core con lavoro (a0) | 0 in tutte le 8 FPGA |
| Prova RTL con trasporto 2.300, troppo lento apposta | "NON TORNA", uscita 1: adesso `tutto.sh` si ferma |
| `conto.awk` e `prove.py` rieseguiti | identici a `conto.txt` e `prove.txt` |
| Numeri di `RISULTATI.md` §1-§4 contro `risultati/` e `scartato/` | tornano, tranne i rilievi qui sotto |
| Catena più lunga del lavoro urgente | 1.494-1.850 cicli: torna |
| "Fermo fino a X circa 2.000" (a0) | con X 2.000 il periodo è 4.205 contro 4.161: torna |

**Non verificato:** compilazioni e divisioni rifatte da capo; `tutto.sh` dall'inizio alla fine; `controlla.py` sui 6 file salvati (rieseguito solo sui miei 3 calendari di M1); le corse RTL salvate, tranne quella con il trasporto sbagliato apposta.

## MEDI
### M1. "Regge solo perché la FPGA 3 sta sempre avanti; se tutte partissero insieme il periodo sarebbe 5.958 / 5.692 / 6.033" è falso
`RISULTATI.md` §2; `insieme.py` (`tratta` chiama sempre con `fasi=True`).

**Perché.** Quei numeri sono i calendari fatti **per** lo sfasamento, letti senza. Se le scadenze si trattano dall'inizio senza sfasamento (`Scambio.tratta(..., fasi=False)`, c'è già nel codice), il periodo è lo stesso o più corto.

**Prova** (`fermi2.py`, 7 lotti per coppia, 25 giri; X 1.700 con 12 giri):
| | a0 | a1 | a2 |
| --- | --- | --- | --- |
| X 2.666, scritto come periodo senza sfasamento | 5.958 | 5.692 | 6.033 |
| **X 2.666, trattato senza sfasamento** | **4.671** | **4.729** | **4.660** |
| X 2.666, risultato dichiarato (con sfasamento) | 4.718 | 4.896 | 4.647 |
| X 1.700, trattato senza / dichiarato | 4.183 / 4.161 | 4.648 / 4.640 | 4.343 / 4.325 |

I tre calendari a X 2.666 passano `controlla.py` (`CONTROLLO: OK`, 0 lotti in ritardo, tutto nei limiti) e l'RTL con trasporto 2.032: 4.671,0 / 4.729,0 / 4.660,0 cicli, **0 pause**, scambio più lungo 2.591 / 2.620 / 2.527, sempre sotto X.

**Effetto.**
- a1 lento scende da 4.896 a 4.729: scambio nascosto 97 % (non 90), resta perso 1,9 % (non 5,5). a0 lento: 78 % e 14,1 %.
- Senza sfasamento vale la regola semplice del contratto (ISA-v4 §5.4), e torna vero il "0 pause" del piano: il compilatore v4 non deve gestire le fasi.

**Correzione:** in `insieme.py` provare anche `fasi=False` e tenere il P più piccolo; rifare tabelle, §2 e "le FPGA sfasate" fra le tre cose che servono.

### M2. "Serve anche non mandare le parole che nessuno legge" è falso: basta un lotto in più per coppia
`RISULTATI.md` §2 e decisione in §3 (0,5 g su 1,5); `scambio.py`, `con_non_lette`.

**Perché.** `con_non_lette` le mette nei lotti che ci sono già, e quelle partite tardi ritardano una scadenza vera. Ma nessun `XRCV` le legge: in un lotto tutto loro la scadenza può essere la fine del periodo (ISA-v4 §5.2: "non più tardi del primo `XRCV` che lo legge", e qui non ce n'è).

**Prova** (`nonlette.py`, gli stessi calendari dichiarati, 20.165 parole):
| Lento | a0 | a1 | a2 |
| --- | --- | --- | --- |
| Scritto in `RISULTATI.md` | 5.149 | 5.549 | 5.172 |
| **RTL con il lotto in più, trasporto 2.032** | **4.718,0** | **4.896,0** | **4.647,0** |
| Lotti per verso, al più (limite 64) | 56 | 35 | 56 |

Cioè gli stessi periodi di quando non si mandano. Col trasporto veloce, solo conto: anche lì in tempo, con almeno 3.090 cicli di margine.

**Effetto.** Il pezzo da 0,5 g non serve per arrivare a questi numeri: la decisione costa **1 g in più**, non 1,5. Resta un risparmio sul filo, sotto l'1 % (`gstack/03b`, rilievo 3).
**Attenzione:** la FPGA che manda la fermata ha altri 9 lotti: 56 + 9 = 65, uno sopra il limite. Lì una coppia deve farne uno di meno.
**Correzione:** togliere "serve anche" e i numeri 5.149... / 4.696..., oppure dire che valgono solo senza il lotto in più; portare la stima a 1 g.

## BASSI
- **B1. §4: 2.666 parole è il conto con quelle non lette, ma il periodo 5.080 è senza.** Per FPGA che riceve (`dentro.py`): tutte al più 2.666, lette al più 2.463. Quindi circa 2.525 cicli invece di 2.700, e circa 7.600 invece di 7.800.
- **B2. Il limite vale anche solo con queste `XRCV`, non detto.** §3 scrive "vale con queste divisioni"; `limite.py` r. 1 dice anche "e queste XRCV". Con una `XRCV` in ogni core che legge, a0 scende da 4.173 a 4.146 (`tutti.py`). Correzione: aggiungere tre parole.
- **B3. "Voce D serve con qualunque trasporto" non ha il numero.** Col trasporto veloce, se la FPGA 3 non pesasse deciderebbe la seconda: 4.161 → 4.049, 4.640 → 4.185, 4.325 → 4.108 (`periodo-a*.txt`), cioè al più il 3 / 10 / 5 %. Correzione: scriverlo accanto ai 3 g.

## Punti confermati, corretti, aperti
| Stato | Punti |
| --- | --- |
| **Confermati** | periodi del §1 raggiungibili; limite nuovo; causa (lavoro urgente ammucchiato) e rimedio (divisione in due passi); tabella della sensibilità |
| **Corretti dal giro 1** (`03`) | A1 (limite sulle parole), M1 (effetto a parità di divisione), B1-B5 |
| **Corretti dal giro 1** (`03b`) | 1 (FPGA 3), 2 (quota nascosta), 4 (96 core), 6 (trasporto con più lotti), 7 (frasi) |
| **Corretti a metà** | `03b` 3: il testo ora dice che le parole non lette sono fuori, ma la conclusione è sbagliata (M2). `03b` 5: tolto "V = 2 è l'unico modo", manca la dipendenza dalle `XRCV` (B2) |
| **Aperti** | M1, M2, B1, B2, B3 |
