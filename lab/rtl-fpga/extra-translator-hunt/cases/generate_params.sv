//@ g_prefix - clk=2
module g_prefix #(parameter N = 7)(input clk, input [N-1:0] a, output [N-1:0] y);
  wire [N-1:0] l [0:$clog2(N)]; assign l[0] = a;
  genvar s, i; generate for (s = 0; s < $clog2(N); s = s + 1) begin : st for (i = 0; i < N; i = i + 1) begin : b if (i >= (1 << s)) assign l[s+1][i] = l[s][i] ^ l[s][i-(1<<s)]; else assign l[s+1][i] = l[s][i]; end end endgenerate
  assign y = l[$clog2(N)];
endmodule
//@ g_recursive_mod - clk=2
module orx #(parameter W = 8)(input [W-1:0] a, output y); generate if (W == 1) assign y = a[0]; else begin wire l, h; orx #(W/2) u(a[W/2-1:0], l); orx #(W-W/2) v(a[W-1:W/2], h); assign y = l ^ (h & a[0]); end endgenerate endmodule
module g_recursive_mod(input clk, input [12:0] a, output y); orx #(13) u(a, y); endmodule
//@ g_defparam - clk=2
module dp #(parameter K = 1, parameter [3:0] M = 4'hf)(input [7:0] a, output [7:0] y); assign y = (a + K) ^ M; endmodule
module g_defparam(input clk, input [7:0] a, output [7:0] y, z, w); dp u(a, y); defparam u.K = -2; dp #(.M(20)) v(a, z); dp #(8'shff) x(a, w); endmodule
//@ g_untyped_width - clk=2
module uw #(parameter P = 1)(input [7:0] a, output [15:0] y, output [7:0] b, output s); assign y = a + P; assign b = $bits(P); assign s = P < 0; endmodule
module g_untyped_width(input clk, input [7:0] a, output [15:0] y0, y1, y2, y3, output [7:0] b0, b1, b2, b3, output [3:0] s);
  uw #(-1) u0(a, y0, b0, s[0]); uw #(4'hf) u1(a, y1, b1, s[1]); uw #(-4'sd1) u2(a, y2, b2, s[2]); uw #('1) u3(a, y3, b3, s[3]);
endmodule
//@ g_type_param - clk=2
module tp #(parameter type T = logic [3:0], parameter T INIT = T'(-1))(input clk, input [15:0] d, output T q, output T c); always_ff @(posedge clk) q <= T'(d) + INIT; assign c = INIT >>> 1; endmodule
module g_type_param(input clk, input [15:0] d, output [3:0] a, a2, output signed [8:0] b, b2, output [15:0] e, e2); tp u(clk, d, a, a2); tp #(.T(logic signed [8:0])) v(clk, d, b, b2); tp #(.T(logic [15:0]), .INIT(7)) w(clk, d, e, e2); endmodule
//@ g_case_gen - clk=2
module g_case_gen(input clk, input [7:0] a, output [7:0] y);
  genvar i; generate for (i = 0; i < 8; i = i + 1) case (i % 3) 0: assign y[i] = a[i]; 1: assign y[i] = ~a[i-1]; default: begin : d localparam J = i - 2; assign y[i] = a[J] ^ a[i]; end endcase endgenerate
endmodule
//@ g_param_array - clk=2
module pa #(parameter int N = 2, parameter int V [N] = '{default: 0})(input [7:0] a, output logic [7:0] y); always_comb begin y = a; for (int i = 0; i < N; i++) y = y * 8'(V[i]) + 8'(i); end endmodule
module g_param_array(input clk, input [7:0] a, output [7:0] y, z); pa #(3, '{3, 5, 7}) u(a, y); localparam int Q [4] = '{1, 2, 3, -4}; pa #(.N(4), .V(Q)) v(a, z); endmodule
//@ g_param_struct - clk=2
package gp; typedef struct packed { int w; logic [7:0] k; logic e; } cfg; localparam cfg D = '{w: 5, k: 8'h3c, e: 1}; function automatic cfg mod(cfg c, int w); c.w = w; c.e = ~c.e; return c; endfunction endpackage
module ps #(parameter gp::cfg C = gp::D)(input [15:0] a, output [15:0] y); wire [C.w-1:0] t = a[C.w-1:0]; if (C.e) assign y = 16'(t) + C.k; else assign y = 16'(t) - C.k; endmodule
module g_param_struct(input clk, input [15:0] a, output [15:0] y, z); ps u(a, y); ps #(gp::mod(gp::D, 9)) v(a, z); endmodule
//@ g_inst_array - clk=2
module ia(input clk, input [3:0] a, input b, output logic [3:0] y); always_ff @(posedge clk) y <= a + b; endmodule
module g_inst_array(input clk, input [15:0] a, input [3:0] b, input [0:3] c, output [15:0] y, z); ia u [3:0](clk, a, b, y); ia v [0:3](clk, a, c, z); endmodule
//@ g_hier_ref - clk=2
module hr(input clk, input [3:0] a); logic [3:0] r; always_ff @(posedge clk) r <= a ^ r; endmodule
module g_hier_ref(input clk, input [3:0] a, output [3:0] y, z); hr u(clk, a); hr v(clk, u.r); assign y = v.r; genvar i; for (i = 0; i < 2; i++) begin : g logic [3:0] q; always_ff @(posedge clk) q <= a + 4'(i); end assign z = g[0].q ^ g[1].q; endmodule
//@ g_width_expr - clk=2
module g_width_expr(input clk, input [9:0] a, output [7:0] o); localparam A = 3, B = 4'd12 + 4'd6, C = (5 > 3) ? A : 9, D = $clog2(33), E = {2'b10, 2'b01}; localparam signed [3:0] F = 4'd9; localparam G = F + 0;
  assign o = a[C +: 2] + 8'(B) + 8'(D) + 8'(E) + 8'(G >>> 1); endmodule
//@ g_real_param - clk=2
module g_real_param(input clk, input [9:0] a, output [15:0] o, p); localparam real R = 2.5; localparam int I = R; localparam int J = $rtoi(R * 3.0); localparam int K = int'(-0.5); localparam W = $ceil(4.2); assign o = a * I + J; assign p = a + K + 16'($floor(R)) + 16'(int'(W)); endmodule
//@ g_string_param - clk=2
module g_string_param #(parameter MODE = "FAST", parameter [31:0] TAG = "ab")(input clk, input [7:0] a, output [7:0] o, output [31:0] t); generate if (MODE == "FAST") assign o = a + 1; else assign o = a; endgenerate assign t = TAG + {24'b0, a}; endmodule
//@ g_if_scope - clk=2
module g_if_scope(input clk, input [3:0] a, output [3:0] o); parameter X = 2; if (X == 1) begin : s logic [3:0] w; assign w = a; end else if (X == 2) begin : s logic [3:0] w; assign w = ~a; end assign o = s.w; endmodule
//@ g_multi_clk_gen - clk=2,clk2=6@1
module g_multi_clk_gen(input clk, clk2, input [3:0] a, output logic [3:0] q); wire [1:0] ck = {clk2, clk}; for (genvar i = 0; i < 4; i++) always_ff @(posedge ck[i % 2]) q[i] <= a[i] ^ q[(i + 1) % 4]; endmodule
