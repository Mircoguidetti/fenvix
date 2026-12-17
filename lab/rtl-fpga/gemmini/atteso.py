"""Il valore di controllo del programma di prova di Gemmini (programma/main.c), rifatto in Python: stessi numeri
casuali, C = A × B in interi, uscita in int8 con saturazione (scala 1,0, nessuna attivazione), somma di controllo."""
N = 16
M = 0xFFFFFFFF


def matrici():
    x, A, B = 2024, [], []
    for _ in range(N * N):
        x = (x * 1103515245 + 12345) & M
        A.append(((x >> 16) & 3) - 2)
        x = (x * 1103515245 + 12345) & M
        B.append(((x >> 16) & 3) - 2)
    return A, B


def prodotto(A, B):
    return [sum(A[i * N + k] * B[k * N + j] for k in range(N)) for i in range(N) for j in range(N)]


def controllo_atteso():
    A, B = matrici()
    s = 0
    for c in prodotto(A, B):
        c = max(-128, min(127, c))
        s = (s * 31 + (c & 0xFF)) & M
    return s


if __name__ == "__main__":
    A, B = matrici()
    C = prodotto(A, B)
    print(f"controllo atteso {controllo_atteso():#x}; |c| massimo {max(abs(c) for c in C)}")
