
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always @(clk) x <= a; logic [7:0] y; always @(posedge clk, negedge clk) y <= a; assign o = x; assign e = y;
endmodule
