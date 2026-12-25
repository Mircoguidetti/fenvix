// top=t
module t #(N=640)(input clk, en, input [7:0] p, output logic [7:0] m); logic [7:0] l0[N], l1[N], l2[3]; always_ff @(posedge clk) if (en) begin l0[0]<=p; for (int i=1;i<N;i++) l0[i]<=l0[i-1]; l1[0]<=l0[N-1]; for (int i=1;i<N;i++) l1[i]<=l1[i-1]; l2[0]<=l1[N-1]; l2[1]<=l2[0]; l2[2]<=l2[1]; end
 always_ff @(posedge clk) begin logic [7:0] w[9]; logic [7:0] x; for (int i=0;i<3;i++) begin w[i]=l0[i]; w[3+i]=l1[i]; w[6+i]=l2[i]; end for (int i=0;i<9;i++) for (int j=0;j<8-i;j++) if (w[j]>w[j+1]) begin x=w[j]; w[j]=w[j+1]; w[j+1]=x; end m<=w[4]; end endmodule
