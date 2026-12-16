"""Prove delle prove di T5 (CONFRONTO-VERILATOR.md S5), su PicoRV32 con il banco e i due Verilator della fase 1.

Ogni guasto deve fermare il confronto con Verilator, con il nome e il ciclo giusti; senza guasti la corsa passa:
(a) un bit di `reg_pc` cambiato al ciclo 299; (b) un bit di `trap` al ciclo 20 e di `mem_addr` al ciclo 300;
(c) `fronte` senza `valuta` e `valuta` due volte; (d) un registro tolto dallo stato; (e) un'uscita tolta;
(g) una memoria più corta (confronta usa zip); (h) bit accesi oltre la larghezza in un registro e in un'uscita;
(f) 30 istruzioni del programma cambiate dopo `da_file` (seme 1, non NOP, bit 0 del primo campo fra v, k, b, a), una
per corsa da 400 cicli: almeno SOGLIA `Differenza`, le altre senza differenze o con un errore del modello.

Uso (da fase2/): venv/python modello/test/test_confronto_verilator.py [--lavoro DIR]
"""
import argparse
import os
import random
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
import confronto_verilator as CV  # noqa: E402
from confronto import Differenza  # noqa: E402
from modello_rif import ErroreModello  # noqa: E402

CICLI = 400
SEME, N_ISTR = 1, 30
SOGLIA = 10            # 70% delle 14 Differenza della prima corsa con Verilator (16/12, MISURATO: 14 / 6 / 10)


class Guasta(CV.ModelloComeInterprete):
    """adattatore con un guasto sui valori: (tipo, nome, ciclo, bit)."""
    guasto = None

    def __init__(self, f, m):
        super().__init__(f, m)
        self.k = 0

    def valuta(self):
        u = super().valuta()
        tipo, nome, ciclo, bit = self.guasto
        if tipo == 'uscita' and self.k == ciclo:
            u[nome] ^= 1 << bit
        return u

    def stato(self):
        s = super().stato()
        tipo, nome, ciclo, bit = self.guasto
        if tipo == 'registro' and self.k == ciclo:
            s[nome] ^= 1 << bit
        self.k += 1
        return s


class MemoriaCorta(CV.ModelloComeInterprete):
    def __init__(self, f, m):
        super().__init__(f, m)
        self.m = _Cambia(m, lambda s: s['memorie'].__setitem__('cpuregs', s['memorie']['cpuregs'][:16]))


class BitAlti(CV.ModelloComeInterprete):
    def __init__(self, f, m):
        super().__init__(f, m)
        self.m = _Cambia(m, lambda s: s['registri'].__setitem__('reg_pc', s['registri']['reg_pc'] | 1 << 32))


class UscitaAlta(CV.ModelloComeInterprete):
    def __init__(self, f, m):
        super().__init__(f, m)
        self.m = _Cambia(m, lambda s: s['uscite'].__setitem__('trap', s['uscite']['trap'] | 2))


class MemoriaAlta(CV.ModelloComeInterprete):
    def __init__(self, f, m):
        super().__init__(f, m)

        def alza(s):
            s['memorie']['cpuregs'] = [s['memorie']['cpuregs'][0] | 1 << 32] + list(s['memorie']['cpuregs'][1:])
        self.m = _Cambia(m, alza)


class _Cambia:
    def __init__(self, m, fn):
        self.m, self.fn = m, fn

    def scrivi_ingressi(self, v):
        self.m.scrivi_ingressi(v)

    def vcycle(self):
        s = self.m.vcycle()
        self.fn(s)
        return s


class SenzaRegistro(CV.ModelloComeInterprete):
    def __init__(self, f, m):
        super().__init__(f, m)
        self.m = _Togli(m, 'registri', 'reg_pc')


class SenzaUscita(CV.ModelloComeInterprete):
    def __init__(self, f, m):
        super().__init__(f, m)
        self.m = _Togli(m, 'uscite', 'trap')


class _Togli:
    """una macchina che perde un nome nel risultato del Vcycle."""

    def __init__(self, m, dove, nome):
        self.m, self.dove, self.nome = m, dove, nome

    def scrivi_ingressi(self, v):
        self.m.scrivi_ingressi(v)

    def vcycle(self):
        s = self.m.vcycle()
        del s[self.dove][self.nome]
        return s


def deve(cosa, fn, tipo, *parole):
    try:
        fn()
    except tipo as e:
        if all(p in str(e) for p in parole):
            print(f'preso     {cosa}: {str(e)[:110]}')
            return
        raise AssertionError(f'{cosa}: errore senza {parole}: {e}')
    raise AssertionError(f'{cosa}: NON preso')


def guasti_valori(pronto, p):
    def con(g):
        cls = type('G', (Guasta,), {'guasto': g})
        return lambda: CV.corri(pronto, p, CICLI, cls)
    deve('(a) bit 0 di reg_pc al ciclo 299', con(('registro', 'reg_pc', 299, 0)), Differenza, 'ciclo 299', 'reg_pc')
    deve('(b) bit 0 di trap al ciclo 20', con(('uscita', 'trap', 20, 0)), Differenza, 'ciclo 20', 'uscita trap')
    deve('(b) bit 4 di mem_addr al ciclo 300', con(('uscita', 'mem_addr', 300, 4)), Differenza, 'ciclo 300',
         'uscita mem_addr')
    deve('(d) reg_pc tolto dallo stato', lambda: CV.corri(pronto, p, CICLI, SenzaRegistro), CV.ErroreAdattatore,
         'copertura', 'reg_pc')
    deve('(e) trap tolta dalle uscite', lambda: CV.corri(pronto, p, CICLI, SenzaUscita), CV.ErroreAdattatore,
         'uscite', 'trap')
    deve('(g) cpuregs con 16 voci invece di 32', lambda: CV.corri(pronto, p, CICLI, MemoriaCorta),
         CV.ErroreAdattatore, 'cpuregs', '16 voci')
    deve('(h) bit 32 di reg_pc acceso', lambda: CV.corri(pronto, p, CICLI, BitAlti), CV.ErroreAdattatore,
         'reg_pc', 'oltre la larghezza')
    deve('(h) bit 1 di trap acceso', lambda: CV.corri(pronto, p, CICLI, UscitaAlta), CV.ErroreAdattatore,
         'trap', 'oltre la larghezza')
    deve('(h) bit 32 di cpuregs[0] acceso', lambda: CV.corri(pronto, p, CICLI, MemoriaAlta), CV.ErroreAdattatore,
         'cpuregs', 'oltre la larghezza')
    import veloce
    a = CV.ModelloComeInterprete(pronto['fnx'], veloce.Macchina(p))
    deve('(c) fronte senza valuta', a.fronte, CV.ErroreAdattatore, 'fronte senza valuta')
    a.imposta(pronto['banco']().ingressi(0))
    a.valuta()
    deve('(c) valuta due volte', a.valuta, CV.ErroreAdattatore, 'due volte')


def guasti_programma(pronto, p):
    r = random.Random(SEME)
    cand = [(fc, j) for fc in sorted(p.core) for j, x in enumerate(p.core[fc]['prog']) if x[1] != 'NOP']
    scelte = r.sample(cand, N_ISTR)
    conti = {'Differenza': 0, 'ErroreModello': 0, 'nessuna': 0}
    for fc, j in scelte:
        prog = p.core[fc]['prog']
        vecchia = prog[j]
        ciclo, nome, val, testo = vecchia
        campo = next(c for c in ('v', 'k', 'b', 'a') if c in val)
        prog[j] = (ciclo, nome, dict(val, **{campo: val[campo] ^ 1}), testo + ' (guasto)')
        try:
            CV.corri(pronto, p, CICLI)
            conti['nessuna'] += 1
        except Differenza:
            conti['Differenza'] += 1
        except ErroreModello:
            conti['ErroreModello'] += 1
        finally:
            prog[j] = vecchia
    print(f'(f) {N_ISTR} istruzioni cambiate (seme {SEME}, {CICLI} cicli): {conti}')
    return conti


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--lavoro', default='/tmp/confronto_verilator/test')
    a = a.parse_args()
    pronto = CV.prepara_pico(a.lavoro)
    p, info = CV.compila_programma(pronto['fnx'])
    r, _b, _m = CV.corri(pronto, p, CICLI)
    print(f'senza guasti: {r["cicli"]} cicli uguali, hash {r["hash_finale"]} (k {info["k"]}, VCPL {info["vcpl"]})')
    guasti_valori(pronto, p)
    conti = guasti_programma(pronto, p)
    if conti['Differenza'] < SOGLIA:
        print(f'ERRORE: {conti["Differenza"]} Differenza, meno della soglia {SOGLIA}')
        return 1
    r, _b, _m = CV.corri(pronto, p, CICLI)         # il programma è tornato quello di prima
    print(f'test_confronto_verilator: tutti i guasti presi; dopo i guasti la corsa senza guasti passa ({r["hash_finale"]})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
