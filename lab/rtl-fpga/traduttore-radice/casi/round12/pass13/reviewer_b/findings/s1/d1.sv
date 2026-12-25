module d1(input clk, input [2:0] i, input [7:0] d, input [2:0] j, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) m[i-1] <= d; assign o = m[j]; endmodule
