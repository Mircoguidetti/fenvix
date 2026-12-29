module n1 #(parameter N=8)(input clk, rst, input lk, input [N-1:0] h, output logic [2:0] vic);
 logic [N-2:0] pl;
 always_comb begin int n; n=0; vic='0; for (int l=0;l<3;l++) begin vic[2-l]=pl[n]; n=2*n+1+int'(pl[n]); end end
 always_ff @(posedge clk) if (rst) pl<='0; else if (lk) for (int i=0;i<N;i++) if (h[i]) for (int l=0;l<3;l++) pl[(1<<l)-1+(i>>(3-l))]<=~i[2-l];
endmodule
