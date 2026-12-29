module t(input clk, input [7:0] d, output logic [7:0] q); alias_ a(); function automatic logic [7:0] f(input logic [7:0] x, input int n); if (n == 0) return x; return f({x[6:0], x[7]} ^ 8'h1D, n-1); endfunction always_ff @(posedge clk) q <= f(d, 3) ^ q; endmodule
module alias_; endmodule
