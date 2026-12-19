"""Luce giro 5: valore di controllo del programma di prova (programma/main.c) per N dato, con le stesse regole di
../../gemmini/atteso.py (che usa N = 16 fisso e resta com'è). Uso: python3 -I atteso_n.py N"""
import sys

M = 0xFFFFFFFF


def controllo_atteso(n):
    x, A, B = 2024, [], []
    for _ in range(n * n):
        x = (x * 1103515245 + 12345) & M
        A.append(((x >> 16) & 3) - 2)
        x = (x * 1103515245 + 12345) & M
        B.append(((x >> 16) & 3) - 2)
    s = 0
    for i in range(n):
        for j in range(n):
            c = max(-128, min(127, sum(A[i * n + k] * B[k * n + j] for k in range(n))))
            s = (s * 31 + (c & 0xFF)) & M
    return s


if __name__ == "__main__":
    print(f"{controllo_atteso(int(sys.argv[1])):#x}")
