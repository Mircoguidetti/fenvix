module dv(input signed [31:0] a, b, output signed [31:0] q); assign q = a / b; endmodule
module rd(input [79:0] x, input [6:0] y, output [7:0] q); assign q = x[y +: 8]; endmodule
module t_mag(input clk, input [31:0] a, output logic y); logic v = 1; always_comb v = a == 32'hDEADBEEF; always_ff @(posedge clk) y <= v; endmodule
