import random,sys,os
def rng(r,wmax=60):
    w=r.choice([1,2,3,4,5,7,8,9,12,16,17,24,26,31,32,33,40,wmax]); lo=r.choice([0,0,0,1,2,3,4,8,16,30]); return (lo+w-1,lo) if r.random()<.65 else (lo,lo+w-1)
def idx(r):
    n,s,w=r.choice([('i%d%s'%(w,s),s,w) for w in (1,2,3,4,5,6,7) for s in ('u','s')]); m=r.choice(['i4u','i3s','i6u'])
    return r.choice([n,n,n,f'{n} - 3',f'{n} + {m}',f'{n} + 1',f'{{{n}, 1\'b0}}',f'~{n}',f'({n} >> 1)',f'5 - {n}',f'{n}*2',f'$signed({m})',f'k{r.choice("ab")}[{m} & 7]'])
def modulo(nome,r,tipo,n):
    p=['input clk']+[f'input {"signed " if s=="s" else ""}[{w-1}:0] i{w}{s}' for w in range(1,8) for s in 'us']+['input [7:0] ka','input [0:7] kb','input [63:0] d']
    d=[];b=[];o=[]
    for k in range(n):
        h,l=rng(r); w=abs(h-l)+1; t=tipo if tipo!='mix' else r.choice(['rv','rm'])
        if t in('rv','wv'):
            sw=r.choice([1,1,1,2,3,4,8]); sw=min(sw,w); knd=r.choice(['b','+','-']) if sw>1 else 'b'
            i=idx(r); sel=f'[{i}]' if knd=='b' else f'[{i} {knd}: {sw}]'; ow=1 if knd=='b' else sw
            sg='signed ' if r.random()<.2 else ''
            if t=='rv':
                d.append(f'  reg {sg}[{h}:{l}] v{k};'); b.append(f'    v{k} <= d[{r.randint(0,3)} +: {w}] ;' if w<=60 else f'    v{k} <= d;'); o.append((k,ow)); b.append(f'    q{k} <= v{k}{sel};')
            else:
                o.append((k,w,h,l)); b.append(f'    q{k}{sel} <= d[{ow-1}:0];')
        else:
            mw=r.choice([1,4,8]); i=idx(r); d.append(f'  reg [{mw-1}:0] m{k} [{h}:{l}];')
            if t=='rm': o.append((k,mw)); lo=min(h,l); b.append(f'    m{k}[{lo} + (d[15:8] % {w})] <= d[{mw-1}:0];'); b.append(f'    q{k} <= m{k}[{i}];')
            else: o.append((k,mw)); b.append(f'    m{k}[{i}] <= d[{mw-1}:0];'); b.append(f'    q{k} <= m{k}[{min(h,l)} + (d[15:8] % {w})];')
    outs=[f'output reg [{x[1]-1}:0] q{x[0]}' if len(x)==2 else f'output reg [{x[2]}:{x[3]}] q{x[0]}' for x in o]
    return f'module {nome}('+', '.join(p+outs)+');\n'+'\n'.join(d)+'\n  always @(posedge clk) begin\n'+'\n'.join(b)+'\n  end\nendmodule\n'
if __name__=='__main__':
    dove,tipo,quanti,n,seme=sys.argv[1],sys.argv[2],*map(int,sys.argv[3:6]); os.makedirs(dove,exist_ok=True)
    for k in range(quanti):
        nm=f'{tipo}_{seme+k}'; open(f'{dove}/{nm}.v','w').write(modulo(nm,random.Random(f'{tipo}{seme+k}'),tipo,n))
