interface fi(input clk = 1'b1); logic [3:0] v = 4'd1; modport m(input clk, output v); endinterface
module s(fi.m f, input [3:0] d); always_ff @(posedge f.clk) f.v <= f.v + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o); fi f(.clk); s u(.f, .d); assign o = f.v; endmodule
