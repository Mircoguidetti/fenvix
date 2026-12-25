module t(input clk, input [2:0] p, input [3:0] q, input [7:0] d, output logic [7:0] o);
 logic [7:0] m[8]; always_ff @(posedge clk) m[{q[1:0], 2'b00}] <= d; assign o = m[p]; endmodule
