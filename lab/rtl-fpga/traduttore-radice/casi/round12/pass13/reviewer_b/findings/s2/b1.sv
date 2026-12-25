interface bi(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module b1p(bi.m b, input [7:0] a, input clk); always_ff @(posedge clk) begin b.d <= a; b.v <= a[0]; end endmodule
module b1c(bi.s b, output logic [7:0] q, input clk); assign b.r = 1; always_ff @(posedge clk) if (b.v & b.r) q <= b.d; endmodule
module b1(input clk, input [7:0] a, output [7:0] q); bi b(clk); b1p p(b, a, clk); b1c c(b, q, clk); endmodule
