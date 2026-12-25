module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q); always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1]; endmodule
module t_d4(input clk, input [7:0] a, output logic [3:0] n); always_comb begin int i; for (i = 0; i < 8; i++) if (a[i]) break; n = i; end endmodule
