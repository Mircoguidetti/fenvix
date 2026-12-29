module t(input clk, input [32:1] d, output logic [32:1] y); always_ff @(posedge clk) for (int i=1;i<32;i=i+8) y[i +: 8] <= d[i +: 8]; endmodule
