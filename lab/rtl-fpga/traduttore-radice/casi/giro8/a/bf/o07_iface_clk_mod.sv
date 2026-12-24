interface b_if(input logic clk); logic [3:0] d; modport s(input clk, d); modport m(input clk, output d); endinterface
module cs(b_if.s p, output reg [3:0] q); always_ff @(posedge p.clk) q <= p.d; endmodule
module o07_iface_clk_mod(input clk, input [3:0] a, output [3:0] q); b_if i(clk); assign i.d = a; cs v(i, q); endmodule
