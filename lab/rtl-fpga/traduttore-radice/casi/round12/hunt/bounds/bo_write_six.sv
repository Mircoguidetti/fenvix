module bo_write_six(input clk, input we, input [2:0] i, k, input [7:0] d, output [7:0] o); logic [7:0] m [0:5]; always_ff @(posedge clk) if (we) m[i] <= d; assign o = k < 6 ? m[k] : 0; endmodule
