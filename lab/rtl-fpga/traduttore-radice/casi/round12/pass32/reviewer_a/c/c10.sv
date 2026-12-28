// c10 initial gives the array its values
module s(output [7:0] q); assign q = 8'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:1]; s u(m[0]); initial begin m[1] = 8'd2; r = m[0]; end assign y = m[1]; endmodule
