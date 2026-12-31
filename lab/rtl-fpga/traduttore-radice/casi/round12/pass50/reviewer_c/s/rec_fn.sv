
module rec_fn (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic logic [15:0] f(input int n, input logic [15:0] x); if (n == 0) return x; return f(n - 1, {x[14:0], x[15] ^ x[n]}); endfunction assign y = f(4, d);
endmodule
