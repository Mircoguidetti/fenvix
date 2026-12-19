# Revisore esterno, ISA v2, giro 3 (19/12/2026)

Revisore: un'altra istanza di Claude, con solo i file e la domanda (Codex non è installato).
Domanda: le righe cambiate in `git diff e929807..bbf1b28` (tabelle "Revisione" escluse) sono vere e coerenti con il
resto? File letti: `contratti/ISA.md` (in cima, §1, §4, §7, §9), `ISA.md` v1 (`git show dbf4e7d:...`),
`n4-memoria/RISULTATI-A4-A2.md`, `n4-memoria/N4-MEMORIA.md`, `n4-memoria/BANCO-DIVISO.md`, `PIANO-v4.md`,
`controllo-piano/CONTROLLO.md`, `contratti/isa.csv`. Non ho letto i file in `n4-memoria/gstack/`.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO)

## Controlli fatti, senza rilievi

- Citazioni "v1 r. 38-40" e "v2 r. 49-51" (`N4-MEMORIA.md` r. 51 e 147): `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md`
  ha "## 1. Macchina" a r. 30, la frase "R, W, P, L ... W ≤ 32.768 ... nuova versione dell'ISA" a r. 38-40; nell'`ISA.md`
  di oggi la stessa frase è a r. 49-51 (`grep -n "W ≤ 32.768"` → r. 50). Giuste.
- "`ISA.md` v1 §4" (`N4-MEMORIA.md` r. 68, `RISULTATI-A4-A2.md` r. 104): v1 r. 123 "una porta di scrittura dalla rete,
  oltre a quella della pipeline". Giusto; le altre citazioni v1 del file (r. 123, 124-125, 126) tornano con la v1.
- "contratto v1" / "`ISA.md` v1" in `RISULTATI-A4-A2.md` r. 102, 127, 131: coerenti con la tabella A2 (varianti 2-2d con
  2 scritture nello stesso banco: 8 BRAM, 2d a 210 / 252).
- "nelle forme provate" in `ISA.md` §4 r. 142 e §9: coerente con `RISULTATI-A4-A2.md` (8 BRAM in tutte le forme
  sintetizzate con 2 scritture e un clock solo; la variante 4 a frequenza doppia non sintetizzata).
- RIPORTATO in cima a `ISA.md` (r. 33-34): coerente con `BANCO-DIVISO.md` r. 17-22 (un revisore con allocatore avido,
  l'altro con riallocazione 0-1.791 / 1.792-2.047 e modello di riferimento, stesse uscite).
- `isa.csv`: `LLD` usa 58-37 e 14-0 (liberi 36-15), `LST` usa 47-15 e 14-0 (liberi 58-48); `ISA.md` v2 §7 r. 180
  prevede campi in più pezzi. Tornano con `N4-MEMORIA.md` r. 147-148.

## Rilievi

### MEDIO 1. La nota sul numero di versione in `ISA.md` §9 riporta male `PIANO-v4.md`

`ISA.md` r. 218-220: "`PIANO-v4.md` e `controllo-piano/CONTROLLO.md` (decisione D4) chiamavano "ISA v2" / `isa` = 2 lo
scambio sovrapposto ...; ora `isa` = 2 è il banco diviso, e il prossimo cambio prende `isa` = 3."

Prova: `git show bbf1b28:docs/rtl-fpga/PIANO-v4.md | sed -n 396p` dice, per la regola degli ingressi nel giro di N
Vcycle: "Il cambio alza la versione (campo `isa` = 2: ISA.md r. 5 e r. 175, ...); nel piano "ISA v2" resta il nome
dell'ISA dello scambio sovrapposto, che quando arriva prende il numero dopo". Quindi nel piano `isa` = 2 era già dato
a un altro cambio (la regola degli ingressi, non ancora scritta: `ISA.md` r. 161 dice ancora "Un ingresso non scritto
per un ciclo è un errore"), e lo scambio sovrapposto aveva già il numero dopo (3). `CONTROLLO.md` (r. 165, 208-209,
361) dice solo "ISA v2", mai `isa` = 2 (`grep -n "isa\` = " CONTROLLO.md`: nessuna riga).

Conseguenza: la nota non dice che il banco diviso prende il numero che il piano dava alla regola degli ingressi, e chi
legge `PIANO-v4.md` r. 396 scriverebbe `isa` = 2 per quella regola, lo stesso numero del banco diviso. La regola "il
prossimo cambio prende `isa` = 3" resta giusta, ma la frase sulla fonte è sbagliata e manca il cambio che collide.
Correzione proposta: scrivere che `PIANO-v4.md` r. 396 dava `isa` = 2 alla regola degli ingressi (giro di N Vcycle) e
il numero dopo allo scambio sovrapposto ("ISA v2" solo come nome, anche in `CONTROLLO.md` D4); ora quei due cambi
prendono 3 e il successivo; e passare la riga 396 al coordinatore insieme alle altre citazioni.

### BASSO 1. Una citazione "`ISA.md` §4" in `N4-MEMORIA.md` è rimasta senza "v1"

`N4-MEMORIA.md` r. 310: "con le 2 scritture di `ISA.md` §4 e un clock solo, nelle forme provate, 8 BRAM (210 / 252
core per FPGA)". Il §4 di oggi (v2, r. 137-142) ha sempre 2 scritture, ma in due memorie diverse, e dice 4 BRAM. Il
giro 2 ha messo "v1" nelle stesse frasi di r. 68 e di `RISULTATI-A4-A2.md`, non qui. La riga dopo (r. 311-312) parla
del banco diviso e della v2, quindi il senso si capisce: per questo BASSO. Correzione: "`ISA.md` v1 §4".
