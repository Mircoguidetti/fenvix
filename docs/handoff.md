# Passaggio di consegne (12 dicembre 2026)

**Questo progetto lavora solo sugli agenti AI:** liberare la RAM delle sandbox degli agenti mentre l'agente aspetta il
modello. Metodo attuale: "ricalcolare invece di conservare" (sezione 1). Usa solo il ramo `claude/agenti` del repository
`Mircoguidetti/fenvix`. Gli altri rami del repository non fanno parte di questo progetto.

**Autorizzazioni:** nessun passo nuovo è autorizzato. Il prossimo passo (prova 1, sezione 4) aspetta un "sì" esplicito di
Mirko.

Per chi riprende il lavoro (il Project o una nuova sessione di Claude). Leggi tutto prima di fare qualsiasi cosa. Poi
leggi `CLAUDE.md` (regole del fondatore, valgono sempre) e il memo `docs/memos/agenti-ricalcolo.md` per intero.

Etichette usate su ogni numero o affermazione:
- **[misurato]**: misurato su questa macchina; file e programma indicati.
- **[calcolo]**: calcolato da misure con un programma salvato, rifatto in un secondo modo.
- **[codice]**: letto nel codice sorgente.
- **[fonte]**: fonte pubblica, non verificata da noi oltre la lettura.
- **[stima]**: conto a mano da numeri noti, senza programma; da misurare.
- **[non verificato]**: detto così, senza prova. Lo stesso vale per "non misurato".

Percorsi: tutti relativi alla radice del repo, ramo `claude/agenti`.

Unità: in `lab/exp0-agenti/` gli script dividono per 1048576, quindi "MB" vuol dire MiB.

Glossario:
- **il Project**: il thread di Claude dove il fondatore porta avanti il lavoro;
- **Olix**: startup di Londra che costruisce un chip per l'inferenza senza memoria HBM. Mirko la usa come modello
  ("stile Olix": un mercato già validato, attaccato in un modo diverso da quello dei grandi, come Olix rispetto a
  Nvidia) [fonte: https://siliconangle.com/2026/02/11/photonic-ai-chip-startup-olix-nabs-220m-investment/ ·
  https://uktech.news/ai/uk-chip-firm-olix-valued-at-more-than-2bn-after-major-investment-20260803];
- **MEXT**: software comprato da AMD che sposta le pagine fredde della RAM su disco NVMe. È il concorrente di
  riferimento di Mirko (fonti nel memo `docs/memos/agenti-modo-diverso.md`);
- **seconda opinione**: revisione fatta da un'altra istanza di Claude dentro gstack;
- gli altri termini (sandbox, harness, app builder, language server, watcher, zram, cgroup) sono nel glossario in fondo
  a `docs/memos/agenti-ricalcolo.md`.

## 1. Cosa costruiamo e per chi

**Cosa vendiamo e a chi:** un componente software che libera la RAM delle sandbox degli agenti AI mentre l'agente
aspetta il modello. Primo cliente: app builder e agenti di codice, perché le loro sandbox tengono accesi dev server,
language server e watcher. Secondo: le piattaforme che li ospitano (E2B, Daytona, Modal). Niente licenze: pilot a
prezzo fisso, poi percentuale del risparmio verificato. Non è per le app web con un assistente che chiama solo API (non
hanno sandbox), né per gli agenti che analizzano dati in Jupyter (i dati caricati non si ricostruiscono dai file).

**Il metodo:** i programmi della sandbox che si ricostruiscono dai file (language server, test watcher, dev server) si
spengono mentre l'agente aspetta il modello. Si riaccendono, già scaldati, quando il modello annuncia il tool che li
usa. Il resto si comprime come fanno i concorrenti. Si paga con la CPU, che sui server degli agenti è quasi tutta
ferma. Non dipende dal linguaggio dei programmi: lavora sui processi.

**Perché è "stile Olix":** i concorrenti (MEXT, TideSand, Ambar, AgentZip) conservano la memoria e la comprimono o la
spostano. Noi non la conserviamo: la ricalcoliamo quando serve. Chi spegne i language server lo fa a timer, dopo minuti
di inattività; la combinazione "spegni a ogni attesa del modello, riaccendi sul tool annunciato, solo i programmi che
quel tool usa" non l'abbiamo trovata fatta da nessuno [non verificato oltre le ricerche del 12 dicembre]. Dettagli e
fonti nel memo `docs/memos/agenti-ricalcolo.md`.

## 2. Dove siamo

**Il percorso del 12 dicembre** (per non rifarlo):
1. `docs/memos/agenti-modo-diverso.md`: i concorrenti (TideSand, Ambar, AgentZip, TenonAgent, SpecBox, Blaxel, E2B...).
   Il segnale del modello e la condivisione delle pagine li fanno già.
2. `docs/memos/agenti-pulizia-runtime.md`: "pulire prima di comprimere" con il garbage collector. Misurato su Node:
   nessun guadagno (0-1%). Tolta per Node; Python non provato.
3. `docs/memos/agenti-ricalcolo.md`: **il metodo attuale.**

**Misure** (esperimento 0, agente simulato, 3 prove per tipo [misurato, rifatto con awk];
`lab/exp0-agenti/README.md`, sezione "Misura del ricalcolo"):

| | Memoria nelle attese | Lavoro | CPU |
|---|---|---|---|
| Nessun prodotto | 377,6 MB | — | — |
| Solo compressione | 181,3 MB (−52%) | −3,7% | +1% |
| Ricalcolo + compressione (versione 2) | 81,2 MB (−78,5%; −55% rispetto alla sola compressione) | −0,2% | +36% |

Il language server risponde in 2 ms dopo il riavvio (un solo calcolo, non rifatto in un secondo modo).

## 3. Cosa non è dimostrato

Ambiente costruito da noi, progetto piccolo, confronto contro la compressione semplice e non contro i concorrenti
migliori o lo spegnimento a timer, annuncio del tool 1,5 s prima solo ipotizzato, tempo di lavoro che non comprende
l'attesa dei programmi riaccesi. Elenco completo nel memo `docs/memos/agenti-ricalcolo.md`, sezione "Cosa non è
dimostrato". Un risultato così grande dopo poche misure va sospettato (regola di Mirko, sezione 6).

## 4. Prossimo passo

**Prova 1** del memo, descritta lì per intero (serve il "sì" di Mirko, non ancora dato): misurare in 3 sandbox vere
open source (OpenHands, SWE-agent, un template di app builder con dev server) quanta memoria durante le attese sta in
programmi ricostruibili. Soglia: almeno il 25%. Serve un modello vero (chiave API e budget) o tracce registrate: da
chiedere a Mirko.

**KILL/CONTINUE** (memo, sezione "KILL/CONTINUE"): entro il 31 gennaio 2027 si continua se la parte ricostruibile è
almeno il 25% della memoria nelle attese e il metodo usa almeno il 20% di memoria in meno (in relativo) sia della sola
compressione sia dello spegnimento a timer, senza rallentare il lavoro più del 5%. Il tempo di lavoro deve comprendere
l'attesa delle risposte dei programmi riaccesi: quello misurato oggi (−0,2%) non la comprende, quindi non vale come
prova. Se la parte ricostruibile è piccola, si prova l'idea del language server condiviso tra agenti prima di decidere.

**Come rifare le misure:** `lab/exp0-agenti/README.md`, sezione "Come rifare le misure da zero" (progetto date-fns non
nel repo, cgroup v1, zram; il giro si lancia con `lab/exp0-agenti/script/run_ricalcolo2.sh`). Il secondo modo di fare i
conti è `lab/exp0-agenti/script/verifica_awk.sh`. Le misure di giorni diversi non si confrontano: la cache dei file
cambia (stesso README, "Attenzione ai confronti tra giorni diversi"). Il 12 dicembre la macchina si è riavviata due
volte e la zram andava ricreata.

## 5. Cose aperte

- Prova 1 (sezione 4): aspetta il "sì" e la decisione su chiave API o tracce registrate.
- Le scelte marcate "deciso da Claude, da rivedere" nei memo vanno riviste con Mirko.
- La "pulizia" su Python non è stata provata (memo `docs/memos/agenti-pulizia-runtime.md`).

## 6. Come lavorare con Mirko

Le regole sono in `CLAUDE.md` e valgono sempre. In breve:
- Italiano, semplice, frasi brevi. Alle domande sì/no si risponde prima "Sì" o "No". Una domanda alla volta.
- Non si parte con un lavoro senza un "sì" esplicito al passo preciso. Ci si ferma dopo ogni passo e si mostrano i risultati.
- Lavoro autonomo: gstack per ogni passo; ai punti di approvazione si sceglie la raccomandazione e la si segna "deciso da Claude, da rivedere".
- Ogni numero: programma salvato con i dati, rifatto in un secondo modo. Etichette come in testa a questo file.
- Mai ritirare o "chiudere" un'idea senza dati verificati mostrati prima. Un risultato vicino alla soglia non è un fallimento: si dice che è buono e si propone come arrivare all'obiettivo, con i numeri.
- Davanti a un revisore: prima si difende con prove (codice, esperimenti, fonti).
- Niente esperti pagati.
- Cose che Mirko ha chiesto il 12 dicembre:
  - spiegazioni semplici, con i nomi chiari delle cose (language server, sandbox, MEXT);
  - niente tono "positivo all'inizio e in ginocchio alla fine": la difficoltà fa parte del lavoro, non è un limite;
  - lavori lunghi (come questo passaggio di consegne) si fanno con gstack, non a mano.
- Cose che Mirko ha chiesto la sera del 12 dicembre (con molta forza: per lui sono regole, non preferenze):
  - **Mai ritirarsi.** Prima di mollare qualsiasi cosa, chiedersi: "ho davvero finito tutte le strade, o sto prendendo
    la via facile?". Si molla solo quando non c'è più niente da provare, e lo si mostra con i dati.
  - **Una prova non basta per chiudere niente.** Il 12 dicembre Claude stava per lasciare gli agenti dopo una sola
    prova della "pulizia" (garbage collector, solo su Node, memo `docs/memos/agenti-pulizia-runtime.md`). Mirko l'ha
    chiamata "la via più facile". Più strade, più ambienti, poi si decide.
  - **Non dargli ragione senza verificare.** Mirko si definisce incompetente: anche quando insiste o si arrabbia, quello
    che dice si controlla con codice, misure o fonti prima di accettarlo. "Hai ragione" solo con il dato in mano.
  - **Un risultato "wow" dopo poche misure va sospettato.** I risultati seri richiedono mesi. Ogni risultato grande va
    presentato con l'elenco concreto di cosa potrebbe essere sbagliato.
  - **I concorrenti sono un buon segno.** Vuole un mercato già validato e un modo diverso, più furbo, di fare la stessa
    cosa (il suo esempio: Olix rispetto a Nvidia). Un campo vuoto lo insospettisce.
  - **Non vuole idee legate a un solo linguaggio di programmazione.** Preferisce metodi che valgano per tutti i
    programmi e si possano allargare.
  - **Non girare in tondo e non fare troppe domande.** Portare una direzione decisa e spingerla fino in fondo. Quando dà
    un mandato preciso ("trova il modo diverso"), si lavora fino alla risposta con i numeri, dando aggiornamenti brevi.
    Il mandato vale per il lavoro che ha chiesto; un passo nuovo (come la prova 1) vuole comunque il suo "sì".
  - **Non proporre di scrivere regole in CLAUDE.md al posto di lavorare.** Le regole nuove stanno qui.
  - Spiegazioni con esempi semplici (la "cantina" per la memoria spostata su disco) e nomi chiari dei concorrenti.

## 7. Testo da incollare nel Project

> Leggi prima `docs/handoff.md` sul ramo `claude/agenti` di `Mircoguidetti/fenvix`, poi `CLAUDE.md` e il memo
> `docs/memos/agenti-ricalcolo.md`. Questo progetto lavora solo sugli agenti: usa solo quel ramo.
> Il prossimo passo è la prova 1 del memo: chiedimi il "sì" prima di partire.
> Rispetta le regole della sezione 6. Usa gstack per ogni passo.
