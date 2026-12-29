module t(input clk, input [1999:0] a, input [10:0] i, output logic [1999:0] y, output z); always_ff @(posedge clk) y <= (y << 3) ^ a; assign z = y[i]; endmodule
