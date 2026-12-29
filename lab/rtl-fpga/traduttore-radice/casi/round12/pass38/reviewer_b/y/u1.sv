
module u1(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic rs; always_ff @(posedge clk) rs <= rst; logic [7:0] m [16]; always_ff @(posedge clk or posedge rs) if (rs) for (int k = 0; k < 16; k++) m[k] <= k; else if (v) m[a[3:0]] <= b; assign q = m[b[3:0]]; assign r = 32'(x) * y == 32'h9c41;
endmodule
