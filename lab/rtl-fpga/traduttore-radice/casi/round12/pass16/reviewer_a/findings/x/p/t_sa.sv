module t_sa(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [4:7]; always_ff @(posedge clk) m[i] <= d; assign o = m[4] ^ m[5]; endmodule
