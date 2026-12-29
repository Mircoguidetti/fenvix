
module u8(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
always_ff @(posedge clk or posedge q[2]) if (q[2]) q <= 0; else q <= q + 1; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + q : r;
endmodule
