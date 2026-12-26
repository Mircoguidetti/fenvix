module leaf(input [3:0] d, output [3:0] q); assign q = d; endmodule
module hc(input clk, input [3:0] x, input [3:0] z, output reg [3:0] o);
 leaf a(x, ); leaf b(z, );
 function [3:0] f(input [3:0] w); f = w ^ b.q; endfunction
 always @* o = f(a.q);
endmodule
module hp(input clk, input [3:0] x, input [3:0] z, output reg [3:0] o);
 leaf a(x, ); leaf b(z, );
 always @(a.q[0] or b.q) o = a.q ^ b.q;
endmodule
module hiff(input clk, input [3:0] x, input [3:0] z, output reg [3:0] o);
 leaf a(x, ); leaf b(z, );
 always @(posedge clk iff a.q[0] or posedge clk iff b.q[0]) o <= x;
endmodule
