module t1 #(parameter N=128)(input clk, input [N*8-1:0] d, input [N-1:0][$clog2(N)-1:0] s, input [N-1:0] en, output logic [N*8-1:0] q); logic [N*8-1:0] n;
 always_comb begin n='0; for (int i=0;i<N;i++) if (en[i]) n[i*8+:8]=d[s[i]*8+:8]; end always_ff @(posedge clk) q<=n; endmodule
