"""Prova delle prove: ogni guasto messo apposta nel modello (`modello_rif.py`) deve far fallire almeno una prova.

`isa.py` non ha guasti qui: le sue prove sono in `test_isa.py` (anche con tabelle rotte apposta).

Regola del progetto: nessuna prova senza un errore che prenderebbe. Ogni guasto è una sostituzione di testo nel
sorgente; il modulo guasto si carica a parte e le prove di `test_modello.py` girano su di lui.

Uso: python3 test/test_guasti.py   (dalla cartella motore/). Esce con 1 se un guasto passa inosservato.
"""
import os
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..'))
import test_modello as T  # noqa: E402

SORGENTE = open(os.path.join(QUI, '..', 'modello_rif.py')).read()

GUASTI = {
    'riporto della somma perso': ("scrivi(fc, v['rd'], s & M16, s >> 16,", "scrivi(fc, v['rd'], s & M16, 0,"),
    'prestito al rovescio': ("1 if a < b + bi else 0", "1 if a > b + bi else 0"),
    'ADDC senza riporto in ingresso': ("(leggi_c(fc, v['c'], ciclo, chi) if nome == 'ADDC' else 0)", "0"),
    'latenza L - 1': ("vis = ciclo + L\n", "vis = ciclo + L - 1\n"),
    'lettura in volo non controllata': ("if x and x[0] <= ciclo < x[1]:", "if False:"),
    'doppio effetto non controllato': ("if x and x[1] > ciclo:", "if False:"),
    'VCPL non controllato (registri)': ("if visibile > p.vcpl:", "if False:"),
    'VCPL non controllato (LST)': ("if vis > p.vcpl:\n                        raise ErroreModello(f'{chi}: effetto visibile al ciclo {vis}, dopo VCPL = {p.vcpl}')\n                    mem_volo",
                                  "if False:\n                        pass\n                    mem_volo"),
    'SRA senza segno': ("a = a - 0x10000 if a & 0x8000 else a\n                    scrivi(fc, v['rd'], (a >> v['k'])",
                        "a = a\n                    scrivi(fc, v['rd'], (a >> v['k'])"),
    'FSHR con le parole scambiate': ("(((g('b') << 16) | g('a')) >> v['k'])", "(((g('a') << 16) | g('b')) >> v['k'])"),
    'SLICE con un bit in più': ("& ((1 << v['w']) - 1), 0,", "& ((2 << v['w']) - 1), 0,"),
    'MUX al rovescio': ("a if c & 1 else b", "b if c & 1 else a"),
    'SLTS senza segno': ("b = b - 0x10000 if b & 0x8000 else b\n", "b = b\n"),
    'LUT con c e d scambiati': ("(c if idx & 4 else ~c)\n                                    & (d if idx & 8 else ~d)",
                                "(d if idx & 4 else ~d)\n                                    & (c if idx & 8 else ~c)"),
    'LUT senza maschera a 16 bit': ("                    out &= M16\n", ""),
    'invio in volo dal ciclo di emissione': ("scrivi((f, v['core']), v['rd'], val, 0, ciclo + 1, c + 1, chi)",
                                             "scrivi((f, v['core']), v['rd'], val, 0, ciclo, c + 1, chi)"),
    'ingresso senza C = 0': ("                    self.C[(f, c)][r] = 0\n            self.scritti.add(n)",
                             "            self.scritti.add(n)"),
    'scambio senza C = 0': ("self.V[(f, c)][r], self.C[(f, c)][r] = caselle[k], 0", "self.V[(f, c)][r] = caselle[k]"),
    'core ripetuto accettato': ("            if fc in self.core:\n                raise ErroreModello(f'core {fc} ripetuto')\n", ""),
    'valore iniziale fuori 16 bit': ("intero(v, f'core {fc}: valore iniziale', 0, M16)", "intero(v, f'core {fc}: valore iniziale', 0)"),
    'valore iniziale ripetuto': ("if r in visti:", "if False:"),
    'tipi non controllati': ("if not isinstance(x, int) or isinstance(x, bool):", "if False:"),
    'file binario non contiguo': ("if i != atteso or", "if"),
    'istruzioni in più nel file': ("if atteso != len(tutte):", "if False:"),
    'posti dell host ripetuti': ("if x in host:\n                raise", "if False:\n                raise"),
    'padrone scritto dall host': ("if x in host:\n                    raise", "if False:\n                    raise"),
    'core non nel programma accettato': ("if fc not in self.core:\n            raise ErroreModello(f'core {fc} inesistente",
                                         "if False:\n            raise ErroreModello(f'core {fc} inesistente"),
    'SEND verso un core non nel programma': ("if nome == 'SEND' and (fc[0], val['core']) not in self.core:", "if False:"),
    'ingressi non scritti accettati': ("        if mancano:", "        if False:"),
    'macchina riparte dopo un errore': ("        if self.rotta:\n", "        if False:\n"),
    'F oltre 8': ("TETTI = {'F': 8,", "TETTI = {'F': None,"),
    'MULH come MUL': ("(g('a') * g('b')) >> 16", "(g('a') * g('b')) & M16"),
    'LST ignora il predicato': ("if pr & 1:", "if True:"),
    'LLD nella finestra non controllata': ("if primo <= ciclo < visibile:", "if False:"),
    'rete senza giro del toro': ("('x', (xd - x) % p.NX)", "('x', abs(xd - x))"),
    'rete in y prima di x': ("(('x', (xd - x) % p.NX), ('y', (yd - y) % p.NY))", "(('y', (yd - y) % p.NY), ('x', (xd - x) % p.NX))"),
    'collisioni non controllate': ("if k in collegamenti:", "if False:"),
    'due arrivi non controllati': ("if ka in arrivi:", "if False:"),
    'arrivo visibile subito': ("ciclo + 1, c + 1, chi)", "ciclo + 1, c, chi)"),
    'scambio non consegnato': ("self.V[(f, c)][r], self.C[(f, c)][r] = caselle[k], 0", "pass"),
    'copie non controllate': ("if self._valore(n, d['w'], copia) != stato['registri'][n]:", "if False:"),
    'casella doppia non controllata': ("if k in caselle_scritte:", "if False:"),
    'bit sopra la larghezza ignorati': ("if v >> w:\n            raise ErroreModello(f'{nome}", "if False:\n            raise ErroreModello(f'{nome}"),
    'ingresso solo parola bassa': ("for i, posti in enumerate(d['parole']):", "for i, posti in enumerate(d['parole'][:1]):"),
    'memoria fuori misura non controllata': ("if ind >= p.W:\n                        raise ErroreModello(f'{chi}: indirizzo {ind} fuori dalla memoria locale ({p.W} parole)')\n                    # basta",
                                             "if False:\n                        raise ErroreModello('')\n                    # basta"),
    'NOP lungo 1': ("ciclo += val['n'] if nome == 'NOP' else 1", "ciclo += 1"),
    'GETC legge il valore': ("scrivi(fc, v['rd'], leggi_c(fc, v['a'], ciclo, chi), 0,", "scrivi(fc, v['rd'], g('a') & 1, 0,"),
    'sha del binario non controllato': ("if not isinstance(doc, dict) or doc.get('bin_sha256') != hashlib.sha256(dati).hexdigest():",
                                        "if not isinstance(doc, dict):"),
    'scrivi_file senza controllo': ("    Programma(doc, istruzioni, tab, images)\n    doc = json.loads", "    doc = json.loads"),
    'chiavi JSON ripetute accettate': ("        if k in d:\n            raise ErroreModello(f'chiave", "        if False:\n            raise ErroreModello(f'chiave"),
    'file illeggibile come errore grezzo': ("except (OSError, ValueError, RecursionError) as e:", "except ZeroDivisionError as e:"),
    'coordinate non intere': ("fc = (intero(f, 'fpga', 0), intero(c, 'core', 0))", "fc = (f, c)"),
    'inizio non intero': ("i = intero(voce['inizio'], 'inizio', 0)", "i = voce['inizio']"),
    'interruzione non ferma la macchina': ("            self.rotta = f'Vcycle {self.k}: interrotto da", "            pass  # f'Vcycle {self.k}: interrotto da"),
    'finestra LST corta di un ciclo': ("mem_volo[(fc, ind)] = (ciclo + 1, vis)", "mem_volo[(fc, ind)] = (ciclo + 1, vis - 1)"),
    'finestra LST lunga di un ciclo': ("mem_volo[(fc, ind)] = (ciclo + 1, vis)", "mem_volo[(fc, ind)] = (ciclo + 1, vis + 1)"),
    'SET con riporto 1': ("scrivi(fc, v['rd'], v['v'], 0, ciclo + 1, vis, chi)", "scrivi(fc, v['rd'], v['v'], 1, ciclo + 1, vis, chi)"),
    'SEND con riporto 1': ("scrivi((f, v['core']), v['rd'], val, 0, ciclo + 1, c + 1, chi)",
                           "scrivi((f, v['core']), v['rd'], val, 1, ciclo + 1, c + 1, chi)"),
    'core oltre F accettato': ("intero(voce['fpga'], 'fpga', 0, self.F - 1)", "intero(voce['fpga'], 'fpga', 0)"),
    'parole per voce non controllate': ("if ppv != (w + 15) // 16:", "if False:"),
    'collisioni fra FPGA diverse': ("k = (c, f, y * p.NX + x, direz)", "k = (c, y * p.NX + x, direz)"),
    'W senza tetto': ("'R': 2048, 'W': 32768}", "'R': 2048, 'W': None}"),
    'registro iniziale non controllato': ("            for r, v in voce['init']:\n                self._registro(r)\n",
                                          "            for r, v in voce['init']:\n"),
    'XSEND a 8 bit': ("effetti[vis].append(('x', fc, v['slot'], val))", "effetti[vis].append(('x', fc, v['slot'], val & 0xFF))"),
    'isa booleano accettato': ("if type(doc.get('isa')) is not int or doc['isa'] not in (1, 101):", "if doc.get('isa') not in (1, 101):"),
    'tabella non copiata': ("            tabella = list(tabella)  ", "            tabella = tabella  "),
    'sovrapposizione delle memorie non controllata': ("and altra['base'] < base + ppv * prof:", "and False:"),
}


def carica_guasto(nome, vecchio, nuovo):
    assert SORGENTE.count(vecchio) == 1, f'guasto "{nome}": il testo da cambiare compare {SORGENTE.count(vecchio)} volte'
    mod = types.ModuleType('modello_guasto')
    mod.__file__ = os.path.join(QUI, '..', 'modello_rif.py')
    exec(compile(SORGENTE.replace(vecchio, nuovo), 'modello_guasto', 'exec'), mod.__dict__)
    return mod


def prove():
    return [f for n, f in vars(T).items() if n.startswith('prova_')]


def main():
    # senza guasti tutte le prove passano
    for f in prove():
        f()
    persi = []
    for nome, (vecchio, nuovo) in GUASTI.items():
        T.MOD = carica_guasto(nome, vecchio, nuovo)
        preso = False
        for f in prove():
            try:
                f()
            except Exception:            # qualsiasi fallimento (assert o errore del modello) prende il guasto
                preso = True
                break
        T.MOD = T.modello_rif
        print(('preso    ' if preso else 'NON PRESO'), nome)
        if not preso:
            persi.append(nome)
    if persi:
        print(f'test_guasti: {len(persi)} guasti non presi: {persi}')
        sys.exit(1)
    print(f'test_guasti: {len(GUASTI)} guasti, tutti presi')


if __name__ == '__main__':
    main()
