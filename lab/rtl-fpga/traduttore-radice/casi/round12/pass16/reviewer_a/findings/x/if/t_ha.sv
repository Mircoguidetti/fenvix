interface bus_if(input logic clk); logic [7:0] d; logic v; logic r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(bus_if.m b, input [7:0] x); always @* begin b.d <= x + 1; b.v = x[0]; end endmodule
module cons(bus_if.s b, output logic [7:0] y); assign b.r = !b.v; always_ff @(posedge b.v) y <= b.d; endmodule
module dff #(parameter W = 1) (input clk, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk) q <= d; endmodule
module chk1(input clk, input a); logic seen; always @* seen <= a; always_ff @(posedge clk) if (seen) ; endmodule
module t_ha(input clk, input [7:0] x, output logic [7:0] y); logic [7:0] q; logic e; always_latch if (!clk) e <= x[0]; assign q = e ? x : 8'h0; always_ff @(posedge clk, negedge e) if (!e) y <= 0; else y <= q; endmodule
