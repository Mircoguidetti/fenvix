"""Modello Python di riferimento del motore (contratto `docs/rtl-fpga/contratti/ISA.md` v2, e v1 con `isa` = 1).

Copia per la fase 3 di `lab/rtl-fpga/fase2/motore/modello_rif.py` (originale non toccato, ISA v1), portata alla v2
(docs/rtl-fpga/fase3/PROGETTO-fase3.md, P1): parametro `Rn`; la pipeline scrive solo i registri 0 ... R − Rn − 1, i
`SEND` solo R − Rn ... R − 1 (ISA §2 punto 5). Un programma con `isa` = 1 segue la v1 (senza `Rn` e senza la regola).

Esegue i programmi un ciclo del core alla volta e si ferma con `ErroreModello` su ogni regola stretta del contratto
(§2 punto 5, §4, §5, §6): mai un risultato sbagliato in silenzio. È lento di proposito (chiaro prima che veloce): per
i chip grandi c'è il modello C++ (PROGETTO-fase2 T4), che deve dare lo stesso stato e gli stessi cicli.

Uso:
    prog = Programma.da_file('NOME')            # NOME.fnxp.json + NOME.fnxp.bin
    m = Macchina(prog)
    m.scrivi_ingressi({'reset': 1})             # ingressi del ciclo 0
    stato = m.vcycle()                          # registri, uscite, memorie (per nome) dopo il ciclo
"""
import hashlib
import json
import os
import struct
import sys
from collections import defaultdict

import isa as ISA

sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'fase1', 'fnxir'))
import images as IMMAGINI  # noqa: E402
import split_memories  # noqa: E402

M16 = 0xFFFF


class ErroreModello(Exception):
    pass


# ---------------------------------------------------------------------------------------------------------------
# Programma (ISA.md §8)

PARAMETRI = ('F', 'NX', 'NY', 'R', 'W', 'P', 'L')
SENZA_RD = ('SEND', 'XSEND', 'LST', 'NOP')        # le istruzioni che non scrivono `rd` (ISA v2 §2 punto 5)
TETTI = {'F': 8, 'R': 2048, 'W': 32768}           # ISA.md §1: F 1-8, tetti della codifica (§7)


def intero(x, cosa, lo=0, hi=None):
    """un intero vero (non bool, non float) fra lo e hi, altrimenti ErroreModello."""
    if not isinstance(x, int) or isinstance(x, bool):
        raise ErroreModello(f'{cosa}: {x!r} non è un intero')
    if x < lo or (hi is not None and x > hi):
        raise ErroreModello(f'{cosa}: {x} fuori {lo}-{hi}')
    return x


class Programma:
    """Programma già controllato: parametri, VCPL, core, scambi, ingressi e mappa dei nomi.

    `doc` è il documento JSON di §8 senza le istruzioni; `istruzioni` dà per ogni core (FPGA, core) la lista delle
    parole da 64 bit. Ogni chiave mancante, valore del tipo sbagliato o riferimento a un core che non è nel
    programma è un ErroreModello al caricamento, mai un errore di Python durante la corsa."""

    def __init__(self, doc, istruzioni, tab=None, images=False):
        """images=True: chi chiama sa che alcune memorie possono avere un contenuto iniziale (ISA §9, versioni da 101 in su)."""
        self.tab = tab or ISA.leggi_tabella()
        try:
            self._leggi(doc, istruzioni, images)
        except IMMAGINI.ImageError as e:
            raise ErroreModello(f'immagini del programma: {e}')
        except split_memories.SplitError as e:
            raise ErroreModello(f'documento del programma malformato: {e}')
        except (KeyError, TypeError, ValueError, AttributeError) as e:
            raise ErroreModello(f'documento del programma malformato: {type(e).__name__} {e}')

    @property
    def memorie(self):
        """le memorie, per chi non sa delle immagini: se ce n'è una ci si ferma, invece di partire da 0 in silenzio."""
        if self.immagini.images:
            raise ErroreModello(f'memorie con un contenuto iniziale (immagine), qui non gestito: {", ".join(self.immagini.images)}')
        return self._memorie

    def memories_with_images(self):
        """-> (le memorie, ProgramImages: immagini, nomi che si possono riempire, letture anticipate)."""
        return self._memorie, self.immagini

    def load_image(self, nome, percorso, form=None, warn=IMMAGINI.tell):
        """-> lo stesso programma, non ricompilato, con il file al posto del contenuto della memoria `nome`. Solo prima del ciclo 0: una
        macchina già creata non cambia."""
        if not self.immagini.images:
            raise ErroreModello(f'immagine non caricata: memoria {nome}: il programma non dice che il suo contenuto si può cambiare')
        try:
            doc = IMMAGINI.replace_in_document(self._doc, nome, percorso, form, warn)
        except IMMAGINI.ImageError as e:
            raise ErroreModello(f'immagine non caricata: {e}')
        return type(self)(doc, self._istruzioni, self.tab, images=True)

    def _leggi(self, doc, istruzioni, images):
        if type(doc.get('isa')) is not int or doc['isa'] not in (1, 2, 101, 102):
            raise ErroreModello(f'isa {doc.get("isa")!r}: questo modello esegue le versioni 1 e 2')
        if doc['isa'] > 100 and not images:
            raise ErroreModello(f'isa {doc["isa"]}: memorie con un contenuto iniziale (immagine), qui non gestito')
        self.isa = doc['isa']                  # 101 e 102: la 1 e la 2 con le immagini
        for p in PARAMETRI:
            if p not in doc:
                raise ErroreModello(f'parametro {p} mancante')
            intero(doc[p], f'parametro {p}', 1, TETTI.get(p))
        self.F, self.NX, self.NY, self.R, self.W, self.P, self.L = (doc[p] for p in PARAMETRI)
        if self.isa % 100 == 2:                # ISA v2 §1: Rn potenza di 2, 1 <= Rn <= R / 2
            if 'Rn' not in doc:
                raise ErroreModello('parametro Rn mancante (isa = 2)')
            intero(doc['Rn'], 'parametro Rn', 1, self.R // 2)
            if doc['Rn'] & (doc['Rn'] - 1):
                raise ErroreModello(f'parametro Rn = {doc["Rn"]} non è una potenza di 2')
            self.Rn = doc['Rn']
        else:
            if 'Rn' in doc:
                raise ErroreModello('parametro Rn in un programma con isa = 1 (la v1 non ha le parti)')
            self.Rn = 0
        if self.NX * self.NY > 2048:
            raise ErroreModello('core per FPGA oltre il tetto della codifica (ISA.md §1)')
        if 'vcpl' not in doc:
            raise ErroreModello('vcpl mancante')
        self.vcpl = intero(doc['vcpl'], 'vcpl', 0)
        # prima tutti i core, poi i riferimenti: un riferimento a un core non elencato è un errore
        self.core = {}                         # (f, c) -> dict(init, tabella, prog=[(ciclo, nome, valori, testo)])
        voci = doc['core']
        for voce in voci:
            fc = (intero(voce['fpga'], 'fpga', 0, self.F - 1), intero(voce['core'], 'core', 0, self.NX * self.NY - 1))
            if fc in self.core:
                raise ErroreModello(f'core {fc} ripetuto')
            self.core[fc] = None
        for voce in voci:
            fc = (voce['fpga'], voce['core'])
            tabella = voce['tabella']
            if not isinstance(tabella, list) or len(tabella) != 32:
                raise ErroreModello(f'core {fc}: la tabella delle funzioni vuole 32 voci')
            for t in tabella:
                intero(t, f'core {fc}: voce della tabella', 0, M16)
            tabella = list(tabella)                    # copia: un cambio del documento dopo il controllo non conta
            init, visti = [], set()
            for r, v in voce['init']:
                self._registro(r)
                intero(v, f'core {fc}: valore iniziale', 0, M16)
                if r in visti:
                    raise ErroreModello(f'core {fc}: valore iniziale di r{r} ripetuto')
                visti.add(r)
                init.append((r, v))
            parole = istruzioni.get(fc, [])
            if len(parole) > self.P:
                raise ErroreModello(f'core {fc}: {len(parole)} istruzioni, più di P = {self.P}')
            prog, ciclo = [], 0
            for w in parole:
                try:
                    nome, val = ISA.decodifica(self.tab, w)
                except ISA.ErroreISA as e:
                    raise ErroreModello(f'core {fc}: {e}')
                for n in ISA.REGISTRI:           # il campo rd di SEND è un registro del core di arrivo
                    if n in val:
                        self._registro(val[n])
                if nome == 'SEND' and (fc[0], val['core']) not in self.core:
                    raise ErroreModello(f'core {fc}: SEND verso il core {val["core"]}, che non è nel programma')
                if self.isa % 100 == 2:          # ISA v2 §2 punto 5: banco diviso
                    rete = self.R - self.Rn
                    if nome == 'SEND' and val['rd'] < rete:
                        raise ErroreModello(f'core {fc} ciclo {ciclo} {ISA.testo(nome, val, self.tab)}: un SEND scrive '
                                            f'solo nella parte della rete (registri {rete}-{self.R - 1}, ISA v2)')
                    if nome not in SENZA_RD and val['rd'] >= rete:
                        raise ErroreModello(f'core {fc} ciclo {ciclo} {ISA.testo(nome, val, self.tab)}: la pipeline '
                                            f'scrive solo nella parte della pipeline (registri 0-{rete - 1}, ISA v2)')
                prog.append((ciclo, nome, val, f'core {fc} ciclo {ciclo} {ISA.testo(nome, val, self.tab)}'))
                ciclo += val['n'] if nome == 'NOP' else 1
            if ciclo > self.vcpl:
                raise ErroreModello(f'core {fc}: il programma dura {ciclo} cicli, più di VCPL = {self.vcpl}')
            self.core[fc] = {'init': init, 'tabella': tabella, 'prog': prog}
        for fc in istruzioni:
            if fc not in self.core:
                raise ErroreModello(f'istruzioni per il core {fc} che non è nel programma')
        # posti scritti dall'host (ingressi e scambi): ognuno una volta sola (ISA.md §6)
        host = set()

        def posto_host(d, cosa):
            x = self._posto(d)
            if x in host:
                raise ErroreModello(f'{cosa}: il registro {x} è già scritto dall\'host per un altro valore')
            host.add(x)
            return x

        self.scambi = {}                       # (f, casella) -> [(f, c, r)]
        for voce in doc.get('scambi', []):
            k = (intero(voce['fpga'], 'scambi: fpga', 0, self.F - 1), intero(voce['casella'], 'casella', 0, 0xFFFF))
            if k in self.scambi:
                raise ErroreModello(f'casella {k} ripetuta')
            self.scambi[k] = [posto_host(d, f'casella {k}') for d in voce['destinazioni']]
        self.ingressi = {}
        for n, v in doc.get('ingressi', {}).items():
            if not isinstance(n, str):
                raise ErroreModello(f'nome di ingresso {n!r} non è un testo')
            self.ingressi[n] = {'w': intero(v['w'], f'{n}: larghezza', 1),
                                'parole': [[posto_host(d, f'ingresso {n}') for d in pz] for pz in v['parole']]}
        self.registri = {n: {'w': intero(v['w'], f'{n}: larghezza', 1), 'padrone': [self._posto(d) for d in v['padrone']],
                             'copie': [[self._posto(d) for d in c] for c in v.get('copie', [])]}
                         for n, v in doc.get('registri', {}).items()}
        for n, v in self.registri.items():     # un padrone si calcola nella sua FPGA: l'host non lo scrive
            for x in v['padrone']:
                if x in host:
                    raise ErroreModello(f'registro {n}: il posto padrone {x} è scritto dall\'host')
        self.uscite = {n: {'w': intero(v['w'], f'{n}: larghezza', 1), 'parole': [self._posto(d) for d in v['parole']]}
                       for n, v in doc.get('uscite', {}).items()}
        self._memorie = {}
        for n, v in split_memories.flat(doc.get('memorie', {})).items():      # i pezzi di una memoria divisa, uno per uno
            fc = self._posto_core((v['fpga'], v['core']))
            w = intero(v['w'], f'memoria {n}: larghezza', 1)
            prof = intero(v['profondita'], f'memoria {n}: profondità', 1)
            ppv = intero(v['parole_per_voce'], f'memoria {n}: parole per voce', 1)
            base = intero(v['base'], f'memoria {n}: base', 0)
            if ppv != (w + 15) // 16:
                raise ErroreModello(f'memoria {n}: parole per voce {ppv} per {w} bit')
            if base + ppv * prof > self.W:
                raise ErroreModello(f'memoria {n} fuori dalla memoria locale')
            for m, altra in self._memorie.items():          # due memorie RTL non si sovrappongono
                if altra['fc'] == fc and base < altra['base'] + altra['parole_per_voce'] * altra['profondita'] \
                        and altra['base'] < base + ppv * prof:
                    raise ErroreModello(f'memorie {m} e {n} si sovrappongono nel core {fc}')
            self._memorie[n] = {'fc': fc, 'w': w, 'profondita': prof, 'parole_per_voce': ppv, 'base': base}
        self._memorie = split_memories.regroup(doc.get('memorie', {}), self._memorie)       # una memoria divisa torna una, con la lista dei pezzi
        for nome, voce in list(self.ingressi.items()) + list(self.registri.items()) + list(self.uscite.items()):
            parole = voce['parole'] if 'parole' in voce else voce['padrone']
            if len(parole) != (voce['w'] + 15) // 16:
                raise ErroreModello(f'{nome}: {len(parole)} parole per {voce["w"]} bit')
            for c in voce.get('copie', []):
                if len(c) != len(parole):
                    raise ErroreModello(f'{nome}: copia con {len(c)} parole')
        self.immagini = IMMAGINI.ProgramImages(doc, {n: (d['w'], d['profondita']) for n, d in self._memorie.items()},
                                               {n: d['w'] for n, d in self.registri.items()})
        if self.immagini.images:               # servono a load_image
            self._doc, self._istruzioni = json.loads(json.dumps(doc)), {fc: list(x) for fc, x in istruzioni.items()}

    def _posto_core(self, fc):
        f, c = fc
        fc = (intero(f, 'fpga', 0), intero(c, 'core', 0))
        if fc not in self.core:
            raise ErroreModello(f'core {fc} inesistente o non nel programma')
        return fc

    def _registro(self, r):
        intero(r, 'registro', 0, self.R - 1)

    def _posto(self, d):
        f, c, r = d
        self._posto_core((f, c))
        self._registro(r)
        return (f, c, r)

    @classmethod
    def da_file(cls, nome, tab=None, images=False):
        try:
            with open(nome + '.fnxp.json', encoding='utf-8') as f:
                doc = json.load(f, object_pairs_hook=_senza_doppioni)
            with open(nome + '.fnxp.bin', 'rb') as f:
                dati = f.read()
        except (OSError, ValueError, RecursionError) as e:   # ValueError comprende JSON e UTF-8 rotti
            raise ErroreModello(f'file del programma illeggibile: {type(e).__name__} {e}')
        if not isinstance(doc, dict) or doc.get('bin_sha256') != hashlib.sha256(dati).hexdigest():
            raise ErroreModello('il file binario non è quello scritto con questo JSON (bin_sha256 diverso)')
        if len(dati) % 8:
            raise ErroreModello('file binario non multiplo di 8 byte')
        tutte = struct.unpack(f'<{len(dati) // 8}Q', dati)
        istruzioni, atteso = {}, 0
        try:
            for voce in doc['core']:           # ISA.md §8: i programmi uno dopo l'altro, nell'ordine dei core
                i = intero(voce['inizio'], 'inizio', 0)
                n = intero(voce['lunghezza'], 'lunghezza', 0)
                if i != atteso or i + n > len(tutte):
                    raise ErroreModello(f'core {voce["fpga"], voce["core"]}: inizio {i} e lunghezza {n} non seguono '
                                        f'il programma prima (atteso inizio {atteso}) o escono dal file binario')
                istruzioni[(voce['fpga'], voce['core'])] = list(tutte[i:i + n])
                atteso = i + n
        except (KeyError, TypeError) as e:
            raise ErroreModello(f'documento del programma malformato: {type(e).__name__} {e}')
        if atteso != len(tutte):
            raise ErroreModello(f'il file binario ha {len(tutte) - atteso} istruzioni in più dopo l\'ultimo core')
        return cls(doc, istruzioni, tab, images) if images else cls(doc, istruzioni, tab)    # CORSIA-v4 reads its files from here, and does not ask for images


def _senza_doppioni(coppie):
    d = {}
    for k, v in coppie:
        if k in d:
            raise ErroreModello(f'chiave {k!r} ripetuta nel JSON del programma')
        d[k] = v
    return d


def scrivi_file(nome, doc, istruzioni, tab=None, images=False):
    """Scrive NOME.fnxp.json e NOME.fnxp.bin (ISA.md §8); `doc` non cambia.

    Prima controlla tutto come al caricamento (un programma che il modello rifiuterebbe non si scrive). Il JSON porta
    lo sha256 del binario: se uno dei due file resta di una scrittura vecchia, `da_file` se ne accorge."""
    Programma(doc, istruzioni, tab, images)
    doc = json.loads(json.dumps(doc))
    tutte = []
    for voce in doc['core']:
        p = istruzioni.get((voce['fpga'], voce['core']), [])
        voce['inizio'], voce['lunghezza'] = len(tutte), len(p)
        tutte.extend(p)
    dati = struct.pack(f'<{len(tutte)}Q', *tutte)
    doc['bin_sha256'] = hashlib.sha256(dati).hexdigest()
    with open(nome + '.fnxp.bin.tmp', 'wb') as f:
        f.write(dati)
    with open(nome + '.fnxp.json.tmp', 'w', encoding='utf-8') as f:
        json.dump(doc, f)
    os.replace(nome + '.fnxp.bin.tmp', nome + '.fnxp.bin')
    os.replace(nome + '.fnxp.json.tmp', nome + '.fnxp.json')


# ---------------------------------------------------------------------------------------------------------------
# Macchina

class Macchina:
    def __init__(self, prog):
        self.p = prog
        self.V = {fc: [0] * prog.R for fc in prog.core}
        self.C = {fc: [0] * prog.R for fc in prog.core}
        self.M = {fc: [0] * prog.W for fc in prog.core}
        self.memorie, immagini = prog.memories_with_images()
        for n, x in immagini.images.items():            # il contenuto iniziale; le memorie senza immagine partono da 0
            d = self.memorie[n]
            for i, v in x.words.items():
                for j in range(d['parole_per_voce']):
                    x, a = split_memories.place(d, i, j)
                    self.M[x['fc']][a] = v >> (16 * j) & M16
        for fc, k in prog.core.items():                 # ISA.md §2 punto 1
            for r, v in k['init']:
                self.V[fc][r] = v
        self.k = 0                                      # Vcycle da eseguire (va nei messaggi di errore)
        self.rotta = None                               # dopo un errore la macchina non riparte (stato a metà)
        self.scritti = set()                            # ingressi scritti per il Vcycle che sta per partire
        self.traccia_attiva = False                     # fase 3: traccia degli effetti dell'ultimo Vcycle
        self.traccia = []                               # (visibile, (f, c), tipo 'p'/'n'/'m'/'x', chi, valore, riporto)
        # programma statico: le stesse emissioni a ogni Vcycle
        self.emissioni = defaultdict(list)              # ciclo -> [(fc, nome, valori, testo)]
        for fc, k in prog.core.items():
            for ciclo, nome, val, testo in k['prog']:
                if nome != 'NOP':
                    self.emissioni[ciclo].append((fc, nome, val, testo))

    def _sana(self):
        if self.rotta:
            raise ErroreModello(f'la macchina si è fermata con un errore ({self.rotta}): lo stato è a metà, '
                                f'va ricreata')

    # -- valori -----------------------------------------------------------------------------------------------
    def scrivi_ingressi(self, valori):
        """ISA.md §6: l'host scrive gli ingressi del ciclo che sta per partire (C = 0)."""
        self._sana()
        if not isinstance(valori, dict):
            raise ErroreModello('gli ingressi vanno dati come dizionario nome -> valore')
        for n, v in valori.items():                     # prima tutti i controlli: un errore qui non cambia niente
            if n not in self.p.ingressi:
                raise ErroreModello(f'ingresso sconosciuto {n}')
            intero(v, f'ingresso {n}')
            if not 0 <= v < 1 << self.p.ingressi[n]['w']:
                raise ErroreModello(f'ingresso {n} = {v} non sta in {self.p.ingressi[n]["w"]} bit')
        for n, v in valori.items():
            d = self.p.ingressi[n]
            for i, posti in enumerate(d['parole']):
                for f, c, r in posti:
                    self.V[(f, c)][r] = (v >> (16 * i)) & M16
                    self.C[(f, c)][r] = 0
            self.scritti.add(n)

    def _valore(self, nome, w, posti):
        v = 0
        for i, (f, c, r) in enumerate(posti):
            v |= self.V[(f, c)][r] << (16 * i)
        if v >> w:
            raise ErroreModello(f'{nome}: bit accesi sopra la larghezza {w} (ISA.md §6, forma dei valori)')
        return v

    # -- un Vcycle ----------------------------------------------------------------------------------------------
    def vcycle(self):
        """Un ciclo RTL. Un errore ferma la macchina per sempre (lo stato resta a metà): `ErroreModello` dice
        il Vcycle e l'istruzione."""
        self._sana()
        try:
            return self._vcycle()
        except ErroreModello as e:
            self.rotta = f'Vcycle {self.k}: {e}'
            raise ErroreModello(self.rotta) from None
        except BaseException as e:                      # anche un'interruzione lascia lo stato a metà
            self.rotta = f'Vcycle {self.k}: interrotto da {type(e).__name__}'
            raise

    def _vcycle(self):
        p, L = self.p, self.p.L
        mancano = sorted(set(p.ingressi) - self.scritti)
        if mancano:                                     # ISA.md §6: l'host scrive tutti gli ingressi a ogni ciclo
            raise ErroreModello(f'ingressi non scritti per questo ciclo: {mancano[:5]}')
        self.scritti = set()
        self.traccia = []
        effetti = defaultdict(list)          # ciclo da cui è visibile -> [(tipo, fc, chi, valore)]
        in_volo = {}                         # (fc, r) -> (primo ciclo in volo, ciclo da cui è visibile)
        mem_volo = {}                        # (fc, indirizzo) -> (primo ciclo in volo, visibile) dell'ultimo LST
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

        def scrivi(fc, r, valore, carry, primo, visibile, chi, tipo='p'):
            x = in_volo.get((fc, r))
            if x and x[1] > ciclo:              # l'effetto di prima non è ancora visibile: è in volo
                raise ErroreModello(f'{chi}: scrive r{r} del core {fc} con un altro effetto in volo '
                                    f'(visibile dal ciclo {x[1]})')
            if visibile > p.vcpl:
                raise ErroreModello(f'{chi}: effetto visibile al ciclo {visibile}, dopo VCPL = {p.vcpl}')
            in_volo[(fc, r)] = (primo, visibile)
            effetti[visibile].append(('r', fc, r, (valore, carry)))
            if self.traccia_attiva:
                self.traccia.append((visibile, fc, tipo, r, valore, carry))

        for ciclo in range(0, p.vcpl + 1):
            for tipo, fc, chi, val in effetti.pop(ciclo, ()):           # effetti visibili da questo ciclo
                if tipo == 'r':
                    self.V[fc][chi], self.C[fc][chi] = val
                elif tipo == 'm':
                    self.M[fc][chi] = val
                else:
                    caselle[(fc[0], chi)] = val
            for fc, nome, v, chi in self.emissioni.get(ciclo, ()):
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
                    out = 0                              # somma dei mintermini: bit i = bit (a_i + 2b_i + 4c_i + 8d_i) di t
                    for idx in range(16):
                        if t >> idx & 1:
                            out |= ((a if idx & 1 else ~a) & (b if idx & 2 else ~b) & (c if idx & 4 else ~c)
                                    & (d if idx & 8 else ~d))
                    out &= M16
                    scrivi(fc, v['rd'], out, 0, ciclo + 1, vis, chi)
                elif nome == 'LLD':
                    ind = v['base'] + g('a')
                    if ind >= p.W:
                        raise ErroreModello(f'{chi}: indirizzo {ind} fuori dalla memoria locale ({p.W} parole)')
                    # basta l'ultimo LST: un core emette un'istruzione per ciclo e le finestre sono lunghe uguali,
                    # quindi se il ciclo cade nella finestra di un LST di prima cade anche in quella dell'ultimo
                    primo, visibile = mem_volo.get((fc, ind), (0, 0))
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
                    mem_volo[(fc, ind)] = (ciclo + 1, vis)
                    if pr & 1:
                        effetti[vis].append(('m', fc, ind, val))
                        if self.traccia_attiva:
                            self.traccia.append((vis, fc, 'm', ind, val, 0))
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
                    scrivi((f, v['core']), v['rd'], val, 0, ciclo + 1, c + 1, chi, 'n')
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
                    if self.traccia_attiva:
                        self.traccia.append((vis, fc, 'x', v['slot'], val, 0))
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
        for n, d in self.memorie.items():
            if 'pezzi' in d:
                stato['memorie'][n] = split_memories.whole(d, lambda x, a, quante: self.M[x['fc']][a:a + quante])
                for j, v in enumerate(stato['memorie'][n]):
                    if v >> d['w']:
                        raise ErroreModello(f'{n}[{j}]: bit accesi sopra la larghezza {d["w"]}')
                continue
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
        stato['vcycle'] = self.k - 1
        return stato

    def _voce(self, n, j, fc, base, ppv, w):
        v = 0
        for i in range(ppv):
            v |= self.M[fc][base + i] << (16 * i)
        if v >> w:
            raise ErroreModello(f'{n}[{j}]: bit accesi sopra la larghezza {w}')
        return v
