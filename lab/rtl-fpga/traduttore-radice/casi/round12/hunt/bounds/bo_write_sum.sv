module bo_write_sum(input clk, input we, input [2:0] i, j, k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) if (we) m[i + j] <= d; assign o = m[k]; endmodule
