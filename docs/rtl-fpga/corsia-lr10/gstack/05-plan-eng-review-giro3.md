# 05 — `plan-eng-review`, giro 3, su `PIANO.md` e i programmi (23/12/2026)

**Come è stata eseguita:** letti per intero `SKILL.md`, `preamble.md`, `review-sections.md`, `checklist.md`; fatti preambolo, Scope Challenge, righe di realtà (`PLAN_REALITY` 7 su 7, 2 premesse non verificate: tempi e memoria a 420 core), le 4 sezioni, uscite.
Nessuna domanda: ogni scelta è "deciso da Claude, da rivedere". Non fatti: revisore esterno (a parte, come chiesto), griglie delle domande, aggiornamento di gstack e telemetria (li decide Mirco), ricerca sul web (il metodo è nel repo).
Commit 1335f0cc, bersagli non ancora nel git (`corsia_lr10.py` e `ricontrolla.py` delle 02:20, `esegui.sh` delle 02:21). Prove in `/tmp/g3`, un processo alla volta, al più 0,65 GB. Calendari veri usati: vecchi e **nuovi** della FPGA 5 e della FPGA 6 a 315 core; 4 piccoli (24 core) rifatti con il codice nuovo.

**Risposta:** i rilievi del giro 2 sono corretti; di uno (`esegui.sh`) manca un pezzo. `con_catene` è giusta e la voce `riporto` la controlla davvero. Numeri nuovi, seme 1: **FPGA 5 2.027** (era 2.029), **FPGA 6 2.541** (uguale: lì nessuna catena era spezzata).

## Confermati
- **`con_catene`.** Su tutte e 8 le FPGA chi fa un riporto è sempre `ADD`, `ADDC`, `SUB` o `SUBB`: mai una `SET`, una memoria o un valore di fuori, quindi nessuna catena resta a metà per colpa di `LLD`/`LST`. Catene: 1.680 (339 nella FPGA 5, 448 nella 2), la più lunga di 7 istruzioni.
  La chiusura rifatta da me con una visita del grafo dà lo stesso insieme in 24 prove su 24 (`catene.py`). Vale anche dentro `affina`: chiama il nome globale `CC.divisione_con_corsia`, già sostituito; la avvolge una volta sola (un processo per corsa); le compagne di catena sono già nella corsia, quindi `nuovi` non le ripropone.
- **Voce `riporto`.** FPGA 5 vecchia: `{'riporto': 2}`; FPGA 5 nuova, FPGA 6 vecchia e nuova: 0 errori in tutto. Non dà falsi allarmi.
- **Terzo modo, mio (`valori.py`): il calendario eseguito con valori veri**, V e C per core, con il `SEND` che azzera C, confrontato con W eseguito in fila: ogni risultato, stato nuovo, copia, `XSEND` e scrittura in memoria.
  FPGA 5 nuova: uguale con 6 serie di valori su 6. FPGA 6 nuova: 3 su 3. I 4 piccoli nuovi: 12 su 12. FPGA 5 vecchia: sbagliata in 2 serie su 3, proprio in %301087 e %393527; i 4 piccoli vecchi: tutti sbagliati (24-47 valori). La prova quindi vede il difetto, e il difetto non c'è più.
- **Guasti:** 15 presi su 15 sui calendari veri nuovi della FPGA 5 e della FPGA 6, compresi i due `stato` (scrittura e copia) e `riporto`. La regola "1 core su 4" morde: lo stesso calendario piccolo controllato con N 8 dà `{'memorie': 1}`.
- **Regola per decidere:** con 6 semi "serve" e "non serve" non si sovrappongono, e "non serve" ora si può raggiungere; è scritto che è cambiata dopo aver visto le FPGA 5 e 6. Rifatti: 331 → 420 senza corsia 0,959 / 1,050 / 0,995.
- **Resto del giro 2:** riga "A 331 / a 420" corretta; limite alto scritto; registri oltre il tetto; elenco delle voci; `esegui.sh` rifà la corsa se manca il calendario (provato: salta solo con tutti e due i file); `--senza` ora salva il calendario e il ricontrollo lo legge (provato: 0 errori, 747 = 747).
- **Tempo:** 5-6 ore vere tornano (a 420 core solo le FPGA 2 e 5 possono stare in coppia sotto 12,9 GB, STIMATO: circa 6).

## Da correggere
1. **BASSO (10/10) — `esegui.sh` r. 13, 15 e 16: tre buchi.** *Prova, su una copia:*
   - una forma che non sta (`4:2:4:1`, per `corsia_lr10.py` "è un risultato": `.json` con `errore`, niente `.pkl`) insieme a una buona: `FileNotFoundError ... p4-k2-N4-s1.pkl`, e la buona dopo non viene ricontrollata. In più quella corsa si rifà ogni volta;
   - r. 15 non passa opzioni, quindi le corse con `--migliora-affina 10` della regola 4 non si possono né fare né ricontrollare da qui (il file ha un altro nome: `...-migliora_affina10`);
   - r. 16 non usa `--o`: il ricontrollo resta solo a schermo (era nella correzione B3 del giro 2).

   *Correzione, provata* (forma che non sta + buona: messaggio e uscita 0; `MA=10`: corre, ricontrolla, la seconda volta salta), dalla r. 9 in poi:
   ```bash
   manca=() nomi=() fatti=()
   for c in "$@"; do
     IFS=: read -r p k N s <<< "$c"
     nome=p$p-k$k-N$N-s$s${SENZA:+-senza}${MA:+-migliora_affina$MA}; nomi+=("$nome")
     [ -e "risultati/$nome.json" ] && { [ -e "$DISEGNI/$nome.pkl" ] || grep -q '"errore"' "risultati/$nome.json"; } || manca+=("$c")
   done
   [ ${#manca[@]} = 0 ] || $PY corsia_lr10.py "$PEZZI" --o risultati --disegno "$DISEGNI" --proc "$PROC" ${SENZA:+--senza} ${MA:+--migliora-affina "$MA"} "${manca[@]}"
   for n in "${nomi[@]}"; do if [ -e "$DISEGNI/$n.pkl" ]; then fatti+=("$DISEGNI/$n.pkl"); else echo "$n: non sta, niente da ricontrollare"; fi; done
   [ ${#fatti[@]} = 0 ] || $PY ricontrolla.py "$PEZZI" "${fatti[@]}" --o "risultati/ricontrollo${SENZA:+-senza}${MA:+-ma$MA}.tsv"
   ```
   Il `.tsv` si riscrive a ogni chiamata: l'ultima va fatta con tutte le configurazioni.
2. **BASSO (9/10) — `PIANO.md` r. 86-87: il tempo non conta le corse della regola 4.** *Prova:* FPGA 6, 834 s per circa 160 calendari (12 + 12 + 4 + 30 × 4 + 12), cioè 5,2 s l'uno; con `--migliora-affina 10` sono circa 408, quindi 27 + 21 = **circa 49 minuti** a corsa (STIMATO).
   *Correzione:* aggiungere "più almeno 2 corse con `--migliora-affina 10` (315 e 420 core), circa 50 minuti l'una (STIMATO)".
3. **BASSO (10/10) — `PIANO.md` r. 96: "2 catene di riporto su 879" è sbagliato.** 879 sono i riporti; le catene della FPGA 5 sono 339 (contate). *Correzione:* "spezzava 2 riporti su 879 (339 catene) nella FPGA 5".

## Aperti (non sono errori provati)
- Regola 4: non dice quale VCPL entra nella regola se il numero rifatto con 10 giri cambia l'esito. Consiglio, da scrivere prima dei numeri a 420: "la regola usa le corse uguali per tutti; se il numero rifatto cambia l'esito, si scrive non deciso".
- I numeri già scritti in `corsia-calendario/` (PicoRV32, Rocket) usano la stessa `divisione_con_corsia` senza `con_catene`. Non misurato: i `.fnx` di quelle corse non sono più in `/tmp`. Va scritto lì accanto.
- Con la FPGA 6 a 2.541 la macchina del seme 1 a 315 core va al più 1,009 volte il 331 senza corsia (t_x 2,74). Le altre 6 FPGA a 315, tutte quelle a 420, i semi 2 e 3 e le corse senza corsia non sono finite.

## Uscite della skill
- Scope accettato com'è (2 programmi e uno script). Architettura 0, codice 1 (1), prove 0, prestazioni 1 (2), testo 1 (3). Flusso: `W → divisione O8 → con_catene → corsia → calendario → .pkl → ricontrolla (riporto) → tabelle`. Guasti muti: 0.
- Copertura: divisione, `affina`, 9 voci del ricontrollo, `--senza`, salto delle corse fatte: provati; forma che non sta e opzioni in `esegui.sh`: scoperti (1). Fuori: file di altri, Vivado, AWS. Compiti in fila: 1, 2, 3; **nessuna corsa va rifatta**. TODO: nessuno.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|---|---|---|---|---|---|
| Eng Review | `/plan-eng-review` | Architettura e prove | 3 | ISSUES OPEN | 3 rilievi, 0 guasti muti |

**VERDICT: PULITO** — CRITICO 0, ALTO 0, MEDIO 0, BASSO 3. Voce esterna: a parte.

NO UNRESOLVED DECISIONS
