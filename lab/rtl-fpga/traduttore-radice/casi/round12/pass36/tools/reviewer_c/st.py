import re,collections
c=collections.Counter(); t=[]
for l in open("/tmp/rev_g36_c/tmp/acc1.txt"):
    p=l.split(" ",3); t.append(float(p[2])); c[p[1]]+=1
    c["proved all" if "proved for all" in l else "NOT PROVED whole" if ", NOT PROVED:" in l else "part"]+=1
    m=re.search(r"NOT PROVED: ([^,|]*)",l)
    if m: c[m[1][:60]]+=1
print(c,"median",sorted(t)[len(t)//2],">60:",sum(x>60 for x in t),"n",len(t))
