module p21(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic signed [7:0] sa; always_comb begin sa = $signed(a); if (sa < 0) sa = -sa; end always_ff @(posedge clk) begin q <= sa; r <= 32'(x) * y == 32'h9c41 ? r + 16'(sa) : r; end
endmodule
