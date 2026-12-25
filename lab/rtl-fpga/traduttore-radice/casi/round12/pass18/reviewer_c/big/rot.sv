module t(input clk, input [1023:0] d, input [9:0] n, output logic [1023:0] q); always_ff @(posedge clk) q <= (d << n) | (d >> (1024-n)); endmodule
