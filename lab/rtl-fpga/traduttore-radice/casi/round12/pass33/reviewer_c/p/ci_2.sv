interface fi(input clk = 1'b1); logic v = 1'b1; modport m(input clk, output v); endinterface
module s(fi.m f, input [3:0] d); always_ff @(posedge f.clk) f.v <= d[0]; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic k; always_ff @(posedge clk) k <= ~k; fi f(.clk(k)); s u(.f, .d); always @(negedge f.v) o <= o + 1; endmodule
