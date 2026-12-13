"""Prova 14: prepara il banco di prova per un costruttore (PIANO.md, "Banco di prova"). Uso:
  python3 ripulisci.py CARTELLA_DEL_COSTRUTTORE
Scrive nella cartella: banco.py (da banco_h.py, senza commenti né docstring, condizioni N, Nlib, K, H; padre /sandbox;
il demone gira anche in N, Nlib e K, in modo "nulla"), regola.py, cliente.py (client del protocollo scritto qui),
sessioni.json e cattura_url.cjs. Poi fa il controllo 4 del PIANO (nessuna parola che descrive il nostro metodo o porta
al repo) ed esce con 1 se lo trova."""
import ast, os, re, shutil, sys

QUI = os.path.dirname(os.path.abspath(__file__))
P6 = os.path.normpath(f"{QUI}/../../exp9-densita-vera")
P3 = os.path.normpath(f"{QUI}/../../exp3-contro-scaleops/script/cattura_url.cjs")
OUT = os.path.abspath(sys.argv[1])
os.makedirs(OUT, exist_ok=True)
FUGA = re.compile(r"fenvix|congelament|congelare|congela\b|congelat[ao]\b|svuot|force_empty|pageout|aree_anon|"
                  r"rilettura|exp9|exp3|/home/user|prova 6|giro 2|\bS e F\b|\bF e S\b|exp3app|\bfx\d|name=fx", re.I)

CLIENTE = '''import json, socket


class Cliente:
    def __init__(self, percorso, ritardo=1.0):
        self.percorso, self.ritardo = percorso, ritardo

    def _chiedi(self, *parti):
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as c:
            c.connect(self.percorso)
            c.sendall((" ".join(parti) + "\\n").encode())
            r = json.loads(c.makefile().readline())
        if isinstance(r, dict) and "errore" in r:
            raise RuntimeError(f"demone {parti[0]}: {r['errore']}")
        return r

    def aggiungi(self, nome, mem_cg, freezer_cg):
        return self._chiedi("aggiungi", nome, mem_cg, freezer_cg)

    def dormi(self, nome):
        return self._chiedi("dormi", nome)

    def sveglia(self, nome):
        return self._chiedi("sveglia", nome)

    def congelate(self):
        return self._chiedi("congelate")

    def riassunto(self):
        return self._chiedi("riassunto")
'''


def senza_docstring(src):
    t = ast.parse(src)
    for n in ast.walk(t):
        if isinstance(n, (ast.Module, ast.FunctionDef, ast.ClassDef)) and n.body and \
                isinstance(n.body[0], ast.Expr) and isinstance(getattr(n.body[0], "value", None), ast.Constant) and \
                isinstance(n.body[0].value.value, str):
            n.body = n.body[1:] or [ast.Pass()]
    return ast.unparse(t) + "\n"


def sost(s, a, b):
    assert s.count(a) == 1, a[:70]
    return s.replace(a, b)


s = open(f"{QUI}/banco_h.py").read()
s = sost(s, 'P6 = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../exp9-densita-vera/script"))',
         'P6 = os.path.dirname(os.path.abspath(__file__))')
s = sost(s, "from fenvixd import Cliente", "from cliente import Cliente")
s = sost(s, 'SESSIONI = json.load(open(f"{P6}/../dati/sessioni.json"))', 'SESSIONI = json.load(open(f"{P6}/sessioni.json"))')
s = re.sub(r'CATTURA = "[^"]*"', 'CATTURA = f"{P6}/cattura_url.cjs"', s)
s = sost(s, '[os.path.abspath(__file__), f"{P6}/fenvixd.py", f"{P6}/regola.py"]',
         '[os.path.abspath(__file__), f"{P6}/regola.py"]')
s = sost(s, '''    if modo == "H":
        assert DEMONE, "condizione H senza DEMONE"
        cmd = DEMONE + ["H", sock]
    else:
        cmd = ["python3", f"{P6}/fenvixd.py", modo, sock]''', '''    assert DEMONE, "manca DEMONE"
    cmd = DEMONE + [modo, sock]''')
s = sost(s, 'modo = {"S": "S", "H": "H"}.get(COND, "nulla")', 'modo = {"H": "H"}.get(COND, "nulla")')
s = sost(s, '    assert COND != "F", "F non fa parte della prova 14"\n', '    assert COND in ("N", "Nlib", "K", "H"), COND\n')
s = sost(s, 'segno = f"// fenvix {sb[\'nome\']} {n}"', 'segno = f"// modifica {sb[\'nome\']} {n}"')
s = s.replace("/tmp/exp9_urls_", "/tmp/urls_")
s = s.replace("name=fx", "name=sb").replace('nome = f"fx{i}"', 'nome = f"sb{i}"')
s = sost(s, 'SEME = int(os.environ.get("SEME", "0"))', 'SEME = int(os.environ["SEME"])  # obbligatorio: usate 3')
s = sost(s, 'IMG, PORTA0, SWAPFILE = "exp3app:1", 8100, "/home/user/exp3/swapfile16"',
         'IMG, PORTA0, SWAPFILE = "devapp:1", 8100, "/var/swapfile16"')
s = senza_docstring(s)
s = s.replace("if __name__ == '__main__':\n    main()", """if __name__ == '__main__':
    import fcntl
    _lock = open('/var/lock/banco_di_prova.lock', 'w')
    fcntl.flock(_lock, fcntl.LOCK_EX)
    with open('/var/lib/banco_di_prova_registro.txt', 'a') as _r:
        _r.write(f"{time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime())} {' '.join(sys.argv[1:])} SEME={SEME} DEMONE={' '.join(DEMONE)}\\n")
    main()""")
assert "fcntl.flock" in s, "lucchetto non inserito"
open(f"{OUT}/banco.py", "w").write(
    '"""Banco di prova. Uso: DEMONE="<comando>" SEME=3 python3 banco.py COND N 3 300 USCITA.json 1024 60\n'
    'COND: N (limite, niente), Nlib (senza limite), K (limite, swap del kernel), H (limite, il vostro demone).\n'
    'Stampa p99 ed errori; il JSON contiene lavori, anteprime, campioni, picco di RAM e CPU del demone."""\n' + s)
open(f"{OUT}/regola.py", "w").write(senza_docstring(open(f"{P6}/script/regola.py").read()))
open(f"{OUT}/cliente.py", "w").write(CLIENTE)
shutil.copy(f"{P6}/dati/sessioni.json", f"{OUT}/sessioni.json")
shutil.copy(P3, f"{OUT}/cattura_url.cjs")
trovati = []
for f in ("banco.py", "regola.py", "cliente.py", "cattura_url.cjs", "sessioni.json"):
    for i, l in enumerate(open(f"{OUT}/{f}"), 1):
        if FUGA.search(l):
            trovati.append(f"{f}:{i}: {l.strip()[:100]}")
print("\n".join(trovati) if trovati else "controllo 4: nessuna fuga")
sys.exit(1 if trovati else 0)
