"""ISA del motore (v1 e v2: la tabella è la stessa; copia per la fase 3 di `fase2/motore/isa.py`, non cambiata
nel codice): lettura di `docs/rtl-fpga/contratti/isa.csv`, codifica e decodifica delle istruzioni da 64 bit.

Unica fonte dei codici, dei campi e dei loro bit: la tabella. Qui ci sono solo le regole che la tabella non può dire
(intervalli delle costanti, ISA.md §2 punto 5 e §7). Ogni violazione è un `ErroreISA`, mai un valore troncato.
"""
import csv
import os

TABELLA = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..',
                       'docs', 'rtl-fpga', 'contratti', 'isa.csv')

REGISTRI = ('rd', 'a', 'b', 'c', 'd')          # campi che nominano un registro
# intervalli delle costanti (ISA.md §3 e §2 punto 5); `w` e `lo` insieme in `controlla_costanti`
INTERVALLI = {'k': (0, 15), 'lo': (0, 15), 'w': (1, 16), 'n': (1, 0xFFFF), 'v': (0, 0xFFFF), 'f': (0, 31),
              'slot': (0, 0xFFFF), 'base': (0, 0x7FFF), 'core': (0, 0x7FF)}


class ErroreISA(Exception):
    pass


def _pezzi(testo):
    """'59:59+3:0' -> [(59, 59), (3, 0)], la parte alta per prima."""
    out = []
    for p in testo.split('+'):
        a, b = p.split(':')
        a, b = int(a), int(b)
        if not (63 >= a >= b >= 0):
            raise ErroreISA(f'bit fuori 0-63 o al rovescio: {testo}')
        out.append((a, b))
    return out


class Istruzione:
    def __init__(self, nome, codice, campi, sintassi):
        self.nome = nome
        alto_basso, val = codice.split('=')
        (self.cod_alto, self.cod_basso), = _pezzi(alto_basso)
        self.cod_val = int(val)
        if not 0 <= self.cod_val < 1 << (self.cod_alto - self.cod_basso + 1):
            raise ErroreISA(f'{nome}: codice {self.cod_val} non sta nei bit {alto_basso}')
        self.campi = {}                    # nome -> [(alto, basso), ...]
        for c in campi.split():
            n, r = c.split(':', 1)
            if n in self.campi:
                raise ErroreISA(f'{nome}: campo {n} ripetuto')
            self.campi[n] = _pezzi(r)
        # i nomi della sintassi sono i campi (con o senza #)
        nomi = [t.lstrip('#') for t in sintassi.split()]
        if sorted(nomi) != sorted(self.campi):
            raise ErroreISA(f'{nome}: sintassi {sintassi!r} diversa dai campi {sorted(self.campi)}')
        self.ordine = nomi

    def larghezza(self, campo):
        return sum(a - b + 1 for a, b in self.campi[campo])

    def maschera_usata(self):
        m = _bits(self.cod_alto, self.cod_basso)
        for pz in self.campi.values():
            for a, b in pz:
                m |= _bits(a, b)
        return m


def _bits(a, b):
    return ((1 << (a - b + 1)) - 1) << b


def leggi_tabella(percorso=TABELLA):
    with open(percorso, newline='') as f:
        righe = list(csv.DictReader(f))
    if not righe or list(righe[0].keys()) != ['nome', 'codice', 'campi', 'sintassi', 'latenza', 'descrizione']:
        raise ErroreISA('intestazione di isa.csv diversa da quella attesa')
    tab = {}
    for r in righe:
        if r['nome'] in tab:
            raise ErroreISA(f'istruzione {r["nome"]} ripetuta')
        if None in r.values() or None in r:
            raise ErroreISA(f'riga di isa.csv con colonne mancanti o in più: {r.get("nome")!r}')
        if r['latenza'] != 'L':
            raise ErroreISA(f'{r["nome"]}: latenza {r["latenza"]!r}, la v1 ha solo L')
        try:
            i = Istruzione(r['nome'], r['codice'], r['campi'], r['sintassi'])
        except (ValueError, TypeError, AttributeError) as e:      # riga malformata
            raise ErroreISA(f'riga di isa.csv malformata ({r.get("nome")!r}): {type(e).__name__} {e}')
        # nessuna sovrapposizione fra campi e codice
        usati = _bits(i.cod_alto, i.cod_basso)
        for n, pz in i.campi.items():
            for a, b in pz:
                if usati & _bits(a, b):
                    raise ErroreISA(f'{i.nome}: il campo {n} si sovrappone')
                usati |= _bits(a, b)
        for n in i.campi:
            if n in REGISTRI and i.larghezza(n) != 11:
                raise ErroreISA(f'{i.nome}: registro {n} non da 11 bit')
            if n not in REGISTRI and n not in INTERVALLI:
                raise ErroreISA(f'{i.nome}: campo {n} sconosciuto')
            if n in INTERVALLI and INTERVALLI[n][1] >= 1 << i.larghezza(n):
                raise ErroreISA(f'{i.nome}: il campo {n} non contiene il suo intervallo')
        tab[i.nome] = i
    # nessun codice condiviso: ogni parola si decodifica in al più una istruzione
    for x in tab.values():
        for y in tab.values():
            if x is not y and _codici_toccano(x, y):
                raise ErroreISA(f'{x.nome} e {y.nome} hanno codici che si confondono')
    return tab


def _codici_toccano(x, y):
    """vero se esiste una parola che ha sia il codice di x sia quello di y."""
    lo, hi = max(x.cod_basso, y.cod_basso), min(x.cod_alto, y.cod_alto)
    if lo > hi:
        return True
    m = _bits(hi, lo)
    return ((x.cod_val << x.cod_basso) & m) == ((y.cod_val << y.cod_basso) & m)


def controlla_costanti(nome, valori):
    for n, v in valori.items():
        if not isinstance(v, int) or isinstance(v, bool):
            raise ErroreISA(f'{nome}: {n} non è un intero')
        if n in REGISTRI:
            if not 0 <= v < 2048:
                raise ErroreISA(f'{nome}: registro {n} = {v} fuori 0-2047')
        else:
            lo, hi = INTERVALLI[n]
            if not lo <= v <= hi:
                raise ErroreISA(f'{nome}: {n} = {v} fuori {lo}-{hi}')
    if 'lo' in valori and 'w' in valori and valori['lo'] + valori['w'] > 16:
        raise ErroreISA(f'{nome}: lo + w = {valori["lo"] + valori["w"]} > 16')


def codifica(tab, nome, **valori):
    if nome not in tab:
        raise ErroreISA(f'istruzione sconosciuta {nome}')
    i = tab[nome]
    if set(valori) != set(i.campi):
        raise ErroreISA(f'{nome}: campi {sorted(valori)}, attesi {sorted(i.campi)}')
    controlla_costanti(nome, valori)
    parola = i.cod_val << i.cod_basso
    for n, pz in i.campi.items():
        v = valori[n]
        resto = i.larghezza(n)
        for a, b in pz:                         # parte alta per prima
            resto -= a - b + 1
            parola |= ((v >> resto) & ((1 << (a - b + 1)) - 1)) << b
    return parola


def decodifica(tab, parola):
    if not isinstance(parola, int) or isinstance(parola, bool):
        raise ErroreISA(f'parola {parola!r} non è un intero')
    if not 0 <= parola < 1 << 64:
        raise ErroreISA(f'parola fuori 64 bit: {parola}')
    trovate = [i for i in tab.values()
               if (parola >> i.cod_basso) & ((1 << (i.cod_alto - i.cod_basso + 1)) - 1) == i.cod_val]
    if len(trovate) != 1:
        raise ErroreISA(f'codice operativo non valido nella parola {parola:016x}')
    i = trovate[0]
    if parola & ~i.maschera_usata():
        raise ErroreISA(f'{i.nome}: bit accesi fuori dai campi nella parola {parola:016x}')
    valori = {}
    for n, pz in i.campi.items():
        v = 0
        for a, b in pz:
            v = (v << (a - b + 1)) | ((parola >> b) & ((1 << (a - b + 1)) - 1))
        valori[n] = v
    controlla_costanti(i.nome, valori)
    return i.nome, valori


def testo(nome, valori, tab):
    """forma leggibile, per i messaggi e il disassemblatore."""
    i = tab[nome]
    return nome + ' ' + ', '.join(('#' if n not in REGISTRI or nome == 'SEND' and n == 'rd' else 'r')
                                  + str(valori[n]) for n in i.ordine)
