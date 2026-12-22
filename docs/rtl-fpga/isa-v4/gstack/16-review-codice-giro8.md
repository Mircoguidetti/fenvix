# Revisione del codice dell'ISA v4, giro 8: modello, prove, guasti, conti (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO, provati. Nessuna correzione applicata nel repo.

- **M1: la correzione di M1 del giro 7 è fatta a metà.** Il modello confronta l'uscita mandata all'host con il registro solo nell'**ultimo** Vcycle di
  ogni corsa. Un'uscita sbagliata nei Vcycle prima passa senza errore. Lo stesso buco c'è per i lotti di stato.
- **B1: 17 regole si possono rompere senza che una prova se ne accorga.** Il modello di oggi è giusto in tutti i 17 casi.
- Gli altri rilievi del giro 7 sono corretti. I numeri del testo tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato**, su una copia di `a03ae051` (questi file sono di `dc2529f5`) sotto `/tmp/rev8-codice`:
  - `prove_v4.py` intero: uscita identica a `risultati/prove.txt`, 67 s. Conti in Python e in awk: identici a `conti.txt`;
  - `risultati/guasti.txt` contro il codice: 142 nomi nello stesso ordine, 142 "PRESO", nessun "NON FINISCE"; 100 controlli = 91 + 2 + 7, le 9 righe citate sono
    quelle giuste. Gli 11 guasti nuovi del giro 7 rifatti: 11 presi;
  - un validatore e interprete scritto da me contro il modello, su 22.000 programmi a caso (sotto);
  - 30 guasti miei; la correzione di M1 provata in copia.
- **NON verificato:** `guasti_v4.py` intero (vietato dal mandato), neanche sul modello corretto; il compilatore vero (l'hanno provato i revisori del giro 7); le fonti esterne; i giorni
  di §10; RTL e chip veri. Il mio validatore copre una FPGA con 2 core, corse da 4 Vcycle, senza `LUT`, fermata e lotti di stato: per quelli valgono le prove del progetto.
- Dei rapporti `15` e `15b` di questo giro ho visto solo il nome.

## Rilievo MEDIO

### M1. Un'uscita o uno stato mandato sbagliato passa senza errore, se nell'ultimo Vcycle torna uguale
`modello_v4.py` r. 696-697: `for (nome, q), v in self.uscite.get(fine - 1, {}).items():` guarda solo `fine - 1`. Contratto §5.1: "L'uscita mandata all'host è quella che
resta nel suo registro alla fine del Vcycle"; il lotto `stato` "del Vcycle k porta S(k+1)". Valgono per ogni k.

**Prova 1, uscita.** Un core, VCPL 20, L 3, Q 2, q in r600 che cresce di 1, uscita `o` in r620. Con V = 1 (con V = 2 tutto con `u` = 1): `SET r620 = 1` al ciclo 0, `XSEND r620` al 3,
`SEQ r700 = (q = 1)` al 4, `XOR r620 = r700 ^ 1` al 7, `ADD q = q + 1` al 10. Il valore che resta è (q ≠ 1).

| Corsa | O(1) mandata | O(1) nel registro | Errore |
| --- | --- | --- | --- |
| `corsa(4)`, V = 1 e V = 2 | **1** | **0** | **nessuno** |
| `corsa(2)`, stesso programma | 1 | 0 | sì, "non vale come il registro" |

Lo stesso programma è accettato o rifiutato secondo come l'host divide le corse.

**Prova 2, stato.** 2 FPGA, V = 1. La FPGA 0 manda sempre 1 per il registro r, ma in r scrive (q ≠ 1). La FPGA 1 somma quello che riceve in s. `corsa(5)` e poi `fotografia()`: nessun
errore, **s = 4 invece di 3**. `leggi_registro` confronta padrone e cassette, ma solo quando l'host legge.

**Una prova del progetto ci casca.** `prove_v4.py` r. 307 usa come programma giusto uno che manda 1 mentre q0 vale 0: `corsa(5)` passa, e subito dopo
`leggi_registro('q0')` dà "una cassetta non vale come il padrone".

**Quanto capita:** dei miei programmi a caso, su 10.204 accettati 153 (85 con V = 1, 68 con V = 2) hanno dato all'host almeno un'uscita sbagliata senza errore.

**Ho provato a smentirlo.** Forse è dichiarato: no, il modello (r. 8) e il contratto (r. 32) dicono che la sola regola controllata a metà è lo stadio della `LUT`. Forse lo vedono le prove a
caso: sì, ma grazie al confronto con l'interprete RTL; il modello da solo tace.

**Perché MEDIO:** è lo stesso rilievo, con lo stesso voto, del giro 7. Il modello accetta un programma vietato e dà un valore sbagliato. **Non ALTO:** serve un errore del compilatore, il
confronto con l'RTL lo trova, e nessun programma del compilatore di prova lo fa.

**Correzione** (`modello_v4.py`): un controllo solo, a ogni Vcycle chiuso, per uscite e stato.
```python
# Fpga.passo, subito prima di "ferma = self.fermata and ..."
                self._chiudi(fatto)

# Fpga, metodo nuovo, prima di _pausa
    def _chiudi(self, k):
        """§2.4 e §5.1: a ogni Vcycle chiuso padrone, copie, cassette e lotti di una parola portano lo stesso valore."""
        p = self.m.p
        posti = [('uscita', n, q, y, k) for n, x in p.uscite.items() for q, y in enumerate(x['parole'])]
        posti += [('stato', n, q, y, k + 1) for n, x in p.registri.items() for z in [x['padrone']] + x['copie'] for q, y in enumerate(z)]
        for tipo, n, q, (g, c, r), fase in posti:
            if g == self.f:
                self.m.vale(tipo, n, q, k, self.V[c][self.m._posto(g, c, r, fase)])

# Fpga.consegna, prima riga dentro "for z, val in zip(x['voci'], valori):"
                if x['tipo'] == 'stato':
                    self.m.vale('stato', *z['stato'], k, val)

# Macchina, metodo nuovo, prima di _trasporta
    def vale(self, tipo, nome, q, k, v):
        """il primo che dice quanto vale la parola q nel Vcycle k fa testo; gli altri devono dire lo stesso (§2.4, §5.1)."""
        esige(self.detti.setdefault((tipo, nome, q, k), v) == v, f'{nome}: {tipo} del Vcycle {k}, un lotto o una copia non vale come il registro')

# Macchina._trasporta, prima di "self.uscite.setdefault(k, {})[(nome, q)] = v"
                            self.vale('uscita', nome, q, k, v)

# Macchina.corsa, prima di "self.parole = {}"; e si tolgono le due righe 696-697
        self.detti = {}                                         # (tipo, nome, parola, Vcycle) -> valore
```
- `prove_v4.py` r. 307: `core_extra={(f, 0): dict(init=[[K, 1], [1000, 1]], cassetta=[[0, 1]]) for f in (0, 1)}`.
- Fra le prove, le prove 1 (V = 1 e 2, `N=4`) e 2 (`N=5`) con `ferma_con('non vale come il registro', ...)`.
- `guasti_v4.py`: il guasto "uscita mandata prima dell'ultima scrittura" cita la riga tolta. Al suo posto tre: senza `self._chiudi(fatto)`, senza `self.vale('uscita', ...)`, senza `self.m.vale('stato', ...)`.

**Provata in copia:** `prove_v4.py` intero dà la stessa uscita di `risultati/prove.txt`, 67 s. Su 6.000 miei programmi rifiuta tutti i 1.765 con un'uscita storta in un Vcycle qualunque e accetta
tutti i 2.796 giusti. Le prove nuove falliscono sul modello di oggi, passano su quello corretto, e ognuno dei tre guasti ne fa fallire almeno una.

## Rilievo BASSO

### B1. Diciassette regole si possono rompere senza che una prova se ne accorga
Ho messo 30 guasti nuovi (tutte le prove, `prova_caso` con 45 circuiti): 13 presi, 17 no. Ogni prova qui sotto è stata eseguita: passa sul modello sano, fallisce sul suo guasto.
`Z` = (0, 0), `K` = 1500 (vale 1), `d` = `doc_a_mano`, `F` = `ferma_con`.

| Regola | Guasto non preso | Prova che lo prende |
| --- | --- | --- |
| §5.1, uscita mandata | confrontata solo la parola 0 | `o` da 20 bit in r620-621, `init` 1 e 0, due `XSEND` di K: "non vale come il registro" |
| §5.1 | confrontata solo la prima uscita | `o` in r620 = 1, `z` in r630 = 0, due `XSEND` di K: rifiutato |
| §5.1 | non confrontata se è una costante | `o` in r620 = 0, `XSEND` di K: rifiutato |
| §2.5, posto singolo | una `XRCV` può scriverlo nello stadio 0 | `F("fuori dall'ultimo stadio", {Z: [(0, I('XRCV', rd=600, posto=0))]}, **reg(600), **entra(0))` |
| §2.5 | una `LLD` può scriverlo nello stadio 0 | `F("fuori dall'ultimo stadio", {Z: [(0, I('LLD', rd=600, a=K, base=0))]}, **reg(600))` |
| §2.5, riporto | si legge il riporto vecchio di un'**uscita** | V = 1, uscita in r620: `GETC a=620` al ciclo 1, `ADD rd=620` al 9: "non scritto in questo Vcycle" |
| §2.4, stato che nessuno scrive | rifiutato dal secondo Vcycle | `{Z: [(1, I('OR', rd=700, a=600, b=600))]}, **reg(600)`, `corsa(3)`: accettato |
| §5.4, scadenza di stato | con V = 1, un ciclo in più accettato | V = 1, X = 9, scadenza 0: `XSEND` al ciclo 8 accettato (8 + 3 + 9 = 20), al 9 rifiutato |
| §6.3, derivati | indirizzo uguale alla profondità | profondità 4, `deposita({'q': 4, 'd': 9})`: d vale 0 |
| §2.2 | L = VCPL rifiutato | `d({Z: [(0, S(600))]}, voli=1, L=20, **reg(600))`, `corsa(2)` |
| §8, condizioni | nomi ripetuti accettati | `F('condizioni ripetute', {Z: []}, condizioni=['a', 'a'])` |
| limiti della macchina (v2 §1) | rifiutati Rn = R/2, W = 32.768, F = 8, 2.048 core | `d({Z: []}, Rn=1024)`, `W=32768`, `F=8`, `NX=64, NY=32`: accettati |
| §1 e v2 | rifiutati Rd fino alla rete e un core con P istruzioni giuste | `core_extra={Z: dict(Rd=1792, init=[])}`; una `SET` con `P=1`: accettati |

**Perché BASSO:** modello e testo sono giusti in tutti i casi; manca la rete per chi li cambierà. Le prime tre contano di più: sono la correzione del giro 7. Con la correzione di M1 quelle
tre diventano un controllo unico, e bastano le sue prove.
**Correzione:** le prove della tabella in `prova_una_parola_sola`, i guasti in `guasti_v4.py`.

## Rilievi del giro 7, uno per uno

| Rilievo | Stato | Prova |
| --- | --- | --- |
| `13` B1: uscita doppia, uscita da due `SEND`, parole vecchie dopo una fermata | corretto | tre prove, tre guasti rifatti e presi |
| `13b` 1: svuotare anche le parole della fermata | corretto | §5.5 lo dice, "anche con la maschera a 0"; `HostSenzaFermata` si blocca 118 volte su 118; la prova ora esige che si blocchino **tutti** |
| `14` M1: uscita a flusso diversa dal registro | **a metà** | l'ultimo Vcycle sì, quelli prima no: M1 |
| `14` B1: nove regole senza prova | corretto | nove prove, nove guasti (due in comune con `13` B1), rifatti e presi |

**Errori nuovi portati dalle correzioni:** nessuno. Il controllo nuovo non rifiuta programmi giusti (qui sotto). I valori iniziali cambiati nelle 5 prove sono quelli che si mandano davvero.

## Le domande del compito

**Il modello fa quello che dice il contratto?** Sì, tranne M1 e la `LUT` già dichiarata. Il mio validatore srotola la corsa e applica le regole di §2-§5 dal testo; poi confronto accettato o rifiutato,
registri, memoria, uscite da fermo e a flusso. 22.000 programmi fatti istruzione per istruzione (11.000 con V = 1 e 11.000 con V = 2, 200.447 istruzioni nei programmi giusti):

| Il mio validatore | Il modello | Programmi |
| --- | --- | --- |
| giusto | accettato, stessi valori | 10.051 |
| giusto, ma un'uscita di mezzo è sbagliata | accettato (M1) | 153 |
| giusto, ma l'ultima uscita è sbagliata | rifiutato, errore giusto | 6.372 |
| vietato | rifiutato | 5.424 |
| giusto e rifiutato, vietato e accettato, valori diversi | — | **0** |

**Le prove e i guasti dimostrano quello che il testo dichiara?** Sì, per quello che ho rifatto: le prove intere e gli 11 guasti nuovi. Degli altri 131 ho letto l'uscita salvata, senza trovare un guasto dato per preso a torto. Il limite è B1.

**I numeri tornano?** Sì: 856 (398 + 458), 457, 19.075, 242, 172, 321, 142, 168, 100 = 91 + 2 + 7, 116, 118, 96, 22, 20, 17 su 86, e quelli di §9. La riga del giro 7 in §14 è uguale ai tre rapporti.

## Skill e passaggi

Skill gstack `review` 1.0.0 (gstack 1.113.1.0), full review con `--all-specialists`. Bersaglio: `dc2529f5` contro il commit prima, più i file interi. I miei programmi sono in
`/tmp/rev8-codice/mio` e spariscono con la macchina: per questo i casi sono descritti qui.

| Passo | Come è andato |
| --- | --- |
| Script `bin/` | su un clone in `/tmp`, stato in `/tmp`: `gstack-gate-diff` (0 elencati), `gstack-review-precision select` (592 righe, tipo misto), `gstack-state-matrix detect` (`false`), `gstack-banned-terms` (nessuna lista) |
| Avvio, telemetria, registro, `learnings`, `git fetch`, coda versioni, `gstack-approval-classes` | non eseguiti: vietati dal mandato o senza oggetto |
| Specialisti e casi limite | fatti da me uno dopo l'altro: **non sono agenti indipendenti** |
| Revisore esterno | gira a parte; Codex non usato: qui è copertura mancante |
| Commenti dei bot, piano legato al ramo, ricerca web | non applicabili: nessuna PR, nessun rilievo dipende da una fonte esterna |
| `gstack-review-precision gate` | non serve: zero critici |
| Correzioni (Step 5) | non fatte nel repo, per ordine. Raccomandazioni "decise da Claude, da rivedere" |

`Pre-Landing Review: 2 issues (0 critical, 2 informational)`. **Scope Check: CLEAN**, con M1 del giro 7 consegnato a metà.
**Gate edits:** none detected (0 listed). Letti a mano: l'asserzione di `prova_code` è diventata più severa.

| Specialista | Esito |
| --- | --- |
| testing | B1; la prova di r. 307 (M1) |
| api-contract (contratto contro modello) | M1 |
| cross-cutting, casi limite | M1 esteso ai lotti di stato |
| data-migration (fotografia e ripristino) | nessun rilievo |
| maintainability | l'intestazione del modello r. 8 torna vera con la correzione di M1 |
| simplification, codice in comune | niente da togliere o da unire |
| security, performance | nessun rilievo: niente rete né dati esterni; prove in 67 s |
| state-machines, design | non applicabili |

## Per chiudere

Il giro è pulito. Le correzioni di M1 e B1 ripassano da un revisore nuovo.
