p="/tmp/rev_g13_c/report.md"; s=open(p).read()
def r(a,b):
    global s
    assert s.count(a)==1,(a,s.count(a)); s=s.replace(a,b)
r("| non misurato | @T200@ |","| 15,2 s | 301,0 s (macchina carica: forse la metà da sola) |")
r("traduzione da 11,7 a 67,5 s, giudizio da 28 a 90 s; peggiora in fretta con la grandezza","traduzione da 11,7 a 67,5 s; con 200, da 15 a 301 s (macchina carica)")
r("Verilator da solo ci mette 3-5 s.","Verilator da solo ci mette 3-5 s. I tempi sono presi su una macchina divisa con altri lettori: contano gli ordini di grandezza.")
r("e il processo parte. Per Verilator e per noi no: `same`, nessun avviso.","e il processo parte. Per Verilator e per noi no: `same`, nessun avviso. Con `tools/ver.sh` (`a=0,b=0`, poi `a=1`, poi `a=0,b=1`) `n` resta 1 in tutte e quattro le versioni.")
r("`findings/b1.sv` è in `findings/a/`:","`findings/a/b1.sv`:")
r("@N@ circuiti","109 circuiti")
open(p,"w").write(s)
