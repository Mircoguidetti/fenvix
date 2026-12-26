//C clk=2
module scase_1800000029 #(parameter K = 0)(input clk, input [2:0] a, b, input [3:0] p, output logic [31:0] y, output logic [31:0] z, output logic [31:0] u);
task automatic f(input [2:0] x, input [3:0] p, output [2:0] o); integer k; reg c; begin c = p[3]; if (p[0]) begin o[1:0] = x[2:1]; o[2:2] = x[0:0]; end else o = x; end endtask
function signed [2:0] g(input [2:0] x, input [3:0] p); integer k; reg c; begin c = p[3]; case (p[1:0]) 0: g = x; 1: begin g[0] = p[2]; g[2:1] = x; end default: for (k = 0; k < 3; k = k + 1) g[k] = x[k] & p[k%4]; endcase end endfunction
logic [2:0] q, t; logic [7:0] m [4]; initial begin m[0] = 1; m[1] = 7; m[2] = 200; m[3] = 99; end
always_comb f(a, p, t);
assign y = $signed(g(q, p)) >>> 1;
always_ff @(posedge clk) if ((^g(b, p))) z <= (g(b, 3) == b); else z <= t;
always_ff @(posedge clk) q <= -g(a ^ b, p);
always_comb u = (g(b, 3) >> p) ^ t;
endmodule
module case_1800000029(input clk, input [2:0] a, b, input [3:0] p, output logic [31:0] y, output logic [31:0] z, output logic [31:0] u, output logic [31:0] y2, z2, u2);
 scase_1800000029 i(.*); scase_1800000029 #(1) j(clk, b, a, 4'd6, y2, z2, u2);
endmodule
