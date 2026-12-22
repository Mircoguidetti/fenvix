# ISA v4, revisore esterno, giro 2 (22/12/2026)

**Esito: NON PULITO.** 0 CRITICO, 1 ALTO, 3 MEDIO, 1 BASSO, tutti provati.

Lettura indipendente: non ho aperto gli altri rapporti di questa cartella. Lavoro in una copia, `/tmp/rev2-esterno`;
nel repo ho scritto solo questo file. Gli script citati (`p_*.py`) stanno in `/tmp/rev2-esterno` e non sono nel repo:
qui sotto c'è quanto serve per rifarli.

## Rilievi

### R1. ALTO. Il testo non dice di azzerare gli arrivi all'avvio di una corsa: chi lo segue ha risultati sbagliati, senza errore

**Dove:** §5.1 r. 161-163, §5.2 r. 183-186, §2.6. L'unica cosa che il testo dice di azzerare all'avvio sono le raccolte
degli `XSEND` ("Si azzerano all'avvio di una corsa"). Non nomina il segno "di questo lotto è arrivato il Vcycle k", né
i due posti della fermata. §5.2 chiede solo se "il lotto che serve al Vcycle j" è arrivato.

**Perché è sbagliato:** i lotti del Vcycle buttato possono entrare quando la corsa vecchia è ancora in moto, quindi in
regola. Con V = 2 il gruppo di ingressi in più di j e lo `stato` calcolato dal Vcycle buttato hanno proprio i numeri che
la corsa nuova aspetta. Se il segno resta, la FPGA non va in pausa e legge il valore buttato. Scartare i lotti con il
numero di corsa vecchio (§5.6) non basta: questi sono già entrati. Succede anche con V = 1, quando la fermata scatta e
l'host aveva già mandato gruppi in anticipo.

Il modello azzera tutto in `Fpga.avvia` (`self.fatto`, `self.fermate`), ma il contratto non lo riporta. Fra i 58
guasti c'è "raccolte non azzerate all'avvio", non c'è quello degli arrivi.

**Prova minima** (`p_minimo.py`; 1 core, V = 2, ingresso → `XRCV` → `XSEND` → uscita, ingresso 100 + k, tre corse da 2):

```
base   [{0: 100, 1: 101}, {2: 102, 3: 103}, {4: 104, 5: 105}]
arrivi [{0: 100, 1: 101}, {2: 16716, 3: 103}, {4: 31972, 5: 105}]   (attesi 102 e 104)
```

"arrivi" è il modello con una differenza: all'avvio `fatto` resta quello della corsa prima (e `consegna` accetta il
lotto nuovo sopra il vecchio, come farebbe una memoria). 16716 e 31972 sono i valori a caso del gruppo buttato.

**Prova larga** (`p_arrivi.py`, `un_programma` con i semi 0-79):

| Variante | V = 1, sbagliati | V = 2, sbagliati |
| --- | --- | --- |
| modello com'è | 0 su 80 | 0 su 80 |
| arrivi non azzerati | 5 su 80 | **50 su 80** |
| solo i posti della fermata non azzerati | 0 su 80 | 0 su 80 |

La terza riga: per la fermata non ho trovato un caso che sbaglia.

**Correzione:** in §2.6 o §5.2, l'elenco di quello che si azzera all'avvio: raccolte, segni di arrivo di ogni lotto
(ingressi: niente arrivato; stato: arrivato fino a j − 1; ingressi fermi: non si aspettano), posti della fermata. Più un
guasto "arrivi non azzerati all'avvio".

### R2. MEDIO. La stessa condizione ferma a due Vcycle diversi, secondo la FPGA dove il compilatore la calcola

**Dove:** §2.6 punti 3 e 5, §5.1 r. 164-166. Il testo non dice se una condizione su un registro guarda S(k) o S(k + 1).
Per un registro di un'altra FPGA §5.1 obbliga a usare lo stato che arriva con i lotti, cioè S(k). Per un registro locale
il compilatore può usare il valore nuovo, S(k + 1), che è anche quello che l'host legge per nome da fermo.

**Prova** (`p_fermata.py`, V = 1, 2 FPGA, contatore r' = r + 1, condizione "r = 5", N = 20):

```
padrone locale                     j 5  r 5
registro di un'altra FPGA (§5.1)   j 6  r 6
```

Tutti e due i programmi sono accettati e seguono il testo. Così il punto di arresto dipende dalla divisione fra FPGA, e
"la fermata arriva al ciclo giusto, non a quello dopo" non vale per chi chiede "fermati quando r = 5".

**Correzione:** definire una volta che cosa guarda una condizione, per esempio "i segnali durante il Vcycle k: S(k) e
gli ingressi di k", e dire che da fermo l'host legge S(k + 1). Oppure S(k + 1) per tutti, con il costo di copiare il
cono di `next` nella FPGA della fermata.

### R3. MEDIO. Il formato del file (§8) non basta a scrivere il runtime

1. **Fermata:** l'host sceglie una maschera su 16 condizioni, ma nessun campo di §8 dice quale bit è quale condizione. Le
   voci descritte sono casella, posti, e nome e parola solo per ingressi e uscite. L'host non può sapere quale bit
   accendere per un segnale.
2. **`cassette`:** §8 lo descrive come "l'elenco dei posti di cassetta che tengono quel registro", senza la parola. Per un
   registro oltre 16 bit il deposito (§6.3) deve sapere quale parola va in quale posto. Il modello usa quattro numeri
   (parola, FPGA, core, posto) e non controlla la parola contro i lotti. Prova (`p_formato.py`, registro da 20 bit,
   deposito di 0xA5C3B, letto dall'altra FPGA):
   ```
   parola giusta                              registro 0xa5c3b  altra FPGA 0xa5c3b
   parole scambiate, accettato dal caricatore registro 0xa5c3b  altra FPGA 0x5c3b000a
   ```
3. **`derivati`:** §8 dà {`registro`, `memoria`, `indirizzo`} con un'espressione FNX-IR, senza dire come si scrive in
   JSON. Il modello usa un'altra forma: {`registro`, `memoria`, `tabella`, `indirizzo`, `nodi`}, con operazioni dell'ISA
   (`genera_v4.py` r. 437 e 480-492).

**Correzione:** un campo `condizioni` (bit → nome), la parola in `cassette` con il suo controllo nel caricatore, la forma
esatta di `derivati`.

### R4. MEDIO. Il credito chiede un'informazione che il contratto non fa arrivare a chi manda

**Dove:** §5.4 r. 207-209. Chi manda si ferma se "il trasporto ha già Q lotti uguali non ancora entrati". Solo chi riceve
sa quando un lotto è entrato, e può essere un'altra FPGA o l'host. I quattro tipi di lotto di §5.1 non portano indietro
questa notizia, e la tabella dei costi (§10) non ha una voce per il ritorno. Nel modello il mittente legge
`Macchina.transito`, un contatore unico per tutta la macchina, aggiornato nello stesso ciclo.

**Prova che serve:** è già fra i guasti del repo: "credito delle FPGA mai esaurito" → "più di Q in viaggio (§5.4)".

**Prova che si sistema facilmente:** con il ritorno in ritardo di 1-120 cicli a caso (`p_credito.py`) 844 programmi girano
senza errori e senza blocchi. La regola regge, manca solo il testo.

**Correzione:** dire chi manda indietro il credito, che può arrivare in ritardo, e metterlo in §10.

### R5. BASSO. "5-26 operazioni" non è la misura dei circuiti provati

§"NON verificato" r. 29. 5-26 è il numero di giri del ciclo che genera i nodi; indirizzi e fermata ne aggiungono altri.
Contati (`len(Circuito(s).nodi)`): **7-37** nei semi 0-399, 7-38 nei semi 1000-1059, fino a 94 con le letture
anticipate. L'errore è a sfavore del documento: i circuiti provati sono più grandi di quanto dice.

## Cosa ho controllato e regge

- **Prove del repo:** `prove_v4.py --programmi 60` passa tutta (16,5 s). Uguali al testo: 23 bloccati su 86 (una coda
  sola), 118 su 118 (host che non legge), 96 che reggono e 24 bloccati (host reattivo), 86 usi sbagliati. Il conto
  858 = 399 + 459 torna con `risultati/prove.txt`; la corsa intera da 400 non l'ho rifatta.
- **Programmi a caso miei, fuori dai loro parametri:** 1.684 programmi, 53.294 Vcycle, da 2 a 6 FPGA, tori fino a 4 × 3,
  L = 1, 6 e 14, 8 corse l'uno: nessun errore, nessun blocco.
- **Blocchi (§5.4), pausa (§5.3), nomi della doppia copia (§2.3, §2.4), due raccolte, due posti di fermata:** rifatti a
  mano, tornano.
- **Codifica:** nessun campo si sovrappone; `u` al bit 0, bit 15 in `LLD`; `XRCV` 25, liberi 26-29.
- **Letture anticipate:** la regola dei derivati (§6.3) corrisponde a `anticipa.py`; lo spostamento (`sposta.py`) muove
  istruzioni fra core, non registri RTL, quindi non tocca il deposito.
- **Conti:** `conti_v4.py` e `.awk` danno righe uguali, uguali a `risultati/conti.txt`. La somma 2.666, VCPL 4.450-5.040 e
  t_x 3,56-7,51 µs sono in `RISULTATI-A2.md` sez. 2. Le somme 12,5 g e 6 g tornano; 17 g, 10,5 g, 14 g e 12-20 h sono nei
  file citati. Le righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) sono giuste.
- **Fonti pubbliche**, lette con uno strumento che riassume la pagina: Manticore ferma tutti i core e la rete fermando il
  clock (§5.3 dell'articolo); Lotus: "two versions, for even and odd cycles". Confermate.

## Cosa NON ho verificato

- `guasti_v4.py`: ho lanciato la metà "regole" con 2 processi, ma il limite di 118 s l'ha fermata prima della fine. Ho
  solo contato i controlli nel codice (71). "58 presi su 58" e "65 su 71" restano RIPORTATI da `risultati/guasti.txt`.
- La causa dei 2 programmi che il compilatore di prova non sa fare.
- RTL, sintesi, trasporto vero, costi in giorni: qui non c'è niente da eseguire.

## Nota sull'indipendenza

A rapporto già scritto, un `pgrep` per vedere se avevo lasciato processi miei ha stampato la riga di comando di un altro
revisore, con dentro le sue prove. Non ho aggiunto né cambiato rilievi per questo: R1-R5 sono di prima.
