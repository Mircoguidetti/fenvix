# Revisore esterno, giro 2: piano della fase 3 gratis (core RTL v2 e N1), 21/12/2026

Revisore: un'istanza di Claude nuova, con solo i file e la domanda. Ho letto `docs/rtl-fpga/fase3/PROGETTO-fase3.md`
(120 righe) e i file che cita: `contratti/ISA.md` v2 e `isa.csv`, `fase2/motore/modello_rif.py`,
`fase2/modello/motore.cpp`, `fase2/compilatore/calendario.py` (e `registri.py`, `compila.py` per come si chiama
l'allocatore), `n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v`, `corsia-calendario/registri/corsia.v`,
`controllo-piano/CONTROLLO.md` §N1, `fase2/modello/test/test_fuzz.py`, i risultati della fase 2 citati.
Non ho modificato file del repo. Le prove che ho fatto girare stanno in `/tmp/rev_giro2/` (cartella temporanea);
il testo del programma è in fondo, così si può rifare.

## Esito: PULITO

0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO.

## Cosa ho controllato e regge (niente rilievo)

- **Tempi del §4 contro l'ISA, per ogni programma valido.** Il banco N4 legge in modo sincrono e legge il valore
  vecchio nello stesso ciclo della scrittura (`rf_diviso_rete256_lutram.v` r. 7-9 e 16-18: `if (we) m[wa] <= wd;
  rd <= m[ra];`). Quindi:
  - pipeline scritta al ciclo t + L − 1: chi legge a t + L vede il nuovo (ISA §1, §2 punto 3); chi legge prima o è
    l'istruzione stessa (a t, vede il vecchio, giusto) o legge in volo (errore, ISA §2 punto 5). Giusto;
  - `SEND` scritto all'arrivo t + L + h, visibile da t + L + h + 1 (ISA §4). Giusto;
  - `LST` scritto a t + L − 1, `LLD` che legge la memoria a t + d con 1 ≤ d ≤ L − 1. Conto: un `LST` emesso a s cambia
    quello che legge la `LLD` solo se s + L − 1 cade in [t, t + d]. Con s < t questo vuol dire s ≥ t − L + 1, cioè
    l'`LST` è in volo a t (errore, ISA §2 punto 5, e `modello_rif.py` r. 426-428); con s > t vuol dire
    s ≤ t + d − L + 1 ≤ t, impossibile. Quindi per ogni programma valido la `LLD` legge lo stesso valore del modello
    (che legge a t, `modello_rif.py` r. 429). Vale anche con il predicato a 0 (`modello_rif.py` r. 438-440: la
    finestra conta comunque, la scrittura no);
  - fine del Vcycle: con t + L ≤ VCPL e t + L + h + 1 ≤ VCPL tutte le scritture cadono entro il ciclo VCPL − 1, quindi
    a motore fermo non resta niente in volo (ISA §2 punto 3).
- **Rete senza code:** il modello e il compilatore usano la stessa regola dell'ISA §4 (collegamento occupato dal
  ciclo t + L, un salto per ciclo, arrivo a t + L + h: `modello_rif.py` r. 445-466, `calendario.py` r. 233-240). Senza
  scontri sui collegamenti e con al più un arrivo per core, una rete senza arbitri dà gli stessi cicli.
- **Porte:** il banco ha 4 letture (`ra0`-`ra3`), che bastano a `LUT` (a, b, c, d), la più larga; una scrittura per
  parte (`wep`/`wap` 11 bit, `wen`/`wan` 8 bit). L'host a motore fermo usa le stesse porte: giusto.
- **P2:** `pianifica` chiama `_registri` dal modulo `calendario` (r. 177), quindi sostituirla nel processo funziona;
  il VCPL è fissato in `_calendario` (r. 262-265) prima dell'allocazione, quindi "stesso VCPL" è una prova giusta.
- **Fattibilità a costo zero:** Verilator 5.054 e firtool ci sono (`/home/claude/strumenti`, con `ambiente.sh`; senza
  `ambiente.sh` firtool non parte per `libz3.so.4`, ma lo script lo prevede), 4 core, 15 GB, 54 GB liberi su disco.
  Il PicoRV32 intero (621.533 Vcycle) col modello C++ e l'interprete ha già girato in 92-146 s (`fase2/risultati/
  modello-cpp.txt` r. 138: interprete 4.269-6.766 cicli/s): il confronto con l'interprete in P5 sta nei tempi.
- **Totale delle stime:** 0,5 + 1,5 + 1 + 4 + 3 + 1 + 2,5 + 1 + 2,5 = 17 g. Giusto. Il caso "3 g stimati, 2,5 ore"
  è vero (`luce-giro5-ia/RISULTATO-parole-strette.md` r. 58).
- **Piano B di P1:** il modello v1 non rifiuta chiavi in più come `Rn` (`modello_rif.py` r. 58-70 controlla solo
  `isa` = 1 e i parametri), quindi la copia del file con `isa` riscritto si esegue davvero.

## Rilievi

### M1 (MEDIO): il generatore a caso di P4, fatto come scritto (`test_fuzz.py` copiato e filtrato dal modello), quasi non mette mai due istruzioni in volo insieme

Il piano (§3 P4) dice: "programmi a caso validi coprono tempi e rete che le prove dirette non vedono", con il
generatore "base: `test_fuzz.py` della fase 2, filtrati dal modello v2", core a L 6, 8, 14.

Prova. `test_fuzz.py` fa programmi pensati per fare **errori** (r. 3-5: "registri pochi apposta"): 3-8 registri,
e nel 60% dei casi mette fra due istruzioni un `NOP` di L + 2(NX + NY) + 1 cicli (r. 70-71, 91-92). Con L ≥ 6 i
programmi senza `NOP` lunghi leggono quasi sempre in volo e il filtro li butta; restano quasi solo quelli distanziati,
dove in ogni core c'è al più un'istruzione in volo.

Comando (programma in fondo): `python3 -I /tmp/rev_giro2/fuzz_v2.py 2000`. È il generatore di `test_fuzz.py`
con il minimo per la v2 (R = 2.048, `#rd` dei `SEND` = 1.792 + registro) e L fisso; filtro: il modello di
riferimento corre 4 Vcycle senza errori. Risultato:

```
L = 6,  2000 programmi: validi v2 321; con almeno un SEND 169; istruzioni non NOP 3027; con 2 istruzioni in volo insieme 5
L = 8,  2000 programmi: validi v2 321; con almeno un SEND 169; istruzioni non NOP 3027; con 2 istruzioni in volo insieme 5
L = 14, 2000 programmi: validi v2 320; con almeno un SEND 169; istruzioni non NOP 3024; con 2 istruzioni in volo insieme 4
con una lettura esattamente a t + L di un valore scritto a t: 0 in tutti e tre
```

(con il generatore senza cambi, `fuzz_cop.py 3000`: 250 validi su 3.000, 6 con due istruzioni in volo insieme, e
tutti i programmi con un `SEND` sono errori in v2 perché `#rd` < 8 < 1.792).

Quindi su circa 320 programmi validi per L, 4-5 (1,5%) hanno due istruzioni in volo nello stesso core e nessuno legge
un valore al primo ciclo in cui è visibile. I casi che il caso dovrebbe trovare (stadi della pipeline pieni insieme,
scrittura e lettura del banco nello stesso ciclo, letture a t + L esatto, più messaggi sulla rete insieme) qui non ci
sono. La traccia ciclo per ciclo prende comunque un errore sul **ciclo** di una scrittura anche senza chi la legge, e
i chip veri di P5 (scritti dal compilatore, che legge proprio a t + L) coprono le sovrapposizioni: per questo è MEDIO e
non ALTO.

Come arrivare all'obiettivo: un generatore che costruisce programmi validi invece di filtrarli, per esempio tenendo per
ogni registro il ciclo da cui è libero e scegliendo come sorgenti solo registri già visibili e come destinazioni solo
registri liberi, emettendo un'istruzione per ciclo (niente `NOP` obbligatori), e per i `SEND` riusando il controllo
dei collegamenti e degli arrivi di `calendario.py` r. 233-240. Nel piano basta scrivere una soglia da misurare, per
esempio "almeno metà dei programmi validi con ≥ L istruzioni in volo insieme in un core e con letture a t + L".

### M2 (MEDIO): i numeri del Rocket piccolo non sono "del compilatore di oggi"

Il piano (§1 r. 25 e §3 P5): "Rocket piccolo (k 32, toro 6×6, VCPL 1.531 con il compilatore di oggi, RIPORTATO da
`fase2/risultati/m-gen.txt` r. 49)".

Prova:
- `m-gen.txt` r. 40 dice "MISURATO, 16/12/2026 10:05 UTC, ... codice dopo 8c2df36": è il compilatore del 16/12;
- `docs/rtl-fpga/fase2/RISULTATI-fase2.md` r. 6-10: "i 3 chip compilati dal compilatore di oggi ... Rocket piccolo
  VCPL 1.232, 24.000 cicli ... Prima di questa revisione il confronto fino in fondo c'era solo per i programmi del
  16/12 (VCPL 731, 1.531, 1.847)". Il 1.531 è quindi il programma vecchio;
- `fase2/risultati/confronto-verilator-oggi.txt`: "piccolo: ... k = 64, VCPL 1232", 24.000 cicli uguali a Verilator;
- `fase2/risultati/catene-mux.txt` r. 19 (17/12): scelta automatica k = 64 (toro 8 × 8); "VCPL dei k provati {8: 2283,
  16: 1811, 32: 1493, 64: 1232, ...}": anche a k 32 il compilatore dopo il 16/12 dà 1.493, non 1.531.

Conseguenze: la prova di P2 "stesso VCPL di oggi" sul Rocket confronterà con un numero che il compilatore di oggi non
dà (1.493 a k 32 o 1.232 a k 64), e la stima di P5 è fatta su 32 core invece dei 64 con cui la fase 2 ha chiuso
(64 × 1.232 contro 32 × 1.531 cicli di core per Vcycle: 1,6 volte di più). Il rapporto 42,8× di §2 (preso dalla
revisione del giro 1, `01-plan-eng-review.md` r. 78, calcolato con k 32) sale con 64 core, ma con la lettura N1
ogni 1.000 Vcycle resta piccolo: non cambia nessuna decisione. Il rilievo M3 del giro 1 aveva già notato un k vecchio
e la correzione ha preso un altro numero vecchio.

Non l'ho verificato ricompilando (il FNX-IR del Rocket non c'è su questa macchina): la prova sono i tre file della
fase 2 qui sopra. Correzione: scrivere k 64, toro 8 × 8, VCPL 1.232 (o k 32 con VCPL 1.493, scelto con `--k 32` e il
motivo), citando `confronto-verilator-oggi.txt`.

### B1 (BASSO): la traccia del modello veloce e quella del core non escono nello stesso ordine

§2: "Devono essere uguali riga per riga, ciclo compreso", confronto "ciclo per ciclo, mentre la produce". Nel modo
veloce il modello scrive gli effetti quando emette l'istruzione (`motore.cpp` r. 7-9), il core quando la scrittura
avviene. Controesempio valido: NX = 4, NY = 1, core 0 al ciclo 0 `SEND #3, #1792, r1` (h = 3, visibile da L + 4) e al
ciclo 1 `ADD r2, r1, r1` (visibile da L + 1). Il modello scrive prima il `SEND` e poi l'`ADD`; il core prima l'`ADD`
(ciclo L) e poi il `SEND` (ciclo L + 3). Anche nello stesso ciclo l'ordine fra core dipende da come il banco li
scorre. Serve dirlo: un confronto per ciclo con una coda di L + h_max + 1 cicli e un ordine fisso dentro il ciclo
(per esempio core, tipo, registro). Facile da fare, ma senza questo il confronto "riga per riga" dà differenze su
programmi giusti.

### B2 (BASSO): con O8 (memoria solo in alcuni core) manca la regola del banco per i programmi che usano la memoria in un core che non l'ha

§2 dice che il banco rifiuta un programma con R, Rn, L, W, NX, NY diversi dal core; §4 dice che la memoria per core
è un parametro e che "un core senza memoria non ha la URAM". Nell'ISA v2 W è uno solo per tutta la macchina
(ISA §1, §8) e `modello_rif.py` dà W parole a ogni core (r. 263: `self.M = {fc: [0] * prog.W ...}`): un programma con
una `LLD`/`LST` in un core qualsiasi è valido per il modello. Se il core RTL è costruito senza memoria in quel core,
il risultato è diverso e il banco, come scritto, non lo rifiuta. Basta una riga: il banco rifiuta un programma con
`LLD`/`LST` o una memoria per nome in un core costruito senza memoria (oppure: nelle prove di questo lavoro tutti i
core hanno la memoria).

## Programma della prova di M1 (`/tmp/rev_giro2/fuzz_v2.py`)

```python
# Revisore esterno giro 2: quanti programmi del generatore di test_fuzz.py restano validi con L >= 6, e quanti di
# questi hanno due istruzioni in volo insieme nello stesso core (gap di emissione < L) o una lettura a t + L esatto.
import inspect, os, random, sys, collections
M = '/home/claude/fenvix/lab/rtl-fpga/fase2/modello'
sys.path[:0] = [M, os.path.join(M, 'test'), '/home/claude/fenvix/lab/rtl-fpga/fase2/motore']
import test_fuzz as TF
import modello_rif as RIF
src = inspect.getsource(TF.programma).replace('L = rnd.randint(1, 4)', 'L = LFIX').replace('rnd.randint(3, 8), 16,', 'rnd.randint(3, 8), 2048,')
src_i = inspect.getsource(TF.istruzione).replace("return 'SEND', dict(core=rnd.randrange(ncore), rd=r(), a=r())", "return 'SEND', dict(core=rnd.randrange(ncore), rd=1792 + r(), a=r())")
assert '1792' in src_i and '2048' in src
def corri_leggero(p, ingressi):
    try:
        m = RIF.Macchina(p)
        for v in ingressi:
            m.scrivi_ingressi(v); m.vcycle()
    except RIF.ErroreModello as e:
        return [('errore', str(e))]
    return [('ok', None)]
N = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
for LFIX in (6, 8, 14):
    g = dict(TF.__dict__); g['LFIX'] = LFIX
    exec(src_i, g); exec(src, g)
    rnd = random.Random(1)
    c = collections.Counter()
    for i in range(N):
        doc, istr, nreg = g['programma'](rnd)
        try:
            p = RIF.Programma(doc, istr, TF.TAB)
        except RIF.ErroreModello:
            c['rifiutati al caricamento'] += 1; continue
        ingressi = [{x: rnd.randrange(1 << d['w']) for x, d in p.ingressi.items()} for _ in range(4)]
        a = corri_leggero(p, ingressi)
        if a[-1][0] == 'errore':
            c['errore in corsa'] += 1; continue
        c['validi v1'] += 1
        send = any(n == 'SEND' for d in p.core.values() for _c, n, _v, _t in d['prog'])
        v2 = all(not (n == 'SEND' and v['rd'] < 1792) and not ('rd' in v and n not in ('SEND','XSEND','LST','NOP') and v['rd'] >= 1792) for d in p.core.values() for _c, n, v, _t in d['prog'])
        if not v2:
            c['non v2'] += 1; continue
        c['validi v2'] += 1
        if send: c['validi v2 con almeno un SEND'] += 1
        sovr = esatto = False
        for d in p.core.values():
            em = [(t, n, v) for t, n, v, _ in d['prog'] if n != 'NOP']
            for j in range(1, len(em)):
                if em[j][0] - em[j-1][0] < LFIX:
                    sovr = True
            scritto = {}
            for t, n, v in em:
                for f in ('a', 'b', 'c', 'd'):
                    if f in v and n not in ('SET',) and scritto.get(v[f]) == t - LFIX:
                        esatto = True
                if 'rd' in v and n not in ('SEND', 'XSEND', 'LST', 'NOP'):
                    scritto[v['rd']] = t
        n_istr = sum(1 for d in p.core.values() for _t, n, _v, _x in d['prog'] if n != 'NOP')
        c['istruzioni (non NOP) nei validi v2'] += n_istr
        if sovr: c['validi v2 con 2 istruzioni in volo insieme'] += 1
        if esatto: c['validi v2 con una lettura a t+L esatto'] += 1
    print(f'L = {LFIX}, {N} programmi: {dict(c)}', flush=True)
```

`fuzz_cop.py` è lo stesso programma senza i due `replace` della v2 e con "validi anche v2" = validi senza `SEND`.
