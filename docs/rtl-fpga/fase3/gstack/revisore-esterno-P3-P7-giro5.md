# Revisore esterno, P3-P7 (core RTL, porta dell'host, prove, documenti), giro 5 (21/12/2026)

**Esito: PULITO** (zero CRITICO, zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1.

Commit rivisto: 906db119 (ramo `claude/agenti`). Ho ricevuto solo i file e la domanda. Nessun file del repo cambiato
tranne questo rapporto; niente commit né push. Copia del commit, programmi e log miei in `/tmp/rev-est-p8-giro5/`
(fuori dal repo): `repo/` (`git archive 906db119`), `costruito/` (librerie costruite da me, non in `banco/costruito/`),
`prog/guasti_miei.py`, `prog/guasti_miei2.py`, `prog/prova_prep.py`, `g1/` e `g2/` (copie con un guasto ciascuna), e i
log `n1.log`, `guasti-0.log`, `guasti-1.log`, `guasti-2.log`, `miei.log`, `miei2.log`, `prep-commit.log`, `prep-g1.log`,
`prep-g2.log`, `x_err_prep.log` (con `prog/x_err_prep.py`), `dirette.log`, `caso6.log`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054 di questa macchina, 21/12, sulla copia del commit):
  - letti `fnx_macchina.sv`, `fnx_core.sv`, `fnx_nodo.sv`, `fnx.vlt`, il banco dei registri N4
    (`rf_diviso_rete256_lutram.v`), `banco.cpp`, `rtl.py`, `test_n1.py`, `test_guasti_rtl.py`, `git show 906db119`,
    `CL-bozza.md`, `P3-P7-core-rtl.md`, i due rapporti del giro 4, ISA.md e `isa.csv`;
  - rifatte: `test_n1.py` (**10 prove passate**); `test_guasti_rtl.py` intero in 3 parti (**29 + 29 + 28 = 86 presi,
    0 non presi**, stessi nomi dei log dell'autore `/tmp/giro5/guasti_*.log`, nessuno preso per `RuntimeError`, bit 4
    acceso dal guasto "coda del programma corta": "errori 0b10000"); `test_dirette.py` (**25 passate, 19 saltate**, log
    identico a `/tmp/giro4/n1_dirette.log`); `test_caso.py --L 6` (riga del risultato **identica** a
    `/tmp/giro4/caso_L6.log`, tolto il tempo);
  - le 14 righe del rilievo del giro 4 (9 del revisore esterno, 5 di gstack) contro i guasti nuovi: le 11 voci nuove di
    `GUASTI` (contate dal diff) sono prese nella mia corsa per la riga giusta della prova; il guasto di gstack "core
    senza memoria con la memoria vera" (`if (MEM)` → `if (1'b1)`), che non è nella lista, l'ho rifatto: **preso**
    (`miei2.log`);
  - 4 guasti miei nuovi sulla porta, contro `prove()` intera di `test_guasti_rtl.py` (`miei.log`), e una prova piccola
    (`prova_prep.py`) che passa sul commit e prende i due guasti del rilievo;
  - numeri dei documenti (tabella sotto).
- NON verificato: `test_caso.py --L 8` e `--L 14`, PicoRV32 e Rocket non li ho rifatti (il commit non tocca RTL,
  `banco.cpp`, `rtl.py`, `genera.py` né `test_caso.py`: `git show --stat 906db119`; ho letto i log dell'autore
  `/tmp/giro4/caso_L8.log`, `caso_L14.log`, uguali al documento, e i giri prima li hanno rifatti due revisori);
  sintesi e frequenza (fuori da questo lavoro, lo dice il documento). Le istruzioni e i tempi del core li ho riletti
  contro ISA §2-§5 e `isa.csv` (campi, riporto, LLD/LST, SEND, XSEND, NOP, fine del Vcycle) senza trovare differenze,
  ma non li ho rifatti istruzione per istruzione con prove mie: le prendono i 26 guasti delle istruzioni, presi.

## Risposte alle domande

**Il core e la porta fanno quello che dicono ISA.md e CL-bozza.md?** Sì, su tutto quello che ho letto e provato. Il
commit non cambia il RTL. Tempi letti contro ISA §2 punto 3 e §4: scrittura alla fine di t+L−1 (visibile da t+L, il
banco N4 legge il valore vecchio nello stesso fronte, `copia_bram_256` e `copia_lr_256` r. 7-10 e 16-19); `LLD` legge la
memoria alla fine di t+1, che differisce da "letta al ciclo di emissione" solo per una `LST` dello stesso indirizzo in
volo, che ISA §2 punto 5 vieta; `SEND` nella rete a t+L, arrivo scritto alla fine di t+L+h. La porta: `fnx_macchina.sv`
r. 53-58 e 85-87 (bit 0 per ogni comando a stato ≠ 0 tranne le letture della macchina; spegnimento solo dei bit
scritti a 1), r. 131-147 (letture della macchina a ogni stato). Le letture di errori e Vcycle fatti in preparazione
sono giuste sul commit (`prep-commit.log`: "errori letti 1 ... Vcycle fatti letti 2 (atteso 2) OK").

**Le prove dimostrano quello che dicono i documenti?**
- Confronto ciclo per ciclo (`banco.cpp` r. 176-218 e 226-255: effetti dai segnali veri di scrittura, col ciclo da cui
  sono visibili, confrontati come insiemi ordinati), stato intero (r. 288-331: 4 copie del banco e memoria, più la
  porta ogni `ogni_n1`), durata del Vcycle (r. 214-217: VCPL cicli di corsa, VCPL + NPREP in tutto), campi: sì, e i
  guasti di ognuno sono presi nella mia corsa (per esempio "Vcycle un ciclo più lungo": "27 cicli di corsa e 31 in
  tutto"; "campo: base su 6 bit": traccia diversa al ciclo 68).
- Bit di errore: bit 0 in preparazione e in corsa, bit 1-3 dai programmi di scontro, bit 4 dal guasto: sì.
- Guasti presi: 86 su 86, rifatti.
- La tabella riga per riga di `CL-bozza.md`: giusta tranne una parte della riga "regola 1": in preparazione le letture
  di errori, Vcycle fatti e ciclo non le controlla nessuna prova (BASSO 1). La stessa frase è in `P3-P7-core-rtl.md`.

**Il rilievo del giro precedente è chiuso?** Sì per le 14 righe che elencava: 11 guasti nuovi presi, più quello di
gstack sulla memoria vera, preso da `prova_core_senza_memoria`; la frase "tutto" non c'è più, al suo posto la tabella
riga per riga e un elenco di quello che non è provato. Resta lo stesso tipo di buco in una riga della tabella (BASSO 1).

**I numeri dei documenti sono veri?** Sì:

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove (elenco della riga N1) | 10 passate; le 10 funzioni `prova_` (contate con `ast`) corrispondono all'elenco |
| guasti | 86 guasti, 86 presi, 1.504 + 1.513 + 1.485 s | 86 voci in `GUASTI` (`ast`); 75 + 11 nuove (diff del commit); mia corsa 29 + 29 + 28 presi, 0 non presi, in 2.939 + 2.939 + 2.919 s con la macchina carica (un altro revisore in parallelo); i tempi del documento sono quelli dei log `/tmp/giro5/` dell'autore (1504, 1513, 1485 s) |
| `test_dirette` | 25 passate, 19 saltate | uguale, log identico |
| `test_caso --L 6` | 209 programmi, 627 Vcycle, 1.004, 24, 17; 237 s | riga identica tolto il tempo (205 s nella mia corsa) |
| `test_caso --L 8 / 14` | 180 / 167, 540 / 501, 1.002 / 1.005 | uguali ai log dell'autore (non rifatti) |
| "dopo il giro 4 cambiati solo `test_n1.py`, `test_guasti_rtl.py` e i testi" | — | vero: `git show --stat 906db119` (2 file di codice e 4 documenti) |
| giro 4 nella tabella | 0/0/0/1 e 0/0/0/1, PULITO | uguale ai due rapporti del giro 4 |

## Rilievi (provati)

### BASSO 1. "Letture della macchina giuste in preparazione" è scritto come provato, ma errori, Vcycle fatti e ciclo in preparazione non li legge nessuna prova: 2 guasti non presi

- Dove: `docs/rtl-fpga/fase3/CL-bozza.md` r. 22, riga della tabella "regola 1, **in preparazione e in corsa**: ...,
  **letture della macchina giuste**", e `docs/rtl-fpga/fase3/P3-P7-core-rtl.md` r. 60: "registri della macchina **in
  preparazione e in corsa: stato, ciclo, VCPL, errori e Vcycle fatti letti giusti**". La regola sotto (r. 62-63): "Una
  lettura dei registri della macchina vale sempre".
- Prova 1 (guasti non presi): `prog/guasti_miei.py`, stesso meccanismo di `test_guasti_rtl.py` (usa le sue `prepara`
  e `prove`: copie in una cartella temporanea, librerie costruite da capo, 40 programmi 3 × 3, i 4 larghi, tutte le 10
  prove di `test_n1.py`). Log `miei.log`:

  ```text
  senza guasti: tutte le prove passano
  NON PRESO errori letti 0 in preparazione  [172 s]
  NON PRESO Vcycle fatti letti 0 in preparazione  [181 s]
  ```

  | Guasto (una riga di `fnx_macchina.sv`) | Comportamento scritto | Esito |
  | --- | --- | --- |
  | r. 138 `4'd3: q_reg <= {59'b0, err};` → `(stato == PREP) ? 64'b0 : {59'b0, err}` | errori letti giusti in preparazione | NON PRESO |
  | r. 140 `4'd5: q_reg <= {32'b0, nvc};` → `(stato == PREP) ? 64'b0 : {32'b0, nvc}` | Vcycle fatti letti giusti in preparazione | NON PRESO |

  I guasti dell'autore "errori letti 0 in corsa" e "Vcycle fatti letti 0 in corsa" usano `occupato` (preparazione e
  corsa insieme) e sono presi dalla lettura a `quando` 8, che è in corsa; quelli solo in preparazione no.
- Prova 2 (i due guasti cambiano davvero il comportamento, e il RTL del commit è giusto): `prog/prova_prep.py`
  (accende il bit 0, poi legge errori e Vcycle fatti con `comando_in_corsa(..., quando=1, solo_lettura=True)`, cioè in
  preparazione, e controlla che lo stato letto lì sia 1):

  ```text
  commit: in preparazione (stato letto 1 ): errori letti 1  Vcycle fatti letti 2 (atteso 2 )  OK
  g1 (guasto errori): in preparazione (stato letto 1 ): errori letti 0  Vcycle fatti letti 2 (atteso 2 )  DIVERSO
  g2 (guasto Vcycle fatti): in preparazione (stato letto 1 ): errori letti 1  Vcycle fatti letti 0 (atteso 2 )  DIVERSO
  ```

- Perché nessuna prova li guarda (codice di `test_n1.py`): in preparazione (`quando` < 4) si leggono solo lo stato
  (r. 208-209) e VCPL (r. 267-268); la lettura degli errori a `quando` 1 (r. 255) ha il valore letto `x` non
  controllato (r. 256 guarda solo `e`, letto a motore fermo); Vcycle fatti (r. 276) e ciclo (r. 213, `q` 6, 9, 20)
  si leggono solo in corsa. Per il ciclo in preparazione `CL-bozza.md` non dice che valore deve dare (il RTL tiene
  quello di prima fino all'ultimo ciclo della preparazione, r. 74), quindi lì il documento non si può provare finché
  non lo dice.
- Perché solo BASSO: il RTL è giusto (prova 2, commit), nessun programma valido dà un risultato diverso (il banco usa i
  pin `o_stato`, `o_corre`, `o_ciclo`, non questi registri), ed è lo stesso tipo del rilievo del giro 4, ora su una
  parte di una riga sola. Conta per l'host vero, che leggerà gli errori mentre aspetta la fine del Vcycle.
- Come si sistema: in `prova_porta_della_macchina` controllare `x` della lettura degli errori a `quando` 1 (oggi a
  r. 255 il valore c'è già: sul commit vale 0b00011, bit 1 dello scontro e bit 0 della scrittura appena fatta, che la
  lettura del ciclo dopo vede già: `prog/x_err_prep.py`, log `x_err_prep.log`: "x letto in preparazione 0b00011";
  oppure aggiungere una lettura `solo_lettura` a `quando` 1 come in `prova_prep.py`), e una
  lettura dei Vcycle fatti a `quando` 1; i due guasti nella lista. Per il ciclo, o si scrive in `CL-bozza.md` che in
  preparazione vale il valore di prima (e si prova), o si toglie "ciclo" dalla frase di `P3-P7-core-rtl.md` per la
  preparazione.

## Note (non rilievi)

- Scritture nei registri di sola lettura. La tabella di `CL-bozza.md` mette "—" nella colonna Scrittura per stato,
  ciclo, Vcycle fatti, numero degli XSEND e voci del buffer. Due guasti miei che danno un effetto a quelle scritture
  non sono presi (`miei.log`: "NON PRESO Vcycle fatti azzerati da una scrittura in 5", "NON PRESO buffer XSEND scritto
  dall host"). Non lo conto come rilievo: "—" non dice che cosa fa una scrittura lì (niente, o non permessa), e la
  tabella riga per riga non dice che sia provato. Il RTL del commit non scrive niente in quei posti (`fnx_macchina.sv`
  r. 85-86, `fnx_core.sv` r. 292-295 e 306-311). Conviene che il contratto lo dica ("una scrittura lì non fa niente")
  e, se lo dice, provarlo.
- Regola 2 (ordine fra due Vcycle): la tabella dice che per ogni riga c'è un guasto che la rompe. Per i passi della
  regola 2 ci sono (lettura del buffer degli XSEND, scrittura dei registri, avvio); per l'ordine in sé no, ma con un
  programma valido l'ordine fra consegna delle caselle e ingressi non si vede (ISA §6: un registro dell'host ha un
  solo valore), quindi non è un buco provabile.
- Il guasto "buffer degli XSEND di 256 voci" è preso con "ha 0 voci" e non con un valore sbagliato: con XD = 256 il
  contatore `xn` ha 9 bit e 4.096 torna 0. È preso, ma per un motivo diverso da quello che il nome fa pensare (il
  buffer piccolo e il contatore piccolo vanno insieme nel RTL).
- `P3-P7-core-rtl.md` dice che dopo il giro 4 sono stati rifatti `test_n1.py` e `test_guasti_rtl.py` in `/tmp/giro5/`:
  lì ci sono solo i log dei guasti; `test_n1.py` gira dentro ogni guasto (prima riga "senza guasti: tutte le prove
  passano", che chiama tutte le `prova_`), quindi è rifatto, ma senza un suo log.

## Rilievi per voto

| Voto | Numero | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | |
| ALTO | 0 | |
| MEDIO | 0 | |
| BASSO | 1 | BASSO 1: letture di errori, Vcycle fatti (e ciclo) in preparazione scritte come provate in `CL-bozza.md` r. 22 e `P3-P7-core-rtl.md` r. 60, ma non le legge nessuna prova (2 guasti non presi; il RTL è giusto) |

Divisione dei punti:
- **Confermati:** il core e la porta contro ISA e `CL-bozza.md` (letti, e le letture in preparazione provate a mano);
  confronto ciclo per ciclo, stato intero, durata del Vcycle, campi, bit 0-4 degli errori; 86 guasti su 86 presi
  (rifatti); `test_n1` 10 prove, `test_dirette` 25 + 19, `test_caso --L 6` riga identica; tutti i numeri della tabella
  sopra; il rilievo del giro 4 chiuso per le sue 14 righe (11 guasti nuovi presi, il guasto di gstack sulla memoria
  vera preso).
- **Corretti (con la prova):** la frase "letture della macchina giuste" in preparazione (BASSO 1: guasti non presi,
  `miei.log`; prova a mano, `prep-*.log`).
- **Aperti:** BASSO 1; che cosa fa una scrittura nei posti "—" (nota); quello che è nella sezione "NON verificato".
