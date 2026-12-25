module t_sb(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [1:4]; always_ff @(posedge clk) m[i] <= d; assign o = m[1] ^ m[4]; endmodule
