module bo_write_blocking(input clk, input we, input [4:0] i, input [2:0] k, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always @(posedge clk) if (we) m[i] = d; assign o = m[k]; endmodule
