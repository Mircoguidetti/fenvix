interface bus(input logic c); logic [3:0] d; logic v; modport m(input c, output d, v); modport s(input c, d, v); endinterface
module src(bus.m b, input [3:0] a); always_ff @(posedge b.c) begin b.d <= a; b.v <= ^a; end endmodule
module dst(bus.s b, input clk2, output logic [3:0] y); always_ff @(posedge clk2 iff b.v) y <= b.d; endmodule
module top(input clk, input clk2, input [3:0] a, output [3:0] y);
 bus b(clk); src s(b, a); dst d(b, clk2, y);
endmodule
