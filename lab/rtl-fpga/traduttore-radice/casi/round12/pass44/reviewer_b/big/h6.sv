module h6 #(parameter N=16)(input clk, input [N*N-1:0][7:0] a, b, output logic [N*N-1:0][19:0] y);
 always_comb begin y='0; for (int i=0;i<N;i++) for (int j=0;j<N;j++) for (int k=0;k<N;k++) y[i*N+j] = y[i*N+j] + a[i*N+k]*b[k*N+j]; end
endmodule
