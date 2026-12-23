# Revisione tecnica del piano del compilatore v4, giro 6 (skill gstack `plan-eng-review`, 23/12/2026)

Bersaglio: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md` (md5 `aa3e0bb8…`, non ancora in git; ramo `claude/agenti`), riletto tutto.
Skill seguita dai file (`SKILL.md` e `sections/*.md`), senza avvio, telemetria, registri né domande: le scelte sono rilievi con una correzione proposta.
**Esito: PULITO. 0 critici / 0 alti / 1 medio / 0 bassi.** Le correzioni del giro 5 sono giuste. Il medio riguarda una regola del compilatore di oggi che nel piano non è scritta e che P5 non guarda.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** il piano, i rapporti dei giri 1-5, il contratto ISA v2, `dividi.py`, `registri.py`, `calendario.py`, `compila.py`, `compila_fpga.py`, `compila_v2.py`, `ridividi.py`, `o8.py`, `lista.cpp`, `modello_rif.py`.
- **Verificato eseguendo** (`/tmp/rv-gs6`, ogni corsa sotto 1 minuto, non salvate nel repository): `p5i.py` (P5 come alla r. 84), `p5j.py` (con le aggiunte di M1), `conta.py`.
- **NON verificato:** nessun chip vero compilato (limite di 1 minuto e 1 GB), quindi né P7 né P8. I rimedi dei registri (§3.6) e lo spostamento con le regole nuove (§3.8) li ho controllati solo come regola.
  `lab/rtl-fpga/compilatore-v4/` (codice in scrittura) non l'ho aperta. Il rapporto `06b`, se c'è, non l'ho letto.

## Le correzioni del giro 5

| Rilievo | Dove è adesso | Giudizio |
| --- | --- | --- |
| 05-M1, codici, costanti, `#base`, tabella, valori iniziali | P5 punti 2 e 3, P6 | giusta: le aggiunte del giro 5 sono tutte nel testo; 1.586 programmi giusti, 0 falsi allarmi |
| 05-B1, copie in altre FPGA | P5 punti 4 e 5 | giusta: a fine Vcycle si guardano solo le copie della stessa FPGA, le altre attraverso la casella |
| 05b-B1, W | §3.7 | giusta: il core più pieno di lr10 a k 331, N 4 ha 32.768 parole, il limite scritto (`lr10sm/p1` e `p5`, seme 1) |
| 05b-B2, ingressi nella pipeline | §3.6 | giusta: come `fissi_p` in `compila_v2.py`; l'host può scrivere in ogni parte (ISA §2 punto 5) |
| 05b-B3, fonte dei tre semi | §6 | giusta |

## Rilievi
### M1. MEDIO: il piano non dice che i gruppi di istruzioni restano interi, e P5 non vede quando uno si spezza
Sezione: architettura e prove. Fiducia 9/10. Piano r. 65 (§3.6), r. 84 (P5), r. 85 (P6).
Due cose non passano da un core all'altro, e `dividi.Grafo` oggi le tiene insieme:
- **il riporto:** "il SEND lo azzera (ISA §4), non passa fra core" (`dividi.py`, commento su `ADDC` e `SUBB`; vale anche per `GETC`);
- **la memoria:** tutte le `LLD` e `LST` di una memoria stanno nel core dove sta la memoria.

Il §3.6 fa **riscrivere** il riparto dei registri "spostando insieme chi calcola una parola di stato e chi la legge" e non nomina i gruppi. "Memorie ferme" è scritto solo nel §3.8; il riporto non è nominato in tutto il piano (`grep`).
P5 non vede l'errore: segue il **nome** del valore nel registro, e il nome resta giusto anche se il riporto si è perso. Per la memoria la r. 84 chiede solo "nei core con memoria" e `#base` giusta: presa alla lettera, un altro core con memoria va bene.

**Prova** (circuiti a caso della fase 2, F 1-4, N 1-7, 12 tori, L 3 e 14, due passi; un guasto messo dopo la divisione; 20 cicli nel modello v2 della fase 3 contro l'interprete):

| Guasto | Eseguiti | Sbagliati in silenzio | Di questi, puliti per P5 com'è scritto | Con le aggiunte |
| --- | --- | --- | --- | --- |
| nessuno | 1.586 | 0 | — (0 falsi allarmi) | 0 falsi allarmi su 1.417 |
| catena di riporto tagliata fra due core | 326 | 89 (per esempio seme 51, F 1, N 4, toro 3 × 2, L 14) | **89** | 0 su 89 |
| una `LLD` in un altro core con memoria | 955 | 121 (seme 24, F 1, N 1, toro 2 × 1, L 3) | **121** | 0 su 109 |

Il numero di programmi cambia fra le due corse perché ognuna si ferma dopo 40 secondi. Con le aggiunte P5 segnala **tutti** i programmi col guasto, anche quelli che in 20 cicli danno valori giusti.
Perché medio e non alto: P2, P3, P7 e P8 eseguono i programmi, e lì si vede (27 % e 13 % dei programmi col guasto). Perché non basso: P5 è l'unica prova che gira a **ogni** compilazione (§3.9), e il codice da riscrivere è proprio quello che può spezzare i gruppi.

**Correzione** (una frase in tre posti, circa 10 righe di codice in P5, provate in `p5j.py`):
1. §3.4 e §3.6: "si spostano sempre i gruppi interi di `dividi.Grafo` (catena di riporto; tutte le istruzioni di una memoria); i gruppi con una memoria non si spostano nei rimedi";
2. P5: "chi legge un riporto (`ADDC`, `SUBB`, `GETC`) lo prende da un registro scritto nello stesso core dall'istruzione che lo fa, mai da un `SEND`" e "ogni `LLD` e `LST` sta nella FPGA e nel core che la mappa dà alla sua memoria";
3. P6: "catena di riporto tagliata" e "`LLD` in un altro core con memoria", presi da P5 da solo.

## Le sezioni della skill
**Perimetro.** Accettato com'è (*deciso da Claude, da rivedere*): moduli piccoli, funzioni esistenti da fuori. Le due forme sono confrontate nel giro 1; resta la prima.
**Fatti ricontrollati** (righe "reality", a mano): 3.601 e 3.781; 2.570 / 2.843 / 2.568; `vivo` a r. 71; `RISULTATI-A2.md` r. 66-67; somme 9 + 7,5 = 16,5 e 13-14.
**Architettura.** M1. **Qualità.** Nessun rilievo. **Prestazioni.** Nessun rilievo: vale il conto del giro 4 per P8 (circa un'ora e mezza, STIMATO).
**Prove.**
```
fronte -> parole [P2 P5 P6] -> dividi4 [P1 P2; gruppi interi: M1] -> tempi [P1 P5] <-> registri4 [P2 P5 P6; riparto riscritto: M1]
       -> scelta [P7 P8] -> sposta -> documento [P5: codici, #base, tabella, init, caselle; manca il riporto e il core della memoria: M1]
```
**Cosa può andare storto.** Riporto perso o `LLD` nel core sbagliato: silenzioso per il modello e per P5, visto solo dalle prove che eseguono (M1). Nessun altro caso trovato.
**Esiste già:** la regola dei gruppi, in `dividi.Grafo`, `registri.ripara` e `sposta.py`: va tenuta nel codice riscritto. **Fuori perimetro:** seconda parte (ferma fino a D4), V = 2, sintesi, runtime, corsia. **In parallelo:** P5 può scriverlo un altro.
**Cose da fare:** - [ ] **T1** §3.4, §3.6, P5, P6: gruppi interi, riporto, core della memoria (M1).

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 6 | ISSUES OPEN, un medio (non registrata: registri vietati) | 1 rilievo: 0 critici, 0 alti, 1 medio, 0 bassi |
| Outside Review | altro lavoro del giro | Seconda opinione | — | non fatta qui | — |

- **VERDICT:** **PULITO** (zero critici e alti): 0 critici / 0 alti / 1 medio / 0 bassi.

NO UNRESOLVED DECISIONS
