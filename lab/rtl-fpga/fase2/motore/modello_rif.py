"""Modello Python di riferimento del motore (contratto `docs/rtl-fpga/contratti/ISA.md` v1).

Esegue i programmi un ciclo del core alla volta e si ferma con `ErroreModello` su ogni regola stretta del contratto
(§2 punto 5, §4, §5, §6): mai un risultato sbagliato in silenzio. È lento di proposito (chiaro prima che veloce): per
i chip grandi c'è il modello C++ (PROGETTO-fase2 T4), che deve dare lo stesso stato e gli stessi cicli.

Uso:
    prog = Programma.da_file('NOME')            # NOME.fnxp.json + NOME.fnxp.bin
    m = Macchina(prog)
    m.scrivi_ingressi({'reset': 1})             # ingressi del ciclo 0
    stato = m.vcycle()                          # registri, uscite, memorie (per nome) dopo il ciclo
"""
import json
import struct
from collections import defaultdict

import isa as ISA

M16 = 0xFFFF


class ErroreModello(Exception):
    pass


# ---------------------------------------------------------------------------------------------------------------
# Programma (ISA.md §8)

PARAMETRI = ('F', 'NX', 'NY', 'R', 'W', 'P', 'L')


class Programma:
    """Programma già controllato: parametri, VCPL, core, scambi, ingressi e mappa dei nomi.

    `doc` è il documento JSON di §8 senza le istruzioni; `istruzioni` dà per ogni core (FPGA, core) la lista delle
    parole da 64 bit. Le chiavi del JSON sono stringhe; qui diventano tuple."""

    def __init__(self, doc, istruzioni, tab=None):
        self.tab = tab or ISA.leggi_tabella()
        if doc.get('isa') != 1:
            raise ErroreModello(f'isa {doc.get("isa")!r}: questo modello esegue la versione 1')
        for p in PARAMETRI:
            if not isinstance(doc.get(p), int) or doc[p] < 1:
                raise ErroreModello(f'parametro {p} mancante o non positivo')
        self.F, self.NX, self.NY, self.R, self.W, self.P, self.L = (doc[p] for p in PARAMETRI)
        if self.R > 2048 or self.W > 32768 or self.NX * self.NY > 2048:
            raise ErroreModello('R, W o core per FPGA oltre i tetti della codifica (ISA.md §1)')
        self.vcpl = doc['vcpl']
        if not isinstance(self.vcpl, int) or self.vcpl < 0:
            raise ErroreModello('vcpl mancante o negativo')
        self.core = {}                         # (f, c) -> dict(init, tabella, prog=[(ciclo, nome, valori)])
        for voce in doc['core']:
            fc = (voce['fpga'], voce['core'])
            self._posto_core(fc)
            if fc in self.core:
                raise ErroreModello(f'core {fc} ripetuto')
            tabella = voce.get('tabella', [0] * 32)
            if len(tabella) != 32 or any(not 0 <= t <= M16 for t in tabella):
                raise ErroreModello(f'core {fc}: la tabella delle funzioni vuole 32 voci da 16 bit')
            init = [tuple(x) for x in voce.get('init', [])]
            for r, v in init:
                self._registro(r)
                if not 0 <= v <= M16:
                    raise ErroreModello(f'core {fc}: valore iniziale {v} fuori 16 bit')
            parole = istruzioni.get(fc, [])
            if len(parole) > self.P:
                raise ErroreModello(f'core {fc}: {len(parole)} istruzioni, più di P = {self.P}')
            prog, ciclo = [], 0
            for w in parole:
                try:
                    nome, val = ISA.decodifica(self.tab, w)
                except ISA.ErroreISA as e:
                    raise ErroreModello(f'core {fc}: {e}')
                for n in ('rd', 'a', 'b', 'c', 'd'):
                    if n in val and not (nome == 'SEND' and n == 'rd'):
                        self._registro(val[n])
                if nome == 'LUT' and val['f'] >= 32:
                    raise ErroreModello(f'core {fc}: voce di tabella {val["f"]}')
                if nome == 'SEND':
                    self._registro(val['rd'])
                    if val['core'] >= self.NX * self.NY:
                        raise ErroreModello(f'core {fc}: SEND verso il core inesistente {val["core"]}')
                prog.append((ciclo, nome, val))
                ciclo += val['n'] if nome == 'NOP' else 1
            if ciclo > self.vcpl:
                raise ErroreModello(f'core {fc}: il programma dura {ciclo} cicli, più di VCPL = {self.vcpl}')
            self.core[fc] = {'init': init, 'tabella': tabella, 'prog': prog}
        for fc in istruzioni:
            if fc not in self.core:
                raise ErroreModello(f'istruzioni per il core {fc} che non è nel programma')
        # scambi: (f, casella) -> [(f, c, r)]
        self.scambi = {}
        for voce in doc.get('scambi', []):
            k = (voce['fpga'], voce['casella'])
            if k in self.scambi:
                raise ErroreModello(f'casella {k} ripetuta')
            self.scambi[k] = [self._posto(d) for d in voce['destinazioni']]
        self.ingressi = {n: {'w': v['w'], 'parole': [[self._posto(d) for d in p] for p in v['parole']]}
                         for n, v in doc.get('ingressi', {}).items()}
        self.registri = {n: {'w': v['w'], 'padrone': [self._posto(d) for d in v['padrone']],
                             'copie': [[self._posto(d) for d in c] for c in v.get('copie', [])]}
                         for n, v in doc.get('registri', {}).items()}
        self.uscite = {n: {'w': v['w'], 'parole': [self._posto(d) for d in v['parole']]}
                       for n, v in doc.get('uscite', {}).items()}
        self.memorie = {}
        for n, v in doc.get('memorie', {}).items():
            fc = (v['fpga'], v['core'])
            self._posto_core(fc)
            ppv = v['parole_per_voce']
            if ppv != (v['w'] + 15) // 16 or v['profondita'] < 1:
                raise ErroreModello(f'memoria {n}: parole per voce {ppv} per {v["w"]} bit')
            if v['base'] < 0 or v['base'] + ppv * v['profondita'] > self.W:
                raise ErroreModello(f'memoria {n} fuori dalla memoria locale')
            for m, altra in self.memorie.items():          # due memorie RTL non si sovrappongono
                if altra['fc'] == fc and v['base'] < altra['base'] + altra['parole_per_voce'] * altra['profondita'] \
                        and altra['base'] < v['base'] + ppv * v['profondita']:
                    raise ErroreModello(f'memorie {m} e {n} si sovrappongono nel core {fc}')
            self.memorie[n] = dict(v, fc=fc)
        for nome, voce in list(self.ingressi.items()) + list(self.registri.items()) + list(self.uscite.items()):
            parole = voce['parole'] if 'parole' in voce else voce['padrone']
            if len(parole) != (voce['w'] + 15) // 16:
                raise ErroreModello(f'{nome}: {len(parole)} parole per {voce["w"]} bit')
            for c in voce.get('copie', []):
                if len(c) != len(parole):
                    raise ErroreModello(f'{nome}: copia con {len(c)} parole')

    def _posto_core(self, fc):
        f, c = fc
        if not (0 <= f < self.F and 0 <= c < self.NX * self.NY):
            raise ErroreModello(f'core {fc} inesistente')

    def _registro(self, r):
        if not 0 <= r < self.R:
            raise ErroreModello(f'registro {r} fuori 0-{self.R - 1}')

    def _posto(self, d):
        f, c, r = d
        self._posto_core((f, c))
        self._registro(r)
        return (f, c, r)

    @classmethod
    def da_file(cls, nome, tab=None):
        with open(nome + '.fnxp.json') as f:
            doc = json.load(f)
        with open(nome + '.fnxp.bin', 'rb') as f:
            dati = f.read()
        if len(dati) % 8:
            raise ErroreModello('file binario non multiplo di 8 byte')
        tutte = struct.unpack(f'<{len(dati) // 8}Q', dati)
        istruzioni = {}
        for voce in doc['core']:
            i, n = voce['inizio'], voce['lunghezza']
            if i < 0 or n < 0 or i + n > len(tutte):
                raise ErroreModello(f'core {voce["fpga"], voce["core"]}: programma fuori dal file binario')
            istruzioni[(voce['fpga'], voce['core'])] = list(tutte[i:i + n])
        return cls(doc, istruzioni, tab)


def scrivi_file(nome, doc, istruzioni):
    """Scrive NOME.fnxp.json e NOME.fnxp.bin (ISA.md §8); `doc['core']` riceve inizio e lunghezza."""
    tutte = []
    for voce in doc['core']:
        p = istruzioni.get((voce['fpga'], voce['core']), [])
        voce['inizio'], voce['lunghezza'] = len(tutte), len(p)
        tutte.extend(p)
    with open(nome + '.fnxp.bin', 'wb') as f:
        f.write(struct.pack(f'<{len(tutte)}Q', *tutte))
    with open(nome + '.fnxp.json', 'w') as f:
        json.dump(doc, f)


# ---------------------------------------------------------------------------------------------------------------
# Macchina

class Macchina:
    def __init__(self, prog):
        self.p = prog
        self.V = {fc: [0] * prog.R for fc in prog.core}
        self.C = {fc: [0] * prog.R for fc in prog.core}
        self.M = {fc: [0] * prog.W for fc in prog.core}
        for fc, k in prog.core.items():                 # ISA.md §2 punto 1
            for r, v in k['init']:
                self.V[fc][r] = v
        self.k = 0                                      # Vcycle da eseguire
        # programma statico: le stesse emissioni a ogni Vcycle
        self.emissioni = defaultdict(list)              # ciclo -> [(fc, nome, valori)]
        for fc, k in prog.core.items():
            for ciclo, nome, val in k['prog']:
                if nome != 'NOP':
                    self.emissioni[ciclo].append((fc, nome, val))

    # -- valori -----------------------------------------------------------------------------------------------
    def scrivi_ingressi(self, valori):
        """ISA.md §6: l'host scrive gli ingressi del ciclo che sta per partire (C = 0)."""
        for n, v in valori.items():
            if n not in self.p.ingressi:
                raise ErroreModello(f'ingresso sconosciuto {n}')
            d = self.p.ingressi[n]
            if not 0 <= v < 1 << d['w']:
                raise ErroreModello(f'ingresso {n} = {v} non sta in {d["w"]} bit')
            for i, posti in enumerate(d['parole']):
                for f, c, r in posti:
                    self.V[(f, c)][r] = (v >> (16 * i)) & M16
                    self.C[(f, c)][r] = 0

    def _valore(self, nome, w, posti):
        v = 0
        for i, (f, c, r) in enumerate(posti):
            v |= self.V[(f, c)][r] << (16 * i)
        if v >> w:
            raise ErroreModello(f'{nome}: bit accesi sopra la larghezza {w} (ISA.md §6, forma dei valori)')
        return v

    # -- un Vcycle ----------------------------------------------------------------------------------------------
    def vcycle(self):
        p, L = self.p, self.p.L
        effetti = defaultdict(list)          # ciclo da cui è visibile -> [(tipo, fc, chi, valore)]
        in_volo = {}                         # (fc, r) -> (primo ciclo in volo, ciclo da cui è visibile)
        mem_volo = defaultdict(list)         # (fc, indirizzo) -> [(primo ciclo in volo, visibile)]
        collegamenti = {}                    # (ciclo, f, nodo, direzione) -> chi
        arrivi = {}                          # (ciclo, f, core) -> chi
        caselle = {}                         # (f, casella) -> valore, quando la scrittura è arrivata
        caselle_scritte = set()              # (f, casella) con un XSEND già emesso in questo Vcycle

        def leggi(fc, r, ciclo, chi):
            x = in_volo.get((fc, r))
            if x and x[0] <= ciclo < x[1]:
                raise ErroreModello(f'{chi}: legge r{r} del core {fc} al ciclo {ciclo} con una scrittura in volo '
                                    f'(visibile dal ciclo {x[1]})')
            return self.V[fc][r]

        def leggi_c(fc, r, ciclo, chi):
            leggi(fc, r, ciclo, chi)                 # il riporto si legge con il registro: stessa regola
            return self.C[fc][r]

        def scrivi(fc, r, valore, carry, primo, visibile, chi):
            x = in_volo.get((fc, r))
            if x and x[1] > ciclo_ora[0]:              # l'effetto di prima non è ancora visibile: è in volo
                raise ErroreModello(f'{chi}: scrive r{r} del core {fc} con un altro effetto in volo '
                                    f'(visibile dal ciclo {x[1]})')
            if visibile > p.vcpl:
                raise ErroreModello(f'{chi}: effetto visibile al ciclo {visibile}, dopo VCPL = {p.vcpl}')
            in_volo[(fc, r)] = (primo, visibile)
            effetti[visibile].append(('r', fc, r, (valore, carry)))

        ciclo_ora = [0]
        for ciclo in range(0, p.vcpl + 1):
            ciclo_ora[0] = ciclo
            for tipo, fc, chi, val in effetti.pop(ciclo, ()):           # effetti visibili da questo ciclo
                if tipo == 'r':
                    self.V[fc][chi], self.C[fc][chi] = val
                elif tipo == 'm':
                    self.M[fc][chi] = val
                else:
                    caselle[(fc[0], chi)] = val
            for fc, nome, v in self.emissioni.get(ciclo, ()):
                chi = f'core {fc} ciclo {ciclo} {ISA.testo(nome, v, p.tab)}'
                g = lambda n: leggi(fc, v[n], ciclo, chi)
                vis = ciclo + L
                if nome == 'SET':
                    scrivi(fc, v['rd'], v['v'], 0, ciclo + 1, vis, chi)
                elif nome in ('ADD', 'ADDC'):
                    s = g('a') + g('b') + (leggi_c(fc, v['c'], ciclo, chi) if nome == 'ADDC' else 0)
                    scrivi(fc, v['rd'], s & M16, s >> 16, ciclo + 1, vis, chi)
                elif nome in ('SUB', 'SUBB'):
                    a, b = g('a'), g('b')
                    bi = leggi_c(fc, v['c'], ciclo, chi) if nome == 'SUBB' else 0
                    scrivi(fc, v['rd'], (a - b - bi) & M16, 1 if a < b + bi else 0, ciclo + 1, vis, chi)
                elif nome == 'GETC':
                    scrivi(fc, v['rd'], leggi_c(fc, v['a'], ciclo, chi), 0, ciclo + 1, vis, chi)
                elif nome == 'MUL':
                    scrivi(fc, v['rd'], (g('a') * g('b')) & M16, 0, ciclo + 1, vis, chi)
                elif nome == 'MULH':
                    scrivi(fc, v['rd'], (g('a') * g('b')) >> 16, 0, ciclo + 1, vis, chi)
                elif nome == 'AND':
                    scrivi(fc, v['rd'], g('a') & g('b'), 0, ciclo + 1, vis, chi)
                elif nome == 'OR':
                    scrivi(fc, v['rd'], g('a') | g('b'), 0, ciclo + 1, vis, chi)
                elif nome == 'XOR':
                    scrivi(fc, v['rd'], g('a') ^ g('b'), 0, ciclo + 1, vis, chi)
                elif nome == 'SHL':
                    scrivi(fc, v['rd'], (g('a') << v['k']) & M16, 0, ciclo + 1, vis, chi)
                elif nome == 'SHR':
                    scrivi(fc, v['rd'], g('a') >> v['k'], 0, ciclo + 1, vis, chi)
                elif nome == 'SRA':
                    a = g('a')
                    a = a - 0x10000 if a & 0x8000 else a
                    scrivi(fc, v['rd'], (a >> v['k']) & M16, 0, ciclo + 1, vis, chi)
                elif nome == 'FSHR':
                    scrivi(fc, v['rd'], (((g('b') << 16) | g('a')) >> v['k']) & M16, 0, ciclo + 1, vis, chi)
                elif nome == 'SLICE':
                    scrivi(fc, v['rd'], (g('a') >> v['lo']) & ((1 << v['w']) - 1), 0, ciclo + 1, vis, chi)
                elif nome == 'SEQ':
                    scrivi(fc, v['rd'], int(g('a') == g('b')), 0, ciclo + 1, vis, chi)
                elif nome == 'SLTU':
                    scrivi(fc, v['rd'], int(g('a') < g('b')), 0, ciclo + 1, vis, chi)
                elif nome == 'SLTS':
                    a, b = g('a'), g('b')
                    a = a - 0x10000 if a & 0x8000 else a
                    b = b - 0x10000 if b & 0x8000 else b
                    scrivi(fc, v['rd'], int(a < b), 0, ciclo + 1, vis, chi)
                elif nome == 'MUX':
                    c, a, b = g('c'), g('a'), g('b')
                    scrivi(fc, v['rd'], a if c & 1 else b, 0, ciclo + 1, vis, chi)
                elif nome == 'LUT':
                    a, b, c, d = g('a'), g('b'), g('c'), g('d')
                    t = p.core[fc]['tabella'][v['f']]
                    out = 0
                    for i in range(16):
                        idx = ((a >> i) & 1) | ((b >> i) & 1) << 1 | ((c >> i) & 1) << 2 | ((d >> i) & 1) << 3
                        out |= ((t >> idx) & 1) << i
                    scrivi(fc, v['rd'], out, 0, ciclo + 1, vis, chi)
                elif nome == 'LLD':
                    ind = v['base'] + g('a')
                    if ind >= p.W:
                        raise ErroreModello(f'{chi}: indirizzo {ind} fuori dalla memoria locale ({p.W} parole)')
                    for primo, visibile in mem_volo.get((fc, ind), ()):
                        if primo <= ciclo < visibile:
                            raise ErroreModello(f'{chi}: legge l\'indirizzo {ind} con un LST in volo')
                    scrivi(fc, v['rd'], self.M[fc][ind], 0, ciclo + 1, vis, chi)
                elif nome == 'LST':
                    ind = v['base'] + g('a')
                    val, pr = g('b'), g('c')
                    if ind >= p.W:
                        raise ErroreModello(f'{chi}: indirizzo {ind} fuori dalla memoria locale ({p.W} parole)')
                    if vis > p.vcpl:
                        raise ErroreModello(f'{chi}: effetto visibile al ciclo {vis}, dopo VCPL = {p.vcpl}')
                    mem_volo[(fc, ind)].append((ciclo + 1, vis))
                    if pr & 1:
                        effetti[vis].append(('m', fc, ind, val))
                elif nome == 'SEND':
                    val = g('a')
                    f = fc[0]
                    x, y = fc[1] % p.NX, fc[1] // p.NX
                    xd, yd = v['core'] % p.NX, v['core'] // p.NX
                    c = ciclo + L
                    for direz, passi in (('x', (xd - x) % p.NX), ('y', (yd - y) % p.NY)):
                        for _ in range(passi):
                            k = (c, f, y * p.NX + x, direz)
                            if k in collegamenti:
                                raise ErroreModello(f'{chi}: collisione al ciclo {c} sul collegamento {direz} '
                                                    f'del core {y * p.NX + x} con {collegamenti[k]}')
                            collegamenti[k] = chi
                            if direz == 'x':
                                x = (x + 1) % p.NX
                            else:
                                y = (y + 1) % p.NY
                            c += 1
                    ka = (c, f, v['core'])
                    if ka in arrivi:
                        raise ErroreModello(f'{chi}: due arrivi al core {v["core"]} al ciclo {c} (con {arrivi[ka]})')
                    arrivi[ka] = chi
                    scrivi((f, v['core']), v['rd'], val, 0, ciclo + 1, c + 1, chi)
                elif nome == 'XSEND':
                    val = g('a')
                    k = (fc[0], v['slot'])
                    if k not in p.scambi:
                        raise ErroreModello(f'{chi}: casella {v["slot"]} non è nella tabella degli scambi')
                    if k in caselle_scritte:
                        raise ErroreModello(f'{chi}: casella {v["slot"]} scritta due volte nello stesso Vcycle')
                    if vis > p.vcpl:
                        raise ErroreModello(f'{chi}: effetto visibile al ciclo {vis}, dopo VCPL = {p.vcpl}')
                    caselle_scritte.add(k)
                    effetti[vis].append(('x', fc, v['slot'], val))
                else:
                    raise ErroreModello(f'{chi}: istruzione {nome} senza semantica')
        if effetti:
            raise ErroreModello('effetti rimasti in volo dopo VCPL')     # non succede: controllato a ogni scrittura
        # fine del Vcycle: stato per nome (ISA.md §6), poi lo scambio (§5)
        stato = {'registri': {}, 'uscite': {}, 'memorie': {}, 'vcpl': p.vcpl}
        for n, d in p.registri.items():
            stato['registri'][n] = self._valore(n, d['w'], d['padrone'])
        for n, d in p.uscite.items():
            stato['uscite'][n] = self._valore(n, d['w'], d['parole'])
        for n, d in p.memorie.items():
            fc, ppv, w = d['fc'], d['parole_per_voce'], d['w']
            stato['memorie'][n] = [self._voce(n, j, fc, d['base'] + j * ppv, ppv, w)
                                   for j in range(d['profondita'])]
        mancanti = [k for k in p.scambi if k not in caselle]
        if mancanti:
            raise ErroreModello(f'caselle dello scambio non scritte in questo Vcycle: {mancanti[:5]}')
        for k, dest in p.scambi.items():                               # consegna fra due Vcycle, C = 0
            for f, c, r in dest:
                self.V[(f, c)][r], self.C[(f, c)][r] = caselle[k], 0
        for n, d in p.registri.items():                                # copie dopo lo scambio (§6, D5)
            for copia in d['copie']:
                if self._valore(n, d['w'], copia) != stato['registri'][n]:
                    raise ErroreModello(f'registro {n}: una copia dopo lo scambio è diversa dal padrone')
        self.k += 1
        return stato

    def _voce(self, n, j, fc, base, ppv, w):
        v = 0
        for i in range(ppv):
            v |= self.M[fc][base + i] << (16 * i)
        if v >> w:
            raise ErroreModello(f'{n}[{j}]: bit accesi sopra la larghezza {w}')
        return v
