module prienc #(parameter N=128)(input clk, input [N-1:0] r, output logic [$clog2(N)-1:0] i, output logic v, output logic [N-1:0] oh, th, output logic [7:0] pc);
 always_comb begin i=0; v=0; for(int k=N-1;k>=0;k--) if(r[k]) begin i=k; v=1; end end always_comb begin oh='0; for(int k=0;k<N;k++) if(r[k]) begin oh[k]=1; break; end end
 always_comb begin th[0]=r[0]; for(int k=1;k<N;k++) th[k]=th[k-1]|r[k]; end always_ff @(posedge clk) begin automatic logic [7:0] c=0; for(int k=0;k<N;k++) c+=r[k]; pc<=c; end
endmodule
