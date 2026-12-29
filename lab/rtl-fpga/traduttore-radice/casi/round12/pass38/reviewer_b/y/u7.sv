
module u7(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [1:0] c; always_ff @(posedge clk or posedge rst) if (rst) c <= 0; else c <= c + 1; wire k = c[1]; logic rs; always_ff @(posedge k or posedge rst) if (rst) rs <= 1; else rs <= 0; always_ff @(posedge k or posedge rs) if (rs) q <= 7; else q <= q + a; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + q : r;
endmodule
