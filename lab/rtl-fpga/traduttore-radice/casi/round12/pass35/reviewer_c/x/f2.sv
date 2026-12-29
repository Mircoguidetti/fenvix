module t(input clk, input [31:0] d, input [3:0] be, output logic [31:0] y); always_ff @(posedge clk) for (int i=0;i<4;i++) if (be[i]) y[8*i +: 8] <= d[8*i +: 8]; endmodule
