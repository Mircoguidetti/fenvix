module t(input clk, input [2:0] p, input [3:0] q, input [7:0] d, output logic [7:0] o);
 logic [7:0] m[4]; always_ff @(posedge clk) m[{q[1:0], 2'b01}] <= d; assign o = m[p[1:0]]; endmodule
