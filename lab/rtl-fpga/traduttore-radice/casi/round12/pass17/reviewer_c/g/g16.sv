interface bus(input logic clk); logic v, r; logic [7:0] d; modport m(output v, d, input r, clk); modport s(input v, d, clk, output r); endinterface
module pr(bus.m b, input [7:0] x); always_ff @(posedge b.clk) if (!b.v || b.r) begin b.v <= x[0]; b.d <= x; end endmodule
module co(bus.s b, output logic [7:0] y); assign b.r = ~y[0] | y[3]; always_ff @(posedge b.clk) if (b.v && b.r) y <= y + b.d; endmodule
module t(input clk, input [7:0] x, output [7:0] y); bus b(clk); pr p(b, x); co c(b.s, y); endmodule
