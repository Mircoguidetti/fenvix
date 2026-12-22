# Revisore esterno indipendente, giro 5: contratto ISA v4 (22/12/2026)

**Esito: NON PULITO.** CRITICO 0, ALTO 1, MEDIO 2, BASSO 1.

Ho letto solo i file indicati nella richiesta e quelli che citano. Non ho aperto altri rapporti in `gstack/`. Copia di
lavoro e programmi di prova in `/tmp/rev5-esterno/` (`t1.py` ... `t6.py`): non sono nel repository.

## Rilievi

### A1 (ALTO) §5.5: con una fermata, la regola dell'host seguita alla lettera blocca la macchina
**Dove.** `ISA-v4.md` §5.5, "Quando un'uscita è buona": con V = 2, se la parola della fermata di k − 1 in AND con la
maschera "non vale 0, O(k) non si dà a nessuno **e non parte nessun altro gruppo**. Il gruppo di ingressi di j già
calcolato si tiene". E subito dopo: "Non può bloccarsi".

**Che cosa non va.** Il Vcycle k − 1 si chiude alla fine del periodo k. Per finire il periodo k la FPGA vuole gli ingressi
di k. La parola di k − 1 può arrivare all'host **prima** di O(k − 1), cioè prima che il gruppo k sia calcolato e mandato.
Un host che da quel momento non manda più gruppi lascia la FPGA ferma alla scadenza del periodo k, per sempre. Il testo
dice "già calcolato", ma qui non lo è ancora.

**Prova 1, caso a mano** (`t6.py`; 1 FPGA, VCPL 40, L 3, ritardo 5, fermata al ciclo 1, uscita al ciclo 6; il
caricatore lo dichiara `reattivo`). Cronologia nel modello com'è:

    15 host ha la parola della fermata di 0 (vale 1)
    20 host ha O(0)
    21 parte ingresso di 1        <- parte DOPO la fermata, e serve
    fine j 1

Con l'host alla lettera (nessun gruppo dopo la parola): `macchina bloccata: (('corsa', 1, 0),)`, con Q = 1 e con Q = 2.

**Prova 2, programmi a caso** (`t6.py`, semi 7000-7599, V = 2, host reattivo, maschera 1): 95 corse fermate prima di N.
Modello com'è: 0 bloccate. Host alla lettera: **28 bloccate su 95** (29 a clock fermo).

**Ho provato a smentirlo.**
- Il modello è giusto: `uscite_buone(k - 1)` guarda la parola di k − 2, quindi il gruppo k parte sempre. È il testo che
  dice un'altra cosa.
- "Con V = 2 manda un gruppo in più, quello del Vcycle che si butta" (primo punto di §5.5) va nella direzione giusta, ma
  parla della fine per N e contraddice "nessun altro gruppo": chi scrive il runtime deve indovinare quale vale.
- La dimostrazione "Non può bloccarsi" parla solo degli ingressi di k + 1, non di quelli di k.
- Con un host a flusso il blocco non è uscito (0 su 28 fermate): colpisce l'host reattivo.

**Correzione.** Sostituire la frase con: "Se non vale 0, O(k) non si dà a nessuno e non parte nessun gruppo **dopo k**. Il
gruppo di k **deve partire lo stesso**, anche se la parola arriva prima di O(k − 1): il periodo k, che chiude k − 1, lo
aspetta. Se è già calcolato è quello vero e si tiene per la corsa dopo; se no può avere un valore qualunque, e quello vero
si calcola da O(k − 1)". Aggiungere a `guasti_v4.py` il guasto "l'host smette di mandare appena vede la parola".

### M1 (MEDIO) §5.5: che cosa tenere degli ingressi già calcolati dopo una fermata è scritto solo in parte
**Dove.** Stesso paragrafo: si tiene "il gruppo di ingressi di **j**", e il paragrafo finisce con "Con V = 1 non serve".

**Prova** (`t2.py`, 150 circuiti, N = 12, maschera 1): quanti gruppi l'host aveva già chiesto al banco quando il motore
si è fermato.
- Host a flusso: oltre j ce n'era almeno un altro in 59 fermate su 71 con V = 1 e in 69 su 71 con V = 2 (fino a j + 6).
- Host reattivo con **V = 1**: il gruppo di j era già calcolato in 56 fermate su 71.

Un generatore di stimoli con memoria (numeri a caso, una coda di transazioni) non si può richiamare: se l'host tiene solo
j, alla ripresa i gruppi j + 1, j + 2... sono persi e il chip riceve stimoli diversi, senza errori. Con V = 1 chi legge
"non serve" richiama il banco due volte per lo stesso Vcycle.

**Smentita provata:** §2.6 dice che "gli ingressi di j e dei Vcycle dopo si aspettano di nuovo", quindi che vadano
rimandati si capisce; che i **valori** vadano tenuti no. Per questo MEDIO e non ALTO.

**Correzione.** Una regola a parte, per V = 1 e V = 2: "Dopo una fermata l'host tiene **tutti** i gruppi già calcolati da j
in poi e li rimanda uguali; il banco non si richiama mai due volte per lo stesso Vcycle". Il "Con V = 1 non serve" va
riferito solo all'attesa della parola.

### M2 (MEDIO) §2.6, §6.1: l'host non ha un modo per finire una corsa prima di N
**Che cosa manca.** Una corsa finisce solo per N o per la fermata calcolata nel chip, con la maschera scelta all'avvio.
Se è il banco a decidere di smettere (fine del test, un deposito deciso guardando O(k), un errore dell'host), non c'è un
comando per farlo: "a motore non fermo un comando non ha effetto", e anche il caricamento vuole il motore fermo.

**Prova** (`t4.py`, caso a): N = 20, il banco non manda più ingressi dopo il gruppo 4. V = 1 e V = 2:
`macchina bloccata: (('corsa', 5, 0),)`, poi la fotografia dà `comando a motore non fermo (§6.1)`.

**Smentita provata:** una via c'è, mandare gruppi qualunque fino a N, ma il testo non la dice, lo stato al Vcycle voluto
si perde, e con un N molto grande ("corri finché scatta la fermata") può durare moltissimo. Anche la larghezza di N non è
scritta. Con corse da N = 1 si può fare tutto, più piano. Per questo MEDIO.

**Correzione.** O un quinto comando, "basta": ogni FPGA riceve un ultimo Vcycle comune, non ancora chiuso da nessuna. Come
scegliere quel Vcycle va progettato e provato: non l'ho fatto. Oppure
scrivere il limite: chi decide nel banco usa corse corte, e per uscire l'host manda gruppi qualunque fino a N. In tutti e
due i casi scrivere la larghezza di N.

### B1 (BASSO) §5.5, §6.4: gli ingressi fermi non stanno nella fotografia, e il testo non lo dice
**Prova** (`t4.py`, caso b): ingressi fermi a 7, corsa, fotografia, ripristino in una macchina nuova, altra corsa ferma
senza riscriverli: l'uscita passa da 7 a **0** e il modello non dà errore (controlla solo che le due copie siano uguali,
e dopo un caricamento valgono 0 tutte e due). Le chiavi della fotografia sono `j, registri, uscite, memorie`.

**Smentita provata:** §5.5 dice "prima della corsa l'host scrive lo stesso valore nelle due copie": chi lo fa prima di
**ogni** corsa non ha il problema. Per questo BASSO.

**Correzione.** In §6.4 aggiungere gli ingressi fermi all'elenco delle cose che stanno nell'host e dire che dopo un
caricamento o un ripristino vanno riscritti.

## Che cosa ho provato e ha retto
- **`prove_v4.py` rifatto:** 12 prove su 12 ok, 59 s; uscita uguale riga per riga a `risultati/prove.txt`.
- **Numeri del testo** contro `risultati/`: 856/398/458, 19.075, 242, 172, 457, 321, 142, 147, 116 su 116, 96, 22, 22 e 20,
  17 su 86, 4 su 860, 105 su 105, 89 su 96 (7 non visti): tornano. `guasti_v4.py` non l'ho rifatto (richiesta): ho
  solo letto la sua uscita.
- **Conti di §9:** `conti_v4.py` e `.awk` danno le stesse righe, uguali a `risultati/conti.txt`. Le somme di §10
  (13 g e 6 g) e i 18 cicli su 12 × 8 (0,4 %) tornano.
- **800 vite intere con semi miei** (5000-5399, V = 1 e 2, 8 corse l'una: flusso, fermi, reattivo, fermata, veleno, deposito,
  fotografia, letture anticipate): 0 errori.
- **675 banchi con memoria miei** (7 corse l'uno, 356 fermate prima di N, depositi, ripristini in macchine nuove, tre tipi
  di coda, clock fermo, partenze sfalsate, numeri di corsa vicini al giro): stato, uscite, parola della fermata e Vcycle
  visti dal banco sempre giusti. Un solo avviso (seme 5115, V = 2): smentito, è del mio banco. Quel circuito non ha
  lotti di ingresso, la corsa finisce prima che l'host chieda l'ultimo gruppo, e le uscite tornano comunque tutte.
- **2.856 corse con ritardi molto diversi** per ogni lotto e per ogni credito (da 1 a 900 cicli, `t4.py` caso c): nessun
  blocco, risultati giusti.
- **Rifatti a mano, senza trovare errori:** la pausa minima (§5.3: la differenza dei salti è al più hmax, la distanza almeno
  hmax + 1); i nomi della doppia copia di §2.3 e della tabella di §2.4; l'ordine delle code e il credito di §5.4; aperture
  di §5.2 anche in scolo e a cavallo di due corse; la condizione dell'host reattivo, che con V = 1 vale sempre; i bit liberi
  usati da `u`; `anticipa.py` contro la regola dei derivati di §6.3 (indirizzi fatti solo di registri, 0 fuori misura).

## Che cosa non ho verificato
- Circuiti veri, RTL e tempi: non ci sono ancora. I miei casi usano lo stesso generatore di circuiti e lo stesso modello
  dell'autore, più pochi programmi fatti a mano.
- Le fonti esterne citate (Manticore, Lotus) non le ho rilette.
