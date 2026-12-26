"""tot.py RUN: totals of a run on GitHub, for each line of corsa.txt"""
import sys,glob,re,collections,json
R=sys.argv[1]; P=sorted(glob.glob(f'/tmp/cr/b3/gh/{R}/*.txt'),key=lambda p:int(re.search(r'(\d+)\.txt',p)[1])); print(len(P),'parts')
known=collections.Counter(); oth=collections.Counter(); std=collections.defaultdict(collections.Counter); odd=0; pub=collections.Counter(); fz=collections.defaultdict(collections.Counter); gen=collections.defaultdict(collections.Counter); smp=collections.defaultdict(collections.Counter); mut=collections.Counter(); reg=collections.Counter(); lost=0; plain=collections.Counter(); pf=collections.Counter(); g=[]
for p in P:
    on=False; seen_pub=0; have=[]
    for l in open(p,errors='replace'):
        l=l.rstrip('\n')
        if l.startswith('COUNT known'): c=eval(re.search(r'\{.*?\}',l)[0]); known.update(c); odd+=int(re.search(r'expected: (\d+)',l)[1]); have.append('known')
        elif l.startswith('COUNT all | seen'):
            for k,n in re.findall(r'(seen|rare|not seen|nothing to see) (\d+)',l.split('all |')[1]): mut[k]+=int(n)
            have.append('mutants')
        elif l.startswith('COUNT all |'): reg['circuits']+=int(re.search(r'(\d+) circuits',l)[1]); lost+=int(re.search(r'here: (\d+)',l)[1]); have.append('regress')
        elif l.startswith('COUNT {') and (m:=re.search(r'\| seeds (\d+)|\| \w+ ([\w.]+): \d+ circuits',l)):
            s=m[1] or m[2]; fz[s].update(eval(re.search(r'\{.*?\}',l)[0])); have.append('fuzz'+s)
        elif l.startswith('COUNT other simulator'): oth.update(eval(re.search(r'\{.*?\}',l)[0])); have.append('other')
        elif l.startswith('COUNT standard'): n=list(map(int,re.findall(r'\d+',l))); std[l.split()[2]].update(circuits=n[0],bad=n[1],missing=n[2],unneeded=n[3]); have.append('standard')
        elif l.startswith('COUNT typed'): std[' '.join(l.split()[1:3])].update(eval(re.search(r'\{.*?\}',l)[0])); have.append('typed')
        elif l.startswith(('COUNT past the end','COUNT scale','COUNT variants')): print('  ',l); have.append(l.split()[1])
        elif re.match(r'COUNT \w+ \{',l) and 'known' not in l: gen[l.split()[1]].update(eval(re.search(r'\{.*?\}',l)[0]))
        elif l.startswith('COUNT {'):
            c=eval(re.search(r'\{.*?\}',l)[0]); n=int(re.search(r'\| (\d+) circuits',l)[1])
            if n<200 and 'public' not in have: pub.update(c); have.append('public')
            elif n<200: plain.update(c); have.append('public plain')
            else: have.append('sample')
        elif l.startswith('CASE ') and (m:=re.search(r'^CASE (\S+) \S+ \| (\w[\w ]*?): .*\| (-|[0-9a-f]{12}) \| [\d.]+s$',l)):
            f=m[1].split('/'); k='ChiBench' if f[1]=='database' else f[0] if f[0]!='chimera' else f[2]; smp[k][m[2]]+=1
    print(re.search(r'(\d+)\.txt',p)[1],' '.join(have))
print('known',dict(known),sum(known.values()),'not as expected',odd); print('public',dict(pub),sum(pub.values())); 
for s,c in sorted(fz.items()): print('fuzz',s,dict(c),sum(c.values()))
for s,c in sorted(gen.items()): print('   generator',s,dict(c),sum(c.values()))
for s,c in sorted(smp.items()): print('sample',s,dict(c),sum(c.values()))
print('other simulator',dict(oth))
for s,c in sorted(std.items()): print('standard',s,dict(c))
t=collections.Counter()
for s,c in smp.items():
    if s!='ChiBench': t.update(c)
print('sample without ChiBench',dict(t),sum(t.values()))
good=mut['seen']+mut['rare']; print('mutants',dict(mut),f"{100*good/max(good+mut['not seen'],1):.1f}% seen; the plan wants at least 95" if mut else ''); print('regress',dict(reg),'lost',lost); print('public plain',dict(plain),sum(plain.values()))
