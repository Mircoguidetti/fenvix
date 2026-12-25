interface bus_if #(parameter W = 4)(input logic clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r, clk); modport s(input d, v, clk, output r); function automatic logic fire(); return v & r; endfunction endinterface
module prod(bus_if.m b, input [7:0] x); assign b.d = x[7:0] ^ 8'(b.r); assign b.v = x[0] | x[3]; endmodule
module cons(bus_if.s b, input go, output logic [7:0] q); assign b.r = go; always_ff @(posedge b.clk) if (b.v & b.r) q <= q + b.d; endmodule
module if_modport(input clk, input [7:0] x, input go, output [7:0] q, output f); bus_if #(8) b(clk); prod p(b, x); cons c(b, go, q); assign f = b.fire(); endmodule
