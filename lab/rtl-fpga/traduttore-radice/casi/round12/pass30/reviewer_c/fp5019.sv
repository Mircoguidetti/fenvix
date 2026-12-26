//C clk=2
module case_1800050019(input clk, input [23:0] a, b, input [3:0] p, output logic [79:0] y, output logic [79:0] z, output logic [79:0] u);
generate if (1) begin : G
task f(input [23:0] x, input [3:0] p, output signed [23:0] o); integer k; reg c; reg signed [23:0] z; begin c = p[3]; for (k = 0; k < 24; k = k + 1) if (k < p) z[k] = x[k]; else z[k] = p[k%4]; o = z == x ? p : z; end endtask
function [23:0] g(input [23:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; case (p[1:0]) 0: g = x; 1: begin g[0] = p[2]; g[23:1] = x; end default: for (k = 0; k < 24; k = k + 1) g[k] = x[k] & p[k%4]; endcase end endfunction
logic [23:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end
always_comb f(a, p, t);
assign y = (g(b, p) ? a : b);
always_ff @(posedge clk) case (m[g(a, p)]) 0: z <= t; b: z <= $signed(g(q, p)) >>> 1; default: z <= a; endcase
always_ff @(posedge clk) q <= ~g(q, 3);
always_comb u = (g(a, 3) >> p) ^ t;
 end endgenerate
endmodule
