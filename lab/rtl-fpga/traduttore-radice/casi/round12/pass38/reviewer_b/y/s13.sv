
module s13(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [3:0] oh; always_ff @(posedge clk) if (rst) oh <= 1; else oh <= {oh[2:0], oh[3]}; always_comb begin q = 0; for (int k = 0; k < 4; k++) if (oh[k]) q |= d[k]; end always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + q : r;
endmodule
