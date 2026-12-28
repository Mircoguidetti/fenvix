// c12 vector: default from 2 inits
module s(output [3:0] q); assign q = 4'd5; endmodule
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m = 8'h12; s u(m[3:0]); initial m[7:4] = 4'd9; initial r = m; assign y = m; endmodule
