# Revisore esterno sul piano della seconda corsa breve (25/12/2026)

**Verdetto: PULITO.** Critici 0, alti 0, **medi 2**, bassi 0.

Il piano copre le misure, i file permessi, le trappole e le prove di chiusura dell'incarico. I due medi riguardano come si leggono i risultati, non la sicurezza né la spesa: si correggono nel testo e in `compare.py`.

## Rilievi

### 1. MEDIO: con le soglie di M6 un tempo raddoppiato risulta "si ripete"
Piano, §4: M6 passa se la nuova mediana sta fra il minimo e il p99 del 21/12; se tutto è dentro, "il conto a 8 FPGA resta com'è".

**Prova.** Per 4 KB su BAR4 il 21/12 dà min 3.229, mediana 3.260, p99 7.060 ns. Una mediana nuova di 7.060 ns, 2,17 volte quella vecchia, è quindi "dentro". Ho messo quel solo numero in una copia della corsa e lanciato `fase3a/conto/otto.py`:

| Mediana M6, 4 KB | Strada con l'host, caso leggero, barriera 1 µs | Margine k 96, 250 MHz |
| --- | --- | --- |
| 3.260 ns (21/12) | 12,05 µs | 1,16 |
| 5.300 ns ("dentro") | 16,39 µs | 0,95 |
| 7.060 ns ("dentro") | 20,14 µs | 0,77 |

A 7.060 ns la soglia della barriera passa da 4,37 a **−3,72 µs**: nessuna barriera basta, ma il piano direbbe ancora 4,37.

**Perché non è alto:** la strada scelta (diretta) non usa M6. Con M1, M2, M3 e M4 tutti al bordo delle loro soglie il caso pesante è 14,42 µs, ancora sotto 14,68.

**Correzione:** `otto.py` si rifà sempre con i numeri nuovi, anche se tutto è dentro, e la soglia della barriera si ricalcola da M5, M4 e M6 nuovi. Per M6 serve anche una soglia più stretta sulla mediana, dichiarata come presa in prestito, oppure la scritta che quella soglia vede solo i cambi oltre 2,17 volte (1,73 a 64 B).

### 2. MEDIO: 4,37 µs vale per i byte del chip a 64 core, non per lr10, e il piano non lo dice
Piano, §4: "la strada con l'host arriva all'obiettivo se la barriera sta sotto 4,37 µs". Lo stesso vale per il confronto fra 13,92 e 14,68 µs.

**Prova.** `fase3a/RISULTATI.md`: "i byte scambiati del conto sono del Rocket a 64 core [...] pesa sulle conclusioni". Stesso conto del piano con i due fattori che quel documento stima per lr10:

| Byte rispetto al 64 core | Tutto il resto, senza barriera | Quanto resta per la barriera |
| --- | --- | --- |
| × 1 (il piano) | 11,05 µs | 4,37 µs |
| × 2,10 | 21,44 µs | −6,02 µs |
| × 3,32 | 32,96 µs | −17,54 µs |

Con quei fattori la strada di riserva non arriva all'obiettivo con nessuna barriera, nemmeno nel caso leggero a 250 MHz con k 96. Per la strada diretta lo stesso documento dà già 22,78 e 32,55 µs nel caso pesante. Chi legge solo il piano può prendere una barriera da 2 µs per un sì su lr10.

**Correzione:** scrivere accanto a 4,37 e a 13,92 "con i byte del 64 core", e che per lr10 il risultato della barriera da solo non basta. I fattori sono STIMATI: se nel progetto ci sono byte di lr10 più nuovi, si usano quelli.

## Cosa ha verificato
- **Numeri rifatti e giusti:** 37 grandezze (7+7+1+3+8+2+1+8); 1,06% fra 54.409 e 53.838; 13,5% fra le tre barriere di sviluppo; −12,4% e +18,0% da M5; 4,37 µs; 13,92 µs.
- **Costo:** `costo.py` e `costo.awk` danno 2,27 € a 60 minuti e 5,10 € a 135, uguali.
- **Sorgenti:** `fase3a/misura/` e `fase3a/aws/` sono identiche fra il commit fb19a1f2 e oggi (`git diff --stat` vuoto).
- **Tempi della prova dell'allarme:** 15 minuti di attesa più 10 di controllo stanno nei 30 minuti chiesti prima dello spegnimento da sola.
- **AWS, documentazione letta:** `SetAlarmState` fa partire l'azione quando lo stato cambia, torna allo stato vero spesso in pochi secondi e rimanda alla storia. `StateReason` distingue lo spegnimento dal sistema operativo da quello con l'API EC2. La pagina re:Post riporta `"actionState": "Succeeded"` e una macchina trovata ancora accesa: è una domanda senza risposte, e il piano la presenta giustamente come racconto di un utente.
- **Trappole dell'incarico:** elenco unico dei file, file scaricati e non incollati, limite di 16 KB, `set-alarm-state` lanciato da CloudShell, ruolo e deposito nuovi assenti: tutte affrontate.

## Cosa NON ha verificato
- Il codice del kit: non esiste ancora. Che le prove vedano davvero i guasti va rivisto sul codice.
- Che la somma di tutti i tempi massimi stia sotto 120 minuti: il piano non dà il conto e lo affida a una prova. I massimi delle cose nuove non sono scritti.
- Che un allarme lasci proprio `Client.UserInitiatedShutdown`: la documentazione letta parla di chiamata all'API EC2, non nomina gli allarmi. Lo dirà solo la corsa.
- Che i programmi delle FPGA finte si compilino con il gcc di Rocky 8.10, e tutto quello che riguarda AWS e FPGA veri.
- `barriera.c` non è stata lanciata qui. Nessuna chiamata ad AWS, nessuna spesa.
- La frase "la corsa dà poche ore di uso: non si promette" (quota da 192 vCPU) manca nel piano; non è un errore, perché il piano non promette niente.
