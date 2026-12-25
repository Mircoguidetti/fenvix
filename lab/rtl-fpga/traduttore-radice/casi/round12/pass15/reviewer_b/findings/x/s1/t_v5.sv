module dv #(parameter P=0)(input clk, input [7:0] d, e, output [7:0] q);
 logic [7:0] r1, r2; always_ff @(posedge clk) r1 <= d; always_ff @(posedge clk) r2 <= P ? d : e;
 assign q = r1 / r2; endmodule
module ta #(parameter P=0)(input clk, input [2:0] s, input signed [31:0] w, output logic signed [31:0] q);
 logic signed [31:0] a, b; always_comb begin a = s[0] ? 32'sh80000000 : 32'sd77; b = s[1] ? -32'sd1 : 32'sd3; if (s[2]) a = a ^ 5; if (P) a = w;
 q = a / b; end endmodule
module t_v5(input clk, input [7:0] d, e, output [7:0] q, p); dv #(1) u(clk, d, d, q); dv #(1) v(clk, e, d, p); endmodule
