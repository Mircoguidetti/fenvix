module noc #(parameter P=16,W=64)(input logic clk,rst, input logic [P-1:0] iv, input logic [P-1:0][W-1:0] id, input logic [P-1:0][$clog2(P)-1:0] dst, output logic [P-1:0] ir, output logic [P-1:0] ov, output logic [P-1:0][W-1:0] od, input logic [P-1:0] orr);
 logic [W+$clog2(P)-1:0] fm [P][4]; logic [2:0] cnt [P]; logic [1:0] wp[P], rp[P]; logic [P-1:0][P-1:0] rq, gt; logic [$clog2(P)-1:0] last [P]; logic [P-1:0] pop;
 logic [P-1:0][W-1:0] hd; logic [P-1:0][$clog2(P)-1:0] hdst;
 for (genvar i=0;i<P;i++) begin : in
  assign ir[i]=cnt[i]!=4; assign {hdst[i],hd[i]}=fm[i][rp[i]];
  always_ff @(posedge clk) begin if (iv[i]&ir[i]) fm[i][wp[i]]<={dst[i],id[i]}; if (rst) begin cnt[i]<=0; wp[i]<=0; rp[i]<=0; end else begin cnt[i]<=cnt[i]+3'(iv[i]&ir[i])-3'(pop[i]); wp[i]<=wp[i]+2'(iv[i]&ir[i]); rp[i]<=rp[i]+2'(pop[i]); end end
 end
 for (genvar o=0;o<P;o++) begin : ou
  for (genvar i=0;i<P;i++) assign rq[o][i]=cnt[i]!=0 && hdst[i]==o;
  always_comb begin gt[o]='0; for (int k=1;k<=P;k++) begin automatic logic [$clog2(P)-1:0] j; j = last[o]+k; if (rq[o][j] && gt[o]=='0) gt[o][j]=1; end end
  always_comb begin od[o]='0; for (int i=0;i<P;i++) if (gt[o][i]) od[o]=hd[i]; end
  assign ov[o]=|rq[o];
  always_ff @(posedge clk) if (rst) last[o]<='0; else if (ov[o]&orr[o]) for (int i=0;i<P;i++) if (gt[o][i]) last[o]<=i;
 end
 always_comb for (int i=0;i<P;i++) begin pop[i]=0; for (int o=0;o<P;o++) pop[i]|=gt[o][i]&orr[o]; end
endmodule
