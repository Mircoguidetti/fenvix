//C clk=2
interface icase_1800050017(input clk);
function [1:0] f(input [1:0] x, input [3:0] p); integer k; reg c; reg [1:0] z; begin c = p[3]; z[1:1] = x[1:1] + p; z[0:0] = x[0:0] ^ p; f = ~z; end endfunction
function [1:0] g(input [1:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; case (p[1:0]) 0: g = x; 1: begin g[0] = p[2]; g[1:1] = x; end default: for (k = 0; k < 2; k = k + 1) g[k] = x[k] & p[k%4]; endcase end endfunction
endinterface
module scase_1800050017 #(parameter K = 0)(input clk, input [1:0] a, b, input [3:0] p, output logic [2:0] y, output logic [2:0] z, output logic [2:0] u);
icase_1800050017 bb(clk);
logic [1:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end
always_comb t = bb.g(b, p);
assign y = (bb.f(q, p) * b);
always_ff @(posedge clk) if (~bb.g(q, p)) z <= bb.g(a, p) + b; else z <= t;
always_ff @(posedge clk) q <= m[bb.g(q, p)];
always_comb u = (bb.g(b, p) < bb.g(a ^ b, p)) ^ t;
endmodule
module case_1800050017(input clk, input [1:0] a, b, input [3:0] p, output logic [2:0] y, output logic [2:0] z, output logic [2:0] u, output logic [2:0] y2, z2, u2);
 scase_1800050017 i(.*); scase_1800050017 #(1) j(clk, b, a, 4'd0, y2, z2, u2);
endmodule
