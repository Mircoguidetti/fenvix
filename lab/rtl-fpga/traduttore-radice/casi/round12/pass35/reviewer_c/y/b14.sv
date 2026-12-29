module t(input clk, input [0:31] d, output logic [0:31] y); always_ff @(posedge clk) for (int i=0;i<32;i=i+8) y[i +: 8] <= d[i +: 8]; endmodule
