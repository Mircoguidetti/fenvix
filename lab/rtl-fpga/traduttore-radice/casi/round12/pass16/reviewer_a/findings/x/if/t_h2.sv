interface bus_if(input logic clk); logic [7:0] d; logic v; logic r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(bus_if.m b, input [7:0] x); always @* begin b.d <= x + 1; b.v = x[0]; end endmodule
module cons(bus_if.s b, output logic [7:0] y); assign b.r = !b.v; always_ff @(posedge b.v) y <= b.d; endmodule
module dff #(parameter W = 1) (input clk, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk) q <= d; endmodule
module chk1(input clk, input a); logic seen; always @* seen <= a; always_ff @(posedge clk) if (seen) ; endmodule
module t_h2(input clk, input [7:0] x, output [7:0] y); bus_if b [2] (clk); prod p0(.b(b[0]), .x); prod p1(.b(b[1]), .x(~x)); wire [7:0] y0, y1; cons c0(.b(b[0]), .y(y0)); cons c1(.b(b[1]), .y(y1)); assign y = y0 ^ y1; endmodule
