module t_mbedge(input clk, input [1:0] v, input [7:0] d, output logic [7:0] q); always_ff @(posedge v) q <= d; endmodule
module t_constar(input clk, input [7:0] d, output logic [7:0] y, q); always @* y = 8'd3; always_ff @(posedge clk) q <= y ^ d; endmodule
module t_twodrv(input clk, input a, b, output y, output logic q); wire w; assign w = a; assign w = b; assign y = w; always_ff @(posedge clk) q <= w; endmodule
module t_revarr(input clk, input [7:0] d, output [7:0] y0, y1); logic [7:0] a [0:3]; logic [7:0] b [3:0]; always_ff @(posedge clk) begin b[0] <= d; b[1] <= b[0]; b[2] <= b[1]; b[3] <= b[2]; end assign a = b; assign y0 = a[0]; assign y1 = a[3]; endmodule
module sb(input [1:0] a, output [1:0] y, input [7:0] k); assign y = a ^ {2{k[0]}}; endmodule
module t_instarr(input clk, input [7:0] d, output [7:0] y, z); sb u [0:3] (.a(d), .y(y), .k(8'd0)); sb v [3:0] (.a(d), .y(z), .k(8'd1)); endmodule
module sr(input [7:0] m [0:3], output [7:0] y); assign y = m[0]; endmodule
module t_revport(input clk, input [7:0] d, output [7:0] y); logic [7:0] b [3:0]; always_ff @(posedge clk) begin b[0] <= d; b[1] <= b[0]; b[2] <= b[1]; b[3] <= b[2]; end sr u(.m(b), .y(y)); endmodule
module t_repneg(input clk, input signed [3:0] n, output logic [7:0] y); always_comb begin y = 0; repeat (n) y = y + 1; end endmodule
module t_wand(input clk, input a, b, output tri1 y); assign y = a ? b : 1'bz; endmodule
primitive p1(output o, input a, b); table 0 0 : 1; 1 1 : 1; 0 1 : 0; endtable endprimitive
module t_udp(input clk, input a, b, output y); p1 u(y, a, b); endmodule
module t_caseneg(input clk, input signed [3:0] a, input [7:0] b, output logic [7:0] y); always_comb case (a) -1: y = 1; -8: y = 2; 5'd15: y = 3; default: y = b; endcase endmodule
module t_powneg(input clk, input signed [3:0] a, input signed [3:0] b, output logic signed [15:0] y); assign y = a ** b; endmodule
module sgn(input signed [15:0] x, output signed [15:0] y); assign y = x; endmodule
module t_portsign(input clk, input signed [7:0] a, input [7:0] b, output [15:0] y, z, w); sgn u(a, y); sgn v(b, z); sgn k(a + 8'sd1, w); endmodule
module t_logicinit(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] k = d; assign y = k; endmodule
module t_pull(input clk, input a, output y); pullup(y); bufif1(y, a, clk); endmodule
module t_statf(input clk, input [7:0] d, output logic [7:0] q); function [7:0] f(input [7:0] x); reg [7:0] c = 5; begin c = c + x; f = c; end endfunction always_ff @(posedge clk) q <= f(d); endmodule
module t_autof(input clk, input [7:0] d, output logic [7:0] q); function automatic [7:0] f(input [7:0] x); reg [7:0] c = 5; begin c = c + x; f = c; end endfunction always_ff @(posedge clk) q <= f(d); endmodule
