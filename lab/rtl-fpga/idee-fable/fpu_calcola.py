"""L4, prova (2) che la FPU calcola: con l'interprete FNX-IR conta, per ogni blocco sotto fpuOpt, quanti registri
cambiano valore dopo il reset e quante volte. Due .fnx dello stesso Rocket con ROM diverse: senza tratto FPU
(compila.sh 64) e con (compila.sh 64fpu). Se la FPU calcola, i blocchi di calcolo (sfma, dfma, divSqrt) cambiano
solo con la ROM FPU; load_wb e simili non bastano (cambiano anche con una sola fld).
Uso: python3 -I fpu_calcola.py SENZA.fnx CON.fnx [CICLI]   (reset alto nei primi 20 cicli, come prova_rocket)
"""
import collections
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, '..', 'fase1', 'fnxir'))
import fnx  # noqa: E402
import interprete  # noqa: E402


def blocco(nome):
    p = nome.split('/')
    if 'fpuOpt' not in p:
        return None
    k = p.index('fpuOpt')
    return '/'.join(p[k:k + 2]) if k + 2 < len(p) else 'fpuOpt'


def misura(percorso, cicli, reset=20):
    f = fnx.leggi_testo(open(percorso).read())
    it = interprete.Interprete(f, 'generato')
    regs = [(i, d['nome'], blocco(d['nome'])) for i, d in f.regs.items()]
    regs = [(i, n, b) for i, n, b in regs if b]
    cambi = collections.Counter()
    prima = None
    for k in range(cicli):
        it.imposta({'reset': 1 if k < reset else 0})
        it.valuta()
        it.fronte()
        ora = [it.R[i] for i, _n, _b in regs]
        if prima is not None and k > reset:
            for j, (a, b) in enumerate(zip(prima, ora)):
                if a != b:
                    cambi[j] += 1
        prima = ora
    per_blocco = collections.defaultdict(lambda: [0, 0, 0])   # registri, registri che cambiano, cambi totali
    for j, (_i, _n, b) in enumerate(regs):
        per_blocco[b][0] += 1
        if cambi[j]:
            per_blocco[b][1] += 1
            per_blocco[b][2] += cambi[j]
    return dict(per_blocco)


def main():
    senza, con = sys.argv[1], sys.argv[2]
    cicli = int(sys.argv[3]) if len(sys.argv) > 3 else 13000
    a, b = misura(senza, cicli), misura(con, cicli)
    print(f'cicli: {cicli} (reset nei primi 20); blocco: registri, che cambiano, cambi totali (MISURATO)')
    print(f'{"blocco":32} {"ROM senza FPU":>22} {"ROM con FPU":>22}')
    for k in sorted(set(a) | set(b)):
        print(f'{k:32} {str(a.get(k)):>22} {str(b.get(k)):>22}')


if __name__ == '__main__':
    main()
