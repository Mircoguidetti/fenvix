
module u2(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic rs; always_ff @(posedge clk) rs <= rst; logic [3:0][7:0] m; always_ff @(posedge clk or posedge rs) if (rs) m <= '1; else m[i][j] <= v; assign q = m[j]; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? m[1:0] : r;
endmodule
