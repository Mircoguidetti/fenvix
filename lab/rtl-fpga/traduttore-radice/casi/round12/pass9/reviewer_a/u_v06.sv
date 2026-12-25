module t(input clk, input a, b, output logic [7:0] n1); always @(posedge clk iff a or posedge clk iff b) n1 <= n1 + 1; endmodule
