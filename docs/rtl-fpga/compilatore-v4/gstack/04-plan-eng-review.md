# Revisione tecnica del piano del compilatore v4, giro 4 (skill gstack `plan-eng-review`, 23/12/2026)

Bersaglio: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md` (md5 `2ddae529…`, non ancora in git; ramo `claude/agenti`), riletto tutto.
Skill seguita dai file (`SKILL.md` e `sections/*.md`), senza avvio, telemetria, registri né domande.

**Esito: PULITO. 0 critici / 0 alti / 0 medi / 0 bassi.** Le correzioni del giro 3 sono giuste e non hanno rotto altro. Ho provato la strada del §3 nelle parti mai provate prima
(tori qualunque compreso 12 × 8, divisione data, `--osserva`, memorie senza istruzioni): 3.866 programmi su 3.866 uguali all'interprete.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** il piano, i sei rapporti dei giri 1-3, il codice citato, parti dei contratti ISA v2 e v4, i file dei risultati da cui vengono i numeri controllati qui sotto.
- **Verificato eseguendo** (`/tmp/rv-gs4`, ogni corsa sotto 1 minuto, non salvate nel repository): `prova.py`, `impronta.py`.
- **NON verificato:** nessun chip vero compilato (limite di 1 minuto e 2 GB), quindi né la soglia di P7 né quanto costano i due passi su lr10: lo dicono P7 e P8. I rimedi dei registri (§3.6) e lo spostamento con le regole
  nuove (§3.8) non esistono ancora: ho controllato solo la regola. `lab/rtl-fpga/compilatore-v4/` è vuota.

## Le correzioni del giro 3

| Rilievo | Dove è adesso | Giudizio |
| --- | --- | --- |
| 03-B1, da dove P5 prende il valore giusto | P5, P6 | giusta: (registro, numero della parola) dal FNX-W prima di togliere, e il guasto lo deve prendere anche P5 da solo |
| 03-B2, soglia di P7 | P7 | giusta: 3.601 è il massimo della riga 1 di `oggi-a0/periodo-meglio.txt`; 3.601 × 1,05 = 3.781 |
| 03-B3 / 03b-B1, memorie senza istruzioni, meno di N core | §3.4 | **giusta, provata** (sotto) |
| 03b-M1, contatori impacchettati e divisione data | §1, §3 `--divisione`, §7, P7 | **giusta, provata** la divisione data (sotto). `RISULTATI-A2.md` r. 66-67 dice quello che il piano riporta |
| 03b-B2, fonte dei 275 cicli | §4 | giusta: 2.570 / 2.843 / 2.568 nei tre file di `lr10sm/` |

## Le prove

**`prova.py`**: la strada del §3 fatta con i pezzi che esistono (prototipo del giro 3 allargato): stato morto, divisione fra le FPGA, due passi con KaHyPar, memorie in 1 core su N, `o8.posti`, banco in due parti, parole non lette tolte
senza cambiare il numero. Circuiti a caso del generatore della fase 2, F 1-4, L 3 e 14, Rn 8, 32 e 256, 12 cicli sul modello v2 della fase 3 contro l'interprete.

| Cosa | Quante volte |
| --- | --- |
| Circuiti provati | 4.165 |
| **Eseguiti e uguali** | **3.866 su 3.866** (N 1: 1.374; N 2: 1.415; N 4: 1.077) |
| di cui con toro 12 × 8 | 298; gli altri su 12 tori, anche con NX < NY (1 × 2, 1 × 4, 2 × 3, 2 × 4, 2 × 6, 3 × 5) |
| Rifiutati | 155 senza stato che arriva a un'uscita, 144 con la rete piena (qui non ci sono i rimedi) |
| Fra i provati | 1.505 con la divisione data da file, 984 con `--osserva` e stato morto tolto, 277 memorie senza istruzioni, 319 parole non lette tolte |

Controllato a ogni programma: il toro è quello chiesto e, con N 2 e 4, ogni memoria sta in un posto di `posti_memoria`.
Nella prima corsa 169 programmi erano fermati dal modello ("casella … non è nella tabella degli scambi"): era il mio prototipo, che toglieva il posto della parola ma lasciava l'`XSEND`. Il §3.3 toglie tutti e due, quindi
il piano è giusto; e se il codice ne dimentica uno il modello si ferma, non dà valori sbagliati.

**`impronta.py`**: FNX-IR scritto e riletto, divisione in un file: l'impronta resta uguale in 400 casi su 400. Quindi `--divisione` può avere lo stesso controllo di `compila_fpga.py`, come dice il §3.

## Rilievi

Nessuno. Le cose che ho guardato e che non diventano rilievi perché non fanno danno: N va bene solo se è 1, 2, 4 o 8 (`o8.py`, `PASSO`): un altro valore si ferma con un errore, e il piano usa 1, 2 e 4;
una divisione data fatta prima di togliere lo stato morto è rifiutata dall'impronta, e P7 usa `--tieni-stato-morto`.

## Le sezioni della skill

**Perimetro.** Accettato com'è. I moduli nuovi sono più della soglia della skill (8 file con le prove), ma ognuno ha un lavoro suo e le funzioni che esistono si usano da fuori. *Deciso da Claude, da rivedere.*

**Fatti ricontrollati** (righe "reality" della skill, a mano; non registrate):

| Voce | Esito | Dove |
| --- | --- | --- |
| premesse | giuste | `FnxRocket.scala` r. 55 e 71; `carica4.py` r. 286-290 (toro uguale); `RISULTATI-A2.md` r. 66-67; `RISULTATI-LR10.md` §3 (impacchettare non conviene) e §4 (31.918 e 2.607) |
| già fatto? | no | nessun compilatore v4 nel repository; la fase 2 è ferma a `924dc4a9` |
| comandi e funzioni citati | ci sono | `divisione=` e impronta in `compila_fpga.py`; `urgenti`, `_parti` in `ridividi.py`; `assegna`, `posti`, `posti_memoria` in `o8.py` |
| decisioni | rispettate | D4 e D5 (`PIANO-v4.md` r. 828-829) |
| numeri | tornano | 645 e 234 registri, 0 core oltre (`lr10sm/p*-k331-N4-s1.json`); 2.717 → 2.770 (`divisione-urgenti` §4); 5.001-5.072 e 4.679-4.696 (`quota-scambio` §2); somme 9 + 7,5 = 16,5 |

**Architettura.** Nessun rilievo. Due forme già confrontate nel giro 1 (moduli per passo, oppure un file che sostituisce a caldo la fase 2): resta la prima.
**Qualità.** Nessun rilievo.
**Prove.** Nessun buco.
```
morti.py    [P4] uguale al vecchio [P3] --osserva      parole     [P2] a caso + a mano  [P6] guasto  [P5] valore dal FNX-W
dividi4     [P1] tori di oggi [P2] N 1, 2, 4 [P7] 12 x 8   registri4  [P2] R e Rn piccoli  [P5] valore letto  [P6] un tetto solo
documento   [P5] a ogni compilazione                    VCPL       [P7] 3.781  [P8] un passo contro due
```
**Prestazioni.** Nessun rilievo. P8 con un passo e con due: 48 compilazioni (8 FPGA × 3 semi × 2) da 87-129 s nei file di O8, circa un'ora e mezza una alla volta (STIMATO), più il primo passo di KaHyPar.
**Cosa può andare storto.** I casi silenziosi trovati nei giri 1-3 (numero della parola, registro riusato troppo presto) hanno tutti e due una prova che li vede. Nessuno nuovo.
**Fuori perimetro:** seconda parte (ferma fino a D4), V = 2, sintesi, runtime, corsia. **In parallelo:** P5 può scriverlo un altro subito. **Cose da fare:** nessuna.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 4 | CLEAN (non registrata: registri vietati) | 0 rilievi |
| Outside Review | altro lavoro del giro | Seconda opinione | — | non fatta qui | — |

- **VERDICT:** **PULITO**: 0 critici / 0 alti / 0 medi / 0 bassi.

NO UNRESOLVED DECISIONS
