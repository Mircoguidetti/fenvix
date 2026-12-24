# Rilettura di COSTO-CLIENTE.md, giro 3 (24/12/2026)

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSO.**
I tre rilievi del giro 11 sono corretti e i conti tornano. Resta un ALTO sulla nuova riga del chip piccolo: il documento dice che la nostra velocità lì "non è né misurata né stimata", ma nel repository la stima contro Verilator c'è, e sta sotto la soglia. Il 4× sul chip grande non cambia.

## Cosa ha verificato / cosa NON ha verificato
- **Programmi:** rifatti; uscite uguali fra loro e ai due file salvati (`cmp`).
- **Chip piccolo, terzo conto mio** (attesa contata secondo per secondo con le date, programma provvisorio non salvato): 5,48 / 5,07 / 5,42 $ oggi; 2,53 / 2,54 / 2,63 $ a 4×; soglie 2,17 / 2,46 / 2,37 (passo 0,01). Uguali ai programmi. La media sulle 40 ore è uguale al lancio alle 9, quindi la seconda condizione è rispettata.
- **Testo:** i numeri di §1, §2, §4, §5 e §6 confrontati a occhio con le uscite: coincidono.
- **NON verificato:** le fonti web non le ho riaperte; i valori di partenza presi da `PREZZI.md` non li ho ricontrollati alla fonte.

## Rilievi del giro 11
| Rilievo | Esito |
| --- | --- |
| 1 ALTO, compilazione del chip piccolo | corretto nel conto (144 s) e nei due programmi; la riga nuova apre il rilievo 1 qui sotto |
| 2 BASSO, listini AWS e regione | corretto: §7 punto 5, §6 riga 4,25× |
| 3 BASSO, "11-17 volte" | corretto: stampato dai due programmi, 11,0-16,7 |

## Rilievi

### 1. ALTO. "Quanto andiamo veloci sui chip piccoli non è né misurato né stimato" è falso contro Verilator, e la stima sta sotto la soglia
- **Testo:** §1, "quanto andiamo veloci sui chip piccoli e medi non è né misurato né stimato contro il simulatore del cliente". La prima tabella mostra il piccolo a 4×: da 5,5 a 2,5 $. Il §5 lo chiama "un'occasione da misurare". Verilator è uno dei simulatori del cliente elencati nel §1.
- **Prova:** `docs/rtl-fpga/fase2/NUMERI.md` §2 stima la nostra velocità a 250 MHz e la confronta con Verilator MISURATO a un thread, sugli stessi Rocket a un core da cui vengono i 108-144 s. Conclude: "sui chip piccoli Verilator basta".
- Ho rifatto il conto anche con i VCPL più nuovi (250 MHz / VCPL, STIMATO da me). Il banco è al 20% con pacchetti da 4 volte e viaggi a zero, il caso migliore:

| Rocket a un core | VCPL, fonte | Noi | Verilator | Motore da solo | Con il banco | Spesa: oggi, poi con noi (motore da solo) |
| --- | --- | --- | --- | --- | --- | --- |
| Piccolo, fase 2 | 1.232, `NUMERI.md` | 203 kHz | 470 kHz | 0,43× | 0,45× | 5,48, poi 13,51 $ |
| Piccolo, con la corsia | 551, `lane-compiler/RISULTATI.md` | 454 kHz | 470 kHz | 0,97× | 0,97× | 5,48, poi 6,71 $ |
| Grande, fase 2 | 1.465, `NUMERI.md` | 171 kHz | 170 kHz | 1,00× | 1,00× | 5,48, poi 6,49 $ |
| Grande, con la corsia | 783, `riporti-corsia/RIMISURA.md` | 319 kHz | 170 kHz | 1,88× | 1,79× | 5,48, poi 4,03 $ |

- La soglia del documento è 2,2×: non ci arriva nessuno dei quattro casi. In tre su quattro il cliente spende di più. E il Verilator è quello di una macchina lenta, a un thread: su un server di oggi il rapporto scende.
- **Limiti della prova:** vale per blocchi fino a un Rocket a un core. Non dice niente contro VCS, Xcelium o Questa. Un blocco più grande che sta ancora in una FPGA può passare: sul Rocket a 6 core la corsia dà 135 kHz (VCPL 1.851), contro 34-78 kHz del miglior Verilator in Parendi sui 3×3 (`dati/parendi_tab3.csv`, sr3 e lr3), cioè 1,7-4×, STIMATO e su macchine diverse. Per questo non prova che il piccolo e il medio vadano chiusi.
- **Quanto conta:** il lettore vede un risparmio della metà a una velocità che le nostre stesse stime non danno.
- **Correzione:** nel §1, al posto della frase: "Sui blocchi fino a un Rocket a un core la stima che abbiamo è 0,4-1,9× Verilator (motore da solo, 250 MHz, `fase2/NUMERI.md` §2, `lane-compiler/RISULTATI.md`, `riporti-corsia/RIMISURA.md`), sotto i 2,2× che servono: contro Verilator oggi non conviene. Sui chip medi, e contro un simulatore a pagamento, non è misurato." Accanto alla riga del piccolo: "a 4×, che contro Verilator non stimiamo di raggiungere". Nel §5 l'occasione va ristretta ai chip che riempiono quasi una FPGA. Allineare la riga "NON misurato" in cima.

### 2. BASSO. "Vale per: ... da circa 5 a 8 ore" non dice che vale solo per il chip grande
- **Prova:** lo stesso §1 dà soglie per test da 10 minuti e da 4 ore su una FPGA. La finestra 5-8 ore esce solo dalle righe "8 FPGAs" dell'uscita (4,02 a 5 ore, 3,98 a 8, 4,75 a 10); su 1 FPGA a 4 ore bastano 2,06×.
- **Correzione:** "Il 4× sul chip grande vale per: ...".

### 3. BASSO. La fonte dei 144 s è citata a metà
- **Prova:** `m-gen.txt` contiene solo i 129,3 s (riga 61). I 14,7 s di conversione stanno in `lab/rtl-fpga/fase1/risultati/rocket-grande-programma.txt`. È il Rocket che il repository chiama "grande".
- **Correzione:** nel §2 citare i due file: "14,7 + 129,3 s".

### 4. BASSO. Il piano dice ancora il contrario sui blocchi piccoli, e il documento non lo segnala
- **Prova:** `PIANO-v4.md` riga 69: "I blocchi piccoli con test corti no: la nostra compilazione non si ripaga". Il §1 ora dà una soglia di 2,2-2,5× per un test da 10 minuti. Il giro 11 chiedeva di segnalarlo a Mirco; nel testo non c'è.
- **Correzione:** una riga nel §9: la frase del piano resta giusta per i test di secondi; per quelli da 10 minuti il motivo è la velocità, non la compilazione.
