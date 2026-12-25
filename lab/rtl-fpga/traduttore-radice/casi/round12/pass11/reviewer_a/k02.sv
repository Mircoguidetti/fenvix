module k02 #(parameter N=48)(input clk, input [N-1:0] a, b, output logic [2*N-1:0] y);
 logic [N:0] s [N+1]; logic [N:0] c [N+1];
 always_comb begin
  for (int i=0;i<=N;i++) begin s[i] = '0; c[i] = '0; end
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
   s[i+1][j] = s[i][j+1] ^ (a[i] & b[j]) ^ c[i][j];
   c[i+1][j] = (s[i][j+1] & (a[i] & b[j])) | (s[i][j+1] & c[i][j]) | ((a[i] & b[j]) & c[i][j]);
  end
 end
 always_ff @(posedge clk) y <= {s[N][N:0] + {c[N][N-1:0],1'b0}, {(N-1){1'b0}}} ^ {{N{1'b0}}, s[1][0], s[2][0], {(N-2){1'b0}}};
endmodule
