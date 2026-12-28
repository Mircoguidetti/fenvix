// c8 loop in an initial
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:3] = '{8'd1, 8'd2, 8'd3, 8'd4}; s u(m[0]); initial begin r = 0; for (int i = 0; i < 4; i++) r = r + m[i]; end assign y = m[1]; endmodule
