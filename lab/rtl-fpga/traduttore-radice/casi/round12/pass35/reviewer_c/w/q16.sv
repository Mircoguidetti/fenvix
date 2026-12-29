module t(input clk, input [7:0] d, input [2:0] k, output logic [7:0] y); always @(posedge clk) for (int i=0;i<8;i++) if (k == i) y[i +: 2] <= d[1:0]; endmodule
