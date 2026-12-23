# Revisione tecnica del piano del compilatore v4, giro 3 (skill gstack `plan-eng-review`, 23/12/2026)

Bersaglio: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md` (md5 `9a077b8a…`, non ancora in git; ramo `claude/agenti`), riletto tutto.
Skill seguita dai file (`SKILL.md` e `sections/*.md`), senza avvio, telemetria, registri né domande: le scelte sono rilievi con una correzione proposta.

**Esito: PULITO. 0 critici / 0 alti / 0 medi / 3 bassi.** Le correzioni del giro 2 sono giuste; le due più importanti (valore letto in P5, lr10 una FPGA alla volta) le ho provate e funzionano.
I 3 bassi sono righe da precisare: non cambiano il disegno.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** il piano, i rapporti dei giri 1 e 2, contratto ISA v2, parti dell'ISA v4 e del progetto del core v4, il codice citato, i file dei risultati da cui vengono i numeri usati qui.
- **Verificato eseguendo** (`/tmp/rv-gs3`, ognuna sotto 1 minuto, non salvate nel repository): `p5val.py`, `a1.py`, `n4.py`, `n5.py`.
- **NON verificato:** nessun chip vero compilato (limite di 1 minuto e 2 GB), quindi né i VCPL di P7 e P8 né i tempi di P8. I rimedi dei registri (§3.6) non esistono ancora: ho controllato solo la regola.
  Il codice nuovo in `lab/rtl-fpga/compilatore-v4/` non c'è: la cartella è vuota.

## Le correzioni del giro 2

| Rilievo | Dove è adesso | Giudizio |
| --- | --- | --- |
| 02b-1 (medio), valore giusto in ogni lettura; lr10 eseguito | P5, P8 | **giusta, provata** (sotto); resta da dire da dove viene il valore voluto (B1) |
| B1, stato tenuto in P7 | P7 | giusta |
| B2 / 02b-2, casella letta da qualcuno | P5 | giusta: vale solo con le parole tolte |
| B3 / 02b-3, N = 1 e tori di oggi | §3.4, P1 | giusta |
| B4, circuiti eseguiti | P2 | giusta |
| B5 / 02b-4, se i due passi costano | §4, dopo la tabella | giusta: scritta prima di misurare, diversa per le due parti |

**Prova** (`p5val.py`): 400 circuiti a caso, F 2-4, k 1-4, L 3 e 14, banco in due parti. Ogni FPGA eseguita da sola contro l'interprete del suo pezzo, con parole `x:` a caso, **registri che partono a caso** (il giro 2
non l'aveva provato) e 34 parole `x:` non lette senza posto. Controllo del valore letto scritto a parte.

| | Programmi giusti | Con il guasto di `02b` (l'allocatore dimentica le letture di `scrivi`) |
| --- | --- | --- |
| Una FPGA alla volta (P8) | 400 uguali su 400 | 144 diversi |
| Valore letto (P5) | 0 errori su 400 | dei 144: 70 presi da questa regola, 74 violano la regola "in volo", che P5 ha già. **Sfuggiti: 0** |

I 12 programmi sbagliati che non violano nessuna regola del modello li prende tutti il controllo del valore. In 2 casi in più P5 vede un errore che in 15 cicli non cambia i valori.

## Rilievi

### B1. BASSO: P5 non dice da dove prende "il valore che quell'istruzione vuole"; se lo prende dalla mappa, non vede il guasto del numero della parola
Sezione: prove. Fiducia 9/10. Piano r. 80 ("rilegge il **programma finito**", "**con la parola che la mappa dice**", "il valore che quell'istruzione vuole").
Il programma finito non contiene il valore voluto (ISA §8: istruzioni, `init`, mappe). E con il guasto A1 del giro 1 è sbagliata anche la mappa, nello stesso modo.
**Prova** (`a1.py`, guasto "numero preso dalla posizione", 2.744 programmi): 5 danno valori sbagliati in silenzio (il primo: seme 142, F 8, k 1, L 14). La regola "la parola che la mappa dice" **non ne vede nessuno (0 su 5)**. Se il
valore voluto è (nome del registro, numero della parola) preso dal FNX-W **prima** di togliere le parole, li vede **5 su 5**.
P2, il caso a mano e P6 proteggono lo stesso il codice: per questo è basso. Ma su lr10 l'unione fra le FPGA la guarda solo P5, perché P8 esegue i pezzi uno alla volta.
**Correzione:** in P5: "il valore voluto è (registro, numero della parola), preso dal FNX-W prima del §3.3, non dalla mappa né dai registri scelti dal compilatore". E il guasto "numero dalla posizione" di P6 deve prenderlo anche P5 da solo.

### B2. BASSO: la soglia di P7 confronta il migliore di 3 semi con un seme solo
Sezione: prove. Fiducia 9/10. Piano r. 82 ("al più 4.017 (5 % sopra 3.826 …)") contro r. 63 (semi 1, 2, 3 e scelta FPGA per FPGA).
3.826 è il seme 1 da solo (`quota-scambio/tutto.sh`: `ridividi.py … 0.03 1`). La stessa compilazione a0, stessi due passi, con 3 semi e la scelta FPGA per FPGA è già misurata: **3.601**
(`divisione-urgenti/risultati/oggi-a0/periodo-meglio.txt`, riga 1; semi da soli 3.826, 3.803, 3.727). Quindi 4.017 lascia passare un VCPL più lungo dell'11,6 % (4.017 / 3.601), non del 5 %.
**Correzione:** soglia 3.781 (5 % sopra 3.601) con i 3 semi; oppure tenere 4.017 ma con il solo seme 1. N 4 costa in mediana circa l'1 % (`RISULTATI-O8.md` §1), quindi il 5 % resta una soglia ragionevole.

### B3. BASSO: con N 2 e 4, `assegna` di O8 "da fuori" rifiuta programmi giusti che oggi si compilano
Sezione: architettura. Fiducia 9/10. Piano r. 25 e §3.4. `o8.py` r. 121: `memoria … senza LLD né LST: caso non previsto qui`.
**Prova** (`n5.py`, 400 circuiti del generatore di P2, F 1): con lo stato morto tenuto **67 hanno una memoria che nessuna istruzione tocca, e tutti e 67 li compila il compilatore di oggi**; con lo stato morto tolto sono 0. Con F 1-4 (`n4.py`) 57 su 400.
Un caso vicino: con meno core di N, `k // N` fa 0 e O8 si ferma (r. 177) anche se il chip non ha memorie (98 circuiti su 380 con lo stato morto tolto). Si ferma con un errore, mai in silenzio; nel 64 core non succede (945 memorie, tutte scritte
o lette). Però P2 perde proprio i casi con `--tieni-stato-morto` e N 2 o 4, che è la forma di P7.
**Correzione:** la memoria senza istruzioni va in un core con memoria dove c'è posto (nella mappa deve esserci); se non ci sono memorie, N non conta. Con k < N e memorie presenti resta l'errore.

## Le sezioni della skill

**Perimetro.** Accettato com'è: moduli piccoli con un lavoro ciascuno, funzioni esistenti da fuori. D5 (O8) e D4 (core ancora da scegliere) rispettate. Somme ricontrollate: 9 + 7,5 = 16,5.
**Architettura.** B3. Restano valide le due forme confrontate nel giro 1; il punto d'incontro delicato è uno, le parole lette da tutte le FPGA prima delle caselle. 18 × 18 con N 4 dà 81 posti con memoria per 324 / 4 = 81.
**Qualità.** Nessun rilievo. Errori con il motivo, nomi tolti scritti, limiti come parametri.
**Prove.**
```
morti.py    [P4] uguale al vecchio, chip senza uscite vere     parole     [P2] a caso + a mano  [P6] guasto  [B1] P5 da solo non lo vede
dividi4     [P1] N 1  [P2] N 2 e 4  [B3] memorie ferme         registri4  [P2] R e Rn piccoli  [P5] valore letto (provato)
tempi       [P1] stessi cicli  [P5] in volo, rete              VCPL       [P8] regola completa  [B2] soglia di P7
```
**Prestazioni.** Nessun rilievo: vale il conto del giro 2 (circa un'ora e mezza per P8, una compilazione alla volta).
**Cosa può andare storto.** Nessun caso silenzioso senza una prova. L'unico che si appoggia a una prova sola è l'unione di lr10 (B1).
**Fuori perimetro:** seconda parte (ferma fino a D4), V = 2, sintesi, runtime, corsia. **In parallelo:** P5 può scriverlo un altro subito.

## Cose da fare
- [ ] **T1** P5: da dove viene il valore voluto; P6: quel guasto preso anche da P5 da solo (B1).
- [ ] **T2** P7: soglia 3.781 con 3 semi (B2).
- [ ] **T3** §3.4: memorie senza istruzioni e chip senza memorie con N 2 e 4 (B3).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 3 | ISSUES OPEN, solo bassi (non registrata: registri vietati) | 3 rilievi: 0 critici, 0 alti, 0 medi, 3 bassi |
| Outside Review | altro lavoro del giro | Seconda opinione | — | non fatta qui | — |

- **VERDICT:** **PULITO** (zero critici e alti): 0 critici / 0 alti / 0 medi / 3 bassi.

NO UNRESOLVED DECISIONS
