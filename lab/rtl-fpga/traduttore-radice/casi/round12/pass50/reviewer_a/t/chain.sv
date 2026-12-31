module t #(parameter N=1024)(input clk, input [N-1:0][7:0] a, input [N-1:0] m, output logic [N-1:0][7:0] y);
 logic [7:0] c [N+1]; assign c[0]='0;
 for (genvar i=0;i<N;i++) begin : g logic [7:0] s [2]; always_comb begin s[0]=c[i]+a[i]; s[1]=c[i]; if (m[i]) s[1]=s[0]; if (s[0]<c[i]) s[0]='1; end assign c[i+1]=s[1]; always_ff @(posedge clk) y[i]<=s[0]; end
endmodule
