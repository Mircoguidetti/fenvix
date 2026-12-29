
module u4(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic rs; always_ff @(posedge clk) rs <= rst; always_ff @(posedge clk or posedge rs) if (rs) q <= 0; else q++; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + 1 : r;
endmodule
