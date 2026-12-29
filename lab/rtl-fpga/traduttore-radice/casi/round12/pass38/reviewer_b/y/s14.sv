
module s14(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
localparam int L [4] = '{1, 2, 4, 8}; always_ff @(posedge clk) begin q <= a * L[i]; r <= 32'(x) * y == 32'h9c41 ? r + L[j] : r; end
endmodule
