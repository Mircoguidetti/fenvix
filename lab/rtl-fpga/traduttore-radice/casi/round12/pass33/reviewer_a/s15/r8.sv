module t(input clk, input [3:0] a, output logic [3:0] y); always @(posedge clk or negedge clk) y <= y + a; endmodule
