
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always @(edge clk) x <= x + 1; logic [7:0] y; always @(posedge clk, negedge clk) y <= y + 1; assign o = x; assign e = y;
endmodule
