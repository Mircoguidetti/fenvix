"""Lo scambio dentro la macchina v4 nei casi che lab/rtl-fpga/core-v4/scambio_a2.py non copre. Usa quel programma da fuori, senza cambiarlo.
  1. matrice di oggi (fase3a/a2/RISULTATI-A2.md sez. 2), cioè A2 che non toglie niente: 12 x 8 core, RTL in Verilator. Con 4 lotti in
     volo per coppia (come scambio_a2.py) le righe da 64 B non ci stanno; si riprova con 1
  2. lr10 = matrice x 3,32 su 20 x 16 core: solo i passi della tabella della raccolta (conto del caricatore, tabelle allargate)
Uso: python3 scambio_oggi.py"""
import os
import sys

LAB = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../../lab/rtl-fpga/core-v4')
sys.path.insert(0, LAB)
import scambio_a2 as s  # noqa: E402

A2 = s.A2
OGGI = [list(r) for r in A2]
OGGI[3] = [2544, 2539, 2539, 0, 2543, 2539, 2545, 2539]
OGGI[6] = [631, 631, 631, 671, 645, 631, 0, 631]
LARGHE = dict(NRAC=65536, NCON=65536, NRIGHE=65536, CP=8192, XF=8192)


A_MANO = s.prove4.a_mano


def passi(car):
    return f'passi di raccolta {max(map(len, car.raccolta.values()))}, di consegna {max(map(len, car.consegna.values()))}'


def carica(matrice, forma, conf, vcpl, volo=4, **limiti):
    s.A2, s.VCPL = matrice, vcpl
    s.prove4.a_mano = lambda *a, **k: A_MANO(*a, **dict(k, Q=volo))
    return s.carica4.Caricatore(*s.programma(forma, conf), dict(s.prove4.limiti(conf), **limiti))


def main():
    conf = s.prove4.GRANDE
    for forma, volo in (('fondo', 4), ('fondo', 1), ('sparsi', 1)):
        nome = f'oggi, {forma}, lotti in volo {volo}'
        try:
            car = carica(OGGI, forma, conf, 4700, volo)
        except Exception as e:  # noqa: BLE001  (il rifiuto è il risultato)
            print(f'{nome}: rifiutato dal caricatore: {str(e)[:120]}')
            continue
        m = s.rtl4.Macchina(car, 1, DP=conf['DP'], ritardo=(1, 1))
        m.corsa(2)
        print(f'{nome}: {passi(car)}; misurato sull\'RTL {m.conti["scambio_max"]} (trasporto 1 compreso), pause {m.conti["pause"]}', flush=True)
    grande = dict(NX=20, NY=16, L=14, DP=3)
    lr = [[round(3.32 * x) for x in r] for r in A2]
    for vcpl in (4450, 5040):
        print(f'lr10 se A2 toglie, sparsi, VCPL {vcpl}: {passi(carica(lr, "sparsi", grande, vcpl, **LARGHE))}; il massimo di oggi è 4096', flush=True)
    n = sum(round(3.32 * x) for x in OGGI[3])
    print(f'lr10 se A2 non toglie: la FPGA 3 manda {n} parole, a 8 per passo almeno {-(-n // 8)} passi, a 16 {-(-n // 16)}')


if __name__ == '__main__':
    main()
