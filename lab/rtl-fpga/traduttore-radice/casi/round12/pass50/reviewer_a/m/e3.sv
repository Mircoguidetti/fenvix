// double buffer with generate banks, conflict check, ECC-less scrub, unpacked struct array via localparam functions
module bank #(parameter D=8,W=16)(input clk, ce, we, input [$clog2(D)-1:0] a, input [W-1:0] d, output logic [W-1:0] q); (* ram_style="block" *) logic [W-1:0] m [D]; always_ff @(posedge clk) if (ce) begin if (we) begin m[a]<=d; q<=d; end else q<=m[a]; end endmodule
module t(input clk, rst, input [3:0] v, we, input [3:0][4:0] a, input [3:0][15:0] d, output logic [3:0] gnt, output logic [3:0][15:0] q);
 logic [3:0][1:0] bs, bd; logic [3:0] ce, bw; logic [3:0][2:0] ba; logic [3:0][15:0] di, qo; logic [3:0][3:0] hit; logic [1:0] rr;
 for (genvar b=0;b<4;b++) begin : g always_comb begin hit[b]='0; ce[b]=0; bw[b]=0; ba[b]='0; di[b]='0; bs[b]='0; for (int k=3;k>=0;k--) begin automatic logic [1:0] j=2'(k)+rr; if (v[j] && a[j][1:0]==b) begin hit[b]='0; hit[b][j]=1; ce[b]=1; bw[b]=we[j]; ba[b]=a[j][4:2]; di[b]=d[j]; bs[b]=j; end end end bank u(clk,ce[b],bw[b],ba[b],di[b],qo[b]); end
 always_comb begin gnt='0; foreach (hit[i]) gnt |= hit[i]; end
 always_ff @(posedge clk) if (rst) begin rr<=0; bd<='0; end else begin rr<=rr+1; for (int i=0;i<4;i++) if (gnt[i]) bd[i]<=a[i][1:0]; end
 always_comb for (int i=0;i<4;i++) q[i]=qo[bd[i]];
endmodule
