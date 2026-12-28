// e28 write guarded by cond? index in lhs
module t(input clk, input [2:0] i, input a, input [7:0] d, output logic [7:0] y); logic [7:0] f [0:4]; always_ff @(posedge clk) f[i < 5 ? i : i - 3] <= d; assign y = f[0]; endmodule
