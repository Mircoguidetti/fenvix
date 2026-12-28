// e11 arr 3 regs
module t(input clk, input [1:0] i, w, input [7:0] d, output [7:0] y); logic [7:0] f [0:2]; always_ff @(posedge clk) f[w] <= d; assign y = f[i]; endmodule
