"""Luce giro 5, 16 tile: stima del codice per ciclo con il codice dei tile scritto una volta (piano A).
Byte di codice per operazione dentro e fuori dai tile, con i minimi quadrati sulle tre misure di `size` dei lotti B = 8
(4, 8, 16 tile). Ogni tile ha 108.279 operazioni in tutti e tre i chip (quota_ripetuta.py, risultati/quota-tile-16g16.txt
e revisori del giro 5); le operazioni fuori dai tile sono nodi - n x 108.279 (28.061, 43.940, 77.624: il bus cresce)."""
import numpy as np

tile_op = 108279                                # risultati/quota-tile-16g16.txt
size = {4: 11639380, 8: 22825178, 16: 45338386}  # size, campo text (risultati/compila-*.txt e RISULTATO §4)
nodi = {4: 461177, 8: 910172, 16: 1810088}
fuori = {n: nodi[n] - n * tile_op for n in size}
A = np.array([[n * tile_op, fuori[n]] for n in size], float)
y = np.array([size[n] for n in size], float)
(a, b), *_ = np.linalg.lstsq(A, y, rcond=None)
print(f'byte per operazione: dentro i tile {a:.1f}, fuori {b:.1f}; rifatte: '
      + ', '.join(f'{n} tile {A[i] @ [a, b] / 1e6:.2f} MB (size {size[n] / 1e6:.2f})' for i, n in enumerate(size)))
print(f'operazioni fuori dai tile: {fuori}')
print(f'codice condiviso a 16 tile: {(tile_op * a + fuori[16] * b) / 1e6:.2f} MB; '
      f'proporzionale alle operazioni: {(0.0429 + 0.9571 / 16) * size[16] / 1e6:.2f} MB')
