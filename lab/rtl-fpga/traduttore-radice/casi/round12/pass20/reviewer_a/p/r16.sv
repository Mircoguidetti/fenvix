
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; task tk(input [7:0] x); y <= x + b; endtask always_ff @(posedge clk) tk(a); logic [7:0] z; always_ff @(posedge clk) z <= a + b; assign o = y; assign e = z;
endmodule
