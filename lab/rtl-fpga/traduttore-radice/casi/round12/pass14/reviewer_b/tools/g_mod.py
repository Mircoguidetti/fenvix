"""hierarchies: 2 or 3 levels of modules with parameters worked out from others, generate if/case/for with instances inside, arrays of instances, ports of unpacked arrays with ranges the other way round, ports wider or
narrower and with a sign, outputs that drive pieces of a vector, names of the level above, registers of a child written from above, clocks passed through logic"""
def make(name,r):
    c=r.choice; L=[]; mods=[]; W=c([4,7,8,9])
    a_,b_=c([(0,3),(3,0),(1,4),(4,1)]),c([(0,3),(3,0)])
    ops=["+","-","^","&","|"]
    leaf=f"""module {name}_l #(parameter W = 4, parameter int M = {r.randrange(1,9)}, parameter logic signed [5:0] S = -6'sd{r.randrange(1,20)}, localparam N = W + M)(input clk, input {c(['signed ',''])}[W-1:0] a, input [N-1:0] b, output logic {c(['signed ',''])}[N-1:0] q, output {c(['signed ',''])}[W-1:0] y);
 logic [N-1:0] st = {c(['S',"'1",'M','0'])}; generate case (M % 3) 0: begin : g always_ff @(posedge clk) st <= st {c(ops)} a; end 1: begin : g always_ff @({c(['posedge','posedge'])} clk) if (b[0]) st <= {{st[N-2:0], ^a}}; end default: begin : g logic [N-1:0] t; always_comb t = b {c(ops)} S; always_ff @(posedge clk) st <= t; end endcase endgenerate
 {c(['always_ff @(posedge clk)','always_comb'])} q = st {c(ops)} a; assign y = a {c(['>>>','<<','>>'])} b[1:0]; endmodule"""
    leaf=leaf.replace("always_ff @(posedge clk) q = ","always_ff @(posedge clk) q <= ")
    k1,k2=r.randint(3,8),r.randint(1,5)
    mid=f"""module {name}_m #(parameter W = 8, K = 2)(input clk, input [W-1:0] v [{a_[0]}:{a_[1]}], input [7:0] x, output logic [W-1:0] z [{b_[0]}:{b_[1]}], output [15:0] p);
 wire [W+{k2}-1:0] q [K]; wire {c(['signed ',''])}[W+2:0] y [K]; for (genvar i = 0; i < K; i++) begin : s if (i % 2 == {r.randrange(2)}) begin : e {name}_l #(.W(W), .M({k2})) u(.clk({c(['clk','clk'])}), .a(v[i + {min(a_)}]), .b({c(['x','x + 8%sd%d'%(chr(39),r.randrange(9)),'v[%d]'%min(a_),'{x, x}','$signed(x)'])}), .q(q[i]), .y(y[i])); end else begin : e {name}_l #({k1}, {k2}, i - 2) u(clk, {c(['x','$signed(x[3:0])','v[%d]'%max(a_)])}, x, q[i], y[i][{k1-1 if k1-1<6 else 5}:0]); assign y[i][W+2:{min(k1,6)}] = '0; end end
 always_ff @(posedge clk) begin z <= v; z[x[1:0]] <= q[x[0] % K] {c(ops)} y[0]; end assign p[7:0] = q[K-1]; {name}_l #(.W(2), .M(3)) w[{c(['3:0','0:3'])}](.clk, .a(x), .b({{4{{x[4:0]}}}}), .q(), .y(p[15:8])); endmodule"""
    d_=c([(0,3),(3,0),(2,5)]); 
    peek=f"m[0].u.w[{r.randrange(4)}].st" ; poke=c(["",f"always_ff @(negedge clk) if (e[0]) m[1].u.z[{r.randrange(4)}] <= e;"]) if 0 else ""
    top=f"""module {name}(input clk, input [7:0] d, e, output [{2*4*W+32+8-1}:0] o);
 logic [{W-1}:0] v [{d_[0]}:{d_[1]}]; always_ff @(posedge clk) begin v[{min(d_)} + 32'(e[1:0])] <= d; {c(['','v[%d] <= e;'%max(d_)])} end wire [{W-1}:0] z [2][{c(['0:3','3:0'])}]; wire [15:0] p [1:0];
 for (genvar g = 0; g < 2; g++) begin : m {name}_m #(.W({W}), .K(g + {r.randint(1,3)})) u(.clk({c(['clk','clk'])}), .v({'v' if r.random()<.6 else 'z[0]' if 0 else 'v'}), .x(g ? d : {c(['e','d ^ e','p[1][7:0]'])}), .z(z[g]), .p(p[g])); end
 assign o = {{z[0][0], z[0][1], z[0][2], z[0][3], z[1][0], z[1][1], z[1][2], z[1][3], p[0], p[1], 8'({peek})}}; endmodule"""
    return f"//C clk=2\n{leaf}\n{mid}\n{top}\n"
