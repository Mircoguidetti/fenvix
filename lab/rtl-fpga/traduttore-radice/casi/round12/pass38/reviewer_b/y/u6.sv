
module u6(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic rs; always_ff @(posedge clk) rs <= rst; logic l; always_latch if (rs) l = 0; else if (!clk) l = v; wire g = clk & l; always_ff @(posedge g) q <= q + a; always_ff @(negedge clk or posedge rs) if (rs) r <= 0; else r <= 32'(x) * y == 32'h9c41 ? r + q : r;
endmodule
