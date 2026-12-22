# Revisione del codice dell'ISA v4, giro 9: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI, provati. Nessuna correzione applicata nel repo.

- **B1: manca un limite.** Un `SEND` dello stadio 0 può arrivare anche due periodi dopo. Il testo non dice che è vietato e il modello non ha una regola. Il controllo nuovo del
  giro 8 in quel caso dà un errore sbagliato, e solo per certe divisioni in corse. Capita solo se VCPL è più corto di L + salti + 1: sui chip veri no.
- **B2: il controllo nuovo è giusto, ma le sue prove guardano poco.** Si può limitare alla prima parola, alla prima copia, alla prima corsa, alla FPGA 0 o al core 0 senza che una prova
  se ne accorga.
- I rilievi del giro 8 sono corretti. I numeri del testo tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO)**, su una copia di `84d1838f` (file di `151437a0`) sotto `/tmp/rev9-codice`:
  - letti per intero contratto, CSV, `contratti/ISA.md`, modello, generatore, prove, guasti, conti e il diff del giro 8;
  - `prove_v4.py` intero: uscita identica a `risultati/prove.txt`, 70 s. Conti in Python e in awk: identici fra loro e a `conti.txt`;
  - `risultati/guasti.txt` contro il codice: 164 nomi nello stesso ordine, tutti "PRESO", nessun "NON FINISCE"; 101 controlli = 92 + 2 + 7, le 9 righe citate sono quelle giuste.
    I 23 guasti nuovi del giro 8 rifatti: 23 presi;
  - 7.520 programmi del compilatore di prova con 1 o 2 cambi a caso (da 1 a 3 FPGA, lotti, fermata), quelli accettati corsi in 5 modi diversi (divisione in corse, ritardi, pause, code).
    Senza `LUT`: 1.415 accettati in ogni modo, **0 risultati diversi**. **0 programmi** che il modello nuovo rifiuta e quello di prima accettava in ogni modo;
  - 27 guasti miei; le correzioni di B1 e B2 provate in copia, con `prove_v4.py` intero.
- **NON verificato:** `guasti_v4.py` intero (vietato dal mandato), neanche con le correzioni; il compilatore vero; le fonti esterne; i giorni di §10; RTL e chip veri. Non ho rifatto un
  validatore indipendente come quello del giro 8: per i programmi giusti istruzione per istruzione vale il suo.
- Non ho aperto i rapporti `17` e `17b` di questo giro.

## Rilievi BASSI

### B1. Un `SEND` dello stadio 0 che arriva dopo la fine del suo Vcycle: nessuna regola, e il controllo nuovo sbaglia
`[INFORMATIONAL] (9/10)` `modello_v4.py`, `_statico`: `if ultimo: esige(t + self.L + h <= self.vcpl, ...)`; per lo stadio 0 con V = 2 non c'è niente. Contratto §2.2: "Gli effetti dello
stadio 0 con V = 2 possono arrivare nel periodo dopo". Non dice "non oltre". Il giro 2 (`03`, N7) aveva visto lo stesso buco per L, chiuso con L ≤ VCPL; per i salti è rimasto aperto.

**Prova.** 1 FPGA, toro 8 × 1, V = 2, L 8, VCPL 9. q conta (r10, doppio, core 0); p prende il valore di q (doppio, r1792 del core 7, con una copia in r20 del core 0); o = p.
- core 0: `ADD r11 = r10 + 1` al ciclo 0; `OR r21 = r10` a 1; `SEND` di r10 al core 7, r1793, a **3**. Arriva a 3 + 8 + 7 + 1 = **19**, e il Vcycle finisce a 18;
- core 7: `OR r620 = r1793` con `u` = 1 al ciclo 1.

| Divisione in corse | Modello prima di `151437a0` | Modello di oggi | Oggi, senza la copia |
| --- | --- | --- | --- |
| 6 | giusto | **errore** "p: stato del Vcycle 1, un lotto o una copia non vale come il registro" | giusto |
| 2, 3, 1 | giusto | **errore**, lo stesso | giusto |
| 1, 1, 1, 1, 1, 1 | giusto | giusto | giusto |

"Giusto" = q, p e o uguali ai valori calcolati a mano a ogni fermata. La copia e il padrone in realtà valgono uguale: `_chiudi` guarda il registro alla fine del periodo, quando il messaggio è
ancora in viaggio. Quindi lo stesso programma passa o no secondo le corse e secondo se il registro ha una copia, e il messaggio dice una cosa falsa.

**Ho provato a smentirlo.** Il testo lo vieta? Lo fa capire ("un Vcycle dura 2 · VCPL cicli"), ma non lo dice, e il modello lo accetta senza la copia. Il compilatore di prova lo sa: mette già il limite
2 · VCPL (`x.max = voli * II - durata(x)`), per questo le prove non lo vedono. Può dare un valore sbagliato in silenzio? Non ne ho trovati: la macchina è ferma solo quando non c'è più niente
in volo, e leggere un registro con un effetto in volo è già un errore.

**Perché BASSO:** nessuno ottiene un risultato sbagliato, l'errore si vede. Serve L + h + 1 > VCPL: con L 14 e un toro 12 × 8 vuol dire VCPL sotto 33, quelli veri sono 4.450-5.040.

**Correzione.** Contratto §2.2, al posto di "Gli effetti dello stadio 0 con V = 2 possono arrivare nel periodo dopo.":
> Gli effetti dello stadio 0 con V = 2 possono arrivare nel periodo dopo, ma non oltre: t + L + h + 1 ≤ 2 · VCPL per un `SEND` (per gli altri basta L ≤ VCPL).

`modello_v4.py`, `_statico`, subito dopo il controllo dell'ultimo stadio (`h` lì vale già i salti + 1):
```python
        esige(t + self.L + h <= self.voli * self.vcpl, f'{dove}: effetto dopo la fine del suo Vcycle (§2.2)')
```
Provata: accetta il `SEND` al ciclo 2 (18 = 2 · 9), rifiuta quello al 3, con e senza copia; `prove_v4.py` intero passa con gli stessi conti. I controlli diventano 102.

### B2. Il controllo a ogni Vcycle si può limitare a un pezzo senza che una prova se ne accorga
`[INFORMATIONAL] (9/10)` `prove_v4.py`, `prova_ogni_vcycle`: usa registri da una parola, una copia, posti singoli, il core 0 della FPGA 0, una corsa sola. Ogni guasto qui sotto passa **tutte** le prove
(`prova_caso` con 45 circuiti):

| Regola | Guasto non preso |
| --- | --- |
| `_chiudi`, stato (§2.4) | solo la parola 0; solo la prima copia; solo i posti singoli |
| `_chiudi`, quando e dove | solo nella prima corsa; non nel Vcycle della fermata; solo nella FPGA 0; solo nel core 0 |
| `_chiudi`, bit sopra la larghezza (v2 §6) | mai per le uscite; larghezza intera anche per la parola 1 (`v >> w`) |
| `consegna`, stato mandato (§5.1) | solo la prima voce del lotto; solo la parola 0 |
| §8, posti di cassetta | due lotti di **ingresso** sullo stesso posto (la prova c'è solo per lo stato) |
| §6.4, ripristino | `mletto` non azzerato all'avvio: una fotografia **più vecchia**, ripristinata nella stessa macchina, dà un errore falso |

**Perché BASSO:** il modello di oggi è giusto in tutti i casi (le prove qui sotto passano); manca la rete per chi lo cambierà.

**Correzione**, in fondo a `prova_ogni_vcycle` (il pezzo "§2.2", quattro righe, serve a B1). Provata: passa sul modello sano, e ognuno dei 13 guasti della tabella la fa fallire. Con questa
gli usi sbagliati contati diventano 190.
```python
    # chi guarda solo la prima parola, copia, voce, corsa, FPGA o core, o solo i posti singoli, deve sbagliare. x vale (q != 1): 1, 0, 1, 1
    r = lambda w, *posti, f=0, c=0: dict(w=w, padrone=[[f, c, p] for p in posti[0]], copie=[[[f, c, p] for p in y] for y in posti[1:]])
    storto = lambda *x: [(4, I('SEQ', rd=700, a=600, b=K)), (10, I('ADD', rd=600, a=600, b=K))] + [
        (7 + i, I('XOR', rd=p, a=700, b=K)) for i, p in enumerate(x)]
    uni = lambda *x: [(i, S(p)) for i, p in enumerate(x)]
    testo = 'r: stato del Vcycle 1, un lotto o una copia'
    ferma_con(testo, {Z: uni(620, 621, 630, 631) + [(5, S(640))] + storto(641)}, 4, voli=1, registri={
        'q': r(16, [600]), 'r': r(32, [620, 621], [630, 631], [640, 641])})
    ferma_con(testo, {Z: [(i, I('XSEND', slot=7 + i, a=K)) for i in (0, 1)] + [(2, S(620))] + storto(621), (1, 0): []}, 4, voli=1, F=2,
              registri={'q': r(16, [600]), 'r': r(32, [620, 621])}, lotti=[dict(tipo='stato', da=0, a=1, scadenza=19, voci=[
                  dict(casella=7 + i, stato=['r', i], posti=[[0, i]]) for i in (0, 1)])])
    ferma_con(testo, {Z: uni(11) + storto(21)}, 4, voli=1, registri={'q': r(16, [600]), 'r': r(16, [10], [20])})
    ferma_con(testo, {Z: [], (1, 1): uni(620) + storto(630)}, 4, voli=1, F=2, registri={
        'q': r(16, [600], f=1, c=1), 'r': r(16, [620], [630], f=1, c=1)})
    for prima, maschera in ((1, 0), (0, 1)):                    # nella seconda corsa, e nel Vcycle della fermata
        m = Macchina(Programma(*doc_a_mano({Z: uni(620) + storto(630) + [(11, I('XSEND', slot=1, a=700))]}, voli=1, registri={
            'q': r(16, [600]), 'r': r(16, [620], [630])}, lotti=fermate())))
        try:
            if prima:
                m.corsa(1)
            m.corsa(3, maschera=maschera)
        except ErroreV4 as e:
            assert testo in str(e), e
        else:
            raise AssertionError(testo)
    # un'uscita senza lotto, larga 17 bit: nella parola 1 passa 0, 1, 2, 3
    ferma_con('o: uscita del Vcycle 2, bit accesi', {Z: [(0, S(620)), (1, I('AND', rd=621, a=600, b=1501)), (3, I('ADD', rd=600, a=600, b=K))]},
              5, voli=1, core_extra={Z: dict(init=[[K, 1], [1501, 3]])}, registri={'q': r(16, [600])},
              uscite={'o': dict(w=17, parole=[[0, 0, 620], [0, 0, 621]])})
    # §2.2: un SEND dello stadio 0 arriva entro la fine del suo Vcycle, 2 + 8 + 7 + 1 = 2 * 9
    lungo = lambda t: dict(core={Z: [(t, I('SEND', core=7, rd=1793, a=K))], (0, 7): []}, vcpl=9, L=8, NX=8, NY=1, registri={'q': r(16, [1792], c=7)})
    Macchina(Programma(*doc_a_mano(**lungo(2)))).corsa(3)
    ferma_con('dopo la fine del suo Vcycle', **lungo(3))
    # §8: due lotti di ingresso non riempiono lo stesso posto; §6.4: una fotografia vecchia, ripristinata nella stessa macchina
    ferma_con('posto (0, 0, 0)', {Z: []}, ingressi={'i': dict(w=16)}, lotti=[
        dict(tipo='ingresso', da='host', a=0, scadenza=0, voci=[dict(ingresso=['i', 0], posti=[[0, 0]])]) for _ in (0, 1)])
    m = Macchina(Programma(*doc_a_mano({Z: [(0, I('LLD', rd=700, a=K, base=2)), (3, I('ADD', rd=600, a=700, b=K)),
                                            (6, I('LST', a=K, base=2, b=600, c=K))]}, voli=1, registri={'q': r(16, [600])})))
    m.corsa(2)
    foto = m.fotografia()
    m.corsa(7)
    m.ripristina(foto)
    m.corsa(3)
    assert (m.j, m.leggi_registro('q')) == (5, 5)
```
Guasti da aggiungere a `guasti_v4.py`: quelli della tabella, e per B1 il controllo nuovo con `True` e con `<` al posto di `<=`.

## Rilievi del giro 8, uno per uno

| Rilievo | Stato | Prova |
| --- | --- | --- |
| `16` M1 = `15` B1: uscita o stato mandato sbagliato in un Vcycle di mezzo | corretto | `_chiudi` a ogni Vcycle chiuso, `vale` su uscite e lotti di stato. I due programmi del rapporto 16 ora sono rifiutati, con V = 1 e V = 2; la prova che ci cascava ha i valori iniziali giusti |
| `16` B1: diciassette regole senza prova | corretto | ogni riga della tabella ha la sua prova e il suo guasto; i 23 guasti nuovi rifatti, 23 presi |
| `15b` B1: "L + X cicli prima" | corretto | §5.5 dice "almeno X cicli prima", come §5.4 |

**Errori nuovi portati dalle correzioni:** uno, il falso errore di B1, solo con periodi cortissimi. Per il resto il controllo guarda il momento giusto: alla fine del periodo gli effetti del Vcycle che si
chiude sono arrivati tutti (tranne quelli di B1), e nessun Vcycle dopo ha già riscritto quelle copie.

## Le domande del compito

- **Il modello fa quello che dice il contratto?** Sì, tranne il limite mancante di B1 e la `LUT` già dichiarata.
- **Le prove e i guasti dimostrano quello che il testo dichiara?** Sì. Il limite è B2.
- **I numeri tornano?** Sì: 856 = 398 + 458, 457, 19.075, 242, 172, 321, 142, 164, 183, 101 = 92 + 2 + 7, 116, 118, 96, 22, 20, 17 su 86, da 7 a 38 operazioni e fino a 94, le somme di §10 (13 g e 6 g)
  e i numeri di §9. La riga del giro 8 in §14 è uguale ai tre rapporti.

## Provati e smentiti (non sono rilievi)

- **"Un programma vietato passa con corse da 1 Vcycle."** Trovato (seme 800341): una `AND` dell'ultimo stadio copre un temporaneo del Vcycle dopo. Con N = 1 passa, con N ≥ 2 è rifiutato. Ma con N = 1
  quella `AND` nel primo periodo non fa niente, e il registro prende quello che calcolano le istruzioni del suo Vcycle (r4 = r3: S(2) ha 20.415, come r3 in S(1)). Da N = 2 il
  temporaneo è coperto davvero, e lì l'errore c'è: nessun risultato sbagliato in silenzio.
- **"Con le `LUT` due modi danno risultati diversi."** 2 programmi su 733 (semi 500157 e 800253): una `LUT` cambiata legge un temporaneo del Vcycle accanto. È il buco che il contratto dichiara in cima.
- **"Le parole dette dal Vcycle buttato restano e danno un falso errore nella corsa dopo."** No: `detti` si azzera a ogni corsa; il guasto che non lo azzera è preso da `prova_banco`.
- **Due guasti non presi che non contano:** credito guardato solo al primo `XSEND` del lotto, e deposito in tutte e due le copie della cassetta. Non cambiano il risultato.

## Skill e passaggi

Skill gstack `review` 1.0.0 (gstack 1.113.1.0), full review con `--all-specialists`. Bersaglio: `151437a0` contro il commit prima, più i file interi. I miei programmi sono in `/tmp/rev9-codice/mio`
e spariscono con la macchina.

| Passo | Come è andato |
| --- | --- |
| Script `bin/` | su un clone in `/tmp`, stato in `/tmp`: `gstack-gate-diff` (0 elencati), `gstack-review-precision select --all-specialists`, `gstack-state-matrix detect` (`false`), `gstack-banned-terms` (nessuna lista) |
| Avvio, telemetria, registro, `learnings`, `git fetch`, coda versioni | non eseguiti: vietati dal mandato o senza oggetto |
| Specialisti e casi limite | fatti da me uno dopo l'altro: **non sono agenti indipendenti** |
| Revisore esterno | gira a parte; Codex non usato: qui è copertura mancante |
| Commenti dei bot, piano legato al ramo, ricerca web | non applicabili |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte nel repo, per ordine. Raccomandazioni "decise da Claude, da rivedere" |

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. **Scope Check: CLEAN.** **Gate edits:** none detected (0 listed); letto a mano: nessuna asserzione indebolita.

| Specialista | Esito |
| --- | --- |
| testing | B2 |
| api-contract (contratto contro modello) | B1 |
| cross-cutting, casi limite | B1: è l'incrocio fra il controllo nuovo e i salti della rete |
| data-migration (fotografia e ripristino) | nessun errore; una prova che manca (B2, ultima riga) |
| maintainability, simplification, codice in comune | niente da togliere o da unire |
| security, performance | nessun rilievo: niente rete né dati esterni; prove in 70 s |
| state-machines, design | non applicabili |

## Per chiudere

Il giro è pulito. Le correzioni di B1 e B2 ripassano da un revisore nuovo.
