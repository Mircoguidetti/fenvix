# Prova 5 (calcolo su tracce vere): risultati

Deciso da Claude, da rivedere. Programma `script/tracce.py`, con due metodi nello stesso file: per giri e per spazzata degli eventi. Leggono i dati nello stesso modo e usano la stessa regola per l'umano, quindi non sono del tutto indipendenti. Il revisore esterno ha rifatto le quote con un suo programma e ottiene gli stessi numeri. Uscita in `risultati/tracce.txt`. Dati TraceLab: 8.058 sessioni, 665 mila giri, 84 mila pause dell'umano.

## Cosa vendiamo e a chi (una riga)
Liberare la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), ad aziende che fanno girare quelle sandbox sui propri server.

## In breve

**1. Dove passa il tempo una sandbox accesa.**

La piattaforma la spegne dopo T minuti senza attività. I due metodi coincidono entro 0,1 punti sull'umano e sugli strumenti; sul modello il metodo 2 dà 3-5 punti in più, perché ci mette dentro anche gli spazi non classificati.

| Spegnimento dopo | Attesa dell'umano | Attesa del modello | Strumenti in esecuzione | Altro |
|---|---|---|---|---|
| 5 min | 37% | 21-26% | 36% | 0-5% |
| 15 min | 50% | 17-21% | 29% | 0-4% |
| 30 min | 57% | 15-18% | 25% | 0-3% |
| mai | 91% | 3-4% | 5% | 0-1% |

- La revisione esterna aveva ragione: il 91% vale solo se la sandbox non si spegne mai.
- Con uno spegnimento realistico, l'attesa dell'umano resta comunque **la parte più grande**: 37-57% del tempo acceso. L'attesa del modello pesa il 15-26%.
- Sommate, le attese sono il **63-75%** del tempo in cui la sandbox occupa RAM senza lavorare. È il tempo su cui Fenvix agisce.

**2. Quanto preavviso c'è prima che la sandbox serva di nuovo.**

- **Dopo un messaggio dell'utente**: la prima chiamata a strumento arriva dopo 9,5 s di mediana (il 90% dopo più di 3,8 s), su 51.580 casi.
  - Se Fenvix scongela quando arriva il messaggio, ha 4-10 secondi per riportare su la sandbox.
  - Le prove 3 e 4 mostrano che bastano 0,34 s (prova 3) e 1,5 s (prova 4).
  - **Per le attese dell'umano il problema del ritorno lento non c'è.**
- **Dopo un risultato di strumento** (attesa del modello): dall'ultimo blocco di testo o ragionamento alla chiamata a strumento passano 1,2 s di mediana. Solo il **31%** dei casi ha almeno 1,5 s; nel 28% la chiamata arriva senza nessun blocco prima.
  - **Correzione dopo la revisione:** Codex scrive tutti i blocchi insieme (spazio di 0,01 s qualunque sia la lunghezza), quindi lì il preavviso non è misurabile e abbassava la media.
  - Solo Claude: mediana 1,76 s.
    - Le chiamate con un blocco prima hanno almeno 1,5 s nel 55,7% dei casi.
    - Contando a zero quelle senza blocco prima, si scende al 38,5%. Quelle hanno comunque lo streaming degli argomenti, ma non è misurabile.
  - Il registro di Claude segna la **fine** del blocco. Lo spazio cresce con la lunghezza degli argomenti, a circa 50-56 token/s (revisore), quindi misura la durata dello streaming degli argomenti.
  - Seconda stima: dalla lunghezza degli argomenti (197 caratteri di mediana) a 47 token/s viene il 38% sopra 1,5 s. Coincide con il 38,5% di Claude.
  - **Per le attese del modello il preavviso basta in circa il 40-55% dei casi.** Negli altri il ritorno con H costa 0,44-0,77 s (prova 4b).

## Cosa vuol dire per il prodotto (deciso da Claude, da rivedere)

Due modalità, scelte dai segnali dell'agente:
1. **Attesa dell'umano** (la più grande). Si congela tutta la sandbox, poi swap e svuotamento: 8 MiB invece di 210 (prova 3). Quando arriva il messaggio dell'utente si scongela.
   - Se l'agente sta fuori dalla sandbox, il messaggio va subito al modello. La sandbox ha 4-10 s per tornare (ne bastano 0,34), quindi l'utente non vede ritardo.
   - Se l'agente sta dentro la sandbox (correzione del revisore), l'agente deve svegliarsi prima di mandare il messaggio al modello. Si aggiunge il suo risveglio prima della risposta: va scongelato per primo. Il costo non è misurato da solo; la sandbox intera torna in 0,34 s.
2. **Attesa del modello**. Si congela solo il contorno (prova 4) quando l'attesa è abbastanza lunga. Si scongela al primo segnale di chiamata a strumento. Quando il preavviso manca si paga 0,4-0,8 s, oppure si usa lo swap senza congelare.

La revisione CEO aveva chiesto un'altra cosa: **l'anteprima viva durante l'attesa dell'umano**. Negli app builder l'utente guarda l'anteprima mentre pensa, quindi la sandbox deve scongelarsi alla prima richiesta all'anteprima. Non è misurato: va nel prototipo.

## Previsioni contro risultati

| Previsione (scritta prima) | Risultato | Esito |
|---|---|---|
| Senza spegnimento, l'umano supera l'85% | 91% | giusta |
| Con 15 min, l'umano tra 40 e 70% | 50% | giusta |
| Preavviso dopo il messaggio dell'utente: mediana 3-8 s | 9,5 s | sbagliata, più alto del previsto |

## Errori trovati e corretti durante il calcolo

- La prima versione del metodo 1 contava solo il primo messaggio dell'utente di ogni giro.
- Contava due volte i messaggi che compaiono in più giri: una risposta del modello è divisa in più messaggi.
- Prendeva come ingresso il primo risultato invece dell'ultimo.
- Effetto: il modello risultava 11% e la quota dell'umano era sbagliata. Dopo la correzione i due metodi coincidono.

## Cosa il calcolo copre e cosa no

Copre:
- uso reale di Claude Code e Codex da parte di 43 sviluppatori;
- tempi di ogni messaggio, chiamata e risultato.

Non copre:
- **Piattaforme che ospitano sandbox** (app builder come Lovable, Bolt, Replit), dove le pause e l'uso dell'anteprima possono essere diversi.
- **Agenti in background** senza umano: CI, webhook. Lì non c'è il preavviso del messaggio dell'utente.
- **La durata vera dello streaming degli argomenti.** I tempi del registro sono di fine blocco; la seconda stima usa una velocità media.
- **L'attesa del permesso dell'utente dentro un'esecuzione di strumento.** Nelle tracce conta come "strumenti".
  - Il revisore ha stimato che l'umano salga fino al 53% a 5 min.
  - Rifatto tagliando anche queste attese allo spegnimento, come le altre: le domande all'utente (AskUserQuestion, ExitPlanMode) e gli strumenti oltre 5 min spostano meno di 1 punto (umano 38% a 5 min, 51% a 15 min).
  - Ci sono poche attese lunghissime: se la sandbox si spegne, non costano RAM.
  - Se invece la piattaforma non spegne una sandbox che aspetta un permesso, l'umano è più alto.
- **Gli spegnimenti veri delle piattaforme.** T è un'ipotesi: 5, 15 e 30 min.

## Revisione esterna e correzioni

- Il revisore ha rifatto le quote con un suo metodo: coincidono (37,2 / 26,6 / 36,2% a 5 min).
- Correzioni applicate:
  - preavviso dopo uno strumento calcolato solo su Claude: 38,5-55,7% invece del 31%;
  - "nessun ritardo" limitato all'agente fuori dalla sandbox;
  - i due metodi dichiarati non del tutto indipendenti.
- Non accettata, con prova: "l'umano sale al 43-53% se si spostano domande e permessi".
  - Rifatto tagliando quelle attese allo spegnimento, come le altre pause, l'effetto è sotto 1 punto (varianti B e C in `risultati/tracce.txt`).
  - Il numero del revisore viene probabilmente dal non tagliarle. Quale lettura è giusta dipende da cosa fa la piattaforma durante un permesso in attesa: non verificato.
