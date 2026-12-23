"""La libreria vista da Python (ctypes): funzioni, strutture e una classe comoda con i valori come interi."""
import ctypes as C
import os

QUI = os.path.dirname(os.path.abspath(__file__))
u32, u64, P = C.c_uint32, C.c_uint64, C.POINTER
(OK, EARGOMENTI, EPROGRAMMA, ENONADATTO, ESTATO, ESTRADA, ETEMPO, EMACCHINA, EBANCO, EFILE, EMEMORIA) = range(11)
STATO, INGRESSO, USCITA = range(3)
REGISTRO, PARTE, MEMORIA, PORTA_IN, PORTA_OUT = range(5)
NESSUN_POSTO = C.c_size_t(-1).value
U32P = P(u32)


class Posto(C.Structure):
    _fields_ = [('fpga', u32), ('indirizzo', u32)]


F_GRUPPO = C.CFUNCTYPE(C.c_int, C.c_void_p, u64, U32P)
F_USCITE = C.CFUNCTYPE(C.c_int, C.c_void_p, u64, U32P, u32)
F_BUSCITE = C.CFUNCTYPE(C.c_int, C.c_void_p, u64, U32P)


class Corsa(C.Structure):
    _fields_ = [('j0', u64), ('N', u32), ('maschera', C.c_uint16), ('fermi', C.c_int), ('reattivo', C.c_int), ('n', C.c_void_p),
                ('gruppo', F_GRUPPO), ('uscite', F_USCITE)]


ERR = P(C.c_char)
FUNZIONI = {'programma': C.CFUNCTYPE(C.c_int, C.c_void_p, C.c_void_p, P(u64), C.c_size_t, ERR),
            'avvisi': C.CFUNCTYPE(C.c_void_p, C.c_void_p),
            'carica': C.CFUNCTYPE(C.c_int, C.c_void_p, ERR),
            'leggi': C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, U32P, u32, ERR),
            'scrivi': C.CFUNCTYPE(C.c_int, C.c_void_p, u32, u32, U32P, u32, ERR),
            'scrivi_ciclo': C.CFUNCTYPE(C.c_int, C.c_void_p, u64, ERR),
            'ingressi_fermi': C.CFUNCTYPE(C.c_int, C.c_void_p, U32P, ERR),
            'corsa': C.CFUNCTYPE(C.c_int, C.c_void_p, P(Corsa), U32P, ERR),
            'posto': C.CFUNCTYPE(u32, C.c_void_p, u32, u32, u32, u64),
            'fuori': C.CFUNCTYPE(C.c_size_t, C.c_void_p, u32, u32, u64, P(Posto), C.c_size_t),
            'arriva': C.CFUNCTYPE(C.c_int, C.c_void_p, u32)}


class Strada(C.Structure):
    _fields_ = [('x', C.c_void_p)] + list(FUNZIONI.items())


class Info(C.Structure):
    _fields_ = [('nome', C.c_char_p), ('classe', C.c_int), ('tipo', C.c_int), ('larghezza', u32), ('profondita', u32),
                ('posto', C.c_size_t), ('derivato', C.c_int)]


class Dep(C.Structure):
    _fields_ = [('h', C.c_int), ('voce', u32), ('n', u32), ('val', U32P)]


class Banco(C.Structure):
    _fields_ = [('x', C.c_void_p), ('ingressi', F_GRUPPO), ('uscite', F_BUSCITE), ('reattivo', C.c_int)]


class Esito(C.Structure):
    _fields_ = [('fatti', u64), ('fermata', C.c_int), ('parola', C.c_int)]


def carica_libreria():
    l = C.CDLL(os.environ.get('FNXRT_LIB') or os.path.join(QUI, '..', 'build', 'prove.so'))
    V, I = C.c_void_p, C.c_int
    for nome, torna, prende in [
            ('apri', I, [P(V), C.c_char_p, P(Strada)]), ('chiudi', None, [V]), ('errore', C.c_char_p, [V]),
            ('avvisi', C.c_char_p, [V]), ('carica', I, [V]), ('ciclo', u64, [V]), ('imposta', I, [V, I, u64]),
            ('quanti', I, [V]), ('cerca', I, [V, I, C.c_char_p]), ('info', I, [V, I, P(Info)]), ('condizione', I, [V, C.c_char_p]),
            ('parole_ingressi', C.c_size_t, [V]), ('parole_uscite', C.c_size_t, [V]), ('leggi', I, [V, I, u32, u32, U32P]),
            ('deposita', I, [V, P(Dep), C.c_size_t]), ('ingresso', I, [V, I, U32P]),
            ('corri', I, [V, u64, C.c_uint16, P(Banco), P(Esito)]), ('gruppi_in_coda', C.c_size_t, [V]), ('scarta_gruppi', I, [V]),
            ('fotografa', I, [V, P(V)]), ('ripristina', I, [V, V]), ('foto_ciclo', u64, [V]), ('foto_salva', I, [V, V, C.c_char_p]),
            ('foto_leggi', I, [V, C.c_char_p, P(V)]), ('foto_libera', None, [V])]:
        f = getattr(l, 'fnxrt_' + nome)
        f.restype, f.argtypes = torna, prende
    return l


L = carica_libreria()
memoria = C.c_long.in_dll(L, 'fnx_prova_memoria')        # la richiesta di memoria che fallisce (memoria.c)
finita = C.c_long.in_dll(L, 'fnx_prova_finita')          # 1: da quella in poi falliscono tutte
scrive = C.c_long.in_dll(L, 'fnx_prova_scrive')          # la fwrite che scrive meno del dovuto
vive = C.c_long.in_dll(L, 'fnx_prova_vive')              # quanta memoria è presa e non ancora resa


def parole(w):
    return (w + 31) // 32


def in_parole(v, n):
    """intero -> n parole da 32 bit"""
    return (u32 * max(n, 1)).from_buffer_copy(v.to_bytes(4 * max(n, 1), 'little'))


def da_parole(p, n, da=0):
    return int.from_bytes(C.string_at(C.addressof(p.contents) + 4 * da if isinstance(p, U32P) else C.addressof(p) + 4 * da, 4 * n), 'little')


def metti(p, da, v, n):
    """l'intero v in n parole di un puntatore, dalla parola `da`"""
    C.memmove(C.addressof(p.contents) + 4 * da, v.to_bytes(4 * n, 'little'), 4 * n)


class Errore(Exception):
    def __init__(self, codice, testo):
        super().__init__(f'{codice}: {testo}')
        self.codice, self.testo = codice, testo


class Rt:
    """Una libreria aperta. Un codice diverso da 0 diventa un `Errore`."""

    def __init__(self, programma, strada):
        self.r, self.strada = C.c_void_p(), strada
        e = L.fnxrt_apri(C.byref(self.r), programma.encode(), C.byref(strada) if strada else None)
        if e:
            x = Errore(e, L.fnxrt_errore(self.r).decode(errors='replace'))
            x.avvisi = L.fnxrt_avvisi(self.r).decode(errors='replace') if self.r else ''
            L.fnxrt_chiudi(self.r)
            self.r = None
            raise x
        self.info = []
        for h in range(L.fnxrt_quanti(self.r)):
            i = Info()
            assert L.fnxrt_info(self.r, h, C.byref(i)) == OK
            self.info.append(dict(nome=i.nome.decode(), classe=i.classe, tipo=i.tipo, w=i.larghezza, voci=i.profondita, posto=i.posto,
                                  derivato=i.derivato))
        self.h = {(x['classe'], x['nome']): h for h, x in enumerate(self.info)}

    def chiudi(self):
        L.fnxrt_chiudi(self.r)
        self.r = None

    def _(self, e):
        if e:
            raise Errore(e, L.fnxrt_errore(self.r).decode(errors='replace'))

    def carica(self): self._(L.fnxrt_carica(self.r))
    def imposta(self, n): self._(L.fnxrt_imposta(self.r, 0, n))
    def ciclo(self): return L.fnxrt_ciclo(self.r)
    def in_coda(self): return L.fnxrt_gruppi_in_coda(self.r)
    def scarta(self): self._(L.fnxrt_scarta_gruppi(self.r))

    def leggi(self, classe, nome, voce=0, n=1):
        h = self.h[classe, nome]
        p = parole(self.info[h]['w'])
        d = (u32 * (p * n + 1))(*[0xdeadbeef] * (p * n + 1))      # chi chiama può dare memoria sporca
        self._(L.fnxrt_leggi(self.r, h, voce, n, d))
        assert d[p * n] == 0xdeadbeef, 'scrive oltre la fine'
        v = [da_parole(d, p, i * p) for i in range(n)]
        return v if self.info[h]['tipo'] == MEMORIA else v[0]

    def deposita(self, cose):
        """[(nome, voce, [valori])], nell'ordine"""
        d = (Dep * max(len(cose), 1))()
        vivi = []
        for x, (nome, voce, valori) in zip(d, cose):
            h = self.h[STATO, nome]
            p = parole(self.info[h]['w'])
            b = (u32 * (p * len(valori) + 1))()
            for i, v in enumerate(valori):
                b[p * i:p * i + p] = in_parole(v, p)
            vivi.append(b)
            x.h, x.voce, x.n, x.val = h, voce, len(valori), C.cast(b, U32P)
        self._(L.fnxrt_deposita(self.r, d, len(cose)))

    def ingresso(self, nome, v):
        h = self.h[INGRESSO, nome]
        self._(L.fnxrt_ingresso(self.r, h, in_parole(v, parole(self.info[h]['w']))))

    def corri(self, n, maschera=0, banco=None):
        """(codice, fatti, fermata, parola)"""
        e = Esito()
        r = L.fnxrt_corri(self.r, n, maschera, C.byref(banco) if banco else None, C.byref(e))
        return r, e.fatti, e.fermata, e.parola

    def fotografa(self):
        f = C.c_void_p()
        self._(L.fnxrt_fotografa(self.r, C.byref(f)))
        return f

    def ripristina(self, f): self._(L.fnxrt_ripristina(self.r, f))
    def salva(self, f, file): self._(L.fnxrt_foto_salva(self.r, f, file.encode()))

    def foto_da(self, file):
        f = C.c_void_p()
        self._(L.fnxrt_foto_leggi(self.r, file.encode(), C.byref(f)))
        return f
