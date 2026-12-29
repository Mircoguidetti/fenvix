module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] y); logic m[4]; always_ff @(posedge clk) m[i] <= ~m[i]; always_ff @(posedge m[1]) y <= y + a; endmodule
