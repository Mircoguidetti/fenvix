import sys,os,re
src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
for b in re.split(r"(?m)^(?=//clk )",open(src).read()):
    if b.startswith("//clk"): open(f"{out}/{b.split()[1]}.sv","w").write(b)
