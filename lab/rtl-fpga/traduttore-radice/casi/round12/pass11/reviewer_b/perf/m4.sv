// top=t
module t #(N=128)(input clk, input [N-1:0] a, input [6:0] s, input [N-1:0] m, output logic [N-1:0] cmp, rot, rev, output logic [7:0] cnt); // compress / permute networks in one block
 always_comb begin int j; j=0; cmp='0; for (int i=0;i<N;i++) if (m[i]) begin cmp[j]=a[i]; j++; end end always_comb for (int i=0;i<N;i++) begin rot[i]=a[(i+s)%N]; rev[i]=a[N-1-i]^m[i]; end always_comb begin cnt=0; for (int i=0;i<N;i++) cnt+=m[i]; end endmodule
