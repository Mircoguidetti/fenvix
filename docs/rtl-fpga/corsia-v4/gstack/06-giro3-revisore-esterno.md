# Giro 3, revisore esterno (23/12/2026)

Istanza di Claude nuova: ha ricevuto solo file e domanda, e non ha letto gli altri pareri in `gstack/`.

**Voti: 0 critici, 0 alti, 0 medi, 4 bassi. Esito: PULITO.**

## Cosa ho rifatto
- `prove.py` P1-P6: tutte passano, numeri uguali a `risultati.txt` (17 s). `conta_salvati.py`: numeri uguali (109 e 27, 160 e 223, 1.751 e 2.181).
- **Prova mia che P2 non fa:** P2 scrive ogni registro una volta sola. Ho fatto 24 programmi a caso con 3 registri per banco, quindi **riscritti** di
  continuo, tenendo solo le istruzioni che `controlla()` accetta (K1-K12, K10 compreso), con i `SEND` dei core normali in arrivo. Valori attesi calcolati dal
  testo (§3, §5) con l'`alu` di `modello_v4.py`, confrontati con `corsia.v` in Verilator: 8.702 uscite con ciclo, registro, valore e riporto, **0 diverse**.
  Copre solo la corsia: i messaggi verso i core normali e la pausa nel Verilog non ci sono ancora (il testo lo dice).
- Pausa minima (§6): rifatto il conto a mano (ritardi L ... L + hmax sul toro, Lf + Sc dalla corsia): la formula è giusta, hmax + 6 con Sc 4 e hmax + 5 con Sc 5.
- `XSEND` negli ultimi cicli del periodo, con s + L oltre VCPL: `fnx4_raccolta.sv` lo regge (`rel > 0` fa partire il passo nel periodo dopo).
- Registro 21: oggi rende 0 (`fnx4_macchina.sv`, `default` del `case`). Il core 2.047 sta negli 11 bit di indirizzo dell'host e del `SEND`.
- Riporti: nel compilatore (`legalizza.py` r. 243-294) il riporto nasce sempre da `ADD`, `ADDC`, `SUB` o `SUBB`. K10 non rifiuta programmi suoi.

## Rilievi

**B1. BASSO. Alcune regole tolte dai controlli non le vede nessuna prova.** Il testo in testa dice "se si toglie una regola dai controlli una prova se ne accorge (55 cambi su 55)".
Vero per i 55 cambi scelti, non in generale. Ho cambiato `corsia_isa.py` in memoria, un cambio alla volta, e rifatto P1, P4 e P5. Questi passano tutti:
- `'k': (0, 15)` → `(0, 0xFFF)`: `SHL #16` accettato, e `corsia.v` usa solo `b1[3:0]`, quindi sposta di 0;
- `'w': (1, 16)` → `(0, 16)`;
- `v['rd'] < m['R']` tolto dal K7 dei core normali: `SEND` dalla corsia al registro 2.048 o oltre;
- `SOMME` con in più `GETC` e `MUX`: il K10 accetta un riporto scritto da loro;
- i salti in y tolti da `salti()`: il K8 sbaglia gli arrivi dal toro;
- nel K13, `0 <= v`, `0 <= r` e `0 <= x` tolti da `init` e `tabella`: valori negativi accettati.

P2 e P3 non aiutano: P2 usa solo programmi giusti, P3 non chiama `controlla`. I controlli di oggi sono giusti: manca la prova che li protegge.
*Correzione:* un guasto in P5 per ognuno e i cambi in `CAMBI`. Nel testo: "55 cambi provati, tutti visti".

**B2. BASSO. K1 non mette un tetto a Lf e Sc.** Due casi:
- **Lf ≥ L con un `XSEND` nella corsia.** `controlla` accetta Lf 14 e 20 con L 14 (eseguito: risponde 0). Il §5 dice "la raccolta aspetta L cicli per tutti": il passo parte a s + L + 1
  (`atterra` = `r_via[DP + L - 1]`, poi `ta > p_quando`), ma il valore esce da `corsia.v` a s + Lf + 1. Con Lf 20 sono s + 15 contro s + 21: la coda è vuota.
- **Campi del registro 21 larghi 8 bit.** `controlla_circuito` con Lf 260 e Sc 4 accetta un circuito con Lf 4 e Sc 5: 260 | 4 << 8 = 4 | 5 << 8 = 0x504 (eseguito).

Con i valori scelti (Lf 4, Sc 4, L 14) non succede.
*Correzione:* K1: 2 ≤ Lf < L, 1 ≤ Sc ≤ 255, Pc ≤ 4.096 (oltre, l'indirizzo "posto · 8.192" del §8 si sovrappone).

**B3. BASSO. Il testo non dice a C7 come distinguere un `SEND` da un `XSEND` all'uscita di `corsia.v`.** Escono sulle stesse uscite: `ps[1] <= ... (op1 == 23 || op1 == 24)`, un solo `sv`, e il codice non
esce. Un `XSEND #16` dà `sdst` = 1, come un `SEND` al core 1. Il §10 (g) parla solo del registro di arrivo su `wa`. Il modo c'è già senza toccare il circuito: in un `SEND` valido
`wa` è 1.792-2.047 (K7), in un `XSEND` è 0 perché i bit di `rd` devono valere 0 (K2). Visto nella prova mia: 721 `XSEND`, tutti con `wa` = 0.
*Correzione:* una riga nel §10 C7: "`sv` vale per tutti e due; è un `SEND` se `wa[10:8]` = 7, un `XSEND` se `wa` = 0".

**B4. BASSO. `leggi_corsie` (K13) accetta valori che non sono interi.** Eseguito: passano `init` [[3, 1.5]], `init` [[3.5, 1]], `tabella` di 0.5, `fpga` 0.0 e `fpga` true (preso come FPGA 1).
Il testo chiede "valore da 16 bit". Il compilatore non li scrive, quindi serve solo contro un file rotto.
*Correzione:* `type(x) is int` su `fpga`, `init`, `tabella` e `posti`.

## Cosa non ho verificato
Il collegamento fra corsia e core normali, la pausa con la corsia, la raccolta con un core in più e la lettura dell'host: il Verilog non c'è. Il testo lo dichiara. I 250 MHz li ho solo letti in `registri/RISULTATI.md` §5
(+0,399 ns, Lf 4): Vivado non rifatto.

## Conclusione
Nessun programma accettato dai controlli dà un valore sbagliato su `corsia.v` nelle prove fatte. Regole, codifica, ritardi e pausa sono coerenti con l'ISA v4 e con il Verilog. C2, C3 e C7 possono partire.
