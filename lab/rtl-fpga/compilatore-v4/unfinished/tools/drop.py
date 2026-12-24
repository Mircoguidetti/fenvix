import re,sys
f='/home/claude/fenvix/lab/rtl-fpga/compilatore-v4/mutants.txt'
s=open(f).read().split('\n'); listed={l for l in s if l.strip() and not l.startswith('#')}
seen={re.sub(r'^SEEN .*? : ','',l) for l in open('/tmp/r3.log').read().split('\n') if l.startswith('SEEN') and not l.startswith('SEEN None')}
seen|={re.match(r'DIFFERS on .*?reach it\): (.*)',l)[1] for l in open('/tmp/reasons1.log').read().split('\n') if l.startswith('DIFFERS') and 'command 89' not in l}
print(len(listed),len(seen),[x for x in seen if x not in listed])
out=[l for l in s if l not in seen]; r=[]
for i,l in enumerate(out):
    if l.startswith('# '):
        j=i+1
        while j<len(out) and not out[j].strip(): j+=1
        if j>=len(out) or out[j].startswith('# '): continue
    r.append(l)
t=re.sub(r'\n{3,}','\n\n','\n'.join(r)).strip()+'\n'
if len(sys.argv)>1: open(f,'w').write(t)
print(t if len(sys.argv)<2 else '')
