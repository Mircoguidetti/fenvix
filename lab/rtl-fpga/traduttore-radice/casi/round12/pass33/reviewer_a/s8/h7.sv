module s(input logic c = 1'b1, input clk, output logic [3:0] n); always_ff @(negedge c) n <= n + 1; endmodule
module t(input clk, input e, output [3:0] n); wire g = clk & e; s u(g, clk, n); endmodule
