module t(input clk, input [3:0] a, output logic [3:0] n); wire w = a != 0; always @(w) n = n + 1; endmodule
