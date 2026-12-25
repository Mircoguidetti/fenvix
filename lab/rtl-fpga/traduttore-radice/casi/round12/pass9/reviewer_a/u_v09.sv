module t(input clk, input [1:0] w, input [7:0] d, output logic [7:0] n1); always @(posedge clk iff w) n1 <= n1 + d; endmodule
