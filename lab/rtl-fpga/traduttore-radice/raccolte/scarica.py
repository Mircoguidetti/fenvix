"""Scarica dalle raccolte solo i file di un elenco (clone parziale, commit fisso). Uso: scarica.py ELENCO.tsv DOVE"""
import os
import subprocess
import sys

QUI = os.path.dirname(os.path.abspath(__file__))


def main(elenco, dove):
    vuole = {}
    for riga in open(elenco):
        if riga.strip() and not riga.startswith("#"):
            f = riga.rstrip("\n").split("\t")[0]
            rac, resto = f.split("/", 1)
            vuole.setdefault(rac, set()).add(resto)
    for riga in open(os.path.join(QUI, "raccolte.tsv")):
        nome, url, commit = riga.split()
        if nome not in vuole:
            continue
        d = os.path.join(dove, nome)
        if not os.path.isdir(d):
            subprocess.run(["git", "init", "-q", d], check=True)
            g = ["git", "-C", d]
            subprocess.run([*g, "remote", "add", "origin", url], check=True)
            subprocess.run([*g, "config", "remote.origin.promisor", "true"], check=True)
            subprocess.run([*g, "config", "remote.origin.partialclonefilter", "blob:none"], check=True)
            subprocess.run([*g, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", commit], check=True)
        file = sorted(vuole[nome])
        for i in range(0, len(file), 500):
            subprocess.run(["git", "-C", d, "--literal-pathspecs", "checkout", "-q", commit, "--", *file[i:i + 500]], check=True)
        print(nome, len(file), "file", flush=True)


if __name__ == "__main__":
    main(*sys.argv[1:])
