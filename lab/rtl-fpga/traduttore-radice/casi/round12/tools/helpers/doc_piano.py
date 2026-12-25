import sys; sys.path.insert(0,"/tmp"); from ed import edit
import os,subprocess,glob,re; os.chdir("/home/claude/fenvix/docs/rtl-fpga/traduttore-radice")
s=open("PIANO.md").read()
s=re.sub(r"Stato al 25/12/2026, 05:20 UTC","Stato al 25/12/2026, 08:00 UTC",s)
s=re.sub(r"Le prime dieci letture del giro 12 non erano pulite \(la decima: zero critici, quattro alti\) e i loro rilievi sono corretti; l'undicesima è da fare\.","Le prime undici letture del giro 12 non erano pulite (l'undicesima: zero critici, cinque alti) e i loro rilievi sono corretti; la dodicesima è da fare.",s)
row="| 12, nona lettura |"
l=next(x for x in s.split("\n") if x.startswith(row))
s=s.replace(l,l+"""
| 12, decima lettura | `gstack/49`: 3 alti, 1 medio, 2 bassi; `gstack/51` (lettore a parte): 2 alti, 4 medi, 1 basso | `gstack/50`: 1 alto, 1 medio; 4 alti diversi in tutto | non pulito: 0 critici e 4 alti diversi. Corretti |
| 12, undicesima lettura | `gstack/52`: 3 alti, 2 bassi; `gstack/54` (lettore a parte): 2 alti, 5 medi, 1 basso | `gstack/53`: 1 alto, 3 medi, 2 bassi; 5 alti diversi in tutto | non pulito: 0 critici e 5 alti diversi, 3 sugli avvisi delle divisioni come nelle due letture prima. **Cambiato metodo**: una regola sola letta dagli alberi (`early.py`) al posto di una per forma, e un generatore per tutta la famiglia (`p_div`) |""")
s=s.replace("Una divisione di un valore per sé stesso che Verilator ha già scritto come 1: l'avviso c'è, perché `-O0` per 0 dà 0.","Una divisione che Verilator ha già risolto da solo (`x / x`, `(a + k) / a` con `k` che vale 0, due registri sempre uguali): l'avviso c'è, perché `-O0` per 0 / 0 dà 0. **Dall'undicesima lettura** non si riconosce più la forma: `early.py` conta, processo per processo e copia per copia del modulo, quali divisioni della sorgente mancano dall'albero finale.")
i=s.index("**`--public-flat-rw`:**")
s=s[:i]+"""Dall'undicesima lettura, avvisi e tempi, non fermate: l'avviso "bits that may be written past the end" esce anche se l'indice è protetto da `if (i < N)` (prudente: il valore è giusto). Un circuito di logica grande tutto in un modulo piatto (moltiplicatore 32 x 32 fatto di 1.024 sommatori): la traduzione prende 11 s, il giudizio 138 s, quasi tutti di Verilator con le variabili pubbliche e di g++: è il banco che è lento, non il traduttore.
"""+s[i:]
s=s.replace("- Un circuito che supera 60 secondi","- Se in una stessa uscita si mescolano due differenze di Verilator, ognuna in un modello diverso, nessun modello da solo dà il nostro valore e l'esito è \"diverso\": falso allarme, si guarda a mano.\n- Un circuito che supera 60 secondi",1)
os.chdir("/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
n=lambda *f: sum(len(open(x).read().splitlines()) for x in f)
f=lambda k: f"{k:,}".replace(",",".")
for x in "tree cxx execute graph schedule moment netlist".split(): s=re.sub(r"(\| `"+x+r"\.py` \| .* \| )[\d.]+( \|)",lambda m:m[1]+f(n(x+".py"))+m[2],s)
if "`early.py` | " not in s:
    l=next(x for x in s.split("\n") if x.startswith("| `cxx.py` |")); s=s.replace(l,l+f"\n| `early.py` | quali divisioni della sorgente Verilator ha tolto, processo per processo (dall'undicesima lettura) | {f(n('early.py'))} |")
else: s=re.sub(r"(\| `early\.py` \| .* \| )[\d.]+( \|)",lambda m:m[1]+f(n("early.py"))+m[2],s)
s=re.sub(r"(\| `bench\.py`, `check\.py` \| .* \| )[\d.]+( \|)",lambda m:m[1]+f(n("bench.py","check.py"))+m[2],s)
l=next(x for x in s.split("\n") if x.startswith("| `by_hand.py`, `cost.py`")); fs=re.findall(r"`(\w+\.py)`",l)
core={x+".py" for x in "tree cxx execute graph schedule moment netlist early bench check".split()}
print("not in table:",set(glob.glob("*.py"))-core-set(fs))
s=s.replace(l,re.sub(r"\| [\d.]+ \|$",f"| {f(n(*fs))} |",l))
open("/home/claude/fenvix/docs/rtl-fpga/traduttore-radice/PIANO.md","w").write(s)
