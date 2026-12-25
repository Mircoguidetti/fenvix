module t_asc(input clk, input [0:15] a, input [3:0] i, output logic [0:7] q, output logic [7:0] r); //CLK clk=2
logic [1:8] m [3:0]; logic [-1:-8] n;
always_ff @(posedge clk) begin m[i[1:0]] <= a[i[2:0] +: 8]; q <= m[i[3:2]]; q[i[2:0]] <= a[3]; n[-1 -: 4] <= a[i -: 4]; n[-8 +: 4] <= {<<{a[0:3]}}; end
assign r = n; endmodule
module t_static(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] c); //CLK clk=2
function static [7:0] cnt(input [7:0] x); logic [7:0] s = 3; s = s + x; return s; endfunction
always_ff @(posedge clk) begin static int k = 5; automatic logic [7:0] z = d; k = k + 1; z += k; q <= z; end
always_ff @(posedge clk) c <= cnt(d); endmodule
module t_union(input clk, input [31:0] d, input [1:0] s, output logic [31:0] q); //CLK clk=2
typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op;} r_t;
typedef struct packed {logic [11:0] imm; logic [4:0] rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op;} i_t;
typedef union packed {r_t r; i_t i; logic [3:0][7:0] b; logic [31:0] w;} ins_t;
ins_t x, y; always_comb begin y = x; unique case (s) 0: y.r.rd = d[4:0]; 1: y.i.imm = 12'(signed'(d[5:0])); 2: y.b[d[1:0]] = d[15:8]; 3: y.w = {<<8{d}}; endcase end
always_ff @(posedge clk) begin x <= y; end assign q = x; endmodule
module t_ddr(input clk, input rst_n, input [3:0] d, output [7:0] q, output logic [3:0] p); //CLK clk=2
logic [3:0] a, b; always_ff @(posedge clk or negedge rst_n) if (!rst_n) a <= '1; else a <= d; always_ff @(negedge clk or negedge rst_n) if (!rst_n) b <= '0; else b <= d ^ a;
assign q = {a, b}; always_ff @(posedge clk, negedge clk) p <= clk ? a : b; endmodule
module t_srff(input clk, input r, s, input d, output logic q, qn); //CLK clk=2
always_ff @(posedge clk, posedge r, posedge s) if (r) q <= 0; else if (s) q <= 1; else q <= d; assign qn = ~q; endmodule
module t_real(input clk, input [7:0] d, output logic [15:0] q); //CLK clk=2
parameter real F = 48.5; localparam int DIV = int'(F * 2.0 / 3); localparam logic [15:0] T = $rtoi(F * 100.0); always_ff @(posedge clk) q <= d * DIV + T; endmodule
module t_str(input clk, input [1:0] d, output logic [7:0] q); //CLK clk=2
parameter string S = "FAST"; localparam [8*5-1:0] H = "hello"; if (S == "FAST") always_ff @(posedge clk) q <= H[8*d +: 8]; else always_ff @(posedge clk) q <= S[d]; endmodule
interface bus_if #(parameter W = 8)(input clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r, clk, import ok); modport s(input v, d, clk, output r); function automatic logic ok(); return v & r; endfunction endinterface
module prod(bus_if.m b, input [7:0] x, input go); always_ff @(posedge b.clk) if (!b.v || b.r) begin b.v <= go; b.d <= x; end endmodule
module cons(bus_if.s b, input st, output logic [15:0] sum); assign b.r = !st; always_ff @(posedge b.clk) if (b.v & b.r) sum <= sum + b.d; endmodule
module t_if(input clk, input [7:0] x, input go, st, output [31:0] s, output k); //CLK clk=2
bus_if #(8) b[2](clk); for (genvar i=0;i<2;i++) begin prod p(b[i], x ^ i, go); cons c(b[i], st ^ i, s[16*i +: 16]); end assign k = b[0].v & b[1].r; endmodule
module t_enum(input clk, input go, input [1:0] c, output logic [2:0] o, output logic [3:0] w); //CLK clk=2
typedef enum logic [2:0] {IDLE = 3'd1, RUN = 3'd2, WAIT = 3'd4, DONE = 3'd7} st_t; st_t s, n;
always_comb begin n = s; case (s) IDLE: if (go) n = RUN; RUN: n = n.next(); WAIT: if (c == 3) n = s.next; DONE: n = s.first(); default: n = IDLE; endcase end
always_ff @(posedge clk) s <= n; assign o = s; assign w = s.num() + (s == s.last()); endmodule
module t_wild(input clk, input [7:0] a, b, output logic [3:0] q, output logic [2:0] f); //CLK clk=2
always_ff @(posedge clk) begin q[0] <= a ==? 8'b1x0z_x1?0; q[1] <= a inside {[8'd3:8'd9], 8'b1100_????, b}; q[2] <= a !=? 8'b?1; q[3] <= (a <-> b); end
always_comb case (a) inside [0:9]: f = 1; [10:99]: f = 2; 8'b1???_???1: f = 3; default: f = 4; endcase endmodule
module t_hier(input clk, input [7:0] d, output [7:0] q); //CLK clk=2
sub u(clk); assign u.x = d; assign q = u.y; endmodule
module sub(input clk); wire [7:0] x; logic [7:0] y; always_ff @(posedge clk) y <= x + t_hier.d; endmodule
module t_gates(input a, b, c, en, output y, z, w, output [3:0] v); 
wire n1, n2; nand (n1, a, b); xnor #1 g(n2, n1, c, a); buf (y, z, n2); notif1 (w, a, en); pmos(v[0], a, b); assign v[3:1] = en ? {a,b,c} : 3'bz; endmodule
module t_pow(input clk, input signed [7:0] a, input [2:0] b, output logic signed [15:0] q, r, output logic [7:0] s); //CLK clk=2
always_ff @(posedge clk) begin q <= a ** b; r <= (-8'sd2) ** b; s <= 2 ** b; end endmodule
module t_mix(input clk, input signed [7:0] a, input [7:0] b, output logic signed [15:0] q, r, s, output logic [15:0] t); //CLK clk=2
always_ff @(posedge clk) begin q <= a * b; r <= a * $signed(b); s <= (a >>> 2) + 16'sd1; t <= $signed({1'b0,b}) * a >>> 3; end endmodule
