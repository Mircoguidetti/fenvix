
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic d2 = 0; always_ff @(posedge clk) d2 <= ~d2; logic [7:0] x; always_ff @(posedge d2) x <= x + 1; logic [7:0] y; always_ff @(posedge clk) if (!d2) y <= y + 1; assign o = x; assign e = y;
endmodule
