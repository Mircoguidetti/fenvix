module t(input clk, input [1:0] i, input [3:0] a, output [3:0] y); reg [3:0] m[0:3]; initial begin m[1] = 4; m[2] = 5; end always @(posedge clk) m[i] <= a; assign y = m[i ^ 2]; endmodule
