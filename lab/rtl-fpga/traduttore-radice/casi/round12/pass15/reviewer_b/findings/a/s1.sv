module dv #(parameter P=0)(input clk, input [7:0] d, e, output [7:0] q);
 logic [7:0] r1, r2; always_ff @(posedge clk) r1 <= d; always_ff @(posedge clk) r2 <= P ? d : e;
 assign q = r1 / r2; endmodule
module ta #(parameter P=0)(input clk, input [2:0] s, input signed [31:0] w, output logic signed [31:0] q);
 logic signed [31:0] a, b; always_comb begin a = s[0] ? 32'sh80000000 : 32'sd77; b = s[1] ? -32'sd1 : 32'sd3; if (s[2]) a = a ^ 5; if (P) a = w;
 q = a / b; end endmodule
module t_v1(input clk, input [7:0] d, e, output [7:0] q); dv #(1) u(clk, d, e, q); endmodule
module t_v2(input clk, input [7:0] d, e, output [7:0] q, p); dv #(1) u(clk, d, e, q); dv #(0) v(clk, d, e, p); endmodule
module t_v3(input clk, input [2:0] s, input signed [31:0] w, output signed [31:0] q); ta #(0) u(clk, s, w, q); endmodule
module t_v4(input clk, input [2:0] s, input signed [31:0] w, output signed [31:0] q, p); ta #(0) u(clk, s, w, q); ta #(1) v(clk, s, w, p); endmodule
module t_v5(input clk, input [7:0] d, e, output [7:0] q, p); dv #(1) u(clk, d, d, q); dv #(1) v(clk, e, d, p); endmodule
module t_v6(input clk, input [7:0] d, e, output [7:0] q, p); dv #(0) u(clk, d, d, q); dv #(0) v(clk, e, d, p); endmodule
