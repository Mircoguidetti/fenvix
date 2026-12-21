"""A2, stima prima della misura (docs/rtl-fpga/fase3a/a2/PIANO-A2.md sez. 2-3). Cosa si conta: le parole scambiate
per ciclo RTL fra le 8 FPGA del 64 core (k 96) se i contatori da 1 bit viaggiano 16 per parola invece di 1 per parola,
con la stessa divisione fra FPGA di oggi (la divisione vera si rifà e si misura: questa è solo la stima).
Ingressi (MISURATO): fase2/risultati/a2-contatori-k96.txt (parole e contatori per coppia) e
fase3a/risultati/a2-albero-64core.txt (larghezze: mbus 2.048 da 1 bit, sbus 192 da 1 bit e 2 da 4 bit).
Uso: python3 -I stima.py"""
TOTALE = 34865                      # parole scambiate oggi, k 96
CONTATORI = 15694                   # di cui contatori
COPPIE_3 = {0: 2544, 1: 2539, 2: 2539, 4: 2543, 5: 2539, 6: 2545, 7: 2539}   # parole (3, x)
COPPIE_6 = {0: 631, 1: 631, 2: 631, 3: 671, 4: 645, 5: 631, 7: 631}           # parole (6, x)
MBUS_BIT, SBUS_BIT, SBUS_4 = 2048, 192, 2


def parole(bit):
    return -(-bit // 16)


def main():
    dopo3 = {x: p - MBUS_BIT + parole(MBUS_BIT) for x, p in COPPIE_3.items()}
    dopo6 = {x: p - (SBUS_BIT + SBUS_4) + parole(SBUS_BIT) + SBUS_4 for x, p in COPPIE_6.items()}
    tolte = 7 * (MBUS_BIT - parole(MBUS_BIT)) + 7 * (SBUS_BIT - parole(SBUS_BIT))
    dopo = TOTALE - tolte
    print(f'coppie (3, x): da {min(COPPIE_3.values())}-{max(COPPIE_3.values())} a {min(dopo3.values())}-'
          f'{max(dopo3.values())} parole')
    print(f'coppie (6, x): da {min(COPPIE_6.values())}-{max(COPPIE_6.values())} a {min(dopo6.values())}-'
          f'{max(dopo6.values())} parole')
    print(f'totale: da {TOTALE} a {dopo} parole ({100 * (dopo - TOTALE) / TOTALE:.0f} %)')
    w3 = sum(COPPIE_3.values()) * 2, sum(dopo3.values()) * 2
    print(f'FPGA 3 scrive: da {w3[0]} B a {w3[1]} B ({w3[0] / 1000:.1f} KB -> {w3[1] / 1000:.1f} KB); a blocchi da '
          f'64 B per coppia: da {7 * 5120} B a {sum(-(-2 * p // 64) * 64 for p in dopo3.values())} B (STIMATO)')


if __name__ == '__main__':
    main()
