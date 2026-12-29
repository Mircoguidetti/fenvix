module t(input clk, input [1:0] a, output logic [3:0] n, m); wire [3:0] w = 4'd5; always @(w or a) n = n + 1; always @(w) m = m + 3; endmodule
