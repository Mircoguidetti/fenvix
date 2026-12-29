module t #(parameter N=16, W=32)(input logic [N-1:0] s, input logic [N-1:0][W-1:0] d, output logic [W-1:0] y); always_comb begin y = '0; for (int i=0;i<N;i++) y |= {W{s[i]}} & d[i]; end endmodule
