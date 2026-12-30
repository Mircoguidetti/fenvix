module t #(parameter N=128)(input clk, rst, input [N-1:0] en, clr, input [N-1:0][7:0] x, y, input [$clog2(N)-1:0] r, output logic [N-1:0][23:0] q);
 logic [N-1:0][23:0] s [N];
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
   if (en[i]) s[i][j] <= s[i][j] + x[i]*y[j];
   if (clr[j]) s[i][j] <= '0; end
 assign q = s[r];
endmodule
