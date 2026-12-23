# Piano: le regole della corsia per il core v4 (C1), 23/12/2026

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

**Passo del piano:** C1, `../PIANO-v4.md` r. 495. Sì di Mirco del 23/12 alla scheda "Faccio partire i tre lavori gratis". Costo 0 €. C2, C3 e C7 non si fanno qui.

## Cosa esce
1. `CORSIA-v4.md`: il contratto. Posti, ritardi, banchi, codifica, passaggio dei valori con i core normali, riporti, pausa, file del programma, e l'elenco numerato dei controlli del caricatore.
2. `corsia-v4.csv`: la tabella delle istruzioni, stesse colonne di `../isa-v4/isa-v4.csv` ma posizioni a 72 bit, quindi con un lettore suo, uno solo: `prova/corsia_isa.py`, che usano anche C2 e C3. È la fonte unica della codifica.
3. `prova/`: le prove delle regole nuove (sotto).
4. I numeri superati di `../riporti-corsia/RIMISURA.md` §3 corretti nei quattro documenti indicati lì, solo quelle righe e le due note in testa. Gli a capo non cambiano, così i numeri di riga citati altrove restano validi.

Non si toccano: `ISA-v4.md`, `core-v4/`, `core-v4-shell/`, il compilatore, l'interprete, `corsia-calendario/` in `lab/`.

## Cosa c'è già (cercato prima di cominciare)
"corsia v4", "corsia-v4", "XRCV", "ISA v5", "isa = 5" in `docs/rtl-fpga` e `lab/rtl-fpga`: nessuna regola della corsia per la v4. Si parte da:
- forma e VCPL: `../riporti-corsia/RIMISURA.md`, `../corsia-lr10/RISULTATI.md`. Non si rimisura niente;
- ritardi, banchi e circuito: `lab/rtl-fpga/corsia-calendario/registri/corsia.v` (250 MHz da sola con Lf 4, MISURATO) e `calendario_vincolato.py`;
- core v4: `lab/rtl-fpga/core-v4/rtl/`; regole dei due Vcycle, dei lotti e della pausa: `../isa-v4/ISA-v4.md`.

## Scelte (decise da Claude, da rivedere)
| # | Scelta | Perché | Scartata |
| --- | --- | --- | --- |
| 1 | Parola da **72 bit** | i campi stanno dove li vuole `corsia.v`, e una URAM è larga 72 bit: non costa memoria in più | 64 bit: ci starebbe, con un prefisso corto per `LUT` (3 + 8 + 48 + 5 = 64), ma con una decodifica in più e nessun risparmio |
| 2 | I campi stanno dove li vuole `corsia.v` | fra la memoria di programma e il circuito già provato e misurato non c'è logica in più | i posti dell'ISA normale |
| 3 | **Niente cassetta** nella corsia: un valore da fuori entra con `XRCV` in un core normale e un `SEND` | la v4 lo fa già quando un core riceve troppi valori (`ISA-v4.md` §9). Nei due calendari di lr10 salvati i valori da fuori sono al più 109 e 27 su circa 14.000 (MISURATO, limite alto; sono i calendari della ricerca vecchia, 2.027 e 2.541 cicli, non quelli finali). Costo: si leggono dal ciclo 33 invece che dal 4 di una cassetta, al più 29 cicli, l'1,3% (STIMATO, solo se sono sulla catena più lunga) | una cassetta nella corsia: un arrivo in più nella consegna |
| 4 | **Solo un Vcycle in volo** (V = 1), e zone doppie a 0 in **tutti** i core | `ISA-v4.md` §9 consiglia di cominciare da lì e il core v4 costruito è solo V = 1. Anche nei core normali perché chi manda gira il bit basso di `rd` con le sue zone, non con quelle di chi riceve | V = 2 subito: nessuno potrebbe provarlo. Il bit `u` resta riservato |
| 5 | **La pausa minima si allunga** con la corsia: max(1, hmax, L + hmax − Lf − Sc, Lf + Sc − L), oggi hmax + 6 | un messaggio della corsia ci mette meno (Lf + Sc) di uno sul toro (L + salti): dopo una pausa di hmax cicli possono arrivare insieme allo stesso core. Usano hmax: `fnx4_passo.sv`, `modello_v4.py`, `banco4.cpp`, `carica4.py` (`scambio_massimo`) | allungare il collegamento: rallenta ogni valore |
| 6 | Un riporto si legge solo se l'ultima scrittura del registro è di `ADD`, `ADDC`, `SUB` o `SUBB` dello stesso core o corsia, nello stesso Vcycle | un legame spezzato diretto si vede dalla sola parola (il campo indica un registro di arrivo); quello che passa da un'altra istruzione (`OR`, `XRCV`) si vede solo guardando chi ha scritto | solo il controllo per nome (resta in C4, è il secondo modo) |
| 7 | Al più un `XSEND` per ciclo in tutta la corsia | la raccolta la vede come un core in più, con una coda sola; su lr10 la corsia ne ha al più 4 in tutto (MISURATO) | 8 code |
| 8 | `isa` = 5 per un programma con la corsia | un caricatore v4 di oggi lo rifiuta invece di ignorare la corsia; i programmi senza corsia restano `isa` = 4 | un campo in più in `isa` = 4 |
| 9 | `SEND` verso la corsia con `#rd` 0-2.047 = banco e posizione; `SEND` da corsia a corsia vietato | la porta d'arrivo esce dai 3 bit alti, senza logica. Fra posti non serve: leggono tutti i banchi (0 nei calendari salvati), e così alle porte della corsia arriva tutto con lo stesso ritardo | la porta scelta dal circuito |
| 10 | Parole della corsia in un file a parte, 16 byte l'una, un programma per posto | `NOME.fnxp.bin` non cambia: chi lo legge oggi resta com'è | 9 byte per parola nello stesso file |
| 11 | L'host legge e scrive i registri della corsia, a motore fermo | nei calendari salvati la corsia tiene 160 e 223 parole di stato (MISURATO): senza, non si leggono e non c'è deposito né fotografia. `corsia.v` non ha quella lettura: lavoro della C7 | copiare lo stato in un core normale: istruzioni in più ogni ciclo |

## Prove (passa o non passa)
| Prova | Cosa dimostra | Deve fallire se |
| --- | --- | --- |
| P1 codifica | ogni istruzione va e torna, nessun campo si sovrappone, ogni bit in più è un errore | si sposta un campo di un bit |
| P2 circuito | parole a caso scritte con la tabella, tagliate in campi con soli fili e date a `corsia.v` in Verilator (Lf 4): stesse scritture e stessi `SEND`, con il ciclo e il registro di arrivo (su `wa`). Banco nuovo, `tb_parole.sv` | si sposta un campo di un bit, provato su tutti e 7 |
| P3 pausa | messaggi a caso su tori diversi più la corsia, porte della corsia comprese: con la pausa del punto 5 nessuno scontro, con un ciclo in meno se ne trovano; e il minimo cercato a tappeto è uguale alla formula | è lei stessa il guasto |
| P4 riporto | catene intere accettate; legami spezzati rifiutati, diretti e che passano da un'altra istruzione | si toglie il controllo K10 |
| P5 controlli | ognuno dei 13 controlli del contratto (§9) prende i suoi guasti, e il contratto elenca gli stessi 13 | un guasto preso da un controllo diverso o da nessuno |
| P6 prove delle prove | si toglie o si sbaglia una regola alla volta nei controlli: P4 o P5 se ne accorgono sempre | una regola tolta che nessuno vede |

`corsia.v` si usa così com'è, da fuori.

## Dove gira
Contenitore di Claude, non GitHub Actions.
- **Quanto dura:** P1, P3 e P4 secondi, P2 circa un minuto (STIMATO: 20 programmi da 200 cicli, come `prove_verilator.sh`). Niente da dividere.
- **Installazione:** circa 5 minuti in tutti e due i posti (`lab/rtl-fpga/installa.sh`): su GitHub si pagherebbe a ogni corsa, qui una volta.
- **Memoria:** meno di 1 GB. **Risultato uguale nei due posti:** sì, sono passa o non passa e cicli, con Verilator 5.054 fissato. Nessuna velocità da misurare.

## Stima e piani B
- **Stima:** il piano dice 2 g. La tabella del piano conta 2,2 ore di lavoro per giorno (5,5 h per 2,5 g, `gstack/01`): circa 4 ore e mezza, revisioni comprese (STIMATO). Se finisce molto prima si rivede da capo.
- **B del punto 1:** se la C7 trova che 72 bit non passano dal caricamento, 64 bit con 32 funzioni e il prefisso corto per `LUT`.
- **B del punto 3:** se in C5b i valori da fuori allungano il VCPL, una cassetta nella corsia, con `XRCV` (codice 25 riservato).
- **B del punto 5:** fermare il clock invece dell'emissione (`ISA-v4.md` §5.3): lì basta un ciclo.
- **Se si sceglie la strada B:** restano codifica, posti, banchi, ritardi, riporti. Cadono la regola della pausa e l'ingresso dei valori da fuori con `XRCV`.

## Revisioni
Voti: critici / alti / medi / bassi.

| Giro | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1, piano | 0 / 1 / 4 / 5 (`gstack/01`) | 0 / 1 / 3 / 2 (`gstack/02`) | corretti tutti. Alti: mancava la regola del `SEND` verso la corsia (scelta 9); zone doppie anche nei core normali (scelta 4) |
| 2, piano, contratto, prove, correzioni | 0 / 0 / 2 / 6 (`gstack/03`) | 0 / 0 / 0 / 3 (`gstack/04`) | corretti tutti. Medi: non si diceva dove leggere le misure della corsia (registro 21); 12 regole senza una prova che le veda (P5 allargata, P6 nuova) |
| 3, contratto e prove | 0 / 0 / 0 / 4 (`gstack/05`) | 0 / 0 / 0 / 4 (`gstack/06`) | **pulito per tutti e due.** Bassi corretti e prove automatiche rifatte (6 su 6); per la regola del 22/12 non serve un altro giro |

## Fine
Pulito per gstack e per il revisore esterno, prove passate, ramo aggiornato. Fatto il 23/12: **C3 può partire.**
