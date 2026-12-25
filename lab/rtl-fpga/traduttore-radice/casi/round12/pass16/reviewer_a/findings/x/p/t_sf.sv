module t_sf(input clk, input [2:0] i, input [7:0] d, output logic [3:0] o); logic [7:0] m [4]; always_ff @(posedge clk) m[i][3:0] <= d; assign o = m[0]; endmodule
