// c1 direct assign to an element
module t(input clk, output [7:0] y, output reg [7:0] r); logic [7:0] m [0:1] = '{8'd1, 8'd2}; assign m[0] = 8'd5; initial r = m[0]; assign y = m[1]; endmodule
