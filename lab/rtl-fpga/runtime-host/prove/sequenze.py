"""Azioni a caso sulla libreria con la macchina finta sotto, e le stesse sul riferimento: dopo ognuna tutto deve essere uguale."""
import os
import random
import tempfile

import finta
import lib
from lib import EARGOMENTI, EBANCO, ESTATO, OK

FERMI, FLUSSO, REATTIVO = range(3)


class Banco:
    """Un banco di prova con una memoria: ogni chiamata consuma numeri a caso, quindi un gruppo perso o chiesto due volte si vede."""

    def __init__(self, chip, seme):
        self.c, self.r = chip, random.Random(seme)
        self.dati, self.falliti = {}, {}        # ciclo -> ingressi dati; ciclo -> che errore, finché l'ultima risposta è un errore
        self.err_in, self.err_out, self.largo = set(), set(), set()     # cicli in cui sbaglia, una volta sola
        self.prossimo = 0                       # il ciclo che la libreria deve chiedere
        self.viste = 0                          # quello delle prossime uscite
        self.consegne, self.reattivo, self.modo = [], False, FERMI
        self.dentro = None                      # funzione chiamata da dentro il banco
        self.errori = []
        self.usa_uscite = True
        self.F = (lib.F_GRUPPO(self.sicura(self.ingressi)), lib.F_BUSCITE(self.sicura(self.uscite)))

    def sicura(self, fa):
        def f(_x, *a):
            try:
                return fa(*a)
            except BaseException as e:          # come nella macchina finta
                self.errori.append(repr(e))
                return 1
        return f

    def memoria(self):
        return self.r.getstate(), dict(self.dati), dict(self.falliti), self.prossimo

    def rimetti(self, m):
        self.r.setstate(m[0])
        self.dati, self.prossimo = dict(m[1]), m[3]
        self.falliti = dict.fromkeys(m[2], "l'errore era nella fotografia")

    def struttura(self, modo):
        self.modo, self.consegne = modo, []
        b = lib.Banco(x=None, reattivo=modo == REATTIVO)
        if modo != FERMI:
            b.ingressi = self.F[0]
        if self.usa_uscite:
            b.uscite = self.F[1]
        self.viste = None
        return b

    def ingressi(self, k, val):
        assert k == self.prossimo, f'chiesto il ciclo {k}, doveva essere {self.prossimo}'
        if self.modo == REATTIVO and self.usa_uscite and self.viste is not None:
            assert self.viste == k, f'chiesto {k} prima delle uscite di {k - 1}'
        if self.dentro:
            self.dentro()
        n = sum(lib.parole(w) for w in self.c.ingressi.values())
        assert not any(val[:n]), 'il posto non arriva a 0'
        p, v = 0, {}
        for nome, w in self.c.ingressi.items():
            v[nome] = self.r.choice([0, (1 << w) - 1, self.r.getrandbits(w), self.r.getrandbits(w)])
            lib.metti(val, p, v[nome], lib.parole(w))
            p += lib.parole(w)
        if k in self.err_in:
            self.err_in.discard(k)
            self.falliti[k] = 'la funzione degli ingressi ha dato errore'
            return 7
        if k in self.largo and any(w % 32 for w in self.c.ingressi.values()):
            self.largo.discard(k)
            nome, w = self.r.choice([(n, w) for n, w in self.c.ingressi.items() if w % 32])
            p = sum(lib.parole(x) for x in list(self.c.ingressi.values())[:list(self.c.ingressi).index(nome) + 1]) - 1
            val[p] |= 1 << self.r.randint(w % 32, 31)
            self.falliti[k] = f'ingresso {nome}: bit accesi sopra la larghezza {w}'
            return 0
        self.falliti.pop(k, None)
        self.dati[k] = v
        self.prossimo = k + 1
        return 0

    def uscite(self, k, val):
        if self.viste is not None:
            assert k == self.viste, f'uscite di {k}, dovevano essere di {self.viste}'
        self.viste = k + 1
        if self.dentro:
            self.dentro()
        v, p = {}, 0
        for (n, x), s in zip(self.c.uscite.items(), self.c.arriva):
            if s:
                v[n] = lib.da_parole(val, lib.parole(x['w']), p)
                p += lib.parole(x['w'])
        self.consegne.append((k, v))
        return 5 if k in self.err_out else 0


def attesa(rif, banco, n, maschera, pezzo):
    """Che cosa deve dare una corsa, ciclo per ciclo, senza coda e senza anticipo: (codice, fatti, fermata, parola, consegne, rotta)"""
    fatti, parola, cons = 0, -1, []
    while fatti < n:
        k = rif.j
        if banco.modo != FERMI and k in banco.falliti:
            return EBANCO, fatti, int(fatti > 0 and parola & maschera != 0), parola if rif.c.condizioni else -1, cons, fatti % pezzo != 0
        parola = rif.ciclo((rif.fermi or {}) if banco.modo == FERMI else banco.dati[k])
        fatti += 1
        if banco.usa_uscite:
            cons.append((k, {n: rif.uscite[n] for (n, _x), s in zip(rif.c.uscite.items(), rif.c.arriva) if s}))
            if k in banco.err_out:
                return EBANCO, fatti, int(parola & maschera != 0), parola if rif.c.condizioni else -1, cons, True
        if parola & maschera:
            return OK, fatti, 1, parola, cons, False
    return OK, fatti, 0, parola if rif.c.condizioni and fatti else -1, cons, False


class Prova:
    def __init__(self, seme, alternata, cartella, avviso=''):
        self.r = r = random.Random(seme)
        self.c = finta.Chip(r, alternata)
        self.nome = os.path.join(cartella, 'p')
        self.c.scrivi(self.nome)
        self.f = finta.Finta(self.c, random.Random(seme + 1), avviso)
        self.rt = lib.Rt(self.nome, self.f.strada)
        self.pulita_apertura()
        self.rif = finta.Riferimento(self.c)
        self.b = Banco(self.c, seme + 2)
        self.rotta, self.rif.fermi, self.pezzo, self.foto = False, None, 65536, []
        self.conta = {}
        self.cartella = cartella
        try:
            self.rt.carica()
        except lib.Errore:
            self.rt.chiudi()
            raise

    def pulita_apertura(self):
        self.f.controlla()
        assert self.f.chiamate == 1 and self.f.aperto, 'la strada deve ricevere il programma, e nient\'altro'

    def chiudi(self):
        for f in self.foto:
            lib.L.fnxrt_foto_libera(f[0])
        self.rt.chiudi()

    # ------------------------------------------------------------------ confronto di tutto
    def uguale(self):
        self.pulita()
        rt, rif, c = self.rt, self.rif, self.c
        assert rt.ciclo() == rif.j, f'ciclo {rt.ciclo()}, doveva essere {rif.j}'
        for n in c.registri:
            assert (v := rt.leggi(lib.STATO, n)) == rif.registro(n), f'registro {n}: {v:#x}, doveva essere {rif.registro(n):#x}'
        for n in c.pacchi:
            assert rt.leggi(lib.STATO, n) == rif.registro(n), f'parte {n}'
        for n, x in c.memorie.items():
            assert rt.leggi(lib.STATO, n, 0, x['profondita']) == rif.it.M[rif.id_mem[n]], f'memoria {n}'
        for n in c.uscite:
            if rif.j:
                assert (v := rt.leggi(lib.USCITA, n)) == rif.uscite[n], f'uscita {n}: {v:#x}, doveva essere {rif.uscite[n]:#x}'
            else:
                self.deve(ESTATO, lambda: rt.leggi(lib.USCITA, n))
        self.pulita()

    def pulita(self):
        self.f.controlla()
        assert not self.b.errori, self.b.errori[0]

    def deve(self, codice, fa, testo=''):
        prima = self.f.chiamate
        try:
            fa()
        except lib.Errore as e:
            assert e.codice == codice, f'codice {e}, doveva essere {codice}'
            assert e.testo and testo in e.testo, f'testo dell\'errore: "{e.testo}"'
        else:
            raise AssertionError(f'riuscita, doveva dare {codice}')
        assert self.f.chiamate == prima, 'un errore di chi chiama ha toccato la macchina'

    # ------------------------------------------------------------------ azioni
    def valore(self, w):
        r = self.r
        return r.choice([0, 1, (1 << w) - 1, 1 << (w - 1), r.getrandbits(w), r.getrandbits(w)])

    def deposita(self):
        r, c, cose = self.r, self.c, []
        nomi = [n for n in c.registri if n not in c.nomi.values()] + list(c.pacchi) + list(c.memorie)
        for _ in range(r.choice([1, 1, 2, 4, 8])):
            n = r.choice(nomi)
            if n in c.memorie:
                x = c.memorie[n]
                da = r.randrange(x['profondita'])
                cose.append((n, da, [self.valore(x['w']) for _ in range(r.randint(0, x['profondita'] - da))]))
            elif n in c.registri:
                v = self.valore(c.registri[n]['w'])
                dentro = [x for x in c.pacchi.values() if x['registro'] == n]
                if dentro:                      # i bit di un pacco che non sono di nessuno restano a 0
                    v &= sum((1 << x['w']) - 1 << x['bit'] for x in dentro)
                cose.append((n, 0, [v]))
            else:
                x = c.pacchi[n]
                cose.append((n, 0, [self.valore(x['w'])]))
                fratelli = [m for m, y in c.pacchi.items() if y['registro'] == x['registro'] and m != n]
                if fratelli and r.random() < .6:                    # due parti dello stesso registro nello stesso gruppo
                    m = r.choice(fratelli)
                    cose.append((m, 0, [self.valore(c.pacchi[m]['w'])]))
        self.rt.deposita(cose)
        self.rif.deposita(cose)

    def ingressi_fermi(self, tutti=True):
        nomi = list(self.c.ingressi)
        nuovi = dict(self.rif.fermi or {})
        for n in nomi:
            if tutti or n not in nuovi or self.r.random() < .5:
                nuovi[n] = self.valore(self.c.ingressi[n])
                self.rt.ingresso(n, nuovi[n])
        self.rif.fermi = nuovi

    def corri(self, n=None, modo=None, maschera=None):
        r, rt, b = self.r, self.rt, self.b
        modo = r.choice([FERMI, FLUSSO, FLUSSO, REATTIVO]) if modo is None else modo
        n = r.choice([0, 1, 1, 2, 3, 5, 9, 20]) if n is None else n
        tutte = (1 << len(self.c.condizioni)) - 1
        maschera = r.choice([0, tutte, r.getrandbits(16) & tutte]) if maschera is None else maschera
        b.usa_uscite = r.random() < .8
        if r.random() < .1:
            self.pezzo = r.randint(1, 6)
            rt.imposta(self.pezzo)
        if modo == FERMI and n:
            if rt.in_coda():
                if r.random() < .5:
                    assert rt.corri(n, maschera)[:2] == (ESTATO, 0), 'una corsa ferma con gruppi in coda è partita'
                    self.pulita()
                rt.scarta()
                b.falliti.clear()               # il banco riparte dal ciclo della macchina
                b.prossimo = self.rif.j
            if self.rif.fermi is None and self.c.ingressi:
                if r.random() < .5:             # tutti meno uno: non basta
                    manca = r.choice(list(self.c.ingressi))
                    for m in self.c.ingressi:
                        if m != manca:
                            rt.ingresso(m, self.valore(self.c.ingressi[m]))
                    e = rt.corri(n, maschera)
                    assert e[:2] == (ESTATO, 0) and f'ingresso {manca}: ' in lib.L.fnxrt_errore(rt.r).decode(), f'senza {manca} è partita: {e}'
                if r.random() < .3:
                    assert rt.corri(n, maschera)[:2] == (ESTATO, 0), 'una corsa ferma senza ingressi è partita'
                self.ingressi_fermi()
            elif r.random() < .5:
                self.ingressi_fermi(False)
            b.prossimo = max(b.prossimo, self.rif.j)
        # senza banco, o con la sola funzione delle uscite
        s = None if modo == FERMI and not b.usa_uscite else b.struttura(modo)
        b.modo = modo
        self.f.lunghe.clear()
        avuto = rt.corri(n, maschera, s)
        self.pulita()
        if modo != FERMI and avuto[1]:
            self.rif.fermi = None
        j0, partite = self.rif.j, sum(self.f.lunghe)
        *vuole, cons, rotta = attesa(self.rif, b, n, maschera, self.pezzo)
        assert avuto == tuple(vuole), f'corsa: codice, cicli, fermata, parola = {avuto}, doveva essere {tuple(vuole)}: {lib.L.fnxrt_errore(rt.r)}'
        if avuto[0]:
            k = j0 + avuto[1] - 1
            if avuto[1] and b.usa_uscite and k in b.err_out:
                dove = f'banco, uscite del ciclo {k}: la sua funzione ha dato errore'
            else:
                dove = f'banco, ingressi del ciclo {k + 1}: ' + b.falliti[k + 1]
            assert dove in (testo := lib.L.fnxrt_errore(rt.r).decode()), testo
        if s is not None and b.usa_uscite:
            assert b.consegne == cons, f'uscite consegnate: {b.consegne}, dovevano essere {cons}'
        assert all(1 <= x <= self.pezzo for x in self.f.lunghe) and partite <= n
        assert not (n and avuto[0] == OK) or partite >= avuto[1]
        if modo == REATTIVO and not vuole[0]:   # il banco è stato chiamato solo per i cicli fatti e per quelli già in coda
            assert b.prossimo >= self.rif.j
        self.conta[('corsa', modo, avuto[0], rotta)] = self.conta.get(('corsa', modo, avuto[0], rotta), 0) + 1
        if modo == FERMI and n:
            b.prossimo = self.rif.j
        if vuole[0]:
            if rotta:
                self.rotta = True
            else:
                b.falliti.pop(self.rif.j)       # l'errore è stato dato: quel ciclo si richiede
        elif modo != FERMI:
            assert rt.in_coda() == b.prossimo - self.rif.j + (b.prossimo in b.falliti), 'gruppi in coda'
        self.rif_j0 = j0
        return avuto

    def fotografa(self):
        if len(self.foto) == 4:
            lib.L.fnxrt_foto_libera(self.foto.pop(self.r.randrange(4))[0])
        f = self.rt.fotografa()
        assert lib.L.fnxrt_foto_ciclo(f) == self.rif.j
        if self.r.random() < .4:
            file = os.path.join(self.cartella, 'foto')
            self.rt.salva(f, file)
            lib.L.fnxrt_foto_libera(f)
            f = self.rt.foto_da(file)
        self.foto.append((f, self.rif.foto(), self.b.memoria(), self.rt.in_coda()))
        self.conta['foto con coda'] = self.conta.get('foto con coda', 0) + (self.rt.in_coda() > 0)

    def ripristina(self):
        if not self.foto:
            return
        f, stato, banco, coda = self.r.choice(self.foto)
        self.rt.ripristina(f)
        self.rif.rimetti(stato)
        self.rif.fermi = None
        self.b.rimetti(banco)
        self.rotta = False
        assert self.rt.in_coda() == coda

    def carica(self):
        self.rt.carica()
        self.rif.carica()
        self.rif.fermi = None
        self.b.prossimo, self.rotta = 0, False
        self.b.falliti.clear()

    def sbagliate(self):
        """chiamate che devono dare errore e non toccare niente"""
        r, rt, c = self.r, self.rt, self.c
        n = r.choice(list(c.registri))
        w = c.registri[n]['w']
        if n in c.nomi.values():
            self.deve(EARGOMENTI, lambda: rt.deposita([(n, 0, [0])]))
        elif w % 32:
            self.deve(EARGOMENTI, lambda: rt.deposita([(n, 0, [1 << w])]))
        self.deve(EARGOMENTI, lambda: rt.deposita([(n, 0, [0, 0])]))
        self.deve(EARGOMENTI, lambda: rt.leggi(lib.STATO, n, 1))
        assert lib.L.fnxrt_deposita(rt.r, lib.Dep(rt.h[lib.STATO, n], 0, 1, None), 1) == EARGOMENTI, 'deposito senza valori'
        assert rt.corri(1, 0, lib.Banco(x=None, reattivo=1))[0] == EARGOMENTI, 'reattivo senza la funzione degli ingressi'
        val = (lib.u32 * 4)()
        for h in [-1, len(rt.info)] + [rt.h[lib.INGRESSO, m] for m in c.ingressi]:         # numeri che non ci sono, o di un'altra cosa
            assert lib.L.fnxrt_leggi(rt.r, h, 0, 1, val) == EARGOMENTI
            assert lib.L.fnxrt_deposita(rt.r, lib.Dep(h, 0, 1, val), 1) == EARGOMENTI
        for h in [-1, len(rt.info), rt.h[lib.STATO, n]] + [rt.h[lib.USCITA, m] for m in c.uscite]:
            assert lib.L.fnxrt_ingresso(rt.r, h, val) == EARGOMENTI
        for m in c.uscite:
            assert lib.L.fnxrt_deposita(rt.r, lib.Dep(rt.h[lib.USCITA, m], 0, 1, val), 1) == EARGOMENTI
        assert rt.corri(1, 1 << len(c.condizioni))[0] == (EARGOMENTI if len(c.condizioni) < 16 else OK)
        for m, x in c.memorie.items():
            self.deve(EARGOMENTI, lambda: rt.leggi(lib.STATO, m, 1, x['profondita']))
            self.deve(EARGOMENTI, lambda: rt.deposita([(m, x['profondita'], [0])]))
            if x['w'] % 32:
                self.deve(EARGOMENTI, lambda: rt.deposita([(m, 0, [0] * (x['profondita'] - 1) + [1 << x['w']])]))
        for m, x in c.ingressi.items():
            if x % 32:
                self.deve(EARGOMENTI, lambda: rt.ingresso(m, 1 << x))
        self.pulita()

    def passo(self):
        if self.rotta:                          # solo un caricamento o un ripristino
            n = self.r.choice(list(self.c.registri))
            self.deve(ESTATO, self.rt.fotografa, 'dopo un errore del banco serve fnxrt_carica o fnxrt_ripristina')
            for fa in (lambda: self.rt.leggi(lib.STATO, n), lambda: self.rt.deposita([]), self.rt.fotografa, self.rt.scarta):
                self.deve(ESTATO, fa)
            assert self.rt.corri(1)[0] == ESTATO and self.rt.in_coda() == 0
            for m, w in self.c.ingressi.items():
                self.deve(ESTATO, lambda: self.rt.ingresso(m, 0))
            if self.foto:                       # queste invece vanno in ogni condizione
                file = os.path.join(self.cartella, 'rotta')
                self.rt.salva(self.foto[0][0], file)
                lib.L.fnxrt_foto_libera(self.rt.foto_da(file))
            self.r.choice([self.carica, self.ripristina] if self.foto else [self.carica])()
        else:
            pesi = [10, 5, 12 if self.rt.in_coda() else 2, 3, .5, 1, 1]
            self.r.choices([self.corri, self.deposita, self.fotografa, self.ripristina, self.carica, self.sbagliate, self.ingressi_se],
                           pesi)[0]()
        if not self.rotta:
            self.uguale()

    def ingressi_se(self):
        if self.c.ingressi:
            self.ingressi_fermi()

    def errori_del_banco(self):
        """semina errori del banco nei prossimi cicli"""
        r, b, j = self.r, self.b, self.rif.j
        for insieme in (b.err_in, b.largo, b.err_out):
            insieme.clear()
            if r.random() < .5:
                insieme.update(j + r.randint(0, 25) for _ in range(r.randint(1, 3)))


def sequenza(seme, passi, errori=False):
    with tempfile.TemporaryDirectory() as t:
        p = Prova(seme, seme % 2 == 1, t, 'un avviso\nun altro' if seme % 3 == 0 else '')
        try:
            assert lib.L.fnxrt_avvisi(p.rt.r) == (b'un avviso\nun altro' if seme % 3 == 0 else b'')
            p.uguale()
            for i in range(passi):
                if errori and i % 4 == 0:
                    p.errori_del_banco()
                p.passo()
            return p.conta, len(p.c.nomi)
        except BaseException as e:
            raise AssertionError(f'seme {seme}, passo {locals().get("i")}: {e}') from e
        finally:
            p.chiudi()
