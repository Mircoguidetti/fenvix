module t(input clk, input [31:0] d, output logic [31:0] y); always_ff @(posedge clk) for (int unsigned i=0;i<32;i=i+8) y[i +: 8] <= d[i +: 8]; endmodule
