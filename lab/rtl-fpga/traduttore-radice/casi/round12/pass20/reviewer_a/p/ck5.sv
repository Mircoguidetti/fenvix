
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic en; always_latch if (!clk) en = c; wire g = clk & en; logic [7:0] x; always_ff @(posedge g) x <= a; logic [7:0] y; always_ff @(posedge clk) if (c) y <= a; assign o = x; assign e = y;
endmodule
