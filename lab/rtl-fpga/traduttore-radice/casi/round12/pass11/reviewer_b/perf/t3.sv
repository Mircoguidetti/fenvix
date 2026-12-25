// top=t
module t #(N=16)(input clk, rst, st, input [31:0] a, d, la, input [3:0] be, output logic [31:0] q, output logic [3:0] hit); logic [N-1:0] v; logic [31:0] ad[N], dd[N]; logic [3:0] b[N]; logic [3:0] p; always_ff @(posedge clk) if (rst) begin v<=0; p<=0; end else if (st) begin v[p]<=1; ad[p]<=a; dd[p]<=d; b[p]<=be; p<=p+1; end
 always_comb begin q='0; hit='0; for (int k=0;k<N;k++) begin automatic logic [3:0] i=p+4'(k); if (v[i]&&ad[i][31:2]==la[31:2]) for (int j=0;j<4;j++) if (b[i][j]) begin q[8*j+:8]=dd[i][8*j+:8]; hit[j]=1; end end end endmodule
