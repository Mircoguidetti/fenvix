
module s7(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic s1, s2; wire rn = e ? ~rst : s2; always_ff @(posedge clk or posedge rst) if (rst) {s2, s1} <= 0; else {s2, s1} <= {s1, 1'b1}; always_ff @(posedge clk or negedge rn) if (!rn) begin q <= 0; r <= 0; end else begin q <= q + a; r <= 32'(x) * y == 32'h9c41 ? r + q : r; end
endmodule
