interface bus; logic v; logic [3:0] s; endinterface
module leaf(input [3:0] d, output [3:0] q); assign q = d; endmodule
module ha(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); assign a.s = x; assign b.s = z;
 function [3:0] f(input [3:0] w); return w ^ b.s; endfunction
 always @* o = f(a.s);
endmodule
module hb(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 wire [3:0] as = x, bs = z;
 function [3:0] f(input [3:0] w); return w ^ bs; endfunction
 always @* o = f(as);
endmodule
module hc(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 leaf a(x, ); leaf b(z, );
 function [3:0] f(input [3:0] w); return w ^ b.q; endfunction
 always @* o = f(a.q);
endmodule
module hd(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); 
 always @* begin b.s = a.s + 1; a.s = x; o = b.s; end
endmodule
module he(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 logic [3:0] as, bs;
 always @* begin bs = as + 1; as = x; o = bs; end
endmodule
module hf(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); 
 always @* begin b.s = x; o = a.s + b.s; a.s = z; end
endmodule
module hg(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 logic [3:0] as, bs;
 always @* begin bs = x; o = as + bs; as = z; end
endmodule
module hh(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b();
 always @(posedge a.s[0]) o <= x; assign a.s = z; assign b.s = x;
endmodule
module hi(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 bus a(); bus b(); assign a.s = x; assign b.s = z;
 always @(a.s) o = a.s ^ b.s;
endmodule
module hj(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o);
 wire [3:0] as = x, bs = z;
 always @(as) o = as ^ bs;
endmodule
