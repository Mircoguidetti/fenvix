module p8(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
always_ff @(posedge clk) if (rst) {q, r} <= 0; else begin q[3:0] <= a[3:0]; q[7:4] <= q[3:0]; r[i*4 +: 4] <= 32'(x) * y == 32'h9c41 ? a[3:0] : b[3:0]; end
endmodule
