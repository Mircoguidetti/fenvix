# Revisione tecnica del piano del compilatore v4, giro 2 (skill gstack `plan-eng-review`, 23/12/2026)

Bersaglio: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md` (md5 `32f1009f…`, non ancora in git; ramo `claude/agenti`, commit ee3cedcd), riletto tutto.
Skill seguita dai file (`SKILL.md` e `sections/*.md`), senza avvio, telemetria, registri né domande: le scelte sono rilievi con una correzione proposta.

**Esito: PULITO. 0 critici / 0 alti / 0 medi / 5 bassi.** Le correzioni del giro 1 sono giuste. Quella dell'alto (parole non lette) l'ho provata: funziona.
I 5 bassi stanno tutti nella tabella delle prove (§4): sono righe da precisare, non cambiano il disegno.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** il piano, i due rapporti del giro 1, il codice e i contratti citati, i file dei risultati da cui vengono i numeri.
- **Verificato eseguendo** (in `/tmp/rv-gs2`, ogni prova sotto 1 minuto, non salvate nel repository): `giusto.py`, `lista.py`, `kah.py`, `p2.py`, `p5.py`.
- **NON verificato:** nessun chip vero compilato (limite di 1 minuto e 2 GB). Quindi non so se P7 starà sotto 4.017 né quanto costano i due passi su lr10: lo dicono P7 e P8.
  I due rimedi dei registri riscritti (§3.6) non esistono ancora fuori dal codice in corso, che qui ho ignorato: ho controllato solo la regola.
  Il rapporto del revisore esterno di questo giro (`02b`) non l'ho letto, per non farmi influenzare.

## Le correzioni del giro 1

| Rilievo | Dove è adesso | Giudizio |
| --- | --- | --- |
| A1 / 01b-2, numero della parola | §1, §3.3, P2, P5, P6 | **giusta, provata** (sotto) |
| 01b-1, Rocket cancellato | §3.1, P3, P4 | giusta; in P7 manca una parola (B1) |
| M1, due tetti nel riparto | §3.6, P6 | giusta: due conti anche per il core d'arrivo, copie trattate a parte, al più 8 giri |
| M2, toro | §3.4, P7, P8 | giusta: 12 × 8 dà 24 posti con memoria per 96 / 4 = 24, 18 × 18 ne dà 81 per 324 / 4 = 81 (contati con la formula di `o8.py` r. 37) |
| M3 / 01b-2, `scrivi_file` e tempi | §3.9, P5, P8 | giusta |
| M4, regola di P8 | §4 | giusta: stessa catena, stessi semi, senza spostamento. I dati sul banco tornano: 645 e 234, 0 core oltre (`lr10sm/p*-k331-N4-s1.json`) |
| 01b-3, X | §5.2 | giusta: 3.713-4.031 e 6.196 tornano (`rtl-a*-X2666.txt`, `sensibilita-a0.txt`) |
| 01b-4, R e Rn piccoli | P2 | giusta: con quei valori il 12 % dei circuiti supera un limite prima dei rimedi (115 su 978), quindi i rimedi partono |
| B1-B4, 01b-5, 6, 7 | §3.1, §4, §6 | giuste: 2.607, 275 su 2.570, soglia 4.017 = 3.826 × 1,05, spostamento nella stima. Somme: 9 + 7,5 = 16,5 |

**Prova della correzione A1** (`giusto.py`): come dice ora il §3.3 (la parola non letta non ha posto né casella, il numero non cambia), con il banco in due parti e F da 2 a 4, nel modello v2 della fase 3 contro l'interprete, 15 cicli:
```
3099 {'parola bassa tolta, alta letta': 49, 'ok': 3099}
```
3.099 circuiti su 3.099 uguali, compresi i 49 con il caso che prima dava valori sbagliati. Prova anche che il banco in due parti con F > 1 gira in quel modello.

**Altre due cose su cui il piano si appoggia, provate:**
- `lista.cpp` era provata solo con L = 14 (`rete.py` r. 20); P2 la usa anche con L = 3. Contro `calendario._calendario`, nodo per nodo, su 1.500 circuiti: L 1, 3 e 14, **1.500 uguali** (`lista.py`).
- KaHyPar con vertici fermi su casi piccoli (il secondo passo, §3.4): 300 circuiti, k 2, 4, 6 e 12, casi piccoli trattati come in `dividi.py` in tutti e due i passi: **nessun blocco, nessun vertice fermo spostato** (`kah.py`).

## Rilievi

### B1. BASSO: P7 non dice che lo stato va tenuto
Sezione: prove. Fiducia 9/10. Piano r. 81 (P7) contro r. 44 (§3.1) e r. 77 (P3).
Il Rocket a 64 core è lo stesso modulo con la sola uscita `vivo` (`FnxRocket.scala` r. 55 e 71). P3 dice "con lo stato tenuto, o con `--osserva`", P7 no: con le opzioni di serie il compilatore si ferma. Con `--osserva` partirebbe, ma
il confronto non sarebbe pari: il 3.826 è del chip con tutto lo stato (`quota-scambio/prepara.py` r. 57-73 non toglie niente).
**Correzione:** in P7 scrivere `--tieni-stato-morto`, e chiedere anche lì quanti registri e memorie cambiano.

### B2. BASSO: P5 boccia programmi giusti quando si tengono tutte le parole
Sezione: prove. Fiducia 9/10. Piano r. 79 ("ogni casella … letta da qualcuno", "0 errori, su ogni programma di P2") contro r. 75-76 (opzione "tutte le parole", "opzioni a caso").
**Prova** (`p5.py`): 150 programmi del compilatore della fase 2, che tiene tutte le parole, tutti con le uscite uguali all'interprete: **5 hanno una casella che nessuna istruzione e nessuna uscita legge** (il primo: seme 23, F 3, k 1).
**Correzione:** "letta da qualcuno" vale solo con le parole non lette tolte; con l'opzione spenta si controlla solo che la casella arrivi a un posto.

### B3. BASSO: P1 non può essere uguale con i posti di O8 sui tori piccoli
Sezione: prove. Fiducia 9/10. Piano r. 75 (P1), §1 e §3.4 (`posti` di `o8.py` "da fuori").
Con pochi pezzi `dividi._posti` prova **tutte** le disposizioni (r. 162-166, fino a 40.320, cioè k ≤ 8 su un toro pieno); `o8.posti` fa solo la ricerca locale.
**Prova** (`lista.py`, 44 traffici a caso): k 4, posti diversi in 12 casi su 22; k 6, 17 su 17; k 8, 5 su 5. In 14 casi su 44 il costo di `o8.posti` è più alto. Posti diversi vuol dire salti e cicli diversi. P1 fallirebbe a voce alta: per questo è basso.
**Correzione:** con N = 1 e k ≤ 8 usare `dividi._posti`. E scrivere che P1 si fa solo sui tori che la regola di oggi sa dare (2 × 1, 2 × 2, 3 × 2, 4 × 3, 10 × 10…): 12 × 8 il compilatore della fase 2 non lo fa.

### B4. BASSO: i 1.000 circuiti di P2 vanno contati fra quelli eseguiti
Sezione: prove. Fiducia 8/10. Piano r. 76, con §3.1 (chip senza stato vivo rifiutato) e §3.7 (errore se nessun seme sta).
Tutti e due i rifiuti capitano con questo generatore. **Misura** (`p2.py`, 1.000 circuiti, R 32-128, Rn 4-32): 52 non hanno nessuno stato che arriva a un'uscita, quindi di serie sono rifiutati; 41 su 978 non stanno nella pipeline con
k = 1, dove non c'è un core vicino in cui spostare. Un compilatore che rifiuta troppo passerebbe P2 con meno prove di quelle scritte.
**Correzione:** "almeno 1.000 circuiti **eseguiti**", scrivere quanti rifiutati e perché, e contare un rimedio solo se il programma poi gira.

### B5. BASSO: la regola di P8 non dice che cosa si fa se i due passi costano
Sezione: prove. Fiducia 8/10. Piano r. 84-85.
La regola dice quando "non costano", non che cosa cambia se costano più del 5 %. Con lo scambio a fine Vcycle (prima parte) mandare presto gli `XSEND` non serve a niente: conta solo il VCPL. Se costano, la scelta giusta è diversa nelle due parti, e il §3.4 li mette sempre.
**Correzione:** una riga prima di misurare, per esempio: "se costano, nella prima parte si compila anche con un passo e si tiene il VCPL più corto; nella seconda decide il periodo". *Scelta proposta da Claude, da rivedere.*

## Le sezioni della skill

**Perimetro.** Accettato com'è: 7 moduli più le prove, ognuno con un lavoro suo; le funzioni che esistono si usano da fuori. Controlli sui fatti: un compilatore v4 vero nel repository non c'è (c'è quello di prova di `isa-v4/`,
per circuiti piccoli); D4 è ancora da scegliere (`PIANO-v4.md` r. 828) e il piano la rispetta; D5 (memorie in 1 core su N) anche; numeri e somme ricontrollati.

**Architettura.** Nessun rilievo. Due forme già confrontate nel giro 1 (moduli per passo, oppure sostituzioni a caldo in un file solo): resta la prima.
Il passaggio delicato è uno: le parole lette si sanno solo dopo le LUT di **tutte** le FPGA, quindi fra il fronte e la divisione fra i core c'è un punto d'incontro. Il §3.2-3.3 lo permette, perché scrive un file per FPGA.

```
chip.fnx -> morti -> catene, letture anticipate, divisione fra FPGA -> per FPGA: legalizza, bilancia, LUT -> file
                                                          |
                     parole lette da ogni FPGA  (si aspettano TUTTE)  -> caselle, numero della parola fisso
                                                          |
per FPGA e seme: due passi -> memorie 1 su N -> posti (B3) -> lista.cpp <-> registri, due tetti, max 8 giri
                                                          |
seme migliore per FPGA -> spostamento sulla più lenta -> documento -> P5 -> modello v2
```

**Qualità.** Nessun rilievo. Errori con il motivo, nomi tolti scritti in un file, niente numeri fissi.

**Prove.**
```
morti.py      [P4] uguale al programma vecchio  [P4] chip senza uscite vere  [B1] P7 di serie si ferma
parole        [P2] a caso + caso a mano  [P5] parola giusta  [P6] guasto     [B2] opzione spenta
dividi4       [P1] un passo, N 1  [P2] N 2 e 4  [P7] 12 x 8                  [B3] tori piccoli
registri4     [P2] R e Rn piccoli  [P5] parti  [P6] un tetto solo            [B4] contare gli eseguiti
tempi         [P1] stessi cicli  [P5] in volo, VCPL, rete, anche su lr10
VCPL          [P7] soglia 4.017  [P8] regola a parità di catena              [B5] manca il "se costano"
```

**Prestazioni.** Nessun rilievo. Conto per P8: 8 FPGA × 3 semi × 2 modi = 48 compilazioni da 83-132 s e 4,1-5,6 GB (JSON di O8): circa un'ora e mezza una alla volta, più il primo passo di KaHyPar, che su lr10 non è misurato. Sta nel giorno previsto.

**Cosa può andare storto.** Nessun caso silenzioso senza una prova: la parola sbagliata la prendono P2, P5 e P6; il programma vuoto lo ferma il §3.1; i tempi di lr10 li guarda P5.

**Fuori perimetro:** seconda parte (ferma fino a D4), V = 2, sintesi, runtime, corsia.

**Lavoro in parallelo:** P5 può scriverlo un altro subito; `dividi4` e `registri4` insieme dopo `fronte`; poi scelta, documento, misure.

## Cose da fare
- [ ] **T1** P7: stato tenuto (B1).
- [ ] **T2** P5: regola "letta da qualcuno" solo con le parole tolte (B2).
- [ ] **T3** P1 e §3.4: `dividi._posti` per k ≤ 8 con N = 1, tori ammessi (B3).
- [ ] **T4** P2: contare gli eseguiti e i rifiutati (B4).
- [ ] **T5** regola di P8: che cosa si fa se costano, prima di misurare (B5).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 2 | ISSUES OPEN, solo bassi (non registrata: registri vietati) | 5 rilievi: 0 critici, 0 alti, 0 medi, 5 bassi |
| Outside Review | altro lavoro del giro | Seconda opinione | — | non fatta qui | — |

- **VERDICT:** **PULITO** (zero critici e alti): 0 critici / 0 alti / 0 medi / 5 bassi.

**UNRESOLVED DECISIONS:**
- B5: che cosa si fa nella prima parte se i due passi costano più del 5 %.
