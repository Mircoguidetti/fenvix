# Revisione 3 (gstack `review`, full review, `--all-specialists`): risultati e programmi dei riporti spezzati (23/12/2026)

Letti: tutti i file nuovi, i 18 file di `risultati/`, il codice agganciato, i documenti pubblicati citati. Specialisti fatti in fila da un solo revisore: sicurezza, prove, prestazioni, manutenzione, semplificazione, macchine a stati, contratti, dati, trasversale, casi limite.
Saltati: preambolo, telemetria, domande, agenti; Codex non è installato. Prove in `/tmp/rip-rev3g`. Non rifatte le corse intere di sr1.

## Rilievi provati

**1. MEDIO. Per i due gruppi da 4 la correzione `con_catene` non basta, e la nota non lo dice** (In breve 5, §4 punto 3: parla solo dei "core separati").
I due gruppi usano `assegna_separati` (`vincolo.py`, variante `separati:isa` con nf 2). Sono il piano C di `registri/RISULTATI.md` §5 e, come "due corsie da 4 posti", il piano B di `../corsia-lr10/RISULTATI.md` §6.
*Prova* (`rimis.py sr1_k64_Lf2_s2 gruppi2 1 1 2`: stesso programma con `con_catene`, pochi giri): a lista 998, B 1 916, B 2 912, **1 legame spezzato corsia → corsia in tutti e tre**, `verifica` e `verifica_banchi` 0 errori. Il gruppo solo, stessa prova su Lf 4: 0 spezzati.
Chi rifà il 693 (o prova il piano B di lr10) con `con_catene` ottiene di nuovo un programma sbagliato, senza avviso.
*Correzione:* In breve 5: "non per i core separati **né per i due gruppi da 4** (1 legame sul Rocket piccolo, prima divisione)"; stessa aggiunta in §4 punto 3; in In breve 6: "se un giorno si usa il piano B di lr10 (due corsie da 4) serve prima l'assegnazione per catene".

**2. MEDIO. L'elenco dei numeri colpiti (§2) è incompleto: manca proprio il guadagno della forma scelta.**
*Prova* (`grep` sui documenti; 1656/674 = 2,457, 1656/666 = 2,486):
- `registri/RISULTATI.md`: **2,46×** (r. 68, Lf 4, la forma scelta) e **2,49×** (r. 46); Lf 4 contro due gruppi **+2,8%** (r. 65 e 249), cioè parte del "sono alla pari" che viene prima della scelta di Lf 4; 2,817, 2,696 e 2,772 µs (r. 238, 248); +2,6% (r. 243); 5.564 letture (r. 164).
- `RISULTATO.md`: 2,69× e 1,61× (r. 142, invio fuso); 2,39× (r. 174); "1,24-1,78×" a lista (r. 156: l'1,78× è il 929 di Rocket piccolo Lf 4, non il 1,78× dei separati già in elenco); 11,4% (r. 164); la diagnosi 637 su 997 (r. 158); 2,7× (r. 177, PicoRV32 k 4).
- Posto sbagliato: 2,73× e 1,58× del PicoRV32 k 4 non stanno in "Migliore di oggi" né in §4 (lì c'è "2,7-4,3×"): stanno nella tabella di §3.
*Correzione:* aggiungerli alle righe di §2 e scrivere "e ogni numero ricavato da questi VCPL". In In breve 6: la scelta di Lf 4 è per il margine, **dopo** aver visto i due gruppi alla pari con numeri in parte colpiti (674, 693); il margine misurato (0,399 contro 0,087 ns) non cambia.

**3. MEDIO. La rimisura di §4 non è la più piccola, e il punto 1 non funziona per tutti i chip.**
- *Il punto 1 è lavoro doppio.* `conta_riporti.py` rifà la corsa intera, quindi contare costa quanto rimisurare. Rocket grande e Rocket a 6 core (gruppo, banchi, Lf 2 e Lf 4, corsa corta): 563,7 + 556,1 + 1.068,1 + 1.247,0 s = **57 minuti** solo per contare (campo `secondi` dei `vincolo-*.json`).
  Rimisurare subito con `con_catene` risponde a tutte e due le domande: dove non c'è niente di spezzato i numeri escono uguali. *Prova:* `pieno.py m1_k16_Lf2_s2`, opzioni piene, `con_catene`: 200 / 200 / 160, tutti i campi uguali al pubblicato, 11 s.
- *16 PicoRV32 non si può contare nella "sola forma scelta".* Non c'è un `vincolo-m16*` né un `da-capo-m16*` pubblicato e il programma si ferma. *Prova:* stesso caso su m1 k 4, `--vincolo gruppo`: `FileNotFoundError … vincolo-m1_k4_Lf2_s2-gruppo-n4.json` dopo 23 s, nessun risultato. Vale anche per Rocket piccolo Lf 4 (lì serve `--da-capo`).
- *I chip non ci sono:* `/tmp/br1`, `/tmp/br6`, `/tmp/multi16` mancano e il README dice come rifare solo i due già contati.
- *Lf 2 non è la forma scelta* (non regge i 250 MHz, `registri` §1): il 666 non serve a nessuna decisione aperta, contro il punto 4 della nota.
*Correzione:* un passo solo: "gruppo, `isa`, banchi, **Lf 4**, con `con_catene`, contando i legami sul calendario finale: Rocket piccolo (circa 6 minuti), poi Rocket grande (9) e a 6 core (21). VCPL uguale al pubblicato = era a posto. Lf 2 e i due gruppi solo se si riapre quella scelta (per i due gruppi vedi rilievo 1)". Aggiungere dove si rifanno gli altri chip (`corsia-calendario/README.md` r. 19).

**4. BASSO. 948 e 880 (Rocket piccolo Lf 4, da capo) non sono pubblicati.** Nel `.json` hanno `"pubblicato": false`; in §1 stanno nella tabella senza segno, e la nota dice "tutti i calendari pubblicati" e "14 corse uguali in ogni numero". *Prova:* `grep -w 948` in `corsia-calendario/` trova solo due passi intermedi di un'altra corsa (Lf 2).
Nelle 3 prove da capo il confronto è sul testo pubblicato (VCPL B 2, letture, uscite), non sui VCPL a ogni passo. *Correzione:* un segno su quelle due colonne; in §5 "11 corse in ogni numero, 3 prove da capo nel testo pubblicato; 88 calendari, di cui 6 (lista e B 1 delle prove da capo) senza confronto diretto".

**5. BASSO. "Va messa in `verifica`" (§3) così non si può fare.** `verifica(P, R, modo, vcpl)` non riceve il programma `W`, e `Piano` non lo tiene (`grep "\.W" calendario.py`: niente): i nodi hanno solo il numero dell'istruzione. *Correzione:* "in `misura_fpga`, accanto a ogni chiamata di `verifica`, dove `W` c'è".

**6. BASSO. `prova_conto.py` non si può rifare dal README:** chiede PEZZI, VECCHIO.pkl e NUOVO.pkl e il README non dice dove sono né come si fanno (il vecchio nasce solo con il codice di prima della correzione). *Correzione:* una riga con l'origine dei tre file e la loro impronta.

**7. BASSO. In §6 la "rilettura da un revisore nuovo: 0 / 0 / 0 / 1" non ha un rapporto** in `gstack/` (ci sono solo 01-04) e non si sa qual era il basso. *Correzione:* aggiungere il rapporto o una riga con il rilievo.

## Controllato, regge
- **Tabella di §1:** tutte le righe uguali ai `.json` (VCPL, legami, catene, direzione, cicli sbagliati), anche 8 e 15 per i separati e 3, 7, 1 con `con_catene`. `errori_di_verifica` e `errori_di_verifica_banchi` vuoti su tutti.
- **Il conto:** rifatto con un mio programma (catene per visita del grafo, direzioni comprese) sugli 88 `.tsv`: uguale. `conta.sh` rilanciato: identico a `conto-awk.txt`.
- **`prova_esegui.py`** rilanciata: 200 + 20 cicli, 0 valori diversi. **`trova_danno.py`**, 1.100 cicli: 1 sbagliato a gruppo (ciclo 1088) e 7 a separati (primo 29), come nel file.
- **Le tre verifiche (§3): vero.** `verifica` guarda archi, posti, rete, arrivi, VCPL; `verifica_banchi` posti, porte, banchi, registri; nessuna legge i riporti. `prova_da_capo.py` dà agli arrivi un valore atteso di 16 bit (`valore(z.x, 16)`, riporto 0) e sceglie l'istruzione dal numero di letture, non dal chip.
- **`con_catene` sul gruppo funziona da fuori:** Rocket piccolo Lf 4 (937 / 937 / 890 con pochi giri) e PicoRV32 k 4: 0 spezzati, 0 errori.
- **§2, il resto:** 14 righe di Rocket piccolo e 4 di PicoRV32 k 4; r. 228 di O8 e r. 199 di LR10 citano 1.831. Nessun altro documento di `docs/rtl-fpga` cita i VCPL colpiti.
- **"La raccomandazione sulla corsia non cambia": regge.** 2.200 e 1.933 sono le mediane di corse a gruppo, Lf 4, con catene intere, ricontrollate da `ricontrolla.py` (voce "riporto", provata con un guasto). Resta fuori solo il suo piano B (rilievo 1).
- **Chip:** impronte `c85b82ce…` e `5bacdd29…`; ricetta del PicoRV32 nel README rifatta: file identico. Nessun file di altri cambiato (`git status`), nessun segreto.
- **Specialisti:** nessun altro difetto. L'`exec` in `conta_riporti.py` lavora solo su un file del repo e ha un `assert`; le corse fallite fermano `corri.sh`.

Pre-Landing Review: 7 rilievi. Gate edits: none (solo `noqa` sugli import). Rilievi: CRITICO 0, ALTO 0, MEDIO 3, BASSO 4.

NON PULITO: CRITICO 0, ALTO 0, MEDIO 3, BASSO 4
