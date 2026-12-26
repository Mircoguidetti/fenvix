
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk iff a[0] or posedge c) if (c) x <= 0; else x <= x + 1; logic [7:0] y; always_ff @(posedge clk, posedge c) if (c) y <= 0; else if (a[0]) y <= y + 1; assign o = x; assign e = y;
endmodule
