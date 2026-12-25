module x_rr #(parameter W=2)(input clk, input [W-1:0] a, b, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a + b) y++; end endmodule
module x_s32(input [31:0] a, output [31:0] y); assign y = a; endmodule
module t_s1(input clk, input [15:0] a, output [31:0] y); assign y = 16'({<<{a}}); endmodule
module t_s2(input clk, input [15:0] a, output [31:0] y); wire [31:0] w = 16'({<<8{a}}); assign y = w; endmodule
module t_s3(input clk, input [15:0] a, output [31:0] y); function [31:0] f(input [15:0] x); return 16'({<<{x}}); endfunction assign y = f(a); endmodule
module t_s4(input clk, input [15:0] a, output [31:0] y); x_s32 u(.a(16'({<<{a}})), .y(y)); endmodule
module t_s5(input clk, input [15:0] a, output [31:0] y); x_s32 u(.a({<<{a}}), .y(y)); endmodule
module t_s6(input clk, input [15:0] a, output [31:0] y); function [31:0] f(input [31:0] x); return x; endfunction assign y = f(16'({<<{a}})); endmodule
module t_s7(input clk, input [15:0] a, input s, output logic [31:0] y); always_comb y = s ? 16'({<<{a}}) : 0; endmodule
module t_s8(input clk, input [15:0] a, output logic [31:0] y); always_comb y = 16'(16'({<<{a}})); endmodule
module t_s9(input clk, input [15:0] a, output logic [31:0] y); always_comb y = (16'({<<{a}})); endmodule
module t_sa(input clk, input [15:0] a, output logic [31:0] y); always_comb y = signed'({<<{a}}); endmodule
module t_sb(input clk, input [15:0] a, output logic [31:0] y); typedef logic [15:0] T; always_comb y = T'({<<{a}}); endmodule
module t_sc(input clk, input [15:0] a, output logic [7:0] y); always_comb y = 16'({<<{a}}); endmodule
module t_sd(input clk, input [15:0] a, output logic [7:0] y); always_comb y = {<<{a[7:0]}}; endmodule
module t_se(input clk, input [15:0] a, output logic [31:0] y, z); always_comb begin y = {<<{a}}; {<<{z}} = {a, a}; end endmodule
module t_sf(input clk, input [15:0] a, output logic [31:0] y); typedef struct packed {logic [15:0] h, l;} S; S s; always_comb begin s = 16'({<<{a}}); y = s; end endmodule
module t_sg(input clk, input [15:0] a, output logic [31:0] y); always_comb begin logic [31:0] t = 16'({<<{a}}); y = t; end endmodule
module t_sh(input clk, input [15:0] a, output logic [31:0] y); always_comb y = 32'({<<{a}}); endmodule
module t_si(input clk, input [15:0] a, output logic [31:0] y); always_comb y = 20'({<<{a}}); endmodule
module t_sj(input clk, input [15:0] a, output logic [31:0] y); always_comb begin y = '1; y ^= 16'({<<{a}}); end endmodule
module t_o1(input clk, input signed [3:0] a, output logic [7:0] y); task k(input signed [3:0] x, output signed [3:0] o); o = x; endtask typedef struct packed {logic [7:0] p;} S; S s; always_comb begin k(a, s.p); y = s; end endmodule
module t_o2(input clk, input signed [3:0] a, output logic [7:0] y); task k(input signed [3:0] x, output signed [3:0] o); o = x; endtask logic [7:0] m [2]; always_ff @(posedge clk) begin k(a, m[a[0]]); y <= m[0]; end endmodule
module t_o3(input clk, input signed [3:0] a, output logic [7:0] y); function automatic logic k(input signed [3:0] x, output logic signed [3:0] o); o = x; return 1; endfunction logic t; always_comb t = k(a, y); endmodule
module t_o4(input clk, input signed [3:0] a, output logic [7:0] y); task k(input signed [3:0] x, output byte o); o = x; endtask int t; always_comb begin k(a, t); y = t >> 8; end endmodule
module t_o5(input clk, input signed [3:0] a, output logic [79:0] y); task k(input signed [3:0] x, output signed [3:0] o); o = x; endtask always_comb k(a, y); endmodule
module t_o6(input clk, input signed [3:0] a, output logic [15:0] y); task k(input signed [3:0] x, inout signed [3:0] o); o = o + x; endtask always_ff @(posedge clk) k(a, y); endmodule
module t_o7(input clk, input signed [3:0] a, output logic [15:0] y); task k(input signed [3:0] x, output signed [3:0] o); o = x; endtask logic [31:0] t; always_ff @(posedge clk) begin k(a, t[15:0]); y <= t; end endmodule
module t_o8(input clk, input signed [3:0] a, input [1:0] i, output logic [31:0] y); task k(input signed [3:0] x, output [7:0] o); o = x; endtask always_ff @(posedge clk) k(a, y[8*i +: 8]); endmodule
module t_r1(input clk, input [1:0] a, b, output logic [7:0] y); function automatic [7:0] f(input [1:0] p, q); f = 0; repeat (p + q) f++; endfunction always_comb y = f(a, b); endmodule
module t_r2(input clk, input [1:0] a, b, output logic [7:0] y, z); x_rr #(2) u(clk, a, b, y); x_rr #(8) v(clk, a, b, z); endmodule
module t_r3(input clk, input [1:0] a, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a << 1) y++; end endmodule
module t_r4(input clk, input [1:0] a, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (~a) begin y++; if (y == 9) break; end end endmodule
module t_r5(input clk, input [1:0] a, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a ^~ 2'd1) begin y++; if (y == 9) break; end end endmodule
module t_r6(input clk, input [1:0] a, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (-a) begin y++; if (y == 9) break; end end endmodule
module t_r7(input clk, input [1:0] a, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a ** 2) begin y++; if (y == 12) break; end end endmodule
module t_r8(input clk, input [1:0] a, b, input c, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (c ? a + b : b) begin y++; end end endmodule
module t_r9(input clk, input [2:0] a, b, input c, output logic [7:0] y); always_ff @(posedge clk) begin y = 0; repeat (a - b) begin y++; if (y == 12) break; end end endmodule
