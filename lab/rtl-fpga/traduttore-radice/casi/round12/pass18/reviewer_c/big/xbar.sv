module t(input clk, input [15:0][31:0] d, input [15:0][3:0] s, output logic [15:0][31:0] q); always_ff @(posedge clk) for (int i=0;i<16;i++) q[s[i]] <= d[i]; endmodule
