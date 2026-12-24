# Revisione del piano E2 con `plan-eng-review`, giro 2 (24/12/2026)

**Critici 0 / alti 0 / medi 0 / bassi 2. PULITO.**
Dei 12 rilievi del giro 1, 11 sono chiusi e 1 (basso) è chiuso a metà. I due bassi nuovi sono correzioni di testo: non fermano il pezzo 1.

## Cosa ha verificato / cosa NON ha verificato
**Verificato con prove piccole in `/tmp/rev-e2-g2`** (copie; nel repository è cambiato solo questo file):
- la prova 4 con lo scambio e i core v4 veri: 2 FPGA, un lotto da 129 righe, Q = 4, A = 9, l'host che non legge;
- la memoria di prova del §3 accanto a quella di oggi, su 140 casi di `prove4.py` ("densi" e "circuiti", `--veloce`): il programma resta giusto, 0 errori;
- un cambio in un file di partenza, fuori dalle righe sostituite, con `fai_ponte.py` (stesso metodo di `make_rtl.py`, che non c'è ancora).

**Verificato leggendo** (ramo al commit f9477eee; i file di partenza sono uguali a 48655716): ponte, macchina, core, rubinetto OCL, banchi, regola 7 di `SCAMBIO.md`. In particolare: 0x30 non tocca i registri dello scambio (0x200-0x3FF); 35 cicli è giusto (DP 3 + L 14 + 14 salti + 4); le richieste perse attorno al `rst` sono coperte dal bit 4 come lo descrive il §2; l'ordine della prova 4 è quello della regola 7.

**NON verificato:** Vivado, il clock, la shell vera; il codice di E2 (non c'è ancora); la frase di AMD sulle porte della URAM e i conti di Yosys (presi dal giro 1); la prova 4 attraverso il top di AWS e con più di 2 FPGA; i tempi su GitHub. Script di gstack, telemetria, Codex e altri agenti: non usati, come chiesto.

## I rilievi del giro 1
| Rilievo | Chiuso? | Perché |
| --- | --- | --- |
| A1 (alto) stessa riga della URAM | **sì** | §3 distingue parola e riga; memoria a caso solo sul quarto scritto, 12 coppie, guasto "tutta la riga"; il controllo delle porte è nella prova 7 |
| Esterno 1 (alto) `-uram` | **sì** | prova 6 senza `-uram`, e i due casi che devono fallire, una memoria per volta |
| M1 / Esterno 2 (medi) scambio mai pieno | **sì, provato** | vedi sotto |
| M2 (medio) percorso con le URAM | **sì** | copie di tutti e due gli script, ritardo da un documento AMD, controllo di partenze e arrivi |
| Esterno 3 (medio) misure vere e valori di partenza | **sì** | i gruppi girano, `grande` compreso; top costruito senza parametri e registri 18-20 riletti |
| B1 (basso) eccezioni nel confronto | **a metà** | vedi N1 |
| B2 (basso) funzioni dell'host e nomi | **sì** | prova 1: solo funzioni di base, registri 2, 6 e 3 |
| B3 (basso) filtro del lint | **sì** | prova 6: filtro della fase 3 |
| B4 (basso) numero di cicli | **sì** | 35, più la prova con il reset più corto |
| Esterno 4 (basso) core che partono diversi | **sì** | stesso contenuto, copiato dal primo al secondo |
| Esterno 5 (basso) ultimo ciclo prima del reset | **sì** | il bit 4 guarda anche la scrittura PCIS non finita e la richiesta appena partita |

**Prova di M1.** Con 129 righe il registro 23 cresce in tutte e due le FPGA (3.662 al ciclo 10.000, 23.686 al 30.000). Con `rst`, poi ricarica e una corsa con il modello: tutto giusto. Senza `rst`: fallisce ("the transport does not empty"). Con 120 righe (484 in tutto, meno di 512) il registro 23 resta a 0: "più di 512" è la soglia giusta.

## Rilievi nuovi
Rimedi **"deciso da Claude, da rivedere"**: si accettano.

### N1. BASSO (9/10): con la memoria a caso del §3 il confronto della prova 2 segna differenze che non contano
- Il piano (riga 57) confronta "tutti i registri interni", con due eccezioni: `mem_q` dopo il selettore e la risposta all'host. Non dice con quale memoria.
- Quando scrive l'host, lettura e scrittura hanno sempre lo stesso indirizzo (`core-v4/rtl/fnx4_core.sv:127-128` e `271-273`). Con la memoria a caso `mem_q`, **anche dopo il selettore**, è diverso: 70.656 cicli a motore fermo nei 140 casi, più 15 in corsa, dove l'istruzione non è una `LLD` e il valore non si usa. Lo stesso vale per `im_q`, che fra le eccezioni non c'è: 112.233 scritture di programma.
- **Rimedio:** scrivere che `mem_q` e `im_q` si confrontano solo quando qualcuno li usa (una `LLD` allo stadio 2, `im_vq` = 1, una lettura dell'host). Oppure: core affiancati con la memoria normale, memoria a caso solo contro il modello.

### N2. BASSO (10/10): un file di partenza che cambia può passare in silenzio
- Il piano (righe 28 e 79) dice che `make_rtl.py` si ferma. Non sempre:
  - **senza `--check` non si ferma** se il cambio è fuori dalle righe sostituite. Prova con `fai_ponte.py`: `parole + 1` cambiato in `parole + 2` in `fase3/rtl/fnx_cl.sv`; risposta "fatto rtl/fnx4_cl.sv", rc 0, e l'errore è nel file nuovo;
  - **`--check` guarda solo i file generati.** Quelli usati così come sono (`fnx4_macchina.sv`, `fnx4_passo.sv`, `fnx4_raccolta.sv`, `fnx4_consegna.sv`, `fnx4_alu.sv`, `exchange_shell.sv` e i suoi) e l'originale di `fnx4_per_cl.sv`, riscritto a mano, non li vede.
- Nessuna delle 8 prove lancia `--check`.
- **Rimedio:** tenere in `sources.txt` lo sha256 di ogni file di partenza, anche di quelli non generati; `--check` li controlla, e gira per primo in ogni prova e su GitHub.

## Le sezioni della skill
- **Dimensione:** resta la scelta del giro 1 (file generati da sostituzioni). Le correzioni aggiungono prove, non circuito.
- **1. Architettura:** nessun rilievo. **2. Qualità:** N2. **3. Prove:** N1; i tre buchi del giro 1 (A1, M1, M2) sono coperti. **4. Velocità:** nessun rilievo.
- **Guasti possibili:** nessuno resta muto e senza prova. **Fuori:** E3, K1, H1, sintesi. **In parallelo:** no, i due pezzi toccano gli stessi file.
- **Lavori:** T1, le righe 28, 57 e 79 del piano (N1, N2), prima della prova 2.

**VERDICT (GSTACK REVIEW REPORT):** Eng Review, giro 2: PULITO, 2 bassi. Registro di gstack non scritto. NO UNRESOLVED DECISIONS.
