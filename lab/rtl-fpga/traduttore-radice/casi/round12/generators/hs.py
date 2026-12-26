"""streams with any size of piece, powers with exponents of any width, and what reads them in something wider"""
def make(name, r):
    P=lambda *x: r.choice(x); I=[(f"a{k}", P(3,8,13,16,17,31,32,33,40,48,63,64,65,70,96,100,128)) for k in range(4)]; L=[]; O=[]
    v=lambda: r.choice(I)
    def e():
        n,w=v(); m,u=v(); k=r.randrange(8); N=min(w,P(1,2,3,5,7,8,16,31,32,33,35,40,63,64,65,66,96,w,max(w-1,1)))
        if k<3: x=f"{{<<{N}{{{P(n, n, f'{n}, {m}')}}}}}"
        elif k==3: x=f"{{>>{N}{{{n}, {m}}}}}"
        elif k<6: x=f"({n} ** {P(m, f'{m}[{r.randrange(u)}:0]', '2', '3', str(u)+chr(39)+'d5')})"
        elif k==6: x=f"($signed({n}) ** {P(m, '$signed('+m+')', '3')})"
        else: x=f"(2 ** {m})"
        if x[0]=="{" : t=f"t{len(L)}"; W=w+(u if ',' in x else 0); L.append(f"wire [{W-1}:0] {t}; assign {t} = {x};"); x=t
        return x
    for k in range(r.randint(3,5)):
        W=P(8,16,20,32,33,40,64,65,90,128); x=e(); y=e(); op=P("+","^","-","|","&",">>","/"); f=P(f"{x}",f"{x} {op} {y}",f"{{{x}, {y}}}",f"({x} > {y})",f"{P(8,33,64)}'({x}) {op} {y}",f"({v()[0]}[0] ? {x} : {y})",f"~{x}",f"^{x}") if not (x.startswith("(") and 0) else x
        if "**" in f and f.startswith("{"): f=f"{x} {op} {y}"
        L.append(f"wire [{W-1}:0] o{k}_; assign o{k}_ = {f};"); O.append((f"o{k}_",W))
    T=sum(w for _,w in O)
    return f"//C clk=2\nmodule {name}(input clk, {', '.join(f'input [{w-1}:0] {n}' for n,w in I)}, output logic [{T-1}:0] o);\n"+"\n".join(L)+f"\nalways_ff @(posedge clk) o <= {{{', '.join(n for n,_ in O)}}};\nendmodule\n"
