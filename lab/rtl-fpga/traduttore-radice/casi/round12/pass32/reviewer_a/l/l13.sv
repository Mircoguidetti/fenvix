// l13 array: all driven, one twice through generate
module s(input [3:0] a, output [3:0] q); assign q = ~a; endmodule
module t(input clk, input [3:0] a, input [1:0] i, output [3:0] y); logic [3:0] m [0:3] = '{4'd1, 4'd2, 4'd3, 4'd4}; for (genvar g = 0; g < 3; g++) s u(a + g, m[g]); assign y = m[i]; endmodule
