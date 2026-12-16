"""Conti per la revisione delle 10 idee di Fable (16/12/2026). Due modi indipendenti per ogni numero.

Ingressi (STIMATI, già rivisti in /mnt/project-files/verifica-fable/VERIFICA.md e conti_fable.py):
  calcolo C = 25.06 us per ciclo (alternativa D ribilanciata, Rocket grande), Verilator V = 107.9 us per ciclo,
  scambio X = 2 o 10 us per ciclo.
Cosa si conta:
  (a) idee che tolgono una frazione f del calcolo dalle FPGA (1, 2, 3, 7): velocita = V / ((1-f) C + X);
  (b) idea 9 (finestre): ogni giro risimula W cicli e fa uno scambio; n giri. Tempo per ciclo = n (W C + X) / W.
      n di pareggio = W (C + X) / (W C + X). n vale almeno 2 (giro 0 + un giro che conferma).
"""
C, V = 25.06, 107.9

def modo1_vel(f, X):
    return V / ((1 - f) * C + X)

def modo2_vel(f, X, cicli=1000):            # secondo modo: tempo sommato ciclo per ciclo
    t = 0.0
    for _ in range(cicli):
        t += C - f * C
        t += X
    return V * cicli / t

def pareggio1(W, X):
    return W * (C + X) / (W * C + X)

def pareggio2(W, X):                         # secondo modo: cerca n con bisezione sui tempi totali
    lo, hi = 1.0, 10.0
    for _ in range(100):
        n = (lo + hi) / 2
        if n * (W * C + X) < W * (C + X):
            lo = n
        else:
            hi = n
    return lo

print("(a) velocita su Verilator togliendo una frazione f del calcolo (STIMATO)")
for f in (0.0, 0.03, 0.05, 0.10, 0.15, 0.30):
    a2, b2 = modo1_vel(f, 2), modo1_vel(f, 10)
    assert abs(a2 - modo2_vel(f, 2)) < 1e-6 and abs(b2 - modo2_vel(f, 10)) < 1e-6
    print(f"  f = {f:4.2f}: {a2:5.2f}x con 2 us, {b2:5.2f}x con 10 us")
print("(b) idea 9: n di pareggio (sotto si guadagna, sopra si perde) (STIMATO)")
for W in (4, 16, 64):
    for X in (2, 10):
        p1, p2 = pareggio1(W, X), pareggio2(W, X)
        assert abs(p1 - p2) < 1e-6
        vel = V / (2.5 * (W * C + X) / W)
        print(f"  W = {W:2d}, X = {X:2d} us: n di pareggio {p1:.3f}; con n = 2,5 (soglia VIVA di Fable) "
              f"velocita {vel:.2f}x contro {V / (C + X):.2f}x senza finestre")
