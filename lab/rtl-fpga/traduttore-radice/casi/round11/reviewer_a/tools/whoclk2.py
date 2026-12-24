"""in the list of the project (without chimera): how often a signal that looks like a reset, or an enable, is taken for a clock"""
import sys, os, random, tempfile, collections, shutil, re, subprocess; sys.path.insert(0,"/tmp/rev_g11_a"); import mine
sys.path.insert(0, mine.R + "traduttore-radice/front"); import tree, netlist, public
rows=[l.split("\t")[:2] for l in open("/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/raccolte/esiti/prova-piccola-oggi.tsv") if l.strip() and not l.startswith("#")]
rows=[r for r in rows if not r[0].startswith("chimera")]; random.Random(5).shuffle(rows); a,b=map(int,sys.argv[1].split("-")); c=collections.Counter(); out=[]
MAP={"yosys":"yosys","verilator":"verilator","iverilog":"iverilog","sv-tests":"sv-tests","vtr":"vtr","vloghammer":"VlogHammer","VlogHammer":"VlogHammer","verismith":"verismith"}
for f,top in rows[a:b]:
    p="/tmp/racc/"+f
    if not os.path.exists(p): c["missing"]+=1; continue
    if public.SYSTEM.search(open(p,"rb").read()): c["skipped"]+=1; continue
    d=tempfile.mkdtemp(dir=mine.W)
    try: tree.verilator([p],top,d); t=tree.load(d); cl,rs=netlist.clocks_of(t)
    except Exception as e: c["no "+type(e).__name__]+=1; continue
    finally: shutil.rmtree(d,ignore_errors=True)
    if not cl: c["no clock"]+=1; continue
    odd=[x for x in cl if re.search(r"rst|reset|clr|clear|set|^en|enable|_en|load",x,re.I)]
    c["with clocks"]+=1
    if odd and len(cl)>1: c["odd clock"]+=1; out.append((f,top,sorted(cl)))
print(dict(c)); print(*out,sep="\n")
