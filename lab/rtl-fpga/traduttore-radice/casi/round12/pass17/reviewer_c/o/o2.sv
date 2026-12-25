module t(input clk, input [7:0] a, output logic [7:0] y); wire signed [7:0] k = 8'sh80, n = -8'sd1; always_ff @(posedge clk) y <= k / n + a; endmodule
