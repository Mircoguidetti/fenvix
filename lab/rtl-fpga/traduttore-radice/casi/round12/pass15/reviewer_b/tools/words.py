import sys,re
for l in sys.stdin:
    m=re.findall(r"=([0-9a-f]{16,}) ",l)
    if m:
        for x in m: 
            n=len(x)//8; print(" ".join(f"{i}:{x[(n-1-i)*8:(n-i)*8].lstrip('0') or 0}" for i in range(n)))
    else: print(l,end="")
