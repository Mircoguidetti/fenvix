module x7(input clk, input [7:0] b, input [1:0] i, output [7:0] o); logic [7:0] q [0:3]; initial begin q[0] <= 4; q[2] <= 7; end always @(posedge clk) q[i] <= b; assign o = q[i]; endmodule
