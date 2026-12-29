module t(input clk, input [1:0] a, output logic [3:0] n); wire [3:0] w = {2'b10, a}; always @(w) n = n + 1; endmodule
