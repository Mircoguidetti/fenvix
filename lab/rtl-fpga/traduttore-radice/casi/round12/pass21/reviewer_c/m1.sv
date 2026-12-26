// other rules seen from more than one instance
interface bus; logic [3:0] s; logic v; endinterface
module leaf(input [3:0] d, output [3:0] q); assign q = d; endmodule
// a function called where value does not count etc: x.q / y.q
module ma(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o); leaf a(x,); leaf b(z,); assign o = a.q / b.q; endmodule
module mb(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o); bus a(); bus b(); assign a.s = x; assign b.s = z; always_ff @(posedge clk) o <= a.s % b.s; endmodule
// always_comb calling a task that reads the other bus
module mc(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o); bus a(); bus b(); assign a.s = x; assign b.s = z;
 task t(output [3:0] y); y = b.s; endtask  always_comb begin logic [3:0] k; t(k); o = a.s ^ k; end endmodule
module md(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o); wire [3:0] as = x, bs = z;
 task t(output [3:0] y); y = bs; endtask  always_comb begin logic [3:0] k; t(k); o = as ^ k; end endmodule
// assign with a function
module me(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o); bus a(); bus b(); assign a.s = x; assign b.s = z;
 function [3:0] f(input [3:0] w); return w ^ b.s; endfunction assign o = f(a.s); endmodule
module mf(input clk, input [3:0] x, input [3:0] z, output logic [3:0] o); wire [3:0] as = x, bs = z;
 function [3:0] f(input [3:0] w); return w ^ bs; endfunction assign o = f(as); endmodule
