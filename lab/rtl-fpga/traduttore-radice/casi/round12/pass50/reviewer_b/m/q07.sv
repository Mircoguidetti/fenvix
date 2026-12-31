interface bus #(parameter W=8)(input logic clk); logic [W-1:0] d; logic v; logic r; modport m(output d, v, input r, clk); modport s(input d, v, clk, output r); task automatic idle(); v = 0; d = 0; endtask function automatic logic fire(); return v & r; endfunction endinterface
module src(bus.m b, input logic [7:0] x, input logic e); always_ff @(posedge b.clk) begin b.v <= e; if (e) b.d <= x; end endmodule
module dst(bus.s b, output logic [7:0] y, input logic t); assign b.r = t; always_ff @(posedge b.clk) if (b.v & b.r) y <= b.d; endmodule
module q07(input logic clk, input logic [7:0] x, input logic e, t, output logic [7:0] y, output logic f); bus b(clk); src s(b, x, e); dst d(.b(b.s), .y, .t); assign f = b.fire(); endmodule
