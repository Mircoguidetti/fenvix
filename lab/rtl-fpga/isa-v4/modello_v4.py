"""Modello Python di riferimento dell'ISA v4 (docs/rtl-fpga/isa-v4/ISA-v4.md): controlla che le regole del contratto
bastino, non la velocità. Ogni FPGA avanza per conto suo, un ciclo VERO alla volta; il tempo LOGICO (Vcycle j, ciclo t)
avanza solo quando i core emettono. Lo scambio ha ritardi a caso: chi non ha i dati si mette in pausa (§5).

Gli effetti già partiti arrivano nel tempo vero anche durante una pausa, come in una pipeline che continua a correre:
così la prova dice se la regola della pausa (§5.3) regge davvero, e non per costruzione.

Ogni regola stretta violata è un `ErroreV4`. Una sola è controllata a metà: una `LUT` non dice il suo stadio (§2.2),
quindi per i valori che legge e scrive il modello accetta tutti e due i Vcycle in volo.
"""
import copy
import hashlib
import json
import os
import random
import sys
from collections import defaultdict

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'fase2', 'motore'))
import isa as ISA                                                              # noqa: E402  (usato da fuori)
sys.path.append(os.path.join(QUI, '..', 'fase1', 'fnxir'))
import derived as DERIVATI                                                     # noqa: E402  (come images.py)
import images as IMMAGINI                                                      # noqa: E402
import split_memories                                                          # noqa: E402

ISA.INTERVALLI.update({'u': (0, 1), 'posto': (0, 0x7FF)})
TABELLA = os.path.join(QUI, '..', '..', '..', 'docs', 'rtl-fpga', 'isa-v4', 'isa-v4.csv')
M16 = 0xFFFF
SENZA_RD = ('SEND', 'XSEND', 'LST', 'NOP')
SENZA_U = ('NOP', 'LST', 'LUT', 'XRCV')
FERMO, CORSA, SCOLO = 'fermo', 'corsa', 'scolo'
RIPORTO = {'GETC': 'a', 'ADDC': 'c', 'SUBB': 'c'}       # campo di cui si legge C
parole_di = lambda w: (w + 15) // 16
BIT_K, BIT_CORSA = 32, 16                               # larghezze dei due numeri di un lotto (§5.1)


def vicino(x, rif, bit):
    """il numero intero più vicino a `rif` che ha `x` nei `bit` bassi: così si leggono i numeri di un lotto (§5.1)."""
    d = (x - rif) & (1 << bit) - 1
    return rif + d - (1 << bit if d >> bit - 1 else 0)


class ErroreV4(Exception):
    pass


def esige(cond, testo):
    if not cond:
        raise ErroreV4(testo)


def alu(nome, v, a, b, c, d, cc, ca, tab):
    """(valore, riporto) delle istruzioni che calcolano (ISA v2 §3, invariata)."""
    s16 = lambda x: x - 0x10000 if x & 0x8000 else x
    if nome == 'SET':
        return v['v'], 0
    if nome in ('ADD', 'ADDC'):
        s = a + b + (cc if nome == 'ADDC' else 0)
        return s & M16, s >> 16
    if nome in ('SUB', 'SUBB'):
        s = a - b - (cc if nome == 'SUBB' else 0)
        return s & M16, int(s < 0)
    if nome == 'LUT':
        t = tab[v['f']]
        return sum((t >> ((a >> i & 1) + 2 * (b >> i & 1) + 4 * (c >> i & 1) + 8 * (d >> i & 1)) & 1) << i
                   for i in range(16)), 0
    r = {'GETC': lambda: ca, 'MUL': lambda: a * b, 'MULH': lambda: a * b >> 16, 'AND': lambda: a & b,
         'OR': lambda: a | b, 'XOR': lambda: a ^ b, 'SHL': lambda: a << v['k'], 'SHR': lambda: a >> v['k'],
         'SRA': lambda: s16(a) >> v['k'], 'FSHR': lambda: (b << 16 | a) >> v['k'],
         'SLICE': lambda: a >> v['lo'] & (1 << v['w']) - 1, 'SEQ': lambda: int(a == b), 'SLTU': lambda: int(a < b),
         'SLTS': lambda: int(s16(a) < s16(b)), 'MUX': lambda: a if c & 1 else b}[nome]()
    return r & M16, 0


class Programma:
    """Programma controllato (ISA-v4 §2, §4, §5, §8). `doc` è il JSON, `istruzioni[(f, c)]` le parole da 64 bit.
    `images=True`: chi chiama sa che alcune memorie possono avere un contenuto iniziale (`isa` = 104, §8)."""

    VERSIONE = 4

    def __init__(self, doc, istruzioni, images=False):
        try:
            isa = doc.get('isa')
            esige(isa != self.VERSIONE + 100 or images, f'isa {isa}: memorie con un contenuto iniziale (immagine), qui non gestito')
            self.con_immagini = isa == self.VERSIONE + 100
            self.origine = (doc, istruzioni) if self.con_immagini else None         # per `load_image`: com'era, senza quello che si aggiunge leggendolo
            doc = copy.deepcopy(doc)
            if self.con_immagini:
                doc['isa'] = self.VERSIONE                      # da qui in poi tutto è come nella versione senza immagini
            self._leggi(doc, istruzioni)
        except IMMAGINI.ImageError as e:
            raise ErroreV4(f'immagini del programma: {e}') from None
        except split_memories.SplitError as e:
            raise ErroreV4(f'documento malformato: {e}') from None
        except (KeyError, TypeError, IndexError, ValueError, AttributeError) as e:
            raise ErroreV4(f'documento malformato: {type(e).__name__} {e}') from None

    @property
    def memorie(self):
        """le memorie, per chi non sa delle immagini: se ce n'è una ci si ferma, invece di partire da 0 in silenzio."""
        esige(not self.con_immagini, 'memorie con un contenuto iniziale (immagine), qui non gestito')
        return self._memorie

    def memories_with_images(self):
        """-> (le memorie, ProgramImages: immagini, nomi che si possono riempire, letture anticipate)."""
        return self._memorie, self.immagini

    def load_image(self, nome, percorso, form=None, warn=IMMAGINI.tell):
        """-> lo stesso programma con il file al posto del contenuto della memoria `nome`, e le letture anticipate rifatte. Solo prima del
        ciclo 0: una macchina già creata non cambia."""
        esige(self.con_immagini, f'immagine non caricata: memoria {nome}: il programma non dice che il suo contenuto si può cambiare')
        try:
            return self._come_questo(IMMAGINI.replace_in_document(self.origine[0], nome, percorso, form, warn))
        except IMMAGINI.ImageError as e:
            raise ErroreV4(f'immagine non caricata: {e}') from None

    def _come_questo(self, doc):
        return type(self)(doc, self.origine[1], images=True)

    def _leggi(self, doc, istruzioni):
        self.tab = ISA.leggi_tabella(TABELLA)
        self.doc = doc
        for n in ('isa', 'voli', 'F', 'NX', 'NY', 'R', 'Rn', 'Rnd', 'W', 'P', 'L', 'Cp', 'X', 'Q', 'vcpl'):
            esige(type(doc.get(n)) is int, f'parametro {n} mancante o non intero')
            setattr(self, n, doc[n])
        esige(self.isa == 4, 'isa diverso da 4')
        esige(self.voli in (1, 2), 'voli fuori 1-2')
        esige(self.X >= 1 and self.Q >= 1 and self.L >= 1 and self.vcpl >= 1, 'X, Q, L e vcpl almeno 1')
        esige(self.L <= self.vcpl, 'L più lungo di VCPL (§2.2)')
        potenza = lambda x: x >= 1 and x & x - 1 == 0
        esige(1 <= self.F <= 8 and self.NX >= 1 and self.NY >= 1 and self.NX * self.NY <= 2048 and self.R <= 2048
              and potenza(self.Rn) and self.Rn <= self.R // 2 and 1 <= self.W <= 32768 and 0 <= self.Cp <= 2048,
              'macchina fuori dai limiti (ISA v2 §1, §1)')
        self.rete = self.R - self.Rn
        esige(self.Rnd % 2 == 0 and 0 <= self.Rnd <= self.Rn, 'Rnd dispari o fuori 0-Rn')
        esige(self.rete % 2 == 0 or self.Rnd == 0, 'zona doppia della rete che comincia da un registro dispari (§1)')
        self.hmax = self.NX + self.NY - 2                       # §5.3: durata minima di una pausa
        self.core, voci = {}, doc['core']
        for k in voci:
            fc = (k['fpga'], k['core'])
            esige(0 <= fc[0] < self.F and 0 <= fc[1] < self.NX * self.NY and fc not in self.core, f'core {fc}')
            esige(k['Rd'] % 2 == 0 and 0 <= k['Rd'] <= self.rete, f'core {fc}: Rd dispari o fuori misura')
            init, cas = dict(map(tuple, k['init'])), dict(map(tuple, k.get('cassetta', [])))
            esige(len(init) == len(k['init']) and all(0 <= r < self.R and 0 <= v <= M16 for r, v in init.items())
                  and all(0 <= r < self.Cp and 0 <= v <= M16 for r, v in cas.items()), f'core {fc}: valore iniziale fuori misura')
            esige(len(k['tabella']) == 32 and all(0 <= v <= M16 for v in k['tabella']), f'core {fc}: tabella fuori misura')
            self.core[fc] = {'Rd': k['Rd'], 'init': [tuple(x) for x in k['init']], 'tabella': list(k['tabella']),
                             'cassetta': [tuple(x) for x in k.get('cassetta', [])]}
        # --- mappa dei nomi: posti di architettura (§2.4)
        self.registri, self.uscite, self._memorie, self.ingressi = (doc[x] for x in
                                                                   ('registri', 'uscite', 'memorie', 'ingressi'))
        self.pacchi, self.derivati = doc.get('pacchi', {}), doc.get('derivati', [])
        self.posti_stato, self.posti_uscita = set(), set()      # nomi (f, c, r) dei registri
        for n, x in self.registri.items():
            self._nome_posti(x['padrone'], n, x['w'], self.posti_stato, self.posti_stato)
            for copia in x['copie']:                            # §8: una copia può usare parole del suo padrone
                esige(len(copia) == len(x['padrone']), f'{n}: copia con {len(copia)} parole')
                proprie = [p for p, q in zip(copia, x['padrone']) if tuple(p) != tuple(q)]
                self._nome_posti(proprie, n, 16 * len(proprie), self.posti_stato, self.posti_stato)
        for n, x in self.uscite.items():                        # §8: due uscite possono stare nello stesso posto
            self._nome_posti(x['parole'], n, x['w'], self.posti_uscita, self.posti_stato)
        self._pezzi = {n: dict(x) for n, x in split_memories.flat(self._memorie).items()}       # una memoria divisa: i suoi pezzi, uno per uno
        for n, x in self._pezzi.items():
            y = (x['fpga'], x['core'])
            esige(y in self.core and x['w'] >= 1 and x['profondita'] >= 1 and x['parole_per_voce'] == parole_di(x['w']),
                  f'memoria {n}: forma sbagliata')
            x['fine'] = x['base'] + x['parole_per_voce'] * x['profondita']
            esige(0 <= x['base'] and x['fine'] <= self.W, f'memoria {n} fuori dalla memoria locale')
            for m, z in self._pezzi.items():
                esige(m == n or 'fine' not in z or (z['fpga'], z['core']) != y or x['fine'] <= z['base']
                      or z['fine'] <= x['base'], f'memorie {m} e {n} sovrapposte')
        self._memorie = split_memories.regroup(self._memorie, self._pezzi)
        self.condizioni = doc.get('condizioni', [])             # §8: nome del bit i della parola della fermata
        esige(len(set(self.condizioni)) == len(self.condizioni) <= 16, 'condizioni ripetute o più di 16')
        for n, x in self.pacchi.items():                        # §8: un registro RTL che è un pezzo di un altro
            esige(n not in self.registri and x['w'] >= 1 and 0 <= x['bit'] <= self.registri[x['registro']]['w'] - x['w'],
                  f'{n}: pezzo fuori dal suo registro')
            for m, z in self.pacchi.items():
                esige(m == n or z['registro'] != x['registro'] or z['bit'] + z['w'] <= x['bit'] or x['bit'] + x['w'] <= z['bit'],
                      f'pezzi {m} e {n} sovrapposti')
        self.immagini = IMMAGINI.ProgramImages({**doc, 'isa': 100 * self.con_immagini + self.VERSIONE}, {n: (x['w'], x['profondita']) for n, x in self._memorie.items()},
                                               {n: x['w'] for n, x in self.registri.items()}, deposits=True)
        self._derivati()
        self.costanti = {(f, c, r) for (f, c), k in self.core.items() for r, _v in k['init']
                         if (f, c, r) not in self.posti_stato}
        for q in self.costanti:
            esige(not self.doppio(*q), f'costante {q} in una zona doppia (§2.5)')
        # --- istruzioni
        self.prog, self.scritti = {}, set()                     # posti di stato e di uscita che qualcuno scrive
        self.rete_usata = set()                                 # collegamenti e arrivi, modulo VCPL (§4)
        esige(set(istruzioni) <= set(self.core), 'istruzioni per un core che non c\'è')
        invii, self.letture_cassetta = {}, defaultdict(list)
        for fc, k in self.core.items():
            t, out = 0, []
            parole = istruzioni.get(fc, [])
            esige(len(parole) <= self.P, f'core {fc}: più di P istruzioni')
            for w in parole:
                try:
                    nome, v = ISA.decodifica(self.tab, w)
                except ISA.ErroreISA as e:
                    raise ErroreV4(str(e)) from None
                self._statico(fc, k, t, nome, v, invii)
                if nome != 'NOP':
                    out.append((t, nome, v))
                t += v['n'] if nome == 'NOP' else 1
            esige(t <= self.vcpl, f'core {fc}: programma più lungo di VCPL')
            self.prog[fc] = dict((t, (nome, v)) for t, nome, v in out)
        for q in self.posti_stato | self.posti_uscita:          # §2.4: chi è doppio si riscrive a ogni Vcycle
            esige(q in self.scritti or not self.doppio(*q) and (q in self.posti_stato or q in self.costanti),
                  f'posto {q} che nessuno scrive (§2.4)')
        base = lambda f, c, r: (f, c, r) in self.scritti
        for n, x in self.registri.items():                      # §2.4: chi scrive il padrone scrive ogni copia
            for copia in x['copie']:
                esige(all(base(*p) == base(*q) for p, q in zip(copia, x['padrone'])), f'{n}: copia e padrone non scritti insieme (§2.4)')
        self._lotti(doc['lotti'], invii)

    def _derivati(self):
        """§8: in ordine di dipendenza, cioè un indirizzo non legge un derivato che viene dopo; e coni senza buchi. Con le immagini le operazioni
        sono quelle del FNX-IR e i controlli li ha già fatti `ProgramImages`; senza, sono istruzioni, come le scrive `genera_v4.py`."""
        if self.con_immagini:
            return
        dopo = {x['registro'] for x in self.derivati}
        esige(len(dopo) == len(self.derivati), 'registro derivato ripetuto')
        for x in self.derivati:
            esige(x['registro'] in self.registri and x['memoria'] in self._memorie, 'registro derivato inesistente')

            def giusto(a, quanti):
                if a[0] == 'r':
                    n = self.pacchi[a[1]]['registro'] if a[1] in self.pacchi else a[1]
                    esige(n in self.registri and n not in dopo, f'derivato {x["registro"]}: legge {a[1]}, che non c\'è o viene dopo (§8)')
                else:
                    esige(a[0] == 'k' and type(a[1]) is int or a[0] == 'n' and 0 <= a[1] < quanti, f'derivato: argomento {a}')
            for i, (op, cost, args) in enumerate(x['nodi']):
                alu(op, cost, 0, 0, 0, 0, 0, 0, x.get('tabella'))       # operazione che non c'è: documento malformato
                for a in args:
                    giusto(a, i)
            giusto(x['indirizzo'], len(x['nodi']))
            dopo.remove(x['registro'])

    def _nome_posti(self, posti, n, w, insieme, occupati):
        esige(len(posti) == parole_di(w), f'{n}: {len(posti)} parole per {w} bit')
        for p in posti:
            f, c, r = p
            esige((f, c) in self.core and 0 <= r < self.R, f'{n}: posto {p} inesistente')
            esige(not self.doppio(f, c, r) or r % 2 == 0, f'{n}: posto doppio {p} dispari (§2.4)')
            esige(tuple(p) not in occupati, f'{n}: posto {p} già di un altro nome')
            insieme.add(tuple(p))

    def doppio(self, f, c, r):
        """r sta in una zona doppia (§2.3)?"""
        if r >= self.rete:
            return r < self.rete + self.Rnd
        return r < self.core[(f, c)]['Rd']

    def fisico(self, f, c, r, j):
        """registro fisico del nome r nel periodo j (§2.3)."""
        return r ^ (j & 1) if self.doppio(f, c, r) else r

    def _statico(self, fc, k, t, nome, v, invii):
        dove = f'core {fc} ciclo {t} {nome}'
        for n in ISA.REGISTRI:
            esige(n not in v or v[n] < self.R, f'{dove}: registro fuori misura')
        u = v.get('u', 0)
        esige(self.voli == 2 or u == 0, f'{dove}: u = 1 con voli = 1')
        ultimo = self.voli == 1 or u == 1 or nome == 'LST'      # stadio finale di sicuro (§2.2)
        h = 0
        if nome == 'SEND':
            esige((fc[0], v['core']) in self.core, f'{dove}: core di arrivo inesistente')
            esige(v['rd'] >= self.rete, f'{dove}: SEND fuori dalla parte della rete')
            h = self.salti(fc[1], v['core']) + 1
            for chi, q in self.strada(fc[1], v['core'], t + self.L):
                z = (fc[0], chi, q % self.vcpl)
                esige(z not in self.rete_usata, f'{dove}: scontro sulla rete modulo VCPL, {chi} (§4)')
                self.rete_usata.add(z)
            arr = (fc[0], v['core'], v['rd'])
        elif nome not in SENZA_RD:
            esige(v['rd'] < self.rete, f'{dove}: la pipeline scrive nella parte della rete')
            arr = fc + (v['rd'],)
        else:
            arr = None
        if ultimo:
            esige(t + self.L + h <= self.vcpl, f'{dove}: effetto dell\'ultimo stadio dopo la fine del periodo (§2.2)')
        esige(t + self.L + h <= self.voli * self.vcpl, f'{dove}: effetto dopo la fine del suo Vcycle (§2.2)')
        if arr:                                                 # §2.5: effetti che non si possono buttare
            esige(arr not in self.costanti, f'{dove}: scrive la costante {arr}')
            base = arr[:2] + (arr[2] & ~1,) if self.doppio(*arr) else arr
            if base in self.posti_stato or base in self.posti_uscita:
                esige(base not in self.scritti or base not in self.posti_stato, f'{dove}: scrive {base} due volte nello stesso Vcycle (§2.4)')
                self.scritti.add(base)
                if self.voli == 2 and self.doppio(*arr):
                    # nome con la copia del Vcycle dell'istruzione: S(k+1) per lo stato, O(k) per le uscite
                    fase = (1 - u) if base in self.posti_stato else u
                    esige(arr[2] & 1 == fase, f'{dove}: scrive la copia sbagliata di {base} (§2.4)')
                elif self.voli == 1 and self.doppio(*arr):
                    esige(arr[2] & 1 == (base in self.posti_stato), f'{dove}: scrive la copia sbagliata di {base}')
                else:
                    esige(ultimo, f'{dove}: scrive il posto singolo {base} fuori dall\'ultimo stadio (§2.5)')
        if nome == 'XSEND':
            esige((fc[0], v['slot']) not in invii, f'{dove}: casella scritta due volte')
            invii[(fc[0], v['slot'])] = t + u * self.vcpl
        if nome == 'XRCV':
            esige(v['posto'] < self.Cp, f'{dove}: posto della cassetta fuori misura')
            self.letture_cassetta[fc + (v['posto'],)].append(t)

    def salti(self, a, b):
        return (b % self.NX - a % self.NX) % self.NX + (b // self.NX - a // self.NX) % self.NY

    def strada(self, a, b, q):
        """[(collegamento o arrivo, ciclo)] di un messaggio che entra in rete al ciclo q: prima x, poi y (ISA v2 §4)."""
        x, y, out = a % self.NX, a // self.NX, []
        while x != b % self.NX:
            out.append((('x', y * self.NX + x), q))
            x, q = (x + 1) % self.NX, q + 1
        while y != b // self.NX:
            out.append((('y', y * self.NX + x), q))
            y, q = (y + 1) % self.NY, q + 1
        return out + [(('arrivo', b), q)]

    def _lotti(self, lotti, invii):
        """§5.1 e §5.2: tabella dei lotti; ogni lotto ha un numero, l'indice nella lista."""
        self.lotti, posti, usate, portate = lotti, set(), set(), defaultdict(int)
        self.lotti_di = defaultdict(list)                       # (f, casella) -> [lotto]
        self.cassette = defaultdict(list)                       # registro -> [(parola, f, core, posto)] nelle altre FPGA
        for i, x in enumerate(lotti):
            tipo, fine = x['tipo'], -1
            esige(tipo in ('stato', 'ingresso', 'uscita', 'fermata') and x['voci'], f'lotto {i} malformato')
            esige((x['da'] == 'host') == (tipo == 'ingresso') and x['a'] in {'uscita': ['host'], 'fermata': ['host', *range(self.F)]}.get(tipo, range(self.F))
                  and all(y == 'host' or 0 <= y < self.F for y in (x['da'], x['a'])),
                  f'lotto {i}: capi sbagliati per il tipo {tipo}')
            for z in x['voci']:
                esige(('posti' in z) == (tipo in ('stato', 'ingresso')), f'lotto {i}: i posti li hanno solo stato e ingressi')
                if tipo != 'ingresso':
                    cas = (x['da'], z['casella'])
                    esige(cas in invii, f'lotto {i}: casella {cas} mai scritta')
                    fine = max(fine, invii[cas] + self.L)
                    usate.add(cas)
                    esige(i not in self.lotti_di[cas], f'lotto {i}: casella ripetuta')
                    self.lotti_di[cas].append(i)
                for c, posto in z.get('posti', []):
                    y = (x['a'], c, posto)
                    esige((x['a'], c) in self.core and 0 <= posto < self.Cp and y not in posti, f'lotto {i}: posto {y}')
                    posti.add(y)
                    for t in self.letture_cassetta.get(y, ()):
                        esige(x['scadenza'] <= t, f'lotto {i}: scadenza dopo l\'XRCV del ciclo {t} (§5.2)')
            x['fine_invio'] = fine
            if tipo in ('stato', 'ingresso'):
                esige(type(x['scadenza']) is int and 0 <= x['scadenza'] < self.vcpl, f'lotto {i}: scadenza fuori dal periodo')
            if tipo == 'stato':
                esige(x['da'] != x['a'], f'lotto {i}: stessa FPGA')
                esige(fine + self.X <= self.vcpl + x['scadenza'], f'lotto {i}: scadenza prima dell\'arrivo (§5.4)')
            if tipo != 'fermata':
                for z in x['voci']:                             # che cosa porta la voce: [nome, parola]
                    (n, q), nomi = z[tipo], {'stato': self.registri, 'ingresso': self.ingressi, 'uscita': self.uscite}[tipo]
                    esige(n in nomi and 0 <= q < parole_di(nomi[n]['w']), f'lotto {i}: {tipo} {n} parola {q} inesistente')
                    portate[(tipo, n, q)] += 1
                    if tipo == 'stato':
                        self.cassette[n] += [(q, x['a'], c, posto) for c, posto in z['posti']]
            if tipo == 'fermata':
                esige(len(x['voci']) == 1, f'lotto {i}: la fermata ha una parola sola')
                esige(fine + self.X <= self.voli * self.vcpl, f'lotto {i}: la fermata arriva dopo la fine del Vcycle')
        esige(set(invii) == usate, 'casella scritta ma in nessun lotto')
        esige(set(self.letture_cassetta) <= posti, 'XRCV di un posto che nessun lotto riempie')
        f = [x['a'] for x in lotti if x['tipo'] == 'fermata']
        esige(not f or len(f) == self.F + 1 and set(f) == {*range(self.F), 'host'}, 'la fermata va a ogni FPGA e all\'host, una volta')
        self.ferma = bool(f)
        for n, x in self.uscite.items():                        # §8: un'uscita va all'host tutta, una volta, o per niente
            esige({portate[('uscita', n, q)] for q in range(parole_di(x['w']))} in ({0}, {1}), f'uscita {n}: parole mancanti o doppie nei lotti')
        self.senza_voci = [(n, q) for n, x in self.ingressi.items() for q in range(parole_di(x['w']))
                           if not portate[('ingresso', n, q)]]  # §8: il caricatore le dice all'host
        esige(len({(x['da'], x['voci'][0]['casella']) for x in lotti if x['tipo'] == 'fermata'}) <= 1,
              'la fermata nasce in una casella sola (§5.1)')
        usc = [x['fine_invio'] for x in lotti if x['tipo'] == 'uscita']
        ing = [x['scadenza'] for x in lotti if x['tipo'] == 'ingresso']
        # §5.5: un host che calcola gli ingressi di k+1 dalle uscite di k non blocca la macchina
        self.reattivo = not usc or not ing or max(usc) <= self.vcpl + min(ing)


class Fpga:
    def __init__(self, m, f):
        self.m, self.f, p = m, f, m.p
        self.nuclei = [c for (g, c) in p.core if g == f]
        self.V = {c: [0] * p.R for c in self.nuclei}
        self.C = {c: [0] * p.R for c in self.nuclei}
        self.M = {c: [0] * p.W for c in self.nuclei}
        self.K = {c: [[0, 0] for _ in range(p.Cp)] for c in self.nuclei}        # cassetta: due copie per posto
        for c in self.nuclei:
            for r, v in p.core[(f, c)]['init']:
                self.V[c][r] = v
            for posto, v in p.core[(f, c)]['cassetta']:
                self.K[c][posto][0] = v
        memorie, immagini = p.memories_with_images()
        for n, x in immagini.images.items():                    # §8: il contenuto iniziale; le altre memorie partono da 0
            d = memorie[n]
            for i, v in x.words.items():
                for q in range(d['parole_per_voce']):
                    pezzo, b = split_memories.place(d, i, q)
                    if pezzo['fpga'] == f:
                        self.M[pezzo['core']][b] = v >> 16 * q & M16
        self.j = 0                                              # Vcycle nello stadio 0 (o il prossimo, da fermo)
        self.stato, self.pausa, self.pause, self.t = FERMO, 0, 0, 0
        self.corsa_n, self.avvio = 0, None                      # corsa in cui è; ciclo vero in cui parte la prossima
        self.effetti = defaultdict(list)                        # ciclo vero -> effetti visibili da quel ciclo
        self.arrivi_lotti = [i for i, x in enumerate(p.lotti) if x['a'] == f]
        self.attese = defaultdict(list)                         # ciclo -> lotti da aspettare prima di emettere
        for i in self.arrivi_lotti:
            if p.lotti[i]['tipo'] != 'fermata':
                self.attese[p.lotti[i]['scadenza']].append(i)
        self.fermata = [i for i in self.arrivi_lotti if p.lotti[i]['tipo'] == 'fermata']
        # parole della mappa dei nomi che stanno qui: (tipo, nome, parola, core, registro)
        self.posti_nomi = [('uscita', n, q, c, r) for n, x in p.uscite.items() for q, (g, c, r) in enumerate(x['parole']) if g == f]
        self.posti_nomi += [('stato', n, q, c, r) for n, x in p.registri.items() for posti in [x['padrone'], *x['copie']]
                            for q, (g, c, r) in enumerate(posti) if g == f]
        self.primo_xsend = {}                                   # lotto -> cicli del periodo dei suoi XSEND
        for i, x in enumerate(p.lotti):
            if x['da'] == f:
                cas = {z['casella'] for z in x['voci']}
                self.primo_xsend[i] = {t for c in self.nuclei for t, (n, v) in p.prog[(f, c)].items()
                                       if n == 'XSEND' and v['slot'] in cas}

    def avvia(self):
        self.t, self.stato, self.pausa, self.avvio = 0, CORSA, 0, None
        self.corsa_n = self.m.corsa_n
        self.raccolta = [{}, {}]                                # per k mod 2: lotto -> [k, {casella: valore}] (§5.1)
        self.scritto = {}                                       # (c, fisico) -> (ciclo, Vcycle di chi scrive, e di chi prima)
        self.mscritto, self.mletto = {}, {}                     # (c, indirizzo) -> ultimo Vcycle che l'ha scritto, letto
        self.j0 = self.j
        self.volo, self.mvolo = {}, {}                          # (c, fisico) -> (emesso, si vede da), cicli logici
        self.colleg = {}                                        # tempo vero: (collegamento o arrivo, ciclo) -> chi
        self.fermate = [None, None]                             # per k mod 2: parola della fermata non ancora usata
        self.fatto = {i: (self.j0 - 1) for i in self.arrivi_lotti}   # ultimo Vcycle consegnato di ogni lotto
        for i in self.arrivi_lotti:
            if self.m.p.lotti[i]['tipo'] == 'ingresso' and self.m.fermi:
                self.fatto[i] = float('inf')

    # ---- consegne (§5.1, §5.2)
    def puo_accettare(self, i, k):
        """la copia che il lotto riempie non serve più a nessuno? (§5.2, apertura)"""
        tipo = self.m.p.lotti[i]['tipo']
        if tipo == 'stato':
            return self.j >= k
        if tipo == 'ingresso':
            return self.j >= k - 1
        return self.j >= k + self.m.p.voli - 2

    def di_prima(self, c, r):
        """Vcycle di chi ha scritto il registro fisico prima di questa corsa: conta solo S(j0) (§2.4)."""
        p, f = self.m.p, self.f
        doppio = p.doppio(f, c, r)
        vale = (f, c, r & ~1 if doppio else r) in p.posti_stato and not (doppio and (r ^ self.j0) & 1)
        return {self.j0 - 1} if vale else set()

    def consegna(self, i, k, valori):
        x = self.m.p.lotti[i]
        esige(k == self.fatto[i] + 1, f'lotto {i}: numero {k} fuori ordine')
        if x['tipo'] == 'fermata':
            esige(self.fermate[k & 1] is None, f'lotto {i}: fermata {k} sopra una non ancora usata')
            self.fermate[k & 1] = valori[0]
        else:
            serve = k + 1 if x['tipo'] == 'stato' else k        # Vcycle che legge questi valori
            for z, val in zip(x['voci'], valori):
                if x['tipo'] == 'stato':
                    self.m.vale('stato', *z['stato'], k, val)
                for c, posto in z['posti']:
                    self.K[c][posto][serve & 1] = val
        self.fatto[i] = k

    def _manca(self, i):
        """il lotto che serve al periodo j non c'è ancora?"""
        serve = self.j - 1 if self.m.p.lotti[i]['tipo'] == 'stato' else self.j
        return self.fatto[i] < serve

    # ---- un ciclo vero
    def passo(self, n):
        for e in self.effetti.pop(n, ()):
            self._applica(e)
        if self.stato == SCOLO:
            self._scolo()
        if self.stato != CORSA:
            return
        if self.pausa:
            self.pausa -= 1
            return
        p = self.m.p
        if self.t == p.vcpl:                                    # fine del periodo (§2.6)
            fatto = self.j - (p.voli - 1)                       # Vcycle che si chiude adesso
            if fatto >= self.j0:
                if self.fermata and self.fatto[self.fermata[0]] < fatto:
                    return self._pausa()
                self._chiudi(fatto)
                ferma = self.fermata and self.fermate[fatto & 1] & self.m.maschera
                self.fermate[fatto & 1] = None
                if ferma or fatto - self.j0 + 1 == self.m.N:
                    if p.voli == 1:
                        self.j += 1
                    self.stato = SCOLO
                    return
            self.j += 1
            self.t = 0
        if any(self._manca(i) for i in self.attese.get(self.t, ())) or self._pieno():
            return self._pausa()
        if self.m.pause_a_caso and self.m.rnd.random() < self.m.pause_a_caso:
            return self._pausa()
        self._emetti(n)
        self.t += 1

    def _chiudi(self, k):
        """§2.4 e §5.1: quando il Vcycle k si chiude, O(k) e S(k + 1) sono nei registri: i lotti e le copie portano lo stesso."""
        for tipo, nome, q, c, r in self.posti_nomi:
            v = self.V[c][self.m._posto(self.f, c, r, k + (tipo == 'stato'))]
            w = (self.m.p.uscite if tipo == 'uscita' else self.m.p.registri)[nome]['w']
            esige(v >> max(0, w - 16 * q) == 0, f'{nome}: {tipo} del Vcycle {k}, bit accesi sopra la larghezza {w} (ISA v2 §6)')
            self.m.vale(tipo, nome, q, k, v)

    def _pausa(self):
        self.pausa = max(self.m.p.hmax, 1) - 1                  # questo ciclo vero è già il primo della pausa
        self.pause += 1

    def _pieno(self):
        """il trasporto ha già Q lotti non accettati di un lotto che sta per partire (§5.4)?"""
        return any(self.t in cicli and self.m.in_viaggio(i) >= self.m.p.Q for i, cicli in self.primo_xsend.items())

    def _scolo(self):
        p = self.m.p
        if self.effetti:
            return
        if p.voli == 1 and any(self.fatto[i] < self.j - 1 for i in self.arrivi_lotti if p.lotti[i]['tipo'] == 'stato'):
            return
        self.stato = FERMO

    def _applica(self, e):
        tipo, c, chi, val = e
        if tipo == 'r':
            self.V[c][chi], self.C[c][chi] = val
        elif tipo == 'm':
            self.M[c][chi] = val
        else:
            self._raccogli(chi, *val)

    def _raccogli(self, casella, k, val):
        """§5.1: un lotto parte quando ha tutte le parole del suo Vcycle; al più due raccolte aperte, scelte da k mod 2."""
        for i in self.m.p.lotti_di[(self.f, casella)]:
            voci = self.m.p.lotti[i]['voci']
            di, x = self.raccolta[k & 1].setdefault(i, (k, {}))
            esige(di == k and casella not in x, f'casella {casella} scritta due volte nel Vcycle {k}')
            x[casella] = val
            if len(x) == len(voci):
                del self.raccolta[k & 1][i]
                self.m.spedisci(i, k, [x[z['casella']] for z in voci])

    def _emetti(self, n):
        p = self.m.p
        T = self.j * p.vcpl + self.t                            # tempo logico
        for c in self.nuclei:
            ist = p.prog[(self.f, c)].get(self.t)
            if ist is None:
                continue
            nome, v = ist
            u = v.get('u', 0)
            ultimo = u or (nome == 'LST' and p.voli == 2)
            if ultimo and self.j == self.j0:                    # §2.6: primo periodo della corsa
                continue
            self._esegui(n, T, c, nome, v, self.j - (1 if ultimo else 0))

    def _esegui(self, n, T, c, nome, v, k):
        p, f, L, j = self.m.p, self.f, self.m.p.L, self.j
        dove = f'FPGA {f} core {c} Vcycle {k} periodo {j} ciclo {self.t} {nome} {v}'
        quali = {j, j - 1} if nome == 'LUT' and p.voli == 2 else {k}

        def leggi(campo):
            if campo not in v:
                return 0, 0
            r = p.fisico(f, c, v[campo], j)
            da, a = self.volo.get((c, r), (-1, -1))             # al ciclo di emissione si legge ancora il vecchio
            esige(not da < T < a, f'{dove}: legge r{r} con una scrittura in volo')
            # §2.5: un temporaneo, e il riporto di un posto di architettura, valgono solo nel Vcycle che li ha scritti
            base = (f, c, r & ~1 if p.doppio(f, c, r) else r)
            fisso = base in p.costanti or base in p.posti_stato and base not in p.scritti
            if not fisso and not (nome == 'LUT' and p.voli == 2 and j == self.j0):      # potrebbe essere dell'ultimo stadio
                quando, ora, prima = self.scritto.get((c, r)) or (-1, self.di_prima(c, r), set())
                chi = prima if quando == T else ora
                if campo == RIPORTO.get(nome) or base not in p.posti_stato:
                    esige(quali & chi, f'{dove}: legge r{r}, non scritto in questo Vcycle')
                else:                                           # §2.4: S(k), scritto da k - 1, o S(k + 1), scritto da k
                    esige((quali | {q - 1 for q in quali}) & chi, f'{dove}: legge lo stato r{r} di un altro Vcycle')
            return self.V[c][r], self.C[c][r]

        def scrivi(core, r, val, dopo):
            r = p.fisico(f, core, r, j)
            esige(self.volo.get((core, r), (-1, -1))[1] <= T, f'{dove}: due effetti in volo su r{r} del core {core}')
            self.volo[(core, r)] = (T, T + dopo)
            self.scritto[(core, r)] = (T, quali, (self.scritto.get((core, r)) or (0, self.di_prima(core, r)))[1])
            self.effetti[n + dopo].append(('r', core, r, val))
        (a, ca), (b, _), (cv, cc), (d, _) = (leggi(x) for x in 'abcd')
        if nome == 'LLD':
            ind = v['base'] + a
            esige(ind < p.W, f'{dove}: indirizzo {ind} fuori dalla memoria')
            esige(self.mvolo.get((c, ind), -1) <= T, f'{dove}: LLD con una LST in volo')
            esige(self.mscritto.get((c, ind), k - 1) < k, f'{dove}: legge la memoria già scritta dal suo Vcycle')
            self.mletto[(c, ind)] = max(k, self.mletto.get((c, ind), k))
            scrivi(c, v['rd'], (self.M[c][ind], 0), L)
        elif nome == 'LST':
            ind = v['base'] + a
            esige(ind < p.W, f'{dove}: indirizzo {ind} fuori dalla memoria')
            self.mvolo[(c, ind)] = T + L
            if cv & 1:
                esige(any((x['fpga'], x['core']) == (f, c) and x['base'] <= ind < x['fine'] for x in p._pezzi.values()),
                      f'{dove}: scrive la parola {ind}, che non è di nessuna memoria (§2.5)')
                esige(self.mletto.get((c, ind), k) <= k, f'{dove}: un Vcycle dopo ha già letto questa parola (§2.4)')
                self.mscritto[(c, ind)] = k
                self.effetti[n + L].append(('m', c, ind, b))
        elif nome == 'XSEND':
            self.effetti[n + L].append(('x', c, v['slot'], (k, a)))
        elif nome == 'XRCV':
            for i in self.arrivi_lotti:
                if any([c, v['posto']] == list(q) for z in p.lotti[i]['voci'] for q in z.get('posti', [])):
                    esige(not self._manca(i), f'{dove}: posto letto prima della consegna')
            scrivi(c, v['rd'], (self.K[c][v['posto']][j & 1], 0), L)
        elif nome == 'SEND':
            for chi, q in p.strada(c, v['core'], n + L):
                esige(self.colleg.setdefault((chi, q), dove) is dove, f'{dove}: scontro sulla rete nel tempo vero, {chi}')
            scrivi(v['core'], v['rd'], (a, 0), q + 1 - n)
        else:
            scrivi(c, v['rd'], alu(nome, v, a, b, cv, d, cc, ca, p.core[(f, c)]['tabella']), L)


class Macchina:
    """F FPGA, il trasporto e l'host. `corsa` fa N Vcycle (§2.6) e torna quando tutte le FPGA sono ferme e l'host ha tutte
    le uscite. `code`: 'lotto' (una coda per ogni lotto), 'coppia' (per mittente e destinatario) o 'mittente' (il minimo, §5.1).
    `sfalsa`: ogni FPGA parte con un ritardo a caso fra 0 e `sfalsa` cicli."""

    def __init__(self, prog, seme=0, ritardo=(1, 1), pause_a_caso=0.0, code='lotto', sfalsa=0, corsa_n=0):
        self.p, self.rnd, self.ritardo, self.pause_a_caso = prog, random.Random(seme), ritardo, pause_a_caso
        self.code, self.sfalsa = code, sfalsa
        self.fpga = [Fpga(self, f) for f in range(prog.F)]
        self.n, self.corsa_n, self.in_corsa = 0, corsa_n, False
        self.pronti = not any(x['tipo'] == 'ingresso' for x in prog.lotti)      # ingressi fermi già scritti (§5.5)
        self.senza_ingressi = self.pronti
        self._numero_di_corsa()
        self.viaggio = defaultdict(list)                        # coda -> [(arrivo, lotto, corsa, k, valori)]
        self.transito = defaultdict(int)                        # lotto -> copie partite di cui non è tornato il credito
        self.ritorni = []                                       # [(ciclo vero, lotto)]: crediti che tornano a chi manda
        for nome in prog.registri:                              # §8: padrone, copie e cassette partono dallo stesso valore
            self.leggi_registro(nome)

    @property
    def j(self):
        esige(not self.in_corsa, 'comando a motore non fermo (§6.1)')
        esige(len({x.j for x in self.fpga}) == 1, 'FPGA non ferme insieme')
        return self.fpga[0].j

    def _numero_di_corsa(self):
        """§5.6: caricamento e ripristino scrivono in ogni FPGA il numero dell'ultima corsa dell'host."""
        for g in self.fpga:
            g.corsa_n = self.corsa_n

    # ---- trasporto (§5.1)
    def coda_di(self, i):
        x = self.p.lotti[i]
        return {'lotto': i, 'coppia': (x['da'], x['a']), 'mittente': x['da']}[self.code]

    def spedisci(self, i, k, valori):
        coda = self.viaggio[self.coda_di(i)]
        quando = self.n + self.rnd.randint(*self.ritardo)
        coda.append((max(quando, coda[-1][0] if coda else 0), i, *self._numeri(k), valori))
        self.transito[i] += 1
        esige(sum(x[1] == i for x in coda) <= self.p.Q, f'lotto {i}: più di Q in viaggio (§5.4)')

    def _numeri(self, k):
        """i numeri che un lotto porta con sé (§5.1): corsa e Vcycle, solo i bit bassi."""
        return self.corsa_n & (1 << BIT_CORSA) - 1, k & (1 << BIT_K) - 1

    def in_viaggio(self, i):
        """§5.4: quello che chi manda sa del trasporto; conta anche i lotti delle corse prima."""
        return self.transito[i]

    def host_legge(self, _i):
        """§5.5: l'host svuota sempre uscite e parole della fermata, qualunque altra cosa stia aspettando."""
        return True

    def vale(self, tipo, nome, q, k, v):
        """la parola q nel Vcycle k ha un valore solo: il primo che lo dice fa testo, gli altri devono dire lo stesso."""
        esige(self.detti.setdefault((tipo, nome, q, k), v) == v,
              f'{nome}: {tipo} del Vcycle {k}, un lotto o una copia non vale come il registro (§2.4, §5.1)')

    def _trasporta(self):
        for x in [x for x in self.ritorni if x[0] <= self.n]:
            self.ritorni.remove(x)
            self.transito[x[1]] -= 1
        for coda in self.viaggio.values():
            while coda and coda[0][0] <= self.n:
                _q, i, corsa, k, valori = coda[0]
                x = self.p.lotti[i]
                if x['a'] == 'host':
                    if not self.host_legge(i):
                        break
                    valido = vicino(corsa, self.corsa_n, BIT_CORSA) == self.corsa_n    # §5.6: gli altri sono del Vcycle buttato
                    if valido:
                        k = self.k_host = vicino(k, self.k_host, BIT_K)
                    if valido and x['tipo'] == 'fermata':
                        self.parole[k] = valori[0]
                    elif valido:
                        for z, v in zip(x['voci'], valori):
                            nome, q = z['uscita']
                            esige(v >> max(0, self.p.uscite[nome]['w'] - 16 * q) == 0, f'{nome}: bit accesi sopra la larghezza')
                            self.vale('uscita', nome, q, k, v)
                            self.uscite.setdefault(k, {})[(nome, q)] = v
                        self.mancano_uscite[k] = self.mancano_uscite.get(k, self.n_uscite) - 1
                else:
                    g = self.fpga[x['a']]
                    corsa, k = vicino(corsa, g.corsa_n, BIT_CORSA), vicino(k, g.j, BIT_K)
                    if corsa > g.corsa_n:                       # §5.6: la corsa nuova, prima che questa FPGA parta
                        break
                    if corsa == g.corsa_n and g.stato != FERMO:
                        if not g.puo_accettare(i, k):
                            break
                        g.consegna(i, k, valori)                # gli altri si buttano: corsa vecchia, o FPGA ferma (§5.2)
                coda.pop(0)
                self.ritorni.append((self.n + self.rnd.randint(*self.ritardo), i))

    # ---- corsa (§2.6)
    def corsa(self, N, ingressi=None, maschera=0, reattivo=None):
        """ingressi: funzione Vcycle -> {nome: valore} (a flusso) oppure None (restano fermi). reattivo: funzione
        (Vcycle, uscite del Vcycle prima) -> ingressi. In `parola` resta la fermata dell'ultimo Vcycle (§2.6). Torna {Vcycle: {(uscita, parola): valore}} dei Vcycle fatti."""
        p, j0 = self.p, self.j
        esige(1 <= N < 1 << BIT_K, 'corsa di 0 Vcycle, o N più largo di 32 bit')
        esige(0 <= maschera <= M16, 'maschera più larga di 16 bit')
        esige(not maschera or p.ferma, 'maschera in un programma senza fermata (§2.6)')
        esige(reattivo is None or p.reattivo or N == 1, 'host reattivo con un programma che non lo regge (§5.5)')
        self.N, self.maschera, self.fermi = N, maschera, ingressi is None and reattivo is None
        esige(not self.fermi or self.pronti, 'ingressi fermi da scrivere prima della corsa (§5.5)')
        self.pronti = self.fermi or self.senza_ingressi         # una corsa a flusso li copre
        self.corsa_n += 1
        self.in_corsa = True
        self.uscite, self.mancano_uscite, self.k_host, self.j0 = {}, {}, j0, j0
        self.detti = {}                                         # (tipo, nome, parola, Vcycle) -> valore
        self.parole = {}                                        # Vcycle -> parola della fermata arrivata all'host
        self.n_uscite = sum(x['tipo'] == 'uscita' for x in p.lotti)
        arrivi = [i for i, x in enumerate(p.lotti) if x['tipo'] == 'ingresso']
        for g in self.fpga:
            g.avvio = self.n + self.rnd.randint(0, self.sfalsa)
        self.prossimo, self.ultimo = j0, j0 + N + p.voli - 2    # gruppi da mandare: con V = 2 uno in più (§5.5)
        fermo_da, prima, troppo = 0, None, 50 * (self.ritardo[1] + p.L + p.hmax + p.vcpl + self.sfalsa + 10)
        while any(g.stato != FERMO or g.avvio is not None for g in self.fpga):
            while not self.fermi and self.prossimo <= self.ultimo and all(self.in_viaggio(i) < p.Q for i in arrivi):
                k = self.prossimo
                if k == j0 + N:                                 # gruppo in più: qualunque valore (§5.5)
                    val = {q: self.rnd.getrandbits(x['w']) for q, x in p.ingressi.items()}
                elif reattivo and k > j0:
                    if self.mancano_uscite.get(k - 1, self.n_uscite) or not self.uscite_buone(k - 1):
                        break
                    val = reattivo(k, self.uscite.get(k - 1, {}))
                else:
                    val = (reattivo(k, None) if reattivo else ingressi(k))
                for i in arrivi:
                    self.spedisci(i, k, [self._parola_ingresso(val, *z['ingresso']) for z in p.lotti[i]['voci']])
                self.prossimo += 1
            self._trasporta()
            for g in self.fpga:
                if g.avvio is not None and self.n >= g.avvio:
                    g.avvia()
                g.passo(self.n)
            self.n += 1
            ora = tuple((g.stato, g.j, g.t) for g in self.fpga)
            fermo_da = fermo_da + 1 if ora == prima else 0
            prima = ora
            esige(fermo_da < troppo, f'macchina bloccata: {ora}')
        self.in_corsa = False
        fine, fermo_da = self.j, 0
        while (any(self.mancano_uscite.get(k, self.n_uscite) for k in range(j0, fine))     # §5.6: l'host le aspetta tutte
               or p.ferma and fine - 1 not in self.parole):
            self._trasporta()
            self.n += 1
            fermo_da += 1
            esige(fermo_da < troppo, 'macchina bloccata: ferma con uscite che non arrivano')
        self.parola = self.parole.get(fine - 1)
        return {k: v for k, v in self.uscite.items() if k < fine}          # §5.5: le altre sono del Vcycle buttato

    def uscite_buone(self, k):
        """§5.5: con due Vcycle in volo O(k) vale solo se k - 1 non ha fermato il motore; se no k si butta."""
        if self.p.voli == 1 or not self.maschera or k == self.j0:
            return True
        return k - 1 in self.parole and not self.parole[k - 1] & self.maschera

    def passa(self, cicli):
        """passa tempo vero a motore fermo: i lotti ancora in viaggio bussano (§5.2)."""
        self.j                                                  # a motore non fermo è un errore
        for _ in range(cicli):
            self._trasporta()
            self.n += 1

    def _parola_ingresso(self, val, nome, q):
        esige(0 <= val[nome] < 1 << self.p.ingressi[nome]['w'], f'{nome}: ingresso più largo di {self.p.ingressi[nome]["w"]} bit')
        return val[nome] >> 16 * q & M16

    # ---- porta dell'host a motore fermo (§6)
    def _posto(self, f, c, r, fase):
        return r | (fase & 1) if self.p.doppio(f, c, r) else r

    def leggi_registro(self, nome):
        if nome in self.p.pacchi:                               # §6.3: un pezzo di un registro impacchettato
            x = self.p.pacchi[nome]
            return self.leggi_registro(x['registro']) >> x['bit'] & (1 << x['w']) - 1
        x, j = self.p.registri[nome], self.j
        v = self._valore(nome, x['padrone'], x['w'], j)
        for copia in x['copie']:                                # ISA v2 §6: le copie valgono come il padrone
            esige(self._valore(nome, copia, x['w'], j) == v, f'{nome}: una copia non vale come il padrone')
        for i, f, c, posto in self.p.cassette[nome]:
            esige(self.fpga[f].K[c][posto][j & 1] == v >> 16 * i & M16, f'{nome}: una cassetta non vale come il padrone')
        return v

    def leggi_uscita(self, nome):
        x = self.p.uscite[nome]
        return self._valore(nome, x['parole'], x['w'], self.j - 1)

    def _valore(self, nome, posti, w, fase):
        v = sum(self.fpga[f].V[c][self._posto(f, c, r, fase)] << 16 * i for i, (f, c, r) in enumerate(posti))
        esige(v >> w == 0, f'{nome}: bit accesi sopra la larghezza {w} (ISA v2 §6)')
        return v

    def _scrivi(self, nome, val):
        """§6.3: padrone, copie e cassette, tutti nella copia di j."""
        if nome in self.p.pacchi:
            x = self.p.pacchi[nome]
            esige(0 <= val < 1 << x['w'], f'{nome}: deposito più largo di {x["w"]} bit')
            resto = self.leggi_registro(x['registro']) & ~((1 << x['w']) - 1 << x['bit'])
            return self._scrivi(x['registro'], resto | val << x['bit'])
        x, j = self.p.registri[nome], self.j
        esige(0 <= val < 1 << x['w'], f'{nome}: deposito più largo di {x["w"]} bit')
        for posti in [x['padrone']] + x['copie']:
            self._scrivi_posti(posti, val, j)
        for i, f, c, posto in self.p.cassette[nome]:
            self.fpga[f].K[c][posto][j & 1] = val >> 16 * i & M16

    def _scrivi_posti(self, posti, val, fase):
        for i, (f, c, r) in enumerate(posti):
            q = self._posto(f, c, r, fase)
            self.fpga[f].V[c][q], self.fpga[f].C[c][q] = val >> 16 * i & M16, 0

    def deposita(self, registri=(), memorie=()):
        """§6.3: registri {nome: valore} e memorie {(nome, voce): valore}; poi ricalcola i registri derivati. Una memoria si riscrive solo se il
        programma lo dice (`loadable`, §8): se no potrebbe esserci un registro calcolato dal suo contenuto che qui nessuno rifà."""
        self.j                                                  # a motore non fermo è un errore
        memorie_, immagini = self.p.memories_with_images()
        for n, _i in dict(memorie):
            esige(n in memorie_, f'deposito: memoria {n} inesistente')
            esige(n in immagini.loadable, f'deposito: memoria {n}: il programma non dice che il suo contenuto si può cambiare')
        for n, v in dict(registri).items():
            self._scrivi(n, v)
        for (n, i), v in dict(memorie).items():
            x = memorie_[n]
            self.leggi_memoria(n)                               # a motore non fermo è un errore
            esige(0 <= i < x['profondita'] and 0 <= v < 1 << x['w'], f'{n}[{i}]: deposito fuori misura')
            self._scrivi_voci(x, i, [v])
        for d in self.p.derivati:                               # nell'ordine del file: una catena torna
            x = memorie_[d['memoria']]
            ind = self._valuta(d)
            self._scrivi(d['registro'], self.leggi_memoria(d['memoria'])[ind] if ind < x['profondita'] else 0)

    def _valuta(self, d):
        """l'indirizzo di un registro derivato, calcolato dall'host sullo stato letto per nome."""
        if self.p.con_immagini:                                 # operazioni del FNX-IR
            nomi = {a[1] for _op, _w, args, _n in d['nodi'] for a in args if a[0] == 'r'} | ({d['indirizzo'][1]} if d['indirizzo'][0] == 'r' else set())
            letti = []
            DERIVATI.values([d], {n: self.leggi_registro(n) for n in nomi}, {n: (self.p.pacchi.get(n) or self.p.registri[n])['w'] for n in nomi},
                            lambda _m, a: letti.append(a) or 0)
            return letti[0]
        V = []
        val = lambda a: V[a[1]] if a[0] == 'n' else (self.leggi_registro(a[1]) if a[0] == 'r' else a[1], 0)
        for op, cost, args in d['nodi']:
            a = [val(x) for x in args] + [(0, 0)] * 4
            V.append(alu(op, cost, a[0][0], a[1][0], a[2][0], a[3][0], a[2][1], a[0][1], d.get('tabella')))
        return val(d['indirizzo'])[0]

    def scrivi_ingressi_fermi(self, valori):
        """§5.5: per una corsa a ingressi fermi l'host scrive tutte e due le copie."""
        self.j                                                  # a motore non fermo è un errore
        self.pronti = True
        for x in self.p.lotti:
            if x['tipo'] == 'ingresso':
                for z in x['voci']:
                    for c, posto in z['posti']:
                        w = self._parola_ingresso(valori, *z['ingresso'])
                        self.fpga[x['a']].K[c][posto][:] = [w, w]

    def leggi_memoria(self, nome):
        self.j                                                  # a motore non fermo è un errore
        x = self.p.memories_with_images()[0][nome]
        if 'pezzi' in x:
            v = split_memories.whole(x, lambda y, a, quante: self.fpga[y['fpga']].M[y['core']][a:a + quante])
        else:
            m, n = self.fpga[x['fpga']].M[x['core']], x['parole_per_voce']
            v = [sum(m[b + i] << 16 * i for i in range(n)) for b in range(x['base'], x['fine'], n)]
        esige(all(y >> x['w'] == 0 for y in v), f'{nome}: bit accesi sopra la larghezza {x["w"]}')
        return v

    def _scrivi_voci(self, x, prima, valori):
        if 'pezzi' in x:
            for q, v in enumerate(valori):
                for i in range(x['parole_per_voce']):
                    y, a = split_memories.place(x, prima + q, i)
                    self.fpga[y['fpga']].M[y['core']][a] = v >> 16 * i & M16
            return
        m, n = self.fpga[x['fpga']].M[x['core']], x['parole_per_voce']
        for q, v in enumerate(valori):
            b = x['base'] + (prima + q) * n
            m[b:b + n] = [v >> 16 * i & M16 for i in range(n)]

    def fotografia(self):
        """§6.4: il numero del prossimo Vcycle, i registri e le uscite per nome, le memorie. Con le immagini anche l'impronta. Niente altro."""
        foto = {'j': self.j, 'registri': {n: self.leggi_registro(n) for n in self.p.registri},
                'uscite': {n: self.leggi_uscita(n) for n in self.p.uscite} if self.j else {},
                'memorie': {n: list(self.leggi_memoria(n)) for n in self.p.memories_with_images()[0]}}
        return {**foto, 'impronta': self._impronta(foto)} if self.p.con_immagini else foto

    def _impronta(self, foto):
        """di questo programma, delle sue immagini e di questi valori"""
        doc, istruzioni = self.p.origine
        return hashlib.sha256(json.dumps([doc, sorted([*fc, list(w)] for fc, w in istruzioni.items()), getattr(self.p, 'dati', b'').hex(),
                                          [foto[k] for k in ('j', 'registri', 'uscite', 'memorie')]], sort_keys=True).encode()).hexdigest()

    def ripristina(self, foto):
        """§6.4: prima j, perché i depositi vanno nella copia di j. I derivati sono registri con un nome: già giusti, se la fotografia è vera.
        Con le immagini si vede dall'impronta; senza, almeno i registri devono esserci tutti."""
        if self.p.con_immagini:
            esige(foto.get('impronta') == self._impronta(foto), 'ripristino: non è una fotografia di questo programma con queste immagini: per cambiare una memoria '
                  'c\'è load_image, o il deposito')
        mancano = sorted(set(self.p.registri) - set(foto['registri']))
        esige(not mancano, f'ripristino: registri che mancano: {mancano[:5]}')
        self.j                                                  # a motore non fermo è un errore
        self.pronti = self.senza_ingressi                       # la fotografia non li ha (§6.4)
        for g in self.fpga:
            g.j = foto['j']
        self._numero_di_corsa()
        for n, v in foto['registri'].items():
            self._scrivi(n, v)
        for n, v in foto['uscite'].items():
            self._scrivi_posti(self.p.uscite[n]['parole'], v, foto['j'] - 1)
        for n, v in foto['memorie'].items():
            self._scrivi_voci(self.p.memories_with_images()[0][n], 0, v)

    def avvelena(self):
        """prova della regola §2.5: da fermo ogni registro che non è una costante né un posto di stato nella copia di
        j si può riempire a caso, e ogni copia di cassetta di j + 1 anche, senza cambiare niente."""
        j, p = self.j, self.p
        salvi = {(f, c, self._posto(f, c, r, j)) for f, c, r in p.posti_stato} | p.costanti
        self.pronti = self.senza_ingressi
        for g in self.fpga:
            for c in g.nuclei:
                nomi = {q for x in p._pezzi.values() if (x['fpga'], x['core']) == (g.f, c) for q in range(x['base'], x['fine'])}
                for q in set(range(p.W)) - nomi:                # parole di nessuna memoria (§2.5)
                    g.M[c][q] = self.rnd.getrandbits(16)
                for r in range(p.R):
                    if (g.f, c, r) not in salvi:
                        g.V[c][r], g.C[c][r] = self.rnd.getrandbits(16), self.rnd.getrandbits(1)
                for posto in g.K[c]:
                    posto[(j + 1) & 1] = self.rnd.getrandbits(16)
