
module s9(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic l; always_latch if (!clk) l = v; wire g = clk & l; logic rs; always_ff @(posedge clk) rs <= rst; always_ff @(posedge g or posedge rs) if (rs) begin q <= 0; r <= 0; end else begin q <= q + a; r <= 32'(x) * y == 32'h9c41 ? r + q : r; end
endmodule
