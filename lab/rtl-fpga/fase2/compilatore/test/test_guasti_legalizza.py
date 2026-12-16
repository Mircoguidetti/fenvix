"""Prova delle prove della legalizzazione: ogni guasto messo apposta in `legalizza.py` deve far fallire almeno una
prova di `test_legalizza.py` (regola del progetto: nessuna prova senza un errore che prenderebbe).

Uso: python3 test/test_guasti_legalizza.py   (dalla cartella compilatore/). Esce con 1 se un guasto passa.
"""
import os
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_legalizza as T  # noqa: E402

SORGENTE = open(os.path.join(QUI, '..', 'legalizza.py')).read()

GUASTI = {
    'riporto perso nella somma': ("else self.emetti('ADDC', a=a[i], b=b[i], c=t)\n            out.append(t)",
                                  "else self.emetti('ADD', a=a[i], b=b[i])\n            out.append(t)"),
    'prestito perso nel confronto': ("else self.emetti('SUBB', a=a[i], b=b[i], c=t)\n        return self.emetti('GETC'",
                                     "else self.emetti('SUB', a=a[i], b=b[i])\n        return self.emetti('GETC'"),
    'maschera dimenticata': ("return a if w == 16 else self.SLICE(a, 0, w)", "return a"),
    'FSHR con le parole scambiate': ("return self.emetti('FSHR', a=a, b=b, k=k)",
                                     "return self.emetti('FSHR', a=b, b=a, k=k)"),
    'stadio dello spostamento saltato': ("        for j in range(J):\n", "        for j in range(1, J):\n"),
    's >= w non controllato': ("        if pezzi:\n", "        if False:\n"),
    'segno non rovesciato': ("seg = self.k(1 << ((ws[0] - 1) % 16))", "seg = self.k(0)"),
    'shrs senza segno esteso': ("x[-1] = self.SRA(self.SHL(x[-1], 16 - wt), 16 - wt)", "pass"),
    'indirizzo fuori misura non controllato': ("        if P < (1 << wA):\n", "        if False:\n"),
    'lettura fuori misura non azzerata': ("out.append(x if dentro is None else self.MUX(dentro, x, self.Z))",
                                          "out.append(x)"),
    'scrittura fuori misura non fermata': ("pred = e if dentro is None else self.AND(e, dentro)", "pred = e"),
    'indirizzo fuori misura non portato a 0': ("a0 = A[0] if dentro is None else self.MUX(dentro, A[0], self.Z)",
                                               "a0 = A[0]"),
    'ordine delle memw rovesciato': ("for en, ind, dato in d['scritture']:",
                                     "for en, ind, dato in reversed(d['scritture']):"),
    'costante piegata male': ("self.costante[fid] = v\n", "self.costante[fid] = v ^ 1\n"),
    'uscita senza copia': ("[senza_stato(x) for x in self.par[v]]", "list(self.par[v])"),
    'next senza copia': ("[senza_stato(x) for x in self.par[d['next']]]", "list(self.par[d['next']])"),
    'AND con 1...1 piegato male': ("if ka == M16 or a == b:\n            return b",
                                   "if ka == M16 or a == b:\n            return a"),
    'OR con 1...1 piegato male': ("if ka == M16 or kb == M16:\n            return self.k(M16)",
                                  "if ka == M16 or kb == M16:\n            return a"),
    'MULH come MUL': ("v[i + j + 1] = self.emetti('MULH'", "v[i + j + 1] = self.emetti('MUL'"),
    'extract sull ultima parola': ("else self.SHR(x[q], r))", "else self.SHR(x[q], r - 1))"),
    'LST tolte come inutili': ("if d['nome'] == 'LST' or d['rd'] in vivi:", "if d['rd'] in vivi:"),
    'spostamento a sinistra senza la parola sotto': ("out.append(self.FSHR(p(i - q - 1), p(i - q), 16 - r))",
                                                    "out.append(self.SHL(p(i - q), r))"),
    'concat al rovescio': ("reversed(list(zip(P, ws)))", "list(zip(P, ws))"),
    'eq solo sulla prima parola': ("r = e if r is None else self.AND(r, e)", "r = e if r is None else r"),
    'memoria troppo grande accettata': ("if d['profondita'] * n > 32768:", "if d['profondita'] * n > 32769:"),
    'P = 2^wA - 1 senza controllo': ("        if P < (1 << wA):\n", "        if P < (1 << wA) - 1:\n"),
    'AND di costanti': ("return self.k(ka & kb)", "return self.k(ka | kb)"),
    'OR di costanti': ("return self.k(ka | kb)\n        if ka == 0", "return self.k(ka & kb)\n        if ka == 0"),
    'XOR di costanti': ("return self.k(ka ^ kb)", "return self.k(ka | kb)"),
    'SHL di costante': ("return self.k(ka << k)", "return self.k(ka << (k + 1))"),
    'SHR di costante': ("return self.k(ka >> k)", "return self.k(ka >> (k + 1))"),
    'SRA di costante senza segno': ("return self.k(s >> k)", "return self.k(ka >> k)"),
    'FSHR di costanti': ("return self.k(((kb << 16) | ka) >> k)", "return self.k(((kb << 16) | ka) >> (k + 1))"),
    'SLICE di costante senza maschera': ("return self.k((ka >> lo) & ((1 << w) - 1))", "return self.k(ka >> lo)"),
    'SEQ di costanti': ("return self.k(1 if ka == kb else 0)", "return self.k(1 if ka != kb else 0)"),
    'SLTU di costanti': ("return self.k(1 if ka < kb else 0)", "return self.k(1 if ka <= kb else 0)"),
    'MUX con rami uguali': ("        if a == b:\n            return a\n        return self.emetti('MUX'",
                            "        if a == b:\n            return self.Z\n        return self.emetti('MUX'"),
    'AND con 0 piegato male': ("if ka == 0 or kb == 0:\n            return self.Z",
                               "if ka == 0 or kb == 0:\n            return a"),
    'AND con 1...1 a destra piegato male': ("if kb == M16:\n            return a",
                                            "if kb == M16:\n            return b"),
    'OR con 0 a sinistra piegato male': ("if ka == 0 or a == b:\n            return b",
                                         "if ka == 0 or a == b:\n            return a"),
    'OR con 0 a destra piegato male': ("if kb == 0:\n            return a\n        if ka == M16",
                                       "if kb == 0:\n            return b\n        if ka == M16"),
    'x XOR x non 0': ("if a == b:\n            return self.Z\n        if ka == 0",
                      "if a == b:\n            return a\n        if ka == 0"),
    'XOR con 0 a sinistra piegato male': ("if ka == 0:\n            return b\n        if kb == 0:\n"
                                          "            return a\n        return self.emetti('XOR'",
                                          "if ka == 0:\n            return a\n        if kb == 0:\n"
                                          "            return a\n        return self.emetti('XOR'"),
    'XOR con 0 a destra piegato male': ("if kb == 0:\n            return a\n        return self.emetti('XOR'",
                                        "if kb == 0:\n            return b\n        return self.emetti('XOR'"),
    'FSHR con parola alta 0 male': ("return self.SHR(a, k)", "return self.SHR(a, k - 1)"),
    'FSHR con parola bassa 0 male': ("return self.SHL(b, 16 - k)", "return self.SHL(b, 15 - k)"),
    'MUX con condizione costante rovesciato': ("return a if kc & 1 else b", "return b if kc & 1 else a"),
    'SEQ x x non 1': ("if a == b:\n            return self.k(1)", "if a == b:\n            return self.Z"),
    'riuso che ignora i campi': ("chiave = (nome, tuple(sorted(campi.items())))",
                                 "chiave = (nome, tuple(sorted(campi)))"),
    'SHR di 0 non piegato bene': ("        if k == 0:\n            return a\n        ka = self.cv(a)\n"
                                  "        if ka is not None:\n            return self.k(ka >> k)",
                                  "        if k == 0:\n            return self.Z\n        ka = self.cv(a)\n"
                                  "        if ka is not None:\n            return self.k(ka >> k)"),
    'x AND x non x': ("if ka == M16 or a == b:\n            return b",
                      "if ka == M16:\n            return b\n        if a == b:\n            return self.Z"),
    'x OR x non x': ("if ka == 0 or a == b:\n            return b",
                     "if ka == 0:\n            return b\n        if a == b:\n            return self.Z"),
    'AND con 0 a sinistra piegato male': ("if ka == 0 or kb == 0:\n            return self.Z",
                                          "if ka == 0:\n            return b\n        if kb == 0:\n"
                                          "            return self.Z"),
    'OR con 1...1 a sinistra piegato male': ("if ka == M16 or kb == M16:\n            return self.k(M16)",
                                             "if ka == M16:\n            return b\n        if kb == M16:\n"
                                             "            return self.k(M16)"),
    'prodotto parziale saltato a sinistra': ("if self.cv(a[i]) == 0 or self.cv(b[j]) == 0:",
                                             "if self.cv(a[i]) is not None or self.cv(b[j]) == 0:"),
    'prodotto parziale saltato a destra': ("if self.cv(a[i]) == 0 or self.cv(b[j]) == 0:",
                                           "if self.cv(a[i]) == 0 or self.cv(b[j]) is not None:"),
    'operazioni di costanti non piegate': ("if nome != 'memr' and args and all(a in self.costante for a in args) or",
                                           "if False and all(a in self.costante for a in args) or"),
    'piegata male solo con argomenti costanti': ("            self.costante[fid] = v\n",
                                                 "            self.costante[fid] = v ^ (nome != 'const')\n"),
    'const piegata male': ("            self.costante[fid] = v\n",
                           "            self.costante[fid] = v ^ (nome == 'const')\n"),
    'valori usati tolti come inutili': ("if d['nome'] == 'LST' or d['rd'] in vivi:", "if d['nome'] == 'LST':"),
    'LST saltata con abilitazione 1': ("if self.cv(e) == 0:", "if self.cv(e) is not None:"),
    'ule come uge': ("return [self.NOT1(lt(b, a))]", "return [self.NOT1(lt(a, b))]"),
}


def carica(nome, vecchio, nuovo):
    volte = SORGENTE.count(vecchio)
    assert volte == 1, f'guasto "{nome}": il testo da cambiare compare {volte} volte'
    mod = types.ModuleType('legalizza_guasta')
    mod.__file__ = os.path.join(QUI, '..', 'legalizza.py')
    exec(compile(SORGENTE.replace(vecchio, nuovo), 'legalizza_guasta', 'exec'), mod.__dict__)
    return mod


def prove():
    return [f for n, f in vars(T).items() if n.startswith('prova_')]


def main():
    for f in prove():
        f()
    persi = []
    for nome, (vecchio, nuovo) in GUASTI.items():
        T.LEG = carica(nome, vecchio, nuovo)
        preso = False
        for f in prove():
            try:
                f()
            except Exception:
                preso = True
                break
        T.LEG = T.legalizza
        print(('preso    ' if preso else 'NON PRESO'), nome)
        if not preso:
            persi.append(nome)
    if persi:
        print(f'test_guasti_legalizza: {len(persi)} guasti non presi: {persi}')
        sys.exit(1)
    print(f'test_guasti_legalizza: {len(GUASTI)} guasti, tutti presi')


if __name__ == '__main__':
    main()
