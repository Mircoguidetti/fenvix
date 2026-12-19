"""Luce giro 5: misura tempo reale, tempo utente e memoria massima di un comando (questa macchina non ha /usr/bin/time).
Uso: python3 -I tempo.py FILE NOME COMANDO...   (aggiunge una riga a FILE; esce con il codice del comando)"""
import resource
import subprocess
import sys
import time

f, nome, cmd = sys.argv[1], sys.argv[2], sys.argv[3:]
t0 = time.time()
r = subprocess.call(cmd)
u = resource.getrusage(resource.RUSAGE_CHILDREN)
with open(f, 'a') as o:
    o.write(f'{nome}: {time.time() - t0:.0f} s reali, {u.ru_utime + u.ru_stime:.0f} s di CPU, {u.ru_maxrss} KB massimi, uscita {r}\n')
sys.exit(r)
