module t_mrout(input clk, input [2:0] i, input [7:0] d, output logic [7:0] y); logic [7:0] m[5]; always_ff @(posedge clk) if (i < 5) m[i] <= d; assign y = m[i]; endmodule
