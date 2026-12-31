interface ci; logic clk, rst_n; endinterface
module leaf(ci c, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge c.clk or negedge c.rst_n) if (!c.rst_n) q <= 0; else q <= d + q; endmodule
module c5(input logic clk, rst_n, input logic [3:0] d, output logic [3:0] q); ci c(); assign c.clk = clk, c.rst_n = rst_n; leaf u(.c(c), .d(d), .q(q)); endmodule
