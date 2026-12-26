
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always @(posedge clk or posedge c) if (c) x <= 0; else x <= x + a; logic [7:0] y; always @(posedge clk, posedge c) y <= c ? 0 : y + a; assign o = x; assign e = y;
endmodule
