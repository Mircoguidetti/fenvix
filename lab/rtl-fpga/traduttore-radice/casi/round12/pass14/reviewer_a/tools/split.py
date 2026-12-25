import sys,re
for x in re.split(r"^//# ",sys.stdin.read(),flags=re.M)[1:]:
    n,_,b=x.partition("\n"); open(sys.argv[1]+"/"+n.strip()+".sv","w").write(b)
