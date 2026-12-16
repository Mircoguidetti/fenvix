"""Ricontrollo dei conti del verdetto di Fable (16/12/2026) con i nostri dati.

Cosa si conta: velocita' = T_Verilator / (C + L) (scambio in coda) oppure T_Verilator / max(C, L) (scambio nascosto),
con C = calcolo per ciclo del chip sulla FPGA piu' carica e L = tempo di uno scambio.
Dati MISURATI: carichi di D ribilanciato su Rocket grande (risultati/ribilancia_d_rocket_grande.txt), operazioni senza copie
32.565, carico senza copie 32.565 + 1.917 + 87 = 34.569 (conti_velocita.py). STIMATI: calcolo 21,28 us (47 kHz), Verilator 9,27 kHz.
Due modi indipendenti: (1) da C e T ricavati dai nostri dati; (2) da C e T ricavati, come ha fatto Fable, dai due soli numeri
dichiarati 3,99x a 2 us e 3,08x a 10 us (sistema 2x2).
"""
from fractions import Fraction as Fr

CARICHI = [5087, 5090, 5088, 5088, 5090, 5085, 5085, 5086]          # MISURATI, dopo il ribilanciamento
OPERAZIONI = [4688, 4944, 4928, 4813, 4756, 4684, 4861, 4953]       # MISURATE, dopo il ribilanciamento
OPS_SENZA_COPIE = 32565
CARICO_SENZA_COPIE = Fr(32565 + 1917 + 87)
CALCOLO_US = Fr(1000) / 47
T_V = Fr(1000) / Fr("9.27")                                          # us per ciclo di Verilator

# Modo 1: dai nostri dati
q = Fr(max(CARICHI)) / (CARICO_SENZA_COPIE / 8)
copia_carico = Fr(sum(CARICHI)) / CARICO_SENZA_COPIE                 # quanto lavoro totale in piu' per le copie
squilibrio_vero = Fr(max(CARICHI)) / (Fr(sum(CARICHI)) / 8)          # squilibrio fra FPGA, copie incluse
copia_ops = Fr(sum(OPERAZIONI)) / OPS_SENZA_COPIE
C1 = CALCOLO_US * q
print(f"q = {float(q):.4f} = (lavoro totale con copie / senza) {float(copia_carico):.4f} x (squilibrio fra FPGA) {float(squilibrio_vero):.4f}")
print(f"logica copiata sulle operazioni: {float(copia_ops - 1):.2%}  (il rapporto dice 18,6%)")
print(f"modo 1: C = {float(C1):.2f} us, T_V = {float(T_V):.2f} us")

# Modo 2: come Fable, dai due numeri dichiarati
a, b = Fr("3.99"), Fr("3.08")
C2 = (b * 10 - a * 2) / (a - b)
T2 = a * (C2 + 2)
print(f"modo 2 (Fable): C = {float(C2):.2f} us, T_V = {float(T2):.2f} us")
assert abs(C1 - C2) < Fr(1, 10) and abs(T_V - T2) < Fr(1, 2)

for nome, C, T in (("modo 1", C1, T_V), ("modo 2", C2, T2)):
    print(f"\n[{nome}]")
    for L in (2, 10):
        print(f"  L={L} us: quota dello scambio {float(Fr(L) / (C + L)):.1%}; in coda {float(T / (C + L)):.2f}x; nascosto {float(T / max(C, L)):.2f}x")
    print(f"  tetto con L = 0: {float(T / C):.2f}x")
    print(f"  FireAxe via CPU host, L = 37,9 us (1/26,4 kHz): {float(T / (C + Fr(1000) / Fr('26.4'))):.2f}x")
    # S2
    for f in (Fr(1, 10), Fr(2, 10)):
        print(f"  S2 f={float(f):.0%}, L=2: {float(T / (C * (1 - f) + 2)):.2f}x")
    # S3: conto di Fable (toglie la copia E porta lo squilibrio da 1,178 a 1,05)
    c_fable = C / Fr("1.186") * Fr("1.05") / Fr("1.178")
    print(f"  S3 conto di Fable: C = {float(c_fable):.2f} us -> {float(T / (c_fable + 2)):.2f}x con L=2 in coda")
    # S3 corretto: 1,178 e' quasi tutto copia; senza copie resta lo squilibrio richiesto 1,05 sul carico senza copie
    c_giusto = C / q * Fr("1.05")
    print(f"  S3 corretto (senza copie, squilibrio 1,05): C = {float(c_giusto):.2f} us -> {float(T / (c_giusto + 2)):.2f}x con L=2 in coda, "
          f"{float(T / (c_giusto + 10)):.2f}x con L=10 in coda, {float(T / c_giusto):.2f}x nascosto")
    # S3 con lo squilibrio misurato oggi (1,0005) invece dell'1,05 di Fable (revisore giro 1, rilievo 6)
    c_mis = C / copia_carico
    print(f"  S3 senza copie con squilibrio misurato {float(squilibrio_vero):.4f}: C = {float(c_mis):.2f} us -> {float(T / (c_mis + 2)):.2f}x con L=2 in coda, "
          f"{float(T / (c_mis + 10)):.2f}x con L=10 in coda, {float(T / c_mis):.2f}x nascosto")
    # Somma di Fable "sovrapposizione + S2 + S3 a meta'" (Fable: circa 5,5x). Lettura del revisore giro 1: L nascosto,
    # S3 a meta' (media fra C e C senza copie), S2 intero con f = 10%.
    for etichetta, c3 in (("conto di Fable per S3", c_fable), ("S3 corretto, squilibrio 1,05", c_giusto)):
        c = (C + c3) / 2 * (1 - Fr(10, 100))
        print(f"  somma sovrapposizione + S3 a meta' + S2 f=10% ({etichetta}): C = {float(c):.2f} us -> {float(T / c):.2f}x")

# Modo 3 (secondo modo per le formule di S3 e della somma, revisore giro 5): frequenze in serie in kHz,
# 1/f = 1/f_calcolo + 1/f_scambio, con f_calcolo = 47 kHz x (lavoro senza copie / lavoro del pezzo piu' carico).
print("\n[modo 3, frequenze in serie]")
f_v = Fr("9.27")
def vel(f_calcolo, L):  # L in us; L = None vuol dire scambio nascosto
    f = f_calcolo if L is None else 1 / (1 / f_calcolo + Fr(L) / 1000)
    return f / f_v
f_d = Fr(47) / q
f_s3_105 = Fr(47) / Fr("1.05")
f_s3_mis = Fr(47) / squilibrio_vero
for nome, fc in (("D ribilanciato", f_d), ("S3 squilibrio 1,05", f_s3_105), ("S3 squilibrio misurato", f_s3_mis)):
    print(f"  {nome}: {float(vel(fc, 2)):.2f}x con L=2, {float(vel(fc, 10)):.2f}x con L=10, {float(vel(fc, None)):.2f}x nascosto")
f_somma = 1 / ((1 / f_d + 1 / f_s3_105) / 2 * Fr(9, 10))
print(f"  somma corretta (nascosto, S3 a meta', S2 f=10%): {float(f_somma / f_v):.2f}x")
