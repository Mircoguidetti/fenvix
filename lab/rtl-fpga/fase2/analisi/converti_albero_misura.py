# MISURA, non codice del prodotto: converte con la lettura di hw.array_create fatta ad albero sui bit dell'indice
# (sottoclasse in memoria: converti.py della fase 1 non cambia). Uso come converti.py.
import sys
sys.path.insert(0, '/home/claude/fenvix/lab/rtl-fpga/fase1/fnxir')
import converti
C = [c for c in vars(converti).values() if isinstance(c, type) and hasattr(c, '_leggi_array_uno')][0]
orig = C._leggi_array_uno
def albero(self, a, idx, w, memo):
    if a[0] != 'create':
        return orig(self, a, idx, w, memo)
    f = self.fnx; el = a[1]; wi = f.larghezza(idx)
    n = min(len(el), 1 << wi)
    def nodo(lo, liv):          # elementi lo .. lo + 2^liv - 1, decide il bit liv-1
        if liv == 0:
            return el[lo] if lo < n else el[0]
        if lo >= n:
            return el[0]
        b = f.op('extract', 1, [idx], [liv - 1])
        return f.op('mux', w, [b, nodo(lo + (1 << (liv - 1)), liv - 1), nodo(lo, liv - 1)])
    return nodo(0, wi)
C._leggi_array_uno = albero
sys.exit(converti.main(sys.argv[1:]))
