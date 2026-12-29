// sorting network, max index with signed, recursion through function automatic
module ls2 #(parameter N=8)(input clk,input signed [N-1:0][7:0] x,output logic signed [7:0] s[N],output logic [2:0] ix, output logic signed [10:0] sum);
  logic signed [7:0] t[N+1][N];
  always_comb begin for(int i=0;i<N;i++) t[0][i]=x[i];
    for(int r=0;r<N;r++) begin for(int i=0;i<N;i++) t[r+1][i]=t[r][i];
      for(int i=r%2;i+1<N;i+=2) if(t[r][i]>t[r][i+1]) begin t[r+1][i]=t[r][i+1]; t[r+1][i+1]=t[r][i]; end end end
  logic signed [7:0] best; logic [2:0] bi;
  always_comb begin best=$signed(x[0]); bi=0; for(int i=1;i<N;i++) if($signed(x[i])>best) begin best=x[i]; bi=i[2:0]; end end
  always_ff @(posedge clk) begin s<=t[N]; ix<=bi; sum<=0; for(int i=0;i<N;i++) sum <= sum + 11'(signed'(x[i])); end
endmodule
