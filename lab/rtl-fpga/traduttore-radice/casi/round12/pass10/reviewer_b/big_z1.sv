module z1 #(parameter N=32)(input clk, input [N-1:0] a, b, output logic [2*N-1:0] p); // partial products, added in a tree
 logic [2*N-1:0] pp [N]; always_comb for (int i=0;i<N;i++) begin pp[i]='0; for (int j=0;j<N;j++) pp[i][i+j] = a[j] & b[i]; end
 logic [2*N-1:0] s; always_comb begin s='0; for (int i=0;i<N;i++) s += pp[i]; end always_ff @(posedge clk) p<=s; endmodule
