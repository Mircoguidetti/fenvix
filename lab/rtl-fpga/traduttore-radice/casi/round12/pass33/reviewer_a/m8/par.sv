module t(input clk, input [15:0] n, input [15:0] len, output logic h); always_ff @(posedge clk) h <= n[15:3] == len[15:3] + (|len[2:0]) - 1; endmodule
