// c7 two dimensions
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:1][0:1] = '{'{8'd1, 8'd2}, '{8'd3, 8'd4}}; s u(m[0][1]); initial r = m[0][1]; assign y = m[1][0]; endmodule
