"""Caricatore del core v4 (docs/rtl-fpga/core-v4/PROGETTO-core-v4.md §2): da un programma ISA v4 già controllato da
`isa-v4/modello_v4.py` (V = 1) alle tabelle della macchina, e alle scritture sulla porta dell'host che la caricano.

Le tabelle sono tre per FPGA, fisse per tutta la corsa:
  agenda    in ordine di ciclo: "qui serve il lotto i" (scadenza) e "qui comincia il lotto i" (primo XSEND, un credito);
  raccolta  passi che portano al più CN valori dalle code degli XSEND a una riga di un lotto in uscita;
  consegna  per ogni lotto in arrivo, passi che portano al più CN parole di una riga alle cassette, una per core.

`NonAdatto`: il programma è valido per il contratto, ma questo core non lo regge (§2.7 del progetto).
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', '..', 'isa-v4'))
import modello_v4 as MV  # noqa: E402  (usato da fuori: controlli statici e stato di riferimento)

PAROLE_RIGA = 32                # parole da 16 bit in una riga da 64 B
HOST = 255                      # "host" nel campo da 8 bit di chi riceve
TIPI = {'stato': 0, 'ingresso': 1, 'fermata': 2, 'uscita': 3}
ATTESA, CREDITO = 0, 1          # voci dell'agenda
# misure del core costruito (parametri di fnx4_macchina.sv)
R, RN, P = 2048, 256, 4096
LIMITI = dict(CP=256, CN=8, XF=512, QMAX=4, NLOT=64, NAG=256, NRAC=4096, NCON=4096, NRIGHE=1024, DT=1, SENZA_MEM=0)      # SENZA_MEM: bit c = 1, core senza memoria
MARGINE_CODA = 4                # cicli fra un passo della raccolta pronto e il posto libero nella coda (fnx4_raccolta.sv), più DT

# --- porta dell'host (fnx4_macchina.sv, fnx4_core.sv)
CICLI_LOTTO = 4                 # cicli per scegliere un lotto arrivato e guardarlo; altri 4 se era troppo presto e si riguarda
SP_REG, SP_MEM, SP_PROG, SP_CTL = range(4)
CTL_PLEN, CTL_RD, CTL_MEM, CTL_CAS = 32, 33, 34, 8192
(M_VCPL, M_AVVIO, M_STATO, M_ERRORI, M_CICLO, M_FATTI, M_J, M_N, M_MASCHERA, M_CORSA, M_FERMI, M_PAROLA, M_FERMATA,
 M_NAGENDA, M_NRACCOLTA, M_NSTATO, M_RND, M_Q, M_MISURE, M_MISURE2, M_MISURE3) = range(21)
Z_REG, Z_AGENDA, Z_RACCOLTA, Z_CONSEGNA, Z_ARRIVI, Z_PARTENZE = range(6)


def a_core(c, spazio, off):
    return c << 20 | spazio << 18 | off


def a_macchina(zona, off):
    return 1 << 31 | zona << 28 | off


class NonAdatto(Exception):
    pass


def chiede(cond, testo):
    if not cond:
        raise NonAdatto(testo)


class Lotto:
    """un lotto visto da una FPGA: posto locale, numero locale dall'altra parte, righe nella memoria."""

    def __init__(self, globale, tipo, voci):
        self.globale, self.tipo, self.voci = globale, tipo, voci
        self.righe = (voci + PAROLE_RIGA - 1) // PAROLE_RIGA


class Caricatore:
    def __init__(self, doc, istruzioni, limiti=None):
        self.lim = lim = dict(LIMITI, **(limiti or {}))
        self.istr = istruzioni
        self.p = p = MV.Programma(doc, istruzioni)
        chiede(p.voli == 1, 'voli = 2: questo core fa un Vcycle alla volta')
        chiede(p.R == R and p.Rn == RN, f'R {p.R} e Rn {p.Rn}: il banco dei registri ha R = {R} e Rn = {RN}')
        chiede(p.L >= 3, f'L = {p.L}: il core vuole L >= 3')
        chiede(p.vcpl <= 65535, f'VCPL {p.vcpl} sopra 65.535')
        chiede(p.Q <= lim['QMAX'], f'Q {p.Q} sopra {lim["QMAX"]}')
        chiede(p.Cp <= lim['CP'] or all(x < lim['CP'] for _f, _c, x in self._posti()), f'cassetta sopra {lim["CP"]} posti')
        chiede(lim['NLOT'] <= 64, 'NLOT sopra 64: il numero di lotto ha 6 bit nelle tabelle')
        chiede(1 <= lim['CN'] <= 8, f'CN = {lim["CN"]}: una voce delle tabelle ha posto per 8 corsie')
        chiede(lim['XF'] >= 2 and lim['XF'] & lim['XF'] - 1 == 0, f'XF = {lim["XF"]}: la coda degli XSEND gira a una potenza di 2')
        chiede(lim['DT'] >= 1, 'DT = 0: serve almeno un registro fra raccolta e core')
        senza = lambda c: lim['SENZA_MEM'] >> c & 1
        chiede(not any(senza(c) and nome in ('LLD', 'LST') for (_f, c), ii in p.prog.items() for nome, _v in ii.values()),
               'LLD o LST su un core senza memoria')
        chiede(not any(senza(x['core']) for x in p.memorie.values()), 'una memoria del chip in un core senza memoria')
        self.usa_mem = {c for (_f, c), ii in p.prog.items() for nome, _v in ii.values() if nome in ('LLD', 'LST')} | \
            {x['core'] for x in p.memorie.values()}
        self.avvisi = [f'ingresso {n}, parola {q}: nessun core la usa' for n, q in p.senza_voci]     # ISA §8: non è un errore, si dice all'host
        for fc, w in istruzioni.items():
            chiede(len(w) <= P, f'core {fc}: {len(w)} parole di programma, il core ne tiene {P}')
        self.arrivi = {f: [] for f in range(p.F)}               # f -> [Lotto], l'indice è il numero locale
        self.partenze = {f: [] for f in range(p.F)}
        self.locale_a, self.locale_da = {}, {}                  # numero globale -> locale di chi riceve, di chi manda
        for i, x in enumerate(p.lotti):
            if x['a'] != 'host':
                self.locale_a[i] = len(self.arrivi[x['a']])
                self.arrivi[x['a']].append(Lotto(i, x['tipo'], len(x['voci'])))
            if x['da'] != 'host':
                self.locale_da[i] = len(self.partenze[x['da']])
                self.partenze[x['da']].append(Lotto(i, x['tipo'], len(x['voci'])))
        self.agenda, self.raccolta, self.consegna, self.picco, self.lavoro_di_troppo = {}, {}, {}, {}, []
        for f in range(p.F):
            for ll, verso in ((self.arrivi[f], 'arrivo'), (self.partenze[f], 'partenza')):
                chiede(len(ll) <= lim['NLOT'], f'FPGA {f}: {len(ll)} lotti in {verso}, il massimo è {lim["NLOT"]}')
                base = 0
                for x in ll:
                    chiede(x.righe <= 255, f'FPGA {f}: lotto di {x.voci} parole, il massimo è {255 * PAROLE_RIGA}')
                    x.base, base = base, base + x.righe * p.Q
                chiede(base <= lim['NRIGHE'], f'FPGA {f}: {base} righe per i lotti in {verso}, il massimo è {lim["NRIGHE"]}')
            self._raccolta(f)
            self._consegna(f)
            self._agenda(f)
            # lavori che ogni periodo devono stare nel periodo: se no i valori restano giusti, ma la FPGA fa pause di continuo, qualunque X
            lavoro = lambda per_lotto, ll: sum(per_lotto + max(1, x.passi) for x in ll)
            minimo = lavoro(CICLI_LOTTO, [x for x in self.arrivi[f] if x.tipo != 'ingresso'])      # se sono fermi, gli ingressi non arrivano
            for quanti, cosa in ((len(self.agenda[f]), 'voci di agenda'), (minimo, 'cicli di consegna')):
                if quanti > p.vcpl:
                    self.lavoro_di_troppo.append(f'FPGA {f}: {quanti} {cosa} in un periodo di {p.vcpl}')
            massimo = lavoro(2 * CICLI_LOTTO, self.arrivi[f])
            if minimo <= p.vcpl < massimo:
                self.avvisi.append(f'FPGA {f}: fino a {massimo} cicli di consegna in un periodo di {p.vcpl}, con ingressi a flusso o lotti in anticipo: può fare pause')
        self.avvisi += [f'{x}: pause di continuo' for x in self.lavoro_di_troppo]

    def _posti(self):
        for i, x in enumerate(self.p.lotti):
            for z in x['voci']:
                for c, posto in z.get('posti', ()):
                    yield x['a'], c, posto

    # ------------------------------------------------------------------------------------------------ agenda
    def _agenda(self, f):
        p = self.p
        v = [(p.lotti[x.globale]['scadenza'], ATTESA, i, x.tipo == 'ingresso') for i, x in enumerate(self.arrivi[f])
             if x.tipo != 'fermata']
        v += [(min(self.xsend[f][z['casella']] for z in p.lotti[x.globale]['voci']), CREDITO, i, False)
              for i, x in enumerate(self.partenze[f])]
        self.agenda[f] = sorted(v)
        chiede(len(v) <= self.lim['NAG'], f'FPGA {f}: agenda di {len(v)} voci')

    # ------------------------------------------------------------------------------------------------ raccolta
    def _raccolta(self, f):
        """passi: (quando, lotto, riga, ultimo, [(core, toglie, parola)]). `quando` è il ciclo di emissione del suo
        ultimo XSEND: il passo può partire L cicli veri dopo che i core l'hanno emesso."""
        p, CN = self.p, self.lim['CN']
        usi = collections.defaultdict(list)                     # casella -> [(lotto, riga, parola)]
        for i, x in enumerate(self.partenze[f]):
            for n, z in enumerate(p.lotti[x.globale]['voci']):
                usi[z['casella']].append((i, n // PAROLE_RIGA, n % PAROLE_RIGA))
        code, self_x = {}, {}
        for (g, c), ist in p.prog.items():
            if g == f:
                q = collections.deque((t, v['slot'], list(usi[v['slot']]))
                                      for t, (nome, v) in sorted(ist.items()) if nome == 'XSEND')
                if q:
                    code[c] = q
                self_x.update({slot: t for t, slot, _u in q})
        if not hasattr(self, 'xsend'):
            self.xsend = {}
        self.xsend[f] = self_x
        arrivati = sorted((t, c) for c, q in code.items() for t, _s, _u in q)
        manca = [x.voci for x in self.partenze[f]]
        passi, ora = [], -1
        while code:
            t, c = min((q[0][0], c) for c, q in code.items())
            ora = max(ora + 1, t)
            lotto, riga, _ = code[c][0][2][0]
            corsie, quando = [], 0
            for t, c in sorted((q[0][0], c) for c, q in code.items()):
                if t > ora or len(corsie) == CN:
                    break
                u = next((u for u in code[c][0][2] if u[:2] == (lotto, riga)), None)
                if u:
                    code[c][0][2].remove(u)
                    corsie.append((c, not code[c][0][2], u[2]))
                    quando = max(quando, t)
                    if not code[c][0][2]:
                        code[c].popleft()
                        if not code[c]:
                            del code[c]
            manca[lotto] -= len(corsie)
            if passi:                                           # la tabella si legge in ordine
                quando = max(quando, passi[-1][0])
            passi.append((quando, lotto, riga, manca[lotto] == 0, corsie))
        self.raccolta[f] = passi
        chiede(len(passi) <= self.lim['NRAC'], f'FPGA {f}: raccolta di {len(passi)} passi')
        chiede(len(passi) <= p.vcpl, f'FPGA {f}: {len(passi)} passi di raccolta in un periodo di {p.vcpl} cicli: il ritardo cresce sempre')
        self.picco[f] = self._riempimento(passi, arrivati)
        chiede(self.picco[f] <= self.lim['XF'], f'FPGA {f}: {self.picco[f]} valori in una coda degli XSEND, il massimo è {self.lim["XF"]}')

    def _in_fila(self, passi):
        """[(k, [ciclo in cui parte ogni passo])] senza pause, un periodo dopo l'altro finché il ritardo della raccolta è uguale a
        quello del periodo prima: i passi che un periodo lascia indietro ritardano quelli del periodo dopo."""
        V, libero, prima, out = self.p.vcpl, -1, None, []
        for k in range(10000 if passi else 0):
            partono = []
            for quando, *_ in passi:
                libero = max(libero + 1, quando + k * V)
                partono.append(libero)
            out.append((k, partono))
            ritardo = libero - k * V
            if ritardo == prima or k and ritardo < V + passi[0][0]:
                break
            prima = ritardo
        return out

    def _riempimento(self, passi, arrivati):
        """massimo numero di valori in una coda, senza pause (§2.3 del progetto: con le pause sono di meno)."""
        V, picco, eventi = self.p.vcpl, 0, []
        for k, partono in self._in_fila(passi):
            for libero, (_q, _l, _r, _u, corsie) in zip(partono, passi):
                eventi += [(libero + MARGINE_CODA + self.lim['DT'], 0, c) for c, toglie, _p in corsie if toglie]
            eventi += [(t + k * V, 1, c) for t, c in arrivati]
        dentro = collections.Counter()
        for _t, metti, c in sorted(eventi):
            dentro[c] += 1 if metti else -1
            picco = max(picco, dentro[c])
        return picco

    # ------------------------------------------------------------------------------------------------ consegna
    def _consegna(self, f):
        """per ogni lotto in arrivo: passi (riga, [(core, posto, parola)]), un core una volta sola per passo."""
        p, CN, tab = self.p, self.lim['CN'], []
        for x in self.arrivi[f]:
            x.primo = len(tab)
            if x.tipo != 'fermata':
                righe = collections.defaultdict(lambda: collections.defaultdict(list))
                for n, z in enumerate(p.lotti[x.globale]['voci']):
                    for c, posto in z['posti']:
                        righe[n // PAROLE_RIGA][c].append((c, posto, n % PAROLE_RIGA))
                for riga in sorted(righe):
                    resto = righe[riga]
                    while resto:                                # prima i core con più parole: i passi sono i meno possibili
                        scelti = sorted(resto, key=lambda c: (-len(resto[c]), c))[:CN]
                        tab.append((riga, [resto[c].pop() for c in scelti]))
                        for c in scelti:
                            if not resto[c]:
                                del resto[c]
            x.passi = len(tab) - x.primo
        self.consegna[f] = tab
        chiede(len(tab) <= self.lim['NCON'], f'FPGA {f}: consegna di {len(tab)} passi')

    # ------------------------------------------------------------------------------------------------ scambio
    def scambio_massimo(self, trasporto, DP):
        """cicli, al più, fra l'arrivo dell'ultimo XSEND di un lotto di stato o di fermata nella sua coda e il lotto "pronto" (o la parola
        della fermata), più quelli della decisione, con un trasporto di `trasporto` cicli e le porte sempre pronte. È un limite
        alto, non una stima: conta tutti i lotti della FPGA in fila davanti a questo, i passi della raccolta rimasti indietro dal
        periodo prima e quanto una FPGA può partire dopo un'altra perché all'avvio aspetta la sua agenda: una voce per ciclo, ma
        una pausa non dura mai meno di hmax cicli. Serve a scegliere X (ISA §5.4). Se `lavoro_di_troppo` non è vuoto nessun X basta, e lo dice."""
        chiede(not self.lavoro_di_troppo, 'nessun X evita le pause: ' + '; '.join(self.lavoro_di_troppo))
        out = 0
        for f in range(self.p.F):
            passi, ritardo = self.raccolta[f], 0
            ultimo = {i: max(self.xsend[f][z['casella']] for z in self.p.lotti[x.globale]['voci'])
                      for i, x in enumerate(self.partenze[f]) if self.p.lotti[x.globale]['tipo'] in ('stato', 'fermata')}
            for k, partono in self._in_fila(passi):             # dall'ultimo XSEND di un lotto al passo che lo completa
                for libero, (_q, lotto, _r, completo, _c) in zip(partono, passi):
                    if completo and lotto in ultimo:
                        ritardo = max(ritardo, libero - k * self.p.vcpl - ultimo[lotto] + 1)
            esce = ritardo + max((len(x[4]) for x in self.raccolta[f]), default=0) + 4 + 2 * self.lim['DT'] + sum(x.righe for x in self.partenze[f])
            for g in range(self.p.F):
                entra = sum(x.righe + x.passi + 5 + CICLI_LOTTO for x in self.arrivi[g]) + self.lim['DT']
                out = max(out, esce + trasporto + entra + len(self.agenda[g]) + DP + 4)
        return out + max(map(len, self.agenda.values())) + max(1, self.p.NX + self.p.NY - 2)

    # ------------------------------------------------------------------------------------------------ parole da 64 bit
    def parole_raccolta(self, passo):
        quando, lotto, riga, ultimo, corsie = passo
        w = quando | lotto << 16 | riga << 22 | int(ultimo) << 32
        for i, (c, toglie, parola) in enumerate(corsie):
            w |= (1 | c << 1 | int(toglie) << 12 | parola << 13) << 33 + 18 * i
        return [w >> 64 * k & (1 << 64) - 1 for k in range((33 + 18 * self.lim['CN'] + 63) // 64)]

    def parole_consegna(self, passo):
        riga, corsie = passo
        w = riga
        for i, (c, posto, parola) in enumerate(corsie):
            w |= (1 | c << 1 | posto << 12 | parola << 23) << 10 + 28 * i
        return [w >> 64 * k & (1 << 64) - 1 for k in range((10 + 28 * self.lim['CN'] + 63) // 64)]

    def controlla_misure(self, leggi):
        """`leggi(indirizzo)` con la porta dell'host, prima di caricare: il programma e le tabelle valgono solo per un core con queste
        misure. Con altre i valori sarebbero sbagliati senza nessun errore (§2.7 del progetto). Torna le misure lette."""
        p, lim = self.p, self.lim
        c = {}
        for reg, campi in ((M_MISURE, (('L', 8), ('NX', 8), ('NY', 8), ('W', 16), ('CP', 16))),
                           (M_MISURE2, (('CN', 8), ('NLOT', 8), ('NAG', 16), ('XF', 16), ('NRIGHE', 16))),
                           (M_MISURE3, (('NRAC', 16), ('NCON', 16), ('P', 16), ('DT', 8), ('DP', 8)))):
            v = leggi(a_macchina(Z_REG, reg))
            for nome, bit in campi:
                c[nome], v = v & (1 << bit) - 1, v >> bit
        vuole = dict(lim, L=p.L, NX=p.NX, NY=p.NY, W=p.W, P=max(map(len, self.istr.values()), default=0),
                     XF=max(self.picco.values(), default=0))         # the places that this program needs, not the limit of the loader: the circuit has 256 or 512
        for n, x in c.items():
            if n == 'DP':                                       # non cambia i valori: serve a scegliere X (`scambio_massimo`)
                continue
            giusto = x == vuole[n] if n in ('L', 'NX', 'NY', 'CN', 'DT') else x >= vuole[n]
            chiede(giusto, f'il core costruito ha {n} = {x}, il programma è fatto per {vuole[n]}')
        for n in range(p.NX * p.NY):
            chiede(n not in self.usa_mem or leggi(a_core(n, SP_CTL, CTL_MEM)) != 0, f'il core {n} costruito non ha la memoria, e il programma la usa')
        return c

    def scritture(self, f, corsa=0):
        """[(indirizzo, dato)] per la porta dell'host: il caricamento di ISA §5.6 (motore fermo). Scrive tutto: anche i
        core senza programma, i registri a 0 e la memoria a 0."""
        p, out = self.p, []
        chiede(not p.con_immagini, 'memorie con un contenuto iniziale (immagine), qui non gestito')
        for c in range(p.NX * p.NY):
            k = p.core.get((f, c))
            w = self.istr.get((f, c), [])
            out += [(a_core(c, SP_PROG, i), x) for i, x in enumerate(w)]
            out += [(a_core(c, SP_CTL, CTL_PLEN), len(w)), (a_core(c, SP_CTL, CTL_RD), k['Rd'] if k else 0)]
            out += [(a_core(c, SP_CTL, i), x) for i, x in enumerate(k['tabella'] if k else [0] * 32)]
            v = dict(k['init']) if k else {}
            out += [(a_core(c, SP_REG, r), v.get(r, 0)) for r in range(R)]
            cas = dict(k['cassetta']) if k else {}
            out += [(a_core(c, SP_CTL, CTL_CAS + 2 * q + b), cas.get(q, 0) if b == 0 else 0)
                    for q in range(self.lim['CP']) for b in (0, 1)]
            out += [(a_core(c, SP_MEM, a), 0) for a in range(p.W)]
        reg = lambda n, x: (a_macchina(Z_REG, n), x)
        out += [(a_macchina(Z_AGENDA, i), t | l << 16 | tipo << 22 | int(ing) << 23)
                for i, (t, tipo, l, ing) in enumerate(self.agenda[f])]
        out += [(a_macchina(Z_RACCOLTA, 4 * i + k), w) for i, x in enumerate(self.raccolta[f])
                for k, w in enumerate(self.parole_raccolta(x))]
        out += [(a_macchina(Z_CONSEGNA, 4 * i + k), w) for i, x in enumerate(self.consegna[f])
                for k, w in enumerate(self.parole_consegna(x))]
        for i, x in enumerate(self.arrivi[f]):
            g = p.lotti[x.globale]
            chi = HOST if g['da'] == 'host' else g['da']
            tag = self.locale_da.get(x.globale, x.globale)      # l'host riconosce il lotto dal numero globale
            out += [(a_macchina(Z_ARRIVI, 2 * i), TIPI[x.tipo] | x.base << 2 | x.righe << 18 | x.primo << 28 | x.passi << 44),
                    (a_macchina(Z_ARRIVI, 2 * i + 1), chi | tag << 8)]
        for i, x in enumerate(self.partenze[f]):
            g = p.lotti[x.globale]
            chi = HOST if g['a'] == 'host' else g['a']
            tag = self.locale_a.get(x.globale, x.globale)
            out += [(a_macchina(Z_PARTENZE, 2 * i), x.base | x.righe << 16),
                    (a_macchina(Z_PARTENZE, 2 * i + 1), chi | tag << 8)]
        out += [reg(M_VCPL, p.vcpl), reg(M_J, 0), reg(M_CORSA, corsa & 0xFFFF), reg(M_FERMATA, int(p.ferma)),
                reg(M_NAGENDA, len(self.agenda[f])), reg(M_NRACCOLTA, len(self.raccolta[f])),
                reg(M_NSTATO, sum(x.tipo == 'stato' for x in self.arrivi[f])), reg(M_RND, p.Rnd), reg(M_Q, p.Q)]
        return out

    # ------------------------------------------------------------------------------------------------ per il modello C++
    def blocco(self):
        """il programma come lista di interi, letta da `motore4.cpp` (stesso ordine). Il contenuto iniziale delle memorie non c'è: un programma
        che ne ha uno si ferma qui anche se l'ha aperto qualcun altro."""
        p = self.p
        chiede(not p.con_immagini, 'memorie con un contenuto iniziale (immagine), qui non gestito')
        out = [p.F, p.NX, p.NY, p.L, p.vcpl, p.Rnd, self.lim['CP'], p.Q, p.W, int(p.ferma), len(p.core), len(p.lotti)]
        for (f, c), k in p.core.items():
            ist = sorted(p.prog[(f, c)].items())
            out += [f, c, k['Rd'], *k['tabella'], len(k['init'])]
            out += [x for q in k['init'] for x in q] + [len(k['cassetta'])] + [x for q in k['cassetta'] for x in q]
            out.append(len(ist))
            for t, (nome, v) in ist:
                imm = {'SET': 'v', 'SHL': 'k', 'SHR': 'k', 'SRA': 'k', 'FSHR': 'k', 'LLD': 'base', 'LST': 'base', 'SEND': 'core',
                       'XSEND': 'slot', 'XRCV': 'posto', 'LUT': 'f'}.get(nome)
                x = v['lo'] | v['w'] << 8 if nome == 'SLICE' else v[imm] if imm else 0
                out += [t, CODICI[nome], *(v.get(q, 0) for q in ('rd', 'a', 'b', 'c', 'd')), x]
        for i, x in enumerate(p.lotti):
            capo = lambda y: -1 if y == 'host' else y
            out += [TIPI[x['tipo']], capo(x['da']), capo(x['a']), self.locale_a.get(i, i), self.locale_da.get(i, i),
                    len(x['voci'])]
            for z in x['voci']:
                out += [z.get('casella', -1), len(z.get('posti', []))] + [y for q in z.get('posti', []) for y in q]
        return out


CODICI = {n: (i.cod_val if n != 'LUT' else 30) for n, i in MV.ISA.leggi_tabella(MV.TABELLA).items()}
