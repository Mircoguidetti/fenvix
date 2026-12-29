module s(input logic c = 1'b1, output logic [3:0] n); always_ff @(negedge c) n <= n + 1; endmodule
module t(input clk, output [3:0] n); s u(clk, n); endmodule
