"""functions without `automatic` that write their result in pieces"""
import random
MIX = True


def one(s):
  r=random.Random(s); n=f"f{s}"; W=r.choice([5,11,12,24,37,40,70,100])
  def pieces(v,W):
    k=r.randrange(4); c=r.randrange(1,W)
    if k==0: return f"for (i = 0; i < {W}; i = i + 1) {v}[i] = {r.choice([f'x[{W-1}-i]','^(x >> i)','x[i] ^ e'])};"
    if k==1: return f"begin {v}[{W-1}:{c}] = x[{W-1-c}:0]; {v}[{c-1}:0] = ~x[{c-1}:0]; end"
    if k==2: return f"begin {v}[0] = ^x; for (i = 1; i < {W}; i = i + 1) {v}[i] = {v}[i-1] ^ x[i]; end"
    return f"begin {{{v}[{W-1}:{c}], {v}[{c-1}:0]}} = x + {W}'d{r.randrange(9)}; end"
  whole=lambda v: r.choice([f"{v} = x;",f"{v} = ~x;",f"{v} = x + 1;",f"{v} = 0;"])
  auto=r.choice(["","","automatic "]); 
  def body(v):
    k=r.randrange(4)
    if k==0: return pieces(v,W)
    if k==1: return f"if (e) {pieces(v,W)} else {whole(v) if MIX else pieces(v,W)}"
    if k==2: return f"case (x[1:0]) 2'd0: {pieces(v,W)} 2'd1: {pieces(v,W)} default: {whole(v) if MIX else pieces(v,W)} endcase"
    return f"begin {pieces(v,W)} if (e) {pieces(v,W)} end"
  f1=f"  function {auto}[{W-1}:0] f(input [{W-1}:0] x, input e); integer i; {body('f')} endfunction\n"
  f2=f"  function {auto}[{W-1}:0] g(input [{W-1}:0] x, input e); integer i; reg [{W-1}:0] t; begin {body('t')} g = {r.choice(['t','t ^ (t >> 1)','t + x','f(t, e)','~t','t << 1'])}; end endfunction\n"
  tk=f"  task {auto}k(input [{W-1}:0] x, input e, output [{W-1}:0] o); integer i; {body('o')} endtask\n"
  call=lambda: r.choice(["f","g"])+"("+r.choice(["a","~a","a ^ q","q"])+","+r.choice(["b[0]","b[1]","1'b1"])+")"
  def use():
    c=call(); return r.choice([c,f"{c} + 1",f"{c} * 3",f"{{4'd0, {c}}}",f"{{{c}, b}}",f"{c} >> 1",f"{c} >> b[1:0]",f"$signed({c})",f"({c} > {W}'d9)",f"({c} == {call()})",f"{c} - {call()}",f"(b[0] ? {c} : a)",f"^{c}",f"{c} % 7",f"{c} / 3",f"-{c}",f"&{c}",f"{c}[{W-1}:1]" if False else c])
  return n,f"""module {n}(input clk, input [{W-1}:0] a, input [2:0] b, output reg [{W+3}:0] y, output reg [{W+3}:0] z, output [{W+3}:0] w, output reg [{W-1}:0] q);
{f1}{f2}{tk}  reg [{W-1}:0] h;
  assign w = {use()};
  always @(posedge clk) begin y <= {use()}; {r.choice(['',f'if (b[2]) '])}z <= {use()}; k({r.choice(['a','q',call()])}, b[1], h); q <= h{r.choice([' + 1','',' >> 1'])}; end
endmodule
"""

def make(name, r): n, text = one(r.getrandbits(40)); return text.replace(n, name)
