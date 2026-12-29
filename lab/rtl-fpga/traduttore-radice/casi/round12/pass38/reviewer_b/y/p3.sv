module p3(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
function [7:0] f(input [7:0] z); integer k; begin f = 0; for (k = 0; k < 8; k = k + 1) f = f + z[k]; end endfunction always @(posedge clk) begin q <= f(a); r <= r + f(b) * (32'(x) * y == 32'h9c41); end
endmodule
