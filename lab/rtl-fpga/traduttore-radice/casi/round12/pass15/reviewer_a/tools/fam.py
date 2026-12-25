"""python3 -I fam.py LIMIT name [n1 n2 ..]: time of families that scale.py does not have"""
import sys,os,signal
sys.path.insert(0,os.environ["FRONT"]); sys.setrecursionlimit(20000)
import scale
J="\n".join; flat=scale.flat; many=scale.many
def behind2(n,sense,body,extra=lambda i:""):
    deep=20*n
    return flat(J([" logic [63:0] s0; always_ff @(posedge clk) s0 <= a;",*(f" wire w{i} = {f'w{i-3}' if i>9 else f's0[{i}]'} {'&|^'[i%3]} ~{f'w{i-7}' if i>9 else f's0[{i+9}]'};" for i in range(deep)),
      *(extra(i)+" "+sense.format(i=i,j=deep-1-i)+body.format(i=i,k=i%8) for i in range(n))]),n,n)
F={
 "rst_plain":(40,lambda n:behind2(n,"wire r{i} = w{j};"," always_ff @(posedge clk or posedge r{i}) if (r{i}) o[{i}]<=0; else o[{i}]<=d[{k}];")),
 "rst_not":(40,lambda n:behind2(n,"wire r{i} = ~w{j} & a[1];"," always_ff @(posedge clk or negedge r{i}) if (!r{i}) o[{i}]<=0; else o[{i}]<=d[{k}];")),
 "clk_logic":(40,lambda n:behind2(n,"wire r{i} = w{j};"," always_ff @(posedge r{i}) o[{i}]<=d[{k}];")),
 "clk_xor":(40,lambda n:behind2(n,"wire r{i} = clk ^ w{j};"," always_ff @(posedge r{i}) o[{i}]<=d[{k}];")),
 "clk_mux":(40,lambda n:behind2(n,"wire r{i} = w{j} ? clk : ~clk;"," always_ff @(posedge r{i}) o[{i}]<=d[{k}];")),
 "clk_reg":(40,lambda n:behind2(n,"logic c{i}; always_ff @(posedge clk) c{i} <= w{j};"," always_ff @(posedge c{i}) o[{i}]<=d[{k}];")),
 "latch_en":(40,lambda n:behind2(n,"logic l{i}; always_latch if (!clk) l{i} = w{j}; "," always_latch if (clk & l{i}) o[{i}]=d[{k}];")),
 "latch_en2":(40,lambda n:behind2(n,"","always_latch if (w{i}) o[{i}]=d[{k}];")),
 "bytes_genvar":(64,lambda n:f"module t(input clk, input [{8*n-1}:0] d, input [{n-1}:0] be, output logic [{8*n-1}:0] q); for (genvar i=0;i<{n};i++) always_ff @(posedge clk) if (be[i]) for (int k=8*i;k<8*i+8;k++) q[k] <= d[k]; endmodule\n"),
 "bytes_wide":(64,lambda n:f"module t(input clk, input [{8*n-1}:0] d, input [{n-1}:0] be, output logic [{8*n-1}:0] q); for (genvar i=0;i<{n};i++) always_ff @(posedge clk) for (int k=0;k<{n};k++) if (k==i && be[i]) q[8*k+:8] <= d[8*k+:8]; endmodule\n"),
 "inst_param":(64,lambda n:f"module r #(parameter P=0)(input clk, input [31:0] d, input we, output logic [31:0] q); always_ff @(posedge clk) if (we) for (int k=0;k<8;k++) q[(k+P)%32] <= d[k]; endmodule module t(input clk, input [31:0] d, input [{n-1}:0] we, output [{32*n-1}:0] q); for (genvar i=0;i<{n};i++) r #(i) u(clk,d,we[i],q[32*i+:32]); endmodule\n"),
 "xbar":(8,lambda n:f"module t(input clk, input [{8*n-1}:0] d, input [{n*n-1}:0] g, output logic [{8*n-1}:0] q); logic [{n-1}:0][7:0] x; always_comb begin x='0; for (int i=0;i<{n};i++) for (int j=0;j<{n};j++) if (g[i*{n}+j]) x[i] |= d[8*j+:8]; end always_ff @(posedge clk) q<=x; endmodule\n"),
 "latchfile":(32,lambda n:flat(f" logic [7:0] m [{n}]; for (genvar i=0;i<{n};i++) begin:x logic e; always_latch if (!clk) e = s[$clog2({n})-1:0]==i; wire c = clk & e; always_latch if (c) m[i] = d; end assign o = m[a[$clog2({n})-1:0]];",n)),
 "latch_pipe":(50,lambda n:flat(" logic [7:0] "+",".join(f"l{i}" for i in range(n))+";"+J(f" always_latch if ({'!' if i%2==0 else ''}clk) l{i} = {f'l{i-1}+1' if i else 'd'};" for i in range(n))+f" assign o=l{n-1};",n)),
 "gate_chain":(20,lambda n:flat(" wire c0=clk;"+J(f" logic l{i}; always_latch if (!c{i-1}) l{i}=a[{i%64}]; wire c{i}=c{i-1}&l{i}; always_ff @(posedge c{i}) o[{i%8}]<=d[{i%8}];" if i>7*0+1 and i<9 else f" logic l{i}; always_latch if (!c{i-1}) l{i}=a[{i%64}]; wire c{i}=c{i-1}&l{i}; logic q{i}; always_ff @(posedge c{i}) q{i}<=d[{i%8}];" for i in range(1,n))+f" always_comb o[0]=q{n-1};" ,n) if False else flat(" wire c0=clk; logic ["+str(n)+":0] q;"+J(f" logic l{i}; always_latch if (!c{i-1}) l{i}=a[{i%64}]; wire c{i}=c{i-1}&l{i}; always_ff @(posedge c{i}) q[{i}]<=d[{i%8}];" for i in range(1,n))+f" assign o=q[{n-1}:{n-8}];",n)),
 "ripple":(16,lambda n:flat(f" logic [{n-1}:0] q=0; always_ff @(posedge clk) q[0]<=~q[0];"+J(f" always_ff @(negedge q[{i-1}]) q[{i}]<=~q[{i}];" for i in range(1,n))+f" assign o=q[{n-1}:{n-8}];",n)),
 "structs":(64,lambda n:f"typedef struct packed {{logic v; logic [6:0] x; logic [7:0] y;}} e_t; module t(input clk, input [7:0] d, input [$clog2({n})-1:0] p, input v, output logic [7:0] o); e_t [{n-1}:0] m; always_ff @(posedge clk) begin if (v) begin m[p].v<=1; m[p].x<=d[6:0]; m[p+1].y<=d; end for (int i=0;i<{n};i++) if (m[i].y==d) m[i].v<=0; end assign o=m[d[$clog2({n})-1:0]].y; endmodule\n"),
 "ucond":(64,lambda n:flat(f" logic [{n-1}:0] v; always_ff @(posedge clk) for (int i=0;i<{n};i++) v[(i<{n//2}) ? i+{n//2} : i-{n//2}] <= a[i%64]; assign o=v[7:0];",n)),
 "rotpos":(64,lambda n:flat(f" logic [{n-1}:0] v; always_ff @(posedge clk) for (int i=0;i<{n};i++) v[(i+s[$clog2({n})-1:0])%{n}] <= a[i%64]; assign o=v[7:0];",n)),
 "guarded":(64,lambda n:flat(f" logic [{n-1}:0] v; always_ff @(posedge clk) for (int i=0;i<{n//4};i++) if (s[9:0]+i<{n}) v[s[9:0]+i] <= a[i%64]; assign o=v[7:0];",n)),
 "task":(64,lambda n:flat(f" logic [7:0] m [{n}]; task put(input int k, input [7:0] x); m[k] <= x; endtask always_ff @(posedge clk) begin {' '.join(f'if (a[{i%64}]) put({i}, d+{i%99});' for i in range(n))} end assign o=m[s[$clog2({n})-1:0]];",n)),
 "ifgen":(64,lambda n:flat(f" logic [7:0] m [{n}]; for (genvar i=0;i<{n};i++) always_ff @(posedge clk) if (a[i%64]) m[i] <= i>0 ? m[i>0?i-1:0] : d; assign o=m[{n-1}];",n)),
 "ring_latches":(32,lambda n:flat(J(f" logic [7:0] l{i}; logic e{i};" for i in range(n))+" logic [7:0] rd; always_comb begin rd=0; "+" ".join(f"e{i} = s[7:0]=={i} & !clk; if (s[15:8]=={i}) rd=l{i};" for i in range(n))+" end"+J(f" always_latch if (e{i}) l{i}=d;" for i in range(n))+" assign o=rd;",n)),
 "ring_latches2":(32,lambda n:flat(f" logic [{n-1}:0] e; logic [7:0] l [{n}]; logic [7:0] rd; always_comb begin rd=0; for (int i=0;i<{n};i++) begin e[i]=s[7:0]==i & !clk; if (s[15:8]==i) rd=l[i]; end end for (genvar i=0;i<{n};i++) always_latch if (e[i]) l[i]=d; assign o=rd;",n)),
 "unread_logic":(200,lambda n:flat(J(f" logic [15:0] u{i}; assign u{i}[7:0]=d+{i}; logic [7:0] q{i}; always_ff @(posedge clk) q{i}<=u{i}[15:8]^u{i}[7:0];" for i in range(n))+f" assign o=q0^q{n-1};",n)),
 "delays":(200,lambda n:flat(J(f" logic [7:0] q{i}; always_ff @(posedge clk) q{i}<= #1 {f'q{i-1}' if i else 'd'}+1;" for i in range(n))+f" assign o=q{n-1};",n)),
 "mult_modules":(50,lambda n:J(f"module m{i}(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q<=d+{i}; endmodule" for i in range(n))+flat(J(f" logic [7:0] q{i}; m{i} u{i}(clk,{f'q{i-1}' if i else 'd'},q{i});" for i in range(n))+f" assign o=q{n-1};",n)),
 "fifo_lanes":(16,lambda n:many("logic [7:0] m [8]; logic [2:0] w, r; always_ff @(posedge clk or posedge a[63]) if (a[63]) begin w<=0; r<=0; end else begin if (a[i%60]) begin m[w]<=d; w<=w+1; end if (a[(i+7)%60]) r<=r+1; end assign o[8*i +: 8] = m[r];",n)),
 "gates_known":(40,lambda n:flat(" logic en=1;"+J(f" logic l{i}; always_latch if (!clk) l{i}=a[{i%64}] | en; wire c{i}=clk&l{i}; logic [7:0] q{i}; always_ff @(posedge c{i}) q{i}<={f'q{i-1}' if i else 'd'};" for i in range(n))+f" assign o=q{n-1};",n)),
 "divclocks":(40,lambda n:flat(J(f" logic [3:0] k{i}; logic c{i}; always_ff @(posedge clk) if (k{i}==a[3:0]) begin k{i}<=0; c{i}<=~c{i}; end else k{i}<=k{i}+1; wire g{i}=a[{i%60}]?c{i}:clk; logic q{i}; always_ff @(posedge g{i}) q{i}<=d[{i%8}];" for i in range(n))+f" assign o={{8{{q{n-1}}}}};",n)),
 "rst_sync":(40,lambda n:flat(J(f" logic r{i}, s{i}; wire x{i} = a[0] | (s[5:0]=={i}); always_ff @(posedge clk or posedge x{i}) if (x{i}) {{s{i},r{i}}}<=3; else {{s{i},r{i}}}<={{r{i},1'b0}}; logic [7:0] q{i}; always_ff @(posedge clk or posedge s{i}) if (s{i}) q{i}<=0; else q{i}<={f'q{i-1}' if i else 'd'};" for i in range(n))+f" assign o=q{n-1};",n)),
 "rst_reg":(40,lambda n:flat(f" logic [{n-1}:0] sw; always_ff @(posedge clk) if (a[0]) sw[s[$clog2({n})-1:0]]<=d[0]; "+J(f" wire x{i} = a[1] | ~sw[{i}]; logic [7:0] q{i}; always_ff @(posedge clk or posedge x{i}) if (x{i}) q{i}<=0; else q{i}<={f'q{i-1}' if i else 'd'};" for i in range(n))+f" assign o=q{n-1};",n)),
 "rst_fsm":(20,lambda n:flat(J(f" logic [2:0] f{i}; wire b{i} = f{i}==5 | (f{i}==2 & {f'b{i-1}' if i else 'a[2]'}); wire x{i} = b{i} ^ {f'x{i-1}' if i else 'a[3]'}; always_ff @(posedge clk) f{i}<=f{i}+{f'x{i-1}' if i else 'a[1]'}; logic [7:0] q{i}; always_ff @(posedge clk or posedge x{i}) if (x{i}) q{i}<=0; else q{i}<=d;" for i in range(n))+f" assign o=q{n-1};",n)),
 "most1":(64,lambda n:flat(f" logic [{4*n-1}:0] v; always_ff @(posedge clk) for (int i=0;i<{n};i++) if (a[i%64]) v[s[11:0]+i] <= d[i%8]; assign o=v[7:0];",n)),
 "most2":(64,lambda n:flat(f" logic [{8*n-1}:0] v; always_ff @(posedge clk) for (int i=0;i<{n};i++) if (a[i%64]) v[(s[11:0]^i)*8 +: 8] <= d; assign o=v[7:0];",n)),
 "most3":(64,lambda n:flat(f" logic [7:0] v [{n}]; for (genvar i=0;i<{n};i++) always_ff @(posedge clk) if (a[i%64]) v[i][(s[11:0]+i)%9] <= d[0]; assign o=v[3];",n)),
 "most4":(64,lambda n:flat(f" logic [{n-1}:0][7:0] v; for (genvar i=0;i<{n};i++) always_ff @(posedge clk) if (a[i%64]) v[i][s[3:0]+:2] <= d[1:0]; assign o=v[3];",n)),
}
if __name__=="__main__":
    lim=int(sys.argv[1]); signal.alarm(lim)
    k=sys.argv[2]; ns=list(map(int,sys.argv[3:])) or [F[k][0]<<s for s in range(3)]; scale.FAMILIES.update(F)
    for n in ns:
        r=scale.one(k,n); print(k,n,r if isinstance(r,str) else "%.1f + %.1f"%r,flush=True)
