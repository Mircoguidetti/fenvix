module so(input [3:0] a, output [3:0] q); assign q = a ^ 4'h3; endmodule
module d8(input clk, input [3:0] a, input [1:0] i, output [3:0] y, output logic [3:0] z); logic [3:0] m[4] = '{4'd1,4'd2,4'd3,4'd4}; so s(a, m[0]); assign y = m[i]; always_ff @(posedge clk) z <= z + m[a[1:0]]; endmodule
