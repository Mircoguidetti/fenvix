module so(input [3:0] a, output [3:0] q); assign q = a ^ 4'h3; endmodule
module d9(input clk, input [3:0] a, input [1:0] i, output [3:0] y, output logic [3:0] z); logic [3:0][3:0] m = 16'h4321; so s(a, m[0]); assign y = m[i]; always_ff @(posedge clk) z <= z + m[a[1:0]]; endmodule
