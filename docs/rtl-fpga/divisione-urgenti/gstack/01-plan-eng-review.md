# Revisione tecnica del piano "dividere il chip fra le 8 FPGA contando il lavoro urgente", giro 1 (23/12/2026)

**Esito: NON PULITO.** 0 critici, 0 alti, 4 medi, 4 bassi. L'idea regge: provato il passo 1 su questo chip, la FPGA più carica di lavoro urgente scende da 67.706 a 31.367 operazioni.
Ma il piano lascia aperte quattro cose che, prese dal verso sbagliato, danno una risposta sbagliata.

- **Skill:** gstack `plan-eng-review` 1.0.0 (`SKILL.md` e `sections/review-sections.md`): perimetro, architettura, qualità, prove, prestazioni. Non eseguiti: script di avvio, telemetria, domande, ricerca web, script delle
  "reality rows" e del registro. Revisore esterno: lo lancia un altro.
- **Oggetto:** `PIANO.md` (md5 `81657b9d…`). Correzioni proposte, non applicate.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato (MISURATO):** i numeri del §2 su `/tmp/u/g2.pkl`; il passo 1 con KaHyPar in due modi (seme 1, 3 %); lo spostamento del gruppo PLIC/CLINT; le parole delle divisioni già fatte in A2. Script: `/tmp/ru-gs/p1.py`, `p2.py`, `p3.py` (non nel repo).
- **NON verificato:** il passo 2, il periodo di una divisione nuova, l'RTL. Quindi non so quanto scende il periodo.

## Rilievi MEDI

### M1. Il peso dei vertici urgenti: quello dell'ipergrafo citato peggiora la FPGA più carica
`(10/10)` Piano §3.1: "si prende l'ipergrafo che fa `dividi_fpga`"; "solo i vertici urgenti, pesati col loro lavoro". Il peso di quell'ipergrafo è tutto il cono del vertice, anche la parte non urgente
(`dividi_fpga.py` r. 156: `peso[v] += 1.0 / conta[j]`). In tutto fa 515.942, ma il lavoro urgente vero è 159.850.
**Prova** (`p3.py`, passo 1 con KaHyPar, operazioni urgenti per FPGA con le copie):

| Peso | Per FPGA | Più alta |
| --- | --- | --- |
| oggi | 22.707-67.706 | 67.706 |
| cono intero (ipergrafo di `dividi_fpga`) | 7.390-**79.401** | peggio di oggi |
| solo operazioni urgenti, divise fra i vertici *urgenti* che le usano | 22.723-**31.367** | 1,15 volte la media |

Col primo peso il conto svelto direbbe "non vale", e sarebbe falso.
**Correzione:** scrivere nel §3.1: peso = operazioni da cui dipende un registro mandato fuori, ognuna divisa per il numero di vertici urgenti che la contengono; anche gli iperarchi del passo 1 contano solo quelle. Tolleranza del passo 1: 3 %.

### M2. Non dice su quale grafo si divide, e i due grafi danno risultati diversi
`(9/10)` La divisione di oggi è fatta **prima** di impacchettare i contatori e con **tutte** le letture anticipate (`misura.py`, `divisione_oggi`; `compila_fpga.py` r. 196). Il grafo del §2 (`g2.pkl`) è **dopo** l'impacchettamento e con le sole 258 letture
anticipate della divisione di oggi, su 1.457 (`/tmp/u/e1.py`, `e1.log`).
**Prova:** in A2, a k 96, dividere dopo aver impacchettato dà VCPL 5.838 / 5.781 / 5.900 (semi 1-3); dividere prima dà 4.605 / 4.553 / 5.272 (`a2-misura/A2-k96-b-s*.txt`, `A2-k96-a-a0.txt`, `a2-misura-extra/A2-k96-su-oggi-s*.txt`): in media 21 % in più.
`RISULTATI-A2.md` r. 65-66 conclude "la strada è (a)". Se la divisione nuova parte dal grafo impacchettato, questo effetto si mescola con quello dell'urgente. (Quei VCPL sono con la vecchia divisione fra i core: con `ridividi.py` non è misurato.)
Inoltre su `g2` le altre letture non si possono tagliare: chi legge resta unito alla sua memoria.
**Correzione:** dividere sul grafo di oggi (non impacchettato, tutte le letture anticipate), coi contatori di uno stesso registro nuovo tenuti insieme (se no `misura.py` r. 72 si ferma); poi, come `prepara.py`: `fissa_per`, letture tagliate rifatte, divisione fissata.
Anche il confronto del §3.4 parte da lì, coi semi **2, 3 e 4**: il seme 1 è già la divisione di oggi. Le divisioni 2 e 3 vanno rifatte (in `/tmp/q/div` c'è solo `oggi.pkl`).

### M3. La regola di decisione non usa il confronto pulito
`(9/10)` Il §3.4 dice "se guadagna anche quella, il merito non è dell'idea", ma il §4 confronta solo con oggi. Un guadagno preso cambiando seme risulterebbe "vale". Il 3 % è preso dal rumore dei nomi (0,4 %), non da quello delle divisioni, che è molto più grande.
**Prova:** stessa strada, solo il seme diverso: VCPL 4.605 / 4.553 / 5.272, cioè 15,8 % fra il più basso e il più alto (file di M2). In più si sceglie la migliore di 2-3 divisioni nuove.
**Correzione:** nel §4 "vale" chiede **anche** che il periodo lento sia almeno il 3 % sotto la migliore delle divisioni di confronto, con lo stesso numero di prove per parte, sulle stesse compilazioni. Se batte oggi ma non il confronto: "guadagna, ma basta cambiare seme".

### M4. Il filtro sulle parole butta via le candidate prima di misurarle
`(9/10)` §3: "si tengono solo divisioni che non superano" 2.666 parole in arrivo, né le parole in uscita di oggi. La FPGA 1 è già a 2.666 esatte.
**Prova 1** (`p2.py`): la prima mossa del piano B (gruppo PLIC/CLINT, 462 pozzi, dalla FPGA 3 alla 0, 2, 6 o 7) porta la FPGA 3 a **3.080** in arrivo e **4.435** in uscita (oggi 2.469 e 4.348): scartata in tutti e 4 i casi.
**Prova 2:** le tre divisioni rifatte di A2 (b) arrivano a 2.775 / 2.825 / 2.718: scartate tutte. Il risultato sarebbe "non vale" per colpa del filtro. E la frase dopo ("se la migliore lo supera, X si rifà") dice il contrario.
Poi `otto.py` dà solo il trasporto: i 788 e 810 cicli di consegna dentro X no (`quota-scambio/PIANO.md`, "X usati").
**Correzione:** togliere il filtro. Per ogni finalista X = trasporto (`otto.py --matrice`, coi lotti veri) + consegna rifatta in proporzione alle parole; stesso trasporto nell'RTL. Le parole restano nel conto svelto come costo, non come divieto.

## Rilievi BASSI
- **B1. La regola non copre tutti i casi (§4).** Lento −2 / −2 / −2 % e veloce −12 / −12 / −12 % dà "non vale" e il rimedio si toglie; "scende in media" non dice di quanto né con quale trasporto. **Correzione:** esito in più "vale solo col trasporto veloce" (almeno 3 % in tutte e tre, lento non peggiore dell'1 %); "in parte" = media almeno −3 %.
- **B2. "Legge 388 registri del PLIC" è solo un pezzo (§2).** **Prova** (`p1.py`): legge 1.375 registri, 692 già in altre FPGA e 683 nella FPGA 3; quelli sotto `plic_domain` sono 390. È il motivo per cui spostarlo costa parole. **Correzione:** scriverlo.
- **B3. Tempo di macchina troppo basso (§8).** **Prova:** `prepara.py` 690-894 s (`/tmp/q/a0.log`, `a1.log`), `ridividi.py` 427 s sommando le 8 FPGA di a0, più calendari e RTL: circa 20-25 minuti l'una, non 15. Servono almeno 8 compilazioni (2-3 nuove e 3 di confronto su a0, la migliore su a1 e a2): circa 3 h, non 1,5; con M3 anche il confronto su a1 e a2, circa 4 h. **Correzione:** stima 6-7 h, o compilare su a0 solo le due migliori per parte.
- **B4. Il controllo del conto svelto è vago (§3.2).** "Circa il doppio" non fa fallire niente. **Correzione:** chiedere i numeri esatti di oggi: operazioni urgenti (contate a 1 l'una, prima dei costi) 30.631 / 26.904 / 22.707 / 67.706 / 27.863 / 25.064 / 28.941 / 23.061; arrivo 2.592 / 2.666 / 2.455 / 2.469 / 2.541 / 2.626 / 2.404 / 2.412; 20.165 parole.

## Le sezioni della skill
- **Perimetro:** accettato com'è. Un programma nuovo più il conto svelto; compilatore, calendari, controlli e RTL si riusano. Nessun doppione trovato nei documenti citati dal §1.
- **Architettura:** M1, M2, M4. Il flusso giusto:
```
grafo di oggi (non impacchettato, tutte le letture) -> urgenti -> passo 1 -> passo 2 -> urgenti nuovi? (al più 3 giri)
   -> fissa_per -> letture tagliate rifatte -> 8 pezzi -> ridividi -> insieme (X della divisione) -> controlla + RTL
```
- **Qualità:** B2. **Prove:** M3, B1, B4. **Prestazioni:** B3; memoria: picco di `prepara.py` 5.089 MiB per il processo padre, coi 3 figli va fatta una compilazione alla volta (già nel piano B).
- **Guasti silenziosi:** nessuno senza controllo, corretti M1-M4: gruppo spezzato fermato da `dividi_fpga.py` r. 190, memorie troppo grandi da `dividi._memorie`, registri e programma da `verifica.troppo`.
- **Lavoro in parallelo:** no, va in fila.

## Punti

**Confermati**
- 671 registri fuori dalla FPGA 3, 225-304 dalle altre; 20.165 parole; 67.706 operazioni urgenti; la lettura da 85 bit vuole 22.916 operazioni; al più 2.666 parole in arrivo.
- Periodi di oggi, e che decide sempre la FPGA 3 (`risultati/conto.txt`, `periodo-a*.txt`: 4.678 / 4.687 / 4.669 e 4.161 / 4.641 / 4.325). Le stime −9 % e −6 / −12 / −5 % sono quelle di `quota-scambio/gstack/05`.
- Il lavoro urgente si può spargere davvero: 31.367 al massimo, contro 67.706 (M1).
- Il gruppo di PLIC/CLINT non è troppo grande: 19.156 operazioni urgenti sue contro 19.981 di media per FPGA, e solo 792 bit di memoria.

**Corretti:** nessuno (primo giro).

**Aperti**
- M1, M2, M3, M4, B1, B2, B3, B4.
- Da guardare nella misura, non è un errore del piano: in a1 la FPGA 3 è lenta anche **senza** scambio (4.686 contro 3.416-3.731 delle altre, `periodo-a1.txt`), con un carico per core normale (2.789). Lì la causa può non essere il lavoro urgente.
