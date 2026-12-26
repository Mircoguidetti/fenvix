//C clk=2
module case_1800000012(input clk, input [14:0] a, b, input [3:0] p, output logic [14:0] y, output logic [14:0] z, output logic [14:0] u);
generate if (1) begin : G
function [14:0] f(input [14:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; case (p[1:0]) 0: f = x; 1: begin f[0] = p[2]; f[14:1] = x; end default: for (k = 0; k < 15; k = k + 1) f[k] = x[k] & p[k%4]; endcase end endfunction
function signed [14:0] g(input [14:0] x, input [3:0] p); integer k; reg c; reg signed [14:0] z; begin c = p[3]; z[14] = x[14]; for (k = 13; k >= 0; k = k - 1) z[k] = z[k+1] ^ x[k]; g = z + p; end endfunction
logic [14:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end
always_comb t = (f(q, p) < g(a, 3));
assign y = f(a ^ b, 3) + b;
always @(posedge clk) begin q2 = (f(b, a[3:0]) < f(q, p)); z <= q2 ^ t; end logic [14:0] q2;
always_ff @(posedge clk) q <= (f(b, p) ? a : b);
always_comb u = (f(a, p) == b) ^ t;
 end endgenerate
endmodule
