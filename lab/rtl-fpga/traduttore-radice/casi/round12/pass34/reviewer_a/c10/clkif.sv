interface ci; logic clk, en; logic [2:0] d; modport m(input clk, en, d); endinterface
module s(ci.m i, output logic [2:0] q); always_ff @(posedge i.clk) if (i.en) q <= i.d + q; endmodule
module t(input clk, en, input [2:0] d, output [2:0] q); ci i(); assign i.clk = clk; assign i.en = en; assign i.d = d; s u(.i(i), .q); endmodule
