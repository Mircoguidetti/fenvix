module t15(input clk, input [7:0] a, output logic [7:0] y); always @(posedge clk) begin if (a==0) y <= 0; y <= y + 1; if (a[1]) y[3:0] <= 7; end endmodule
