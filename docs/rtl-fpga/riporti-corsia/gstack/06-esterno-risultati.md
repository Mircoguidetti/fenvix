# Revisore esterno sui risultati (riporti-corsia, 23/12/2026)

Ho avuto solo i file e la domanda; non ho letto gli altri rapporti di questa cartella. Prove mie in `/tmp/rip-rev3e`. Nessun file del repo cambiato, tranne questo.

**Risposta:** il conto è giusto e le conclusioni principali reggono. L'elenco dei numeri colpiti (§2) è incompleto: mancano numeri pubblicati, tra cui il 2,46× della forma scelta.

## Rilievi

1. **MEDIO: §2 non elenca numeri che vengono dagli stessi calendari spezzati.** Le righe 2 e 3 della tabella danno un elenco chiuso (senza "tra cui"), quindi chi legge crede buoni quelli che mancano.
   - `corsia-calendario/registri/RISULTATI.md` r. 46: Rocket piccolo **2,49×** contro il compilatore di oggi (1.656/666 = 2,486). r. 68: **2,46×** con Lf 4 (1.656/674 = 2,457), cioè la forma scelta.
     r. 65 e 249: Lf 4 **+2,8%** sui due gruppi da 4 (693/674 = 1,028).
   - `corsia-calendario/RISULTATO.md` r. 142: con l'invio fuso **2,69×** (1.416/527) e **1,61×** (1.416/881). r. 174: 2,39×. §4 punto 1: i "637 dei 997 cicli" (`diagnosi-sr1-k64.txt`, calendario a lista del 997).
     §4 punto 5: l'estremo basso "2,7" di PicoRV32 (k 4). §6 punto 1: l'estremo 2,84× di "2,01-2,84×".
   - *Correzione:* aggiungere questi numeri alle righe 2 e 3 e scrivere la regola: "è colpito ogni numero calcolato da un VCPL con la corsia di Rocket piccolo o di PicoRV32 k 4".
2. **BASSO: due gruppi da 4, la correzione di lr10 non basta neanche lì, e non è scritto.** Il punto 5 e il §4.3 parlano solo dei core separati, ma i due gruppi (il piano C della corsia) usano lo stesso `assegna_separati`.
   - *Prova* (`catene.py`): insieme veloce di `sr1_k64_Lf2_s2-gruppi2-n4` (3 calendari su 3), catene chiuse e poi `assegna_separati` con 2 gruppi: resta **1 legame diviso** fra i due gruppi.
   - *Correzione:* nel punto 5 e nel §4.3 scrivere "core separati e due gruppi da 4".
3. **BASSO: r. 67 "Uno solo basta: il programma sbaglia" dice più della misura.** Le r. 13-14 dicono che non è verificato se quegli stati si presentano in un programma vero.
   - *Correzione:* "Uno solo basta a dire che il calendario non è equivalente al chip; se quello stato si presenta in un programma vero non è verificato".
4. **BASSO: `corri.sh` non si rifà con una cartella TSV nuova.** Salta le corse già in `risultati/` (che è nel repo), quindi la cartella resta vuota e il secondo conto si ferma.
   - *Prova:* `bash conta.sh /tmp/rip-rev3e/vuota` → `awk: cannot open ".../*.tsv"`, uscita 2. `corri.sh` non l'ho rilanciato (letto: `[ -e "$f" ] ||` e poi `conta.sh "$T"` con `set -e`).
   - *Correzione:* scrivere in `corri.sh` e nel README che per rifare tutto si svuota prima `risultati/`, oppure saltare la corsa solo se ci sono anche i suoi `.tsv`.

## Cosa ho rifatto (MISURATO)

- **Conto mio** (`mio.py`, senza `conta_riporti.py`) sugli 88 calendari: legami, spezzati, catene, direzione, lista dei legami rotti e istruzioni nella corsia uguali in 88 su 88. Chi dà il riporto è sempre ADD, ADDC, SUB o SUBB.
  PicoRV32 k 16: 0 istruzioni che leggono il riporto nella corsia.
- **Dati indipendenti per PicoRV32** (`rifai.py`): rifatte le corse k 16 e k 4 con un aggancio mio. 24 calendari, stessi VCPL, stessi core dei `.tsv`; spezzati contati dai `SEND`: 0, 1 e 2.
  Per Rocket piccolo i core vengono dai `.tsv` dell'autore (corse intere non rifatte); il programma l'ho ricompilato ed è uguale, istruzione per istruzione.
- **Danno, con un esecutore mio e altri stati a caso** (`sim.py`): Rocket piccolo 22 cicli sbagliati su 200 (documento: 26), 3 parole di stato come nel documento; 16 posti separati 41 su 200 (37). PicoRV32 k 4 0 su 500;
  con parole estreme 2 su 10.000 a gruppo e 68 su 10.000 a core separati (documento: 8 e 166 su 20.000).
- **`con_catene` sui core separati:** chiusura delle catene scritta da me: restano divisi 1 (PicoRV32 k 4), 3 (Rocket piccolo, Lf 2 e Lf 4) e 7 (16 posti), come nel documento.
- **Tabella §1** (`tab.py`): 27 righe su 30 uguali ai VCPL dei `.json` pubblicati; le altre 3 sono le prove da capo (pubblicato solo il B 2: 160, 666, 674, uguali). Spezzati, catene e cicli sbagliati uguali ai `.json` di `risultati/`. Le 14 righe di Rocket piccolo e le 4 di k 4 in `corsia-calendario` §3 ci sono. `conta.sh` ridà `conto-awk.txt`.
- **Verifiche che non vedono (§3), lette nel codice:** `verifica` non guarda i riporti; `prova_da_capo.py` usa altre operazioni con le stesse letture e dà 16 bit (riporto 0) agli arrivi. Giusto.
- **lr10:** `tutte.py` scrive un `.json` solo se `ricontrolla.py` dà 0 errori, e la voce "riporto" c'è (r. 121). 2.029 → 2.027 è nei rapporti di lr10 (`gstack/04`, `05`). La scelta di Lf 4 è per il margine di tempo (`registri/RISULTATI.md` §1): confermato.
- **Rimandi:** O8 r. 228 e lr10-fnxir r. 199 giusti. Circa 6 minuti per corsa: 378 s nel `.json` pubblicato di Lf 2 con i banchi.

Conteggi: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.

NON PULITO (0 critici, 0 alti, 1 medio, 3 bassi)
