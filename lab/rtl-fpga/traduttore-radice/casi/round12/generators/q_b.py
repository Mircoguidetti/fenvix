"""rich SystemVerilog: package with enum/struct/union, interface with modports, tasks with outputs, functions on structs, foreach/do/repeat, streaming, patterns, inside, unique/priority, generate, unpacked ports, wand/tri, UDP-free gates, inc/dec and compound operators, FIFO/arbiter blocks"""
import random
def make(name, r):
    R=r.random; C=r.choice
    wa,wb=C([3,4,5]),C([3,4,7]); TW=2+wa+wb
    n=C([2,3,4]); 
    F=["x.k","x.a","x.b"]
    b8=lambda: C(["d","e","q0","q1","u.v","{s.k,s.a,s.b}","w0","w1","8'(cnt)","t8","st","{i0.dat}","i1.dat","arr[sel]","ap[sel%%%d]"%n,"~d","8'h9c"])
    c1=lambda: C(["en","sel[0]","sel[1]","d[0]","e[3]","s.a[0]","st==S2","st inside {S0,S3}","d inside {[8'h10:8'h5f],8'h7?,8'b1?1?_??01}","i0.rdy","|cnt","s.k==KB","^d","fire","d<e","$signed(d)<$signed(e)","$signed(s.b)>0","!en","u.p.a==0"])
    def ex(k=2):
        if k<=0 or R()<.25: return b8()
        q=r.randrange(14)
        a,b=ex(k-1),ex(k-1)
        return [f"({a} + {b})",f"({a} - {b})",f"({a} ^ {b})",f"({a} & ~{b})",f"({c1()} ? {a} : {b})",f"({a} >> {C(['sel','2','d[2:0]'])})",f"8'({{<<{C(['1','2','4','3'])}{{{b8()}}}}})" if 0 else f"rv({a})",f"({a} * {b})",f"8'($signed(4'({a})) >>> {C(['1','sel'])})",f"mk(KA,{wa}'({a}),{wb}'({b})) [7:0]" if 0 else f"8'(mk({C(['KA','KB','s.k'])},{wa}'({a}),{wb}'({b})))",f"8'($countones({a}))",f"{{{b8()}[{C(['sel+:4','3:0','7-:4'])}],4'({b})}}" if 0 else f"{{4'({a}),4'({b})}}",f"({a} <<< {C(['1','sel','cnt'])})",f"({a} | {b})"][q]
    def lhs8(reg): return C(reg)
    ff_regs=["q0","q1","t8r"]; 
    def stm(k,vars,op):
        q=R()
        v=C(vars)
        if k==0 or q<.4:
            z=R()
            if op=="=" and z<.25: return f"{v} {C(['+=','-=','^=','|=','&=','<<=','>>='])} {C([ex(1),'sel','1']) }; " 
            if op=="=" and z<.32: return f"{v}{C(['++','--'])}; "
            if z<.5: return f"{v}[{C(['sel','sel+:3','3:1','7-:2','d[2:0]'])}] {op} {ex(1)}; "
            if z<.58: return f"{{{v}[3:0],{v}[7:4]}} {op} {ex(1)}; "
            if z<.64: return f"{{<<{C([1,2,4])}{{{v}}}}} {op} {ex(1)}; " if op=="<=" or 1 else ""
            return f"{v} {op} {ex()}; "
        body=lambda: "".join(stm(k-1,vars,op) for _ in range(r.randint(1,2)))
        if q<.62: return f"if ({c1()}) begin {body()}end "+(f"else begin {body()}end " if R()<.5 else "")
        if q<.72: return f"{C(['unique ','priority ','','','unique0 '])}case (st) S0: begin {body()}end S1,S2: begin {body()}end default: begin {body()}end endcase "
        if q<.8: return f"case (d) inside [8'h20:8'h7f]: begin {body()}end 8'b1???_?0?1: begin {body()}end default: begin {body()}end endcase "
        if q<.86: return f"casez ({{sel,en}}) 4'b1??0: begin {body()}end 4'b?1?1: begin {body()}end default: ; endcase "
        if q<.93: return f"repeat ({C([2,3])}) begin {body()}end "
        return f"for (int j=0;j<{C([2,3,5])};j++) begin if (d[j]^sel[0]) begin {body()}end end "
    init=lambda vs: "".join(f"{v} = {ex(1) if 0 else C(['d','e','8\'h0','q0','cnt'])}; " for v in vs)
    comb=init(["w0"])+"".join(stm(2,["w0"],"=") for _ in range(r.randint(1,3)))
    comb=comb.replace("w1","q1").replace("t8 ","t8r ").replace("i1.dat","q0").replace("i0.dat","q1").replace("i0.rdy","en").replace("fire","en")
    import re
    # w0: only from registers and inputs, or itself after it has a value
    clean=lambda t,ok: re.sub(r"\b(w0|w1|t8|fire|i0\.dat|i1\.dat|i0\.rdy)\b(?!\w)",lambda m: m.group(0) if m.group(0) in ok else {"w0":"q0","w1":"q1","t8":"t8r","fire":"en","i0.dat":"d","i1.dat":"e","i0.rdy":"en"}[m.group(0)],t)
    comb=clean(comb,{"w0"}); w1body=clean(init(["w1"])+"".join(stm(2,["w1"],"=") for _ in range(r.randint(1,3))),{"w0","w1"})
    ff="".join(stm(2,ff_regs,"<=") for _ in range(r.randint(2,5)))
    ffb="t8 = %s; "%C(["d","q0","e"])+"".join(stm(2,["t8"],"=") for _ in range(r.randint(1,3)))
    ff=re.sub(r"\bt8\b","w1",ff) if R()<.5 else ff; useT="t8" in re.sub("t8r","",ff)
    ffb=clean(ffb,{"t8","w0","w1","i0.dat","i0.rdy","fire","i1.dat"})
    one = f"  always_ff @(posedge clk) begin {'' if not useT else 'automatic logic [7:0] t8; '+ffb}\n    if (rst) begin q0<=8'h{r.randrange(256):02x}; q1<='0; t8r<='1; end else begin\n      {ff} end end"
    arrw=C([f"arr[sel] <= {ex(1)};",f"arr[sel][d[1:0]+:2] <= {ex(1)};",f"foreach (arr[j]) if (d[j%8]) arr[j] <= arr[(j+1)%8]^{ex(1)};",f"begin arr[sel] <= {ex(1)}; arr[sel^1][3:0] <= {ex(1)}; end", f"{{arr[sel],arr[3'(sel+1)]}} <= {{{ex(1)},{ex(1)}}};"]); arrw=re.sub(r"\bt8\b","t8r",arrw)
    apw=re.sub(r"\bt8\b","t8r",C([f"ap <= '{{default:{ex(1)}}};" ,f"for (int j=0;j<{n};j++) ap[j] <= j==0 ? {ex(1)} : ap[j-1];",f"ap[0:{n-2}] <= ap[1:{n-1}]; ap[{n-1}] <= {ex(1)};"]))
    sw=re.sub(r"\bt8\b","t8r",C([f"s <= mk(KB,{wa}'({ex(1)}),{wb}'({ex(1)}));",f"begin s.a <= {ex(1)}; if ({c1()}) s.k <= kk_t'({ex(1)}); s.b[1+:2] <= {ex(1)}; end",f"s <= '{{k:s.k.next(), a:{ex(1)}, b:{ex(1)}}};",f"{{s.b,s.k,s.a}} <= {{{ex(1)},{ex(1)}}};"]))
    uw=re.sub(r"\bt8\b","t8r",C([f"u.v <= {ex(1)};",f"begin u.p.a <= {ex(1)}; u.n[1] <= {ex(1)}; end",f"u.n[sel[0]] <= {ex(1)};"]))
    rstk=C(["posedge clk","posedge clk or posedge rst"]); ck2=C(["posedge clk","negedge clk"])
    nege=re.sub(r"\bt8\b","t8r",ex(1)); nxt=clean(C(["st.next()","S0","st_t'(d[1:0])","st.prev()"]),set())
    return f"""//C clk=2 rst
package {name}_p; typedef enum logic [1:0] {{KA=2'd{r.randrange(2)},KB=2'd2,KC=2'd3}} kk_t; typedef enum logic [2:0] {{S0=3'd0,S1=3'd3,S2=3'd4,S3=3'd6}} st_t;
  typedef struct packed {{kk_t k; logic [{wa-1}:0] a; logic {C(['signed ',''])}[{wb-1}:0] b;}} s_t; typedef union packed {{logic [7:0] v; logic [1:0][3:0] n; struct packed {{logic [2:0] a; logic [4:0] b;}} p;}} u_t;
  function automatic s_t mk(kk_t k, logic [{wa-1}:0] a, logic [{wb-1}:0] b); mk = '{{k,a,b}}; if (a==0) mk.k = KC; endfunction
  function automatic logic [7:0] rv(input logic [7:0] x); logic [7:0] y; {C(['foreach (y[i]) y[i]=x[7-i]; return y;','y=x; for (int i=0;i<4;i++) {y[i],y[7-i]} = {y[7-i],y[i]}; rv=y;','rv={<<2{x}};','int i; i=0; rv=0; while (i<8) begin rv[i]=x[i^1]; i++; end','y=8\'h0; do begin y={y[6:0],x[0]}; x=x>>1; end while (0); return y^x;'])} endfunction
endpackage
interface {name}_if(input logic clk, rst); logic val, rdy; logic [7:0] dat; modport src(output val,dat,input rdy,clk,rst); modport dst(input val,dat,clk,rst,output rdy,import fire); function automatic logic fire(); return val && rdy; endfunction endinterface
module {name}_st #(parameter int K=1, parameter bit B=0)({name}_if.dst i, {name}_if.src o);
  if (B) begin : g logic [7:0] m[2]; logic [1:0] c; assign i.rdy = c!=2; assign o.val = |c; assign o.dat = m[0];
    always_ff @(posedge i.clk) if (i.rst) c<=0; else begin if (o.rdy && o.val) begin m[0]<=m[1]; c<=c-1; if (i.fire()) begin m[c-1]<=i.dat+8'(K); c<=c; end end else if (i.fire()) begin m[c]<=i.dat+8'(K); c<=c+1; end end end
  else begin : g logic v; logic [7:0] b; assign i.rdy = !v | o.rdy; assign o.val=v, o.dat=b; always_ff @(posedge i.clk) if (i.rst) v<=0; else if (i.rdy) begin v<=i.val; b<=i.dat^8'(K); end end
endmodule
module {name} import {name}_p::*; (input clk, rst, en, input [2:0] sel, input [7:0] d, e, output [7:0] o0, o1, output logic [7:0] ap [{n}], output [{TW-1}:0] os, output [7:0] ow, ou, output [2:0] ost, output iv, ir, output [7:0] id, output logic [7:0] neg);
  s_t s; u_t u; st_t st; logic [7:0] q0,q1,t8r,w0,w1; logic [7:0] arr [8]; logic [4:0] cnt; {name}_if i0(.*); {name}_if i1(.*); {name}_if i2(.*); wire fire = i0.fire();
  assign i0.val = {C(['en','d[2]','en&e[1]'])}; assign i0.dat = d ^ {C(['e','q0','8\'h0'])}; assign i2.rdy = {C(['sel[2]','e[0]','cnt[0]','1\'b1'])};
  {name}_st #({r.randrange(9)},{r.randrange(2)}) a(.i(i0),.o(i1)); {name}_st #(.K({r.randrange(9)}),.B({r.randrange(2)})) b(i1,i2);
  always_comb begin {comb}end
  always_comb begin {w1body}end
{one}
  always_ff @(posedge clk) if (rst) foreach (arr[j]) arr[j] <= 8'(j*{r.randrange(40)}); else if ({c1()}) {arrw}
  always_ff @(posedge clk) begin {apw} end
  always_ff @({rstk}) if (rst) s <= '{{KA,'0,'1}}; else {sw}
  always_ff @(posedge clk) {uw}
  always_ff @({rstk}) if (rst) begin st<=S0; cnt<=0; end else begin if ({c1()}) st <= {nxt}; cnt <= cnt + {C(['1','en','sel'])}; end
  always_ff @({ck2}) neg <= {nege};
  assign o0=q0^t8r, o1=q1, os=s, ow=w0^w1, ou=u, ost=st, iv=i2.val, ir=i0.rdy, id=i2.dat;
endmodule
"""
