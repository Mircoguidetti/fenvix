# Dividere il chip fra le 8 FPGA contando anche il lavoro urgente: piano (23/12/2026)

Richiesta: rimedio 1 di `quota-scambio/RISULTATI.md` §3, affidato dal coordinatore il 22/12 23:41 UTC nell'autonomia data da Mirco. 0 €, solo questa macchina.
**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, a startup di chip che usano Verilator. Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## 1. La domanda
Rocket a 64 core su 8 FPGA da 96 core, V = 1. Oggi il periodo è 4.690 / 4.696 / 4.679 cicli col trasporto lento e 4.163 / 4.643 / 4.327 col veloce (a0 / a1 / a2, MISURATO, `quota-scambio`). Decide la FPGA 3, che ha 64.524
istruzioni urgenti (da cui dipende un valore mandato fuori) contro 23.949-36.453 delle altre. Se il chip si divide contando anche quel lavoro:
1. quanto scende il periodo? Il conto da verificare è STIMATO: −9 % lento (solo a0), −6 / −12 / −5 % veloce;
2. si resta nei limiti del core v4?
**Se non guadagna, si scrive e ci si ferma.**

**Cercato prima, non esiste già:** `fase2/SPOSTA.md` r. 275 (idea B: pesi sui nodi urgenti, ma fra i core, mai fatta); `PIANO-v4.md` r. 373 (voce D, 3 g: rimettere sulla stessa FPGA i registri delle ricorrenze, per due cicli in volo);
`fase3a/a2/RISULTATI-A2.md` (divisioni rifatte con altri semi, senza guardare il lavoro urgente); `fase2/FRA-FPGA.md` (alfa, semi, memorie); `sovrapposizione/` (stessa divisione); `quota-scambio/` (divide solo fra i core); `git log`.

## 2. Cosa si sa già (MISURATO il 23/12, sul grafo del chip)
- La FPGA 3 tiene tutta la parte comune del chip: bus, coerenza, PLIC, CLINT. Manda fuori 671 registri, le altre 225-304.
- **Un solo registro da 85 bit** (la lettura anticipata della memoria `cbus/buffer/nodeIn_d_q`, cioè la risposta di PLIC e CLINT) vuole 22.916 operazioni, 18.838 delle quali non servono ad altri valori mandati: più di un quarto
  dei 67.706 della FPGA 3. (Compilato pesa molto meno: vedi §3.2.) Legge 1.375 registri (390 del PLIC), 692 dei quali stanno già in altre FPGA: spostarlo costa parole.
- Il resto è sparso su centinaia di registri che condividono logica: spostarne uno alla volta non basta, vanno a gruppi.
- **Si può spargere** (conto del revisore, giro 1): KaHyPar sui soli vertici urgenti porta la FPGA più carica da 67.706 a 31.367 operazioni urgenti. Non dice ancora niente sul periodo.
- **Il seme della divisione fra i core conta quanto l'idea** (revisore, giro 1): in a1, stessa divisione fra le FPGA, `ridividi.py` con seme 2 al posto di 1 sulla sola FPGA 3 porta il periodo da 4.696 a 4.453 (lento) e da 4.643 a 4.190 (veloce).
  Quindi buona parte del "−12 %" atteso in a1 è un seme sfortunato, e una corsa sola per parte non dimostra niente.

## 3. Come
Tutto in `lab/rtl-fpga/divisione-urgenti/`. Compilatore, `quota-scambio` e core v4 si leggono e si usano da fuori: core v4 fermo a `5ce5786d`, compilatore a `924dc4a9`. KaHyPar non è modificato.
1. **Il grafo è quello di oggi** (`grafo.py`): con tutte le 1.457 letture anticipate e prima di impacchettare i contatori, perché dividere dopo dà un calcolo più lungo del 21 % (A2). L'ipergrafo è quello che `dividi_fpga` passa davvero a
   KaHyPar, preso da fuori. In più, i contatori di uno stesso registro nuovo restano insieme.
2. **Dividere in due passi** (`dividi_urgenti.py`). Passo 1: solo i vertici che mandano un registro, in 8 parti uguali (3 %). **Peso = sole operazioni urgenti**, ognuna divisa fra i vertici urgenti che la contengono; anche gli iperarchi contano solo
   quelle. Passo 2: tutto il chip con quei vertici fermi, con pesi, iperarchi e 3 % di oggi. Chi manda dipende dalla divisione: si parte da quella di oggi e si ripete 3 volte.
   **Esito (MISURATO, 23/12): peggiora.** Già al primo giro la FPGA più carica sale da 65.323 a 72.737 operazioni urgenti e tutte superano 46.000: spezzare la parte comune fa nascere registri mandati nuovi. Si è passati al
   piano B, che diventa il metodo: **`sposta_urgenti.py`** parte da una divisione e sposta un pozzo, o un blocco del chip, fra tutte le FPGA, rifacendo a ogni mossa il conto vero di urgente, copie e parole (ricottura simulata). Il costo cresce con
   la quarta potenza dell'urgente di ogni FPGA, così conta soprattutto la più carica. Limite di lavoro per FPGA: quello della più carica alla partenza, con le copie (sul peso di KaHyPar può andare un po' sopra il 3 %: 3,5 % nella prima versione).
   **I pesi sono istruzioni compilate, non operazioni** (`pesi.py`): contando le operazioni si sceglie guardando la FPGA sbagliata (provato dal revisore al giro 4). La stima del lavoro urgente per FPGA si controlla su due divisioni che non ha visto.
   **Causa vista nel frattempo:** sulla FPGA 3 stanno 2.048 contatori della porta di memoria, 23.288 istruzioni solo loro su 64.524. La risposta PLIC/CLINT, che nel conto delle operazioni sembrava più di un quarto, compilata vale 5.815 istruzioni.
   Una mossa alla volta non sparge i contatori, perché il primo gruppo spostato deve copiare la loro parte comune: per questo si parte spargendoli già su 2-4 FPGA (`--parti`). Semi, partenze e parametri di ogni corsa stanno nel suo file di testo in `risultati/`.
3. **Conto svelto** per scegliere, senza compilare: per ogni FPGA operazioni, operazioni urgenti, parole in arrivo e in uscita. Il numero delle parole è un costo, **non un divieto**.
4. **Compilazione vera** (`prepara_corta.py`), con gli stessi passi di `prepara.py`: divisione fissata, letture da anticipare **scelte di nuovo** per ogni divisione, pezzi, legalizzazione, LUT; poi `ridividi.py` e `insieme.py`.
   Controllo: con la divisione di oggi deve dare programmi, caselle e parole uguali, istruzione per istruzione, a quelli di `prepara.py`.
5. **Confronto pulito.** Tre divisioni: quella di **oggi**, la **nuova**, la **cieca** (stesso grafo, stessi vincoli, un passo solo, senza guardare l'urgente). Cieca: semi 1, 2 e 3. Nuova: tre corse finali (partenze oggi e cieca seme 2, contatori su 3 o 4 FPGA). Le corse di messa a punto si contano nei risultati. Di ognuna passa alla compilazione la migliore del conto svelto (nuova: meno urgente nella FPGA più carica; cieca: meno km1, cioè la regola di oggi). Se la nuova batte oggi, su a0 si compilano anche le altre due cieche, perché il km1 più basso non è sempre il più veloce (A2). Tutte e tre su a0, a1 e a2, ognuna con i **semi 1, 2 e 3** di `ridividi.py`. Per ogni FPGA si tiene il seme con il calcolo più corto,
   con la stessa regola per tutte e tre; si riportano anche i tre semi da soli.
6. **Lo scambio X di ogni divisione.** Le parole cambiano, quindi X si rifà: trasporto con `otto.py --matrice` sulla matrice delle parole, più la consegna di oggi (788 e 810 cicli) in proporzione alle parole in arrivo della FPGA che ne riceve di
   più. Lo stesso trasporto, con lo stesso aumento, va nell'RTL (oggi 2.032 e 982). Decide l'RTL: se il suo periodo è più lungo di P, X era troppo corto e si alza.
7. **Controlli finali** su ogni caso: `controlla.py` (errori e limiti del core v4), `limite.py`, `rtl_quota.py`.

## 4. Regola di decisione, scritta prima
Si confronta il periodo col trasporto lento e con quello veloce, a parità di tentativi (migliore seme per FPGA), e la mediana dei tre semi. **Gli esiti si leggono in ordine: vale il primo che torna.** Su a0 la cieca con cui si confronta è quella col periodo più corto fra quelle compilate; su a1 e a2 si usa la cieca che vince su a0.
- **Vale** se, nei limiti del core v4, il periodo lento scende di almeno il 3 % in tutte e tre le compilazioni **sia contro oggi sia contro la cieca**, anche come mediana, e il veloce non peggiora di più dell'1 % in nessuna.
- **Vale solo in parte** se, nei limiti del core v4 e anche come mediana dei semi, scende di almeno il 3 % in media contro tutte e due, oppure se scende di almeno il 3 % in tutte e tre con uno solo dei due trasporti. In tutti e due i casi l'altro trasporto non deve peggiorare di più dell'1 %. Si scrive quando usarla.
- **Basta cambiare seme** se batte oggi ma non la cieca, o se il guadagno viene dai semi di `ridividi.py`: si usa quello, che è gratis, e l'idea si toglie.
- **Non vale** altrimenti. Ci si ferma e il rimedio si toglie dalla lista.
- Se la differenza fra i semi (dal più alto al più basso, stessa divisione) è più grande del guadagno mediano, lo si scrive accanto al risultato.

## 5. Controlli
Il circuito non cambia: ogni registro, memoria e uscita sta in una FPGA sola, e `CF.pezzo` ricopia la logica che serve (compilatore di oggi, con le sue prove). In più: ogni parola letta fuori è mandata; stesso numero di registri e memorie del
chip; calendari controllati da `verifica.py`, scritto a parte; con la divisione di oggi le parole dopo la compilazione corta devono essere 20.165 (il conto svelto ne dà di più, perché viene prima dei contatori impacchettati); il lavoro urgente del conto svelto si rifà in un secondo modo sui programmi FNX-W compilati. Guasto messo apposta: una divisione con un gruppo di memoria spezzato deve essere rifiutata.

## 6. Cosa non fa
Non cambia il compilatore: se vale, resta da metterci il passo nuovo. Non misura il trasporto vero (AWS), host e fermata, né altri chip. Il Rocket a 64 core ha una parte comune grande in una FPGA sola: su un chip con più parti
comuni il guadagno può essere diverso.

## 7. Piano B
| Se | Allora |
| --- | --- |
| (scattato) nel conto svelto la FPGA più carica non scende sotto l'urgente di oggi, 65.323 | si parte dalla divisione di oggi e si spostano solo gruppi dalla FPGA 3 (gruppo della risposta PLIC/CLINT per primo) |
| Un gruppo è troppo grande per spostarsi | si toglie quella lettura dalle anticipate, o la si calcola in due FPGA |
| La memoria non basta (15 GB) | una compilazione alla volta |

## 8. Stima, rifatta
Non 3 giorni: **circa 6 h** (fascia 5-8 h). Grafo e divisioni 1 h; compilazioni 2,5 h di macchina (9 in tutto, più 3 semi per ognuna: circa 200 divisioni fra i core da un minuto, 3 alla volta); controlli e RTL 0,5 h; testo 0,5 h;
revisioni 1,5 h. Motivo: calendari, controlli e RTL esistono già; è nuovo solo il passo fra le FPGA. I 3 giorni erano di un altro lavoro (le ricorrenze per due cicli in volo).

## 9. Revisione del piano
| Giro | gstack `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 / 0 / 4 medi / 4 bassi (`gstack/01`) | NON PULITO: 0 / 1 alto / 2 medi / 1 basso (`gstack/01b`) | corretti tutti: peso dei soli urgenti, grafo di oggi, semi uguali per tutti, confronto con la divisione cieca dentro la regola, niente divieto sulle parole, X rifatto, stima |
| 2 | NON PULITO: 0 / 0 / 2 medi / 5 bassi (`gstack/02`) | NON PULITO: 0 / 1 alto / 0 / 4 bassi (`gstack/02b`) | il metodo regge; `grafo.py` andava in errore: corretto. Divisione vera messa nelle cartelle (`metti_div.py`), km1 stampato e 3 % controllato, esiti letti in ordine, righe d'uso |
| 3 | NON PULITO: 0 / 0 / 1 medio / 1 basso (`gstack/03`) | NON PULITO: 0 / 0 / 1 medio / 3 bassi (`gstack/03b`) | `otto.py` rifiutava la matrice (provato: ora dà 890 e 1.878 cicli); regola del §4 e soglia del piano B; scritto l'esito della prima strada e il metodo nuovo |
| 4 | **PULITO**: 0 / 0 / 0 / 3 bassi (`gstack/04`) | NON PULITO: 0 / 0 / 1 medio / 4 bassi (`gstack/04b`) | pesi in istruzioni compilate (`pesi.py`), causa corretta, contatori sparsi alla partenza, parametri scritti nei file, regola del §4 senza doppi sensi, `catena.sh` che riparte bene |
