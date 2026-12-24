import sys,re,os
for f in sys.argv[1:]:
    t=open(f).read(); d=f[:-4]; os.makedirs(d,exist_ok=True)
    for p in re.split(r'(?m)^(?=//C )',t):
        m=re.match(r'//C (\S+)',p)
        if m: open(f'{d}/{m.group(1)}.sv','w').write(p); print(f'{d}/{m.group(1)}.sv')
