"""python3 twice_named.py FOLDER: functions, methods and constants written twice under the same name in the same class or module: the second one takes the place of the first, and nobody says so. Exit 1 if there are any."""
import ast
import collections
import glob
import sys

bad = 0
for f in sorted(glob.glob(sys.argv[1] + "/*.py")):
    for c in ast.walk(ast.parse(open(f).read())):
        if not isinstance(c, (ast.ClassDef, ast.Module)): continue
        k = collections.Counter(n.name for n in c.body if isinstance(n, (ast.FunctionDef, ast.ClassDef)))
        k.update(t.id for n in c.body if isinstance(n, ast.Assign) for t in n.targets if isinstance(t, ast.Name) and t.id.isupper())
        for x in (x for x, v in k.items() if v > 1): bad += 1; print(f, getattr(c, "name", "module"), x)
sys.exit(bool(bad))
