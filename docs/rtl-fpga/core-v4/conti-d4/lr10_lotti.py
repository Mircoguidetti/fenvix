"""Lotti con le parole di lr10 vero (matrice 8 x 8 di ../../lr10-fnxir/RISULTATI-LR10.md, senza stato morto, 266 core, seme 1) e i core del
Rocket a 64 core: di ogni lotto di xrcv.py si tengono tante parole quante ne manda lr10 fra le stesse due FPGA, prese a passo uguale, e i cicli
si accorciano al VCPL di lr10. Serve a scambio_vero.py per lo scambio dentro la macchina: STIMATO, perché i core di arrivo non sono quelli di lr10
(sono 80 o 96 invece di 266, quindi più fila: prudente). Uso: python3 lr10_lotti.py CARTELLA FILE.txt ...  (FILE.txt e FILE.txt.lotti di xrcv.py)"""
import itertools
import os
import pickle
import sys

LR10 = os.path.join(os.path.dirname(os.path.abspath(__file__)), *['..'] * 4, 'lab', 'rtl-fpga', 'lr10-fnxir', 'risultati', 'divisione-10x10-senza-morti-s1.txt')
VCPL = 3074
PAROLE = {int(r[0][10:]): list(map(int, r[1:])) for r in map(str.split, open(LR10)) if r[0].startswith('coppie_da_')}


def main():
    for nome in sys.argv[2:]:
        righe = [r.split() for r in open(nome)]
        vecchio, k = (next(int(r[1]) for r in righe if r[0] == x) for x in ('vcpl', 'k'))
        fuori, lotti = {}, pickle.load(open(nome + '.lotti', 'rb'))
        # quale FPGA del 64 core fa da FPGA di lr10: il primo ordine in cui ogni lotto ha abbastanza parole
        posto = next(p for p in itertools.permutations(range(8)) if all(PAROLE[p[o]][p[g]] <= len(v) for (o, g), v in lotti.items()))
        for (o, g), voci in lotti.items():
            n = PAROLE[posto[o]][posto[g]]
            if n:
                fuori[o, g] = [(voci[i * len(voci) // n][0] * VCPL // vecchio, *voci[i * len(voci) // n][1:]) for i in range(n)]
        uscita = os.path.join(sys.argv[1], 'lr10-' + os.path.basename(nome))
        open(uscita, 'w').write(f'k {k}\nvcpl {VCPL}\n')
        pickle.dump(fuori, open(uscita + '.lotti', 'wb'))
        print(uscita, sum(map(len, fuori.values())), 'parole')


if __name__ == '__main__':
    main()
