"""A2, controllo in più (revisore esterno 15b, MEDIO 1): una divisione rifatta (b) di oggi, salvata da misura.py
(`div-oggi-s<n>.pkl`: solo `blocco_pozzo`, `fnx_sha`, `impronta`), riscritta nella forma della divisione fissata (a)
(`blocco_pozzo`, `anticipa`, `fpga_nome`, `fnx_sha`), così `misura.py ... A2 <k> a a0 --divisione-oggi FILE`
compila A2 su quella divisione. `fpga_nome` e `anticipa` si ricavano da `blocco_pozzo`; prima si prova la stessa
costruzione su `div-oggi.pkl`, che li ha salvati da `dividi_fpga`: devono venire uguali.
Uso: python3 -I divisione_da_b.py DIV_OGGI_A.pkl DIV_B.pkl USCITA.pkl
"""
import os
import pickle
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import misura as MS  # noqa: E402


def costruisci(bp):
    ant = [b for _n, b in sorted((int(n[1].split('/')[1]), b) for n, b in bp.items()
                                 if n[0] == 'r' and n[1].startswith('anticipa/'))]
    nomi = {n[1]: b for n, b in bp.items() if n[0] == 'r' and not n[1].startswith('anticipa/')}
    return ant, nomi


def main():
    a = pickle.load(open(sys.argv[1], 'rb'))
    b = pickle.load(open(sys.argv[2], 'rb'))
    if a['fnx_sha'] != b['fnx_sha']:
        print('FERMO: le due divisioni sono di FNX-IR diversi')
        sys.exit(2)
    # B dev'essere una divisione di oggi: ha i contatori `tl2axi4/count` e nessun registro nuovo di A2
    rb = [n[1] for n in b['blocco_pozzo'] if n[0] == 'r']
    if not any(MS.CONTATORE in n for n in rb) or any('count_pacco_' in n for n in rb):
        print('FERMO: la divisione B non è una divisione di oggi (contatori mancanti o registri nuovi di A2)')
        sys.exit(2)
    ant, nomi = costruisci(a['blocco_pozzo'])
    nomi_a = {n: f for n, f in a['fpga_nome'].items() if not n.startswith('anticipa/')}
    if ant != a['anticipa'] or nomi != nomi_a:
        diversi = sum(1 for n in nomi_a if nomi.get(n) != nomi_a[n])
        print(f'FERMO: la costruzione non ridà div-oggi.pkl (anticipa uguali: {ant == a["anticipa"]}, '
              f'registri diversi: {diversi} su {len(nomi_a)})')
        sys.exit(2)
    ant, nomi = costruisci(b['blocco_pozzo'])
    MS.salva(sys.argv[3], {'blocco_pozzo': b['blocco_pozzo'], 'anticipa': ant, 'fpga_nome': nomi,
                           'fnx_sha': b['fnx_sha'], 'da': os.path.basename(sys.argv[2])})
    print(f'scritta {sys.argv[3]}: {len(nomi)} registri, {len(ant)} letture anticipate; costruzione provata su '
          f'{os.path.basename(sys.argv[1])}')


if __name__ == '__main__':
    main()
