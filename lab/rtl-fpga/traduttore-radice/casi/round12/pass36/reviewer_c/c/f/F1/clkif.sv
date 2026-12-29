interface ci; logic clk, rst_n; modport m(input clk, rst_n); endinterface
module s(ci.m c, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge c.clk or negedge c.rst_n) if (!c.rst_n) q <= 0; else q <= d; endmodule
module t(input logic clk, rst_n, input logic [7:0] d, output logic [7:0] q); ci c(); assign c.clk = clk, c.rst_n = rst_n; s u(.c, .d, .q); endmodule
