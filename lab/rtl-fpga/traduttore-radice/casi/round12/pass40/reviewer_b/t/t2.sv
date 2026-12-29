module t2 #(parameter N=512)(input clk, input [N-1:0] r, output logic [$clog2(N)-1:0] lz, output logic [$clog2(N):0] pc, output logic v, output logic [N-1:0] th, output logic [N-1:0][3:0] pre);
 always_ff @(posedge clk) begin v<=0; for (int i=N-1;i>=0;i--) if (r[i]) begin lz<=i; v<=1; break; end end always_comb begin pc=0; for (int i=0;i<N;i++) pc+=r[i]; end
 always_comb begin th[0]=r[0]; for (int i=1;i<N;i++) th[i]=th[i-1]|r[i]; end always_comb begin logic [3:0] c; c=0; for (int i=0;i<N;i++) begin pre[i]=c; c=c+r[i]; end end endmodule
