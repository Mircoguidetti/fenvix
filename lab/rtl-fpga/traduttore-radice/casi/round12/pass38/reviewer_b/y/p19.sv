module p19(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic s0, s1, sr; always_ff @(posedge clk) {s1, s0} <= {s0, rst}; always_ff @(posedge clk or posedge s1) if (s1) begin q <= 1; r <= 0; end else begin q <= q + a; r <= 32'(x) * y == 32'h9c41 ? r : r + 1; end
endmodule
