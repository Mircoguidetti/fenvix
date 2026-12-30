interface i9(input logic clk); logic [7:0] d; logic v; modport p(input clk, d, output v); clocking cb @(posedge clk); input d; endclocking endinterface
module s9(i9.p x); always_ff @(posedge x.clk) x.v <= ^x.d; endmodule module k09(input clk, input [7:0] d, output v); i9 b(clk); assign b.d = d; s9 u(b); assign v = b.v; endmodule
