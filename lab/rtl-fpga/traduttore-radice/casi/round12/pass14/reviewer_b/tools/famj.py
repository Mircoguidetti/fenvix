import sys,os; sys.path.insert(0,"/tmp/rev_g14_b/tools"); sys.path.insert(0,os.environ["FRONT"]); import fam
for k,(n,f) in fam.F.items():
    open(f"/tmp/rev_g14_b/findings/fam/{k.replace(' ','_')}.sv","w").write(f(n).replace("module t(","module t_"+k.replace(" ","_")+"(",1).replace(");\n",");\n",1))
