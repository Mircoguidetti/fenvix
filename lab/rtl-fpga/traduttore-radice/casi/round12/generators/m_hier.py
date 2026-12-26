"""hierarchy: a leaf used by copies with other parameters and types, in arrays of instances, through interfaces with modports and functions, packed structs and unions on the ports, packages, generate chosen by parameter; signed data; one or two clocks"""
def make(name,r):
    P=lambda *x:r.choice(x); two=r.random()<.45; ck=["clk","ck"][:1+two]; w=P(6,8,12,16,34); i=name; s=P("","signed "); L=[]; n=P(2,3,4); mode=[P(0,1,2,3) for _ in range(5)]
    dp=P(2,3,4); ab=(dp-1).bit_length()
    pre=f"""package pk_{i}; localparam int W = {w}; typedef enum logic [1:0] {{IDLE, RUN = {P(1,2)}, HALT = 3}} st_e; typedef struct packed {{st_e s; logic {s}[W-1:0] d; logic v;}} pk_t; typedef union packed {{pk_t p; logic [W+2:0] w; struct packed {{logic [2:0] hi; logic [W-1:0] lo;}} q;}} un_t;
function automatic logic {s}[W-1:0] mix(input logic {s}[W-1:0] x, input logic {P('','signed ')}[3:0] k); return {P('x + W\'(k)','(x >>> 1) ^ W\'(k)','x - {{(W-4){k[3]}}, k}','k[0] ? ~x : x << 1','x * k')}; endfunction endpackage
interface if_{i} #(parameter int N = 4, type T = logic [7:0]) (input logic clk); import pk_{i}::*; T d; logic v, r; logic [N-1:0] tag; logic [$clog2(N+1)-1:0] cnt; modport src(output d, v, tag, input r, clk, cnt); modport dst(input d, v, tag, clk, output r, import busy); function automatic logic busy(); return {P('v && !r','v & ~r','cnt != 0')}; endfunction
always_ff @(posedge clk) if (v && r) cnt <= cnt == N ? '0 : cnt + 1'b1; endinterface
"""
    rst=P(""," or negedge rn"); rc=f"if (!rn) "
    pre+=f"""module lf_{i} #(parameter int W = 4, MODE = 0, parameter type T = logic [W-1:0], parameter T INIT = T'({P(0,1,5)})) (input clk, rn, en, input T a, b, output T q, output logic f);
if (MODE == 0) begin : g T r; always_ff @(posedge clk{rst}) {rc}r <= INIT; else if (en) r <= T'(a + b); assign q = r; assign f = ^r; end
else if (MODE == 1) begin : g T r [{dp}]; logic [{ab-1}:0] p; always_ff @(posedge clk{rst}) {rc}begin p <= 0; r <= '{{default: INIT}}; end else if (en) begin p <= p == {dp-1} ? 0 : p + 1; r[p] <= a; end assign q = r[p]; assign f = p == {dp-1}; end
else if (MODE == 2) begin : g T l; always_latch if (!clk) l = {P('en ? a : b','a ^ b','T\'(a - b)')}; always_ff @(posedge clk) q <= l; assign f = {P('1\'b0','l == q','en')}; end
else begin : g always_comb begin q = b; f = 0; for (int k = 0; k < W; k++) if (a[k]) begin q = T'(b >> k); f = k[0]; {P('break;','')} end end end endmodule
module sk_{i} #(parameter int N = 4, D = 2, parameter type T = logic [7:0]) (if_{i}.dst s, if_{i}.src m, input rn);
T b [D]; logic [D-1:0] v; logic [N-1:0] t [D]; assign s.r = !v[0] {P('','|| m.r','|| (&v & m.r)')}; assign m.v = {P('v[0]','v[D-1]','|v')}; assign m.d = b[{P('0','D-1')}]; assign m.tag = t[D-1] {P('','^ N\'(s.busy())')};
always_ff @(posedge s.clk{rst}) {rc}begin v <= '0; {P('b <= \'{default: \'0};','')} end else begin for (int k = 1; k < D; k++) begin if (m.r) begin v[k] <= v[k-1]; b[k] <= b[k-1]; t[k] <= t[k-1]; end end if (s.r) begin v[0] <= s.v; b[0] <= s.d; t[0] <= s.tag; end end endmodule
"""
    L.append(f"import pk_{i}::*; un_t u, ur; assign u.w = (W+3)'(a); always_ff @(posedge {P(*ck)}) begin ur <= u; if (a[1]) ur.p.s <= {P('RUN','st_e\'(b[1:0])')}; else if (b[0]) ur.q.hi[{P('0','1',' b[4]')}] <= b[3]; end")
    L.append(f"if_{i} #(.N({P(3,4,5)}), .T(pk_t)) x [{n}] (.clk({P(*ck)})); " if False else f"if_{i} #(.N(3), .T(pk_t)) x0 (.clk({ck[0]})), x1 (.clk({ck[0]})); if_{i} #(.N({P(4,5)})) z0 (.clk({ck[-1]})), z1(.clk({ck[-1]}));")
    L.append(f"assign x0.d = {P('ur.p','u.p','pk_t\'(ur.w ^ u.w)')}; assign x0.v = a[2]; assign x0.tag = b[2:0]; assign x1.r = {P('b[1]','!x1.tag[0]','z1.v')}; sk_{i} #(.N(3), .D({P(2,3)}), .T(pk_t)) s0 (.s(x0), .m(x1), .rn);")
    L.append(f"assign z0.d = {P('x1.d.d[5:0]','8\'(a)','mix(x1.d.d, b[3:0])')}; assign z0.v = {P('x1.v','b[2]')}; assign z0.tag = {P('b','x1.tag','\'1')}; assign z1.r = {P('a[0]','1\'b1')}; sk_{i} #(.N($bits(z0.tag)), .D({P(2,2,4)})) s1 (.s(z0), .m(z1), .rn);")
    L.append(f"logic {s}[W-1:0] q [{n}]; logic [{n-1}:0] f; for (genvar g = 0; g < {n}; g++) begin : gg localparam int M = {P('g % 4','(g + '+str(P(1,2,3))+') % 4','g == 0 ? '+str(P(0,1,2,3))+' : '+str(P(0,1,2,3)))}; if (g == 0) lf_{i} #(.W(W), .MODE(M), .T(logic {s}[W-1:0])) l (.clk({P(*ck)}), .rn, .en(a[g]), .a(ur.p.d), .b(mix(b, a[3:0])), .q(q[g]), .f(f[g])); else lf_{i} #(W{P('',' ')}, M, logic {s}[W-1:0]{P('',', W\'(g + 3)')}) l (.clk({P(*ck)}), .rn, .en(f[g-1]), .a(q[g-1]), .b({P('mix(q[g-1], 4\'(g))','b','a')}), .q(q[g]), .f(f[g])); end")
    L.append(f"assign y = q[{n-1}]; assign o = {{x1.v, x1.d, x1.tag, x1.cnt}}; assign p = {{z1.v, z1.d, 8'(z1.tag), 4'(z1.cnt), f}};")
    per=f"clk=2,ck={P('4@1','6@1','4@0','2@0','10@3')} rn" if two else "clk=2 rn"
    return f"//C {per}\n{pre}module {name}(input clk, {'input ck, ' if two else ''}input rn, input {s}[{w-1}:0] a, b, output {s}[{w-1}:0] y, output [{w+8}:0] o, output [{20+n}:0] p);\n"+"\n".join(L)+"\nendmodule\n"
