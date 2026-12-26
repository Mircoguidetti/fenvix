//C clk=2
module case_1800001063(input clk, input [4:0] a, b, input [3:0] p, output logic [63:0] y, output logic [63:0] z, output logic [63:0] u);
function [4:0] f(input [4:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; for (k = 0; k < 5; k = k + 1) f[k] = x[4 - k]; end endfunction
function signed [4:0] g(input [4:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; g[4] = x[4]; for (k = 3; k >= 0; k = k - 1) g[k] = g[k+1] ^ x[k]; end endfunction
logic [4:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end
always_comb t = (f(a, a[3:0]) < f(q, p));
assign y = (g(q, a[3:0]) ? a : b);
always_ff @(posedge clk) case ((g(a, p) >> p)) 0: z <= t; b: z <= f(q, 3) | f(q, p); default: z <= a; endcase
always_ff @(posedge clk) q <= {g(q, p), p};
always_comb u = (f(q, a[3:0]) - a) ^ t;
endmodule
