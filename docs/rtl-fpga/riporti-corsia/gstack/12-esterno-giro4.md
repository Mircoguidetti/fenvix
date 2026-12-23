# Revisore esterno, giro 4 (23/12/2026)

Letti solo i file e la domanda; la cartella `gstack/` no. Prove in `/tmp/rip-rev6e`. Nessuna corsa di sr1, br1, br6 rilanciata.

## Rilievi provati

**BASSO 1. Il 1.058 del Rocket grande (§2) finisce fra i colpiti senza un conto.** `RISULTATI.md` dice colpite "tutte le colonne "A lista" e "Piano B 1"" del Rocket grande e mette fra i dubbi solo il B 3 (999).
Ma 999 sta nella colonna "Piano B 1" e la sua "A lista" è 1.058 (`corsia-calendario/RISULTATO.md` §3, riga `separati_da_gruppo` k 128). Tutti e due partono dal B 2 a gruppo 782, con 3.754 istruzioni nella corsia contro le 3.394 del
primo insieme; `risultati/b2.txt` lo segna "calendario nuovo: non contato". *Correzione:* "E il B 3 del Rocket grande (999, e il suo 1.058 a lista): non contati".

**BASSO 2. Il 487 dei 16 PicoRV32 è a posto, ma è messo fra i non contati.** §2 dice "a lista e B 1 a posto; il B 2 (...) non contato". `risultati/b2.txt` ha `m16_k128_Lf4_s4 separati:fuso B1 487 B2 487 stesso calendario`, e il primo
insieme ha 0 spezzati su 256: per la regola del documento anche quel B 2 è a 0. *Correzione:* "il B 2 dove è diverso dal B 1 (tra cui 1.838, 1.851 e 409) non contato".

## Cosa ho rifatto (tutto torna)

- **Conto mio** in Python sulle tabelle istruzione/core: 88 calendari e 22 primi calendari, stessi legami, catene e direzioni delle due tabelle del §1. `conta.sh` e `b2.sh` rilanciati: uguali ai file salvati.
- **Tabella del §1** contro i `.json`: VCPL, cicli sbagliati, `con_catene` (3, 7, 1 separati; 1 a due gruppi), errori di `verifica` e `verifica_banchi` (0), prova da capo "diverse 0". Impronte dei 5 chip uguali ai `.json` pubblicati.
- **B 2 uguale a B 1 = stesso calendario:** `affina` tiene un insieme nuovo solo se `v < migliore[0]`, quindi a pari VCPL rende la partenza. Giusto anche per i banchi e i due gruppi, che usano la stessa divisione.
- **Numeri colpiti:** 14 + 4 righe; 3 dei 5 casi "fuso più alto" sono del Rocket piccolo (rifatto dai `.json`); 11,4%, 637, 5.564, 2,37×, 1,87×, 2,03×, 1,53×; 1.831 in O8 r. 228 e in LR10 r. 199; r. 46 di `registri/`.
- **La rimisura proposta parte e basta:** `vincolo.py` da fuori con `con_catene`, sul PicoRV32 k 4 con i banchi. Lf 4: 1 legame spezzato prima, 0 dopo, su lista, B 1 e B 2 (239 → 236), 0 errori. Lf 2: 1 → 0 (235 → 236).
  Confrontare tutti i numeri e non solo il VCPL è giusto: cambiano anche i registri per banco. Tempi 6, 9 e 21 minuti: tornano con i registri pubblicati (6,5, 10 e 24 minuti di corsa intera).
- **Diff di `corsia-lr10/RISULTATI.md`:** giusto. Le mediane 2.200 e 1.933, 0,399 contro 0,087 e 2.029 → 2.027 hanno la loro fonte.

**Non rifatto:** le corse dei Rocket e `con_catene` sui Rocket (vietate o lunghe); letti solo i risultati salvati.

Critici 0, alti 0, medi 0, bassi 2.
PULITO (0 critici, 0 alti, 0 medi, 2 bassi)
