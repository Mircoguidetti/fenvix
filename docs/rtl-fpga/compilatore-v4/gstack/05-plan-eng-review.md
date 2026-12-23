# Revisione tecnica del piano del compilatore v4, giro 5 (skill gstack `plan-eng-review`, 23/12/2026)

Bersaglio: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md` (md5 `fa12473f…`, non ancora in git; ramo `claude/agenti`), riletto tutto.
Skill seguita dai file (`SKILL.md` e `sections/*.md`), senza avvio, telemetria, registri né domande: le scelte sono rilievi con una correzione proposta.

**Esito: PULITO. 0 critici / 0 alti / 1 medio / 1 basso.** Le correzioni del giro 4 funzionano: i tre guasti nuovi li prende P5 da solo, e N qualunque dà programmi giusti.
Tutti e due i rilievi sono sul testo di P5: non cambiano il disegno del compilatore.
## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** il piano, i rapporti dei giri 1-4, il contratto ISA v2, il codice della fase 2, `compila_v2.py`, `o8.py`, `ridividi.py`, `prepara.py`, `compila_pacchi.py`, `modello_rif.py`.
- **Verificato eseguendo** (`/tmp/rv-gs5`, ogni corsa sotto 1 minuto, non salvate nel repository): `npar.py`, `p5f.py`, `p5g.py`.
- **NON verificato:** nessun chip vero compilato (limite di 1 minuto e 2 GB), quindi né P7 né P8. I rimedi dei registri (§3.6) e lo spostamento con le regole nuove (§3.8) li ho controllati solo come
  regola: nelle mie prove non ci sono. `lab/rtl-fpga/compilatore-v4/` (codice in scrittura) non l'ho guardata, come chiesto.

## Le correzioni del giro 4
Ho scritto P5 come dice adesso la r. 84. Legge istruzioni, `init`, `scambi` e mappe del programma finito; i valori voluti vengono dal FNX-W e dal calendario. Circuiti a caso del generatore della fase 2: F 1-4, N 1-7, 12 tori, L 3 e 14, due passi.
Poi 20 cicli sul modello v2 della fase 3 contro l'interprete.

| Guasto messo | Programmi eseguiti | Sbagliati in silenzio | Di questi, puliti per P5 |
| --- | --- | --- | --- |
| nessuno | 985, tutti uguali all'interprete | 0 | — (0 falsi allarmi, con la lettura di B1) |
| registro di un'uscita riusato | 1.012 | 196 | **0** |
| `LLD` dopo una `LST` | 862 | 6 | **0** |
| `LST` in ordine sbagliato | 844 | 34 | **0** |

**N qualunque:** giusta. Dei 985 programmi, 397 hanno N 3, 5, 6 o 7. In più (`npar.py`) i posti con memoria sono sempre k // N e tutti diversi, su 10.419 casi (tori fino a 18 × 18, N fino a 40); in 4.908 casi la
regola `x + y` da sola non basta e `posti_memoria` li completa, come fa già.

## Rilievi

### M1. MEDIO: P5 non guarda le parti dell'istruzione che non sono registri, né i valori iniziali
Sezione: prove. Fiducia 9/10. Piano r. 84: l'elenco parla di registri, tempi, rete, caselle, fine Vcycle e ordine delle memorie. Non dice niente di: codice e costanti dell'istruzione, `#base` di `LLD`/`LST`, `tabella` delle LUT, valori
iniziali dello stato e delle copie in `init`. Sono cose che scrive il codice nuovo (§3.4, §3.9): con N core con memoria, più memorie stanno nello stesso core e le basi non sono più 0.
**Prova** (`p5f.py`, poi `p5g.py` con le aggiunte; un guasto alla volta):

| Guasto | Eseguiti | Sbagliati in silenzio | Di questi, puliti per P5 com'è scritto | Con le aggiunte |
| --- | --- | --- | --- | --- |
| `#base` senza la base della memoria | 892 | 59 (per esempio seme 5, F 1, N 3, toro 4 × 1, L 14) | **59** | 0 su 43 |
| copie `x:` senza il valore iniziale | 850 | 250 (seme 3, F 3, N 3, toro 6 × 2, L 3) | **250** | 0 su 154 |
| `tabella` presa da un'altra FPGA | 787 | 59 (seme 3, F 3, N 3, toro 6 × 2, L 3) | **59** | 0 su 47 |
| nessuno | 985 / 530 | 0 | — | 530 puliti su 530 |

Perché medio e non alto: P2 e P3 eseguono i programmi e questi guasti lì si vedono (fra il 7 e il 29 % dei circuiti). Perché non basso: P5 è l'unica prova che gira a **ogni** compilazione (§3.9). E su lr10
le otto FPGA unite non le esegue nessuno: P8 le esegue una alla volta e fa partire i registri da valori a caso, quindi i valori iniziali di lr10 li può guardare solo P5.
**Correzione:** aggiungere a P5: "ogni istruzione ha il codice e le costanti di quella del FNX-W, con `#base` = base della memoria nella mappa più la parola; la tabella di ogni core è quella del FNX-W della sua FPGA; `init` dà
a ogni padrone, a ogni copia (anche in altre FPGA) e a ogni costante il valore del FNX-W". In P6 un guasto per ognuna delle tre righe, preso da P5 da solo. Sono circa 10 righe (`p5g.py`).

### B1. BASSO: "a fine Vcycle ogni copia contiene il suo `next`" è falso per le copie in altre FPGA
Sezione: prove. Fiducia 10/10. Piano r. 84. Le copie `x:` le riempie lo scambio, **dopo** la fine del Vcycle: "Prima dello scambio una copia vale ancora R_k, ed è giusto" (`contratti/ISA.md` §6).
**Prova** (`p5f.py`, nessun guasto): presa alla lettera, la regola boccia **726 programmi giusti su 985** (5.837 posti). `04b` aveva scritto "ogni copia **nella FPGA**"; nel piano quelle parole mancano.
Chi scrive P5 se ne accorge subito, per questo è basso.
**Correzione:** "ogni padrone e ogni copia nella stessa FPGA contiene il suo `next`; per le copie in altre FPGA la casella che le riempie porta il `next` della loro parola".

## Le sezioni della skill
**Perimetro.** Accettato com'è (*deciso da Claude, da rivedere*): più di 8 file con le prove, ma un lavoro per modulo e funzioni esistenti da fuori. Un file unico con sostituzioni a caldo resta la forma scartata al giro 1.
**Fatti ricontrollati** (righe "reality", a mano): 3.601 (`periodo-meglio.txt` r. 1) e 3.781; 2.570 / 2.843 / 2.568; 31.918 e 2.607; `vivo` a r. 71; `RISULTATI-A2.md` r. 66-67; D4 e D5 (`PIANO-v4.md` r. 828-829) rispettate; somme 9 + 7,5 = 16,5.
**Architettura.** Nessun rilievo. P7 si può fare con la riga di comando del §3: FNX-IR già impacchettato più la divisione fissata di `prepara.py`, che è fatta sullo stesso FNX-IR e quindi passa il controllo dell'impronta.
**Qualità.** Nessun rilievo. **Prestazioni.** Nessun rilievo: vale il conto del giro 4 (P8 circa un'ora e mezza, STIMATO).
**Prove.**
```
morti.py   [P4] [P3] --osserva        parole     [P2] a caso + a mano  [P5] [P6]
dividi4    [P1] [P2] N 1-7 (provato)  registri4  [P2] R e Rn piccoli   [P5] lettura e fine Vcycle (provato)  [B1] testo
tempi      [P1] [P5] in volo, rete    documento  [M1] base, tabella, init: le vedono P2 e P3, non P5
```
**Cosa può andare storto.** Nessun caso silenzioso senza una prova, tranne i valori iniziali di lr10 unito (M1).
**Fuori perimetro:** seconda parte (ferma fino a D4), V = 2, sintesi, runtime, corsia. **In parallelo:** P5 può scriverlo un altro subito.

## Cose da fare
- [ ] **T1** P5 e P6: istruzione, `#base`, tabella, valori iniziali (M1).
- [ ] **T2** P5: copie della stessa FPGA e copie di altre FPGA (B1).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 5 | ISSUES OPEN, un medio e un basso (non registrata: registri vietati) | 2 rilievi: 0 critici, 0 alti, 1 medio, 1 basso |
| Outside Review | altro lavoro del giro | Seconda opinione | — | non fatta qui | — |

- **VERDICT:** **PULITO** (zero critici e alti): 0 critici / 0 alti / 1 medio / 1 basso.

NO UNRESOLVED DECISIONS
