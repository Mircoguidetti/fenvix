// e12 arr one elem
module t(input clk, input i, input [7:0] d, output [7:0] y); logic [7:0] f [0:0]; always_ff @(posedge clk) f[0] <= d; assign y = f[i]; endmodule
