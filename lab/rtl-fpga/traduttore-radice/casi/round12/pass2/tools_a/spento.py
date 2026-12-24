"""mette un errore nella traduzione (n == ABCDE diventa ABCDF) e guarda se il banco lo vede, con e senza la funzione che lascia un valore"""
import os, sys; sys.path.insert(0, os.environ["F"]); sys.setrecursionlimit(20000)
import check
def spoil(f):
    for i, x in f.nodi.items():
        if x[0] == "const" and list(x[3])[0] == 0xABCDE: f.nodi[i] = (x[0], x[1], x[2], type(x[3])([0xABCDF])); return "ABCDE->ABCDF"
    return "niente"
t = "M_stati_a_caso_spenti"; p = [f"/tmp/rev_g12p2_a/findings/{t}.sv"]
for d in ((), ("CON",)): print(d, "senza errore:", check.judge(p, t, [], "clk=2", d)[0:2][0], check.judge(p, t, [], "clk=2", d)[1][:330]); print(d, "con l'errore:", check.judge(p, t, [], "clk=2", d, spoil=spoil))
