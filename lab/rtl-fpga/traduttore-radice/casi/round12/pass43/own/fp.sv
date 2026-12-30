//C clk=2
module case_844967466(input clk, input [69:0] a, b, input [3:0] p, output logic [79:0] y, output logic [79:0] z, output logic [79:0] u);
function [69:0] f(input [69:0] x, input [3:0] p); integer k; reg c; reg [69:0] z; begin c = p[3]; z[69] = x[69]; for (k = 68; k >= 0; k = k - 1) z[k] = z[k+1] ^ x[k]; f = z >> 1; end endfunction
function signed [69:0] g(input [69:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; for (k = 0; k < 70; k = k + 1) begin g[k] = x[k] ^ c; c = c & x[k]; end end endfunction
logic [69:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end
always_comb t = (g(a, p) - a);
assign y = g(b, 3) | f(b, 3);
always @(posedge clk) begin q2 = m[g(b, 3)]; z <= q2 ^ t; end logic [79:0] q2;
always_ff @(posedge clk) q <= (g(b, 3) >> p);
always_comb u = -g(a ^ b, 3) ^ t;
endmodule

