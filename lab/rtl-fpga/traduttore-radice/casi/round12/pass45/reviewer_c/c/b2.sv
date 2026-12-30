// top b2_hbm
// top b2_age
// top b2_ecc
// top b2_ref
module b2_hbm #(parameter Q=4,BK=4,tRCD=3,tRP=2,tRAS=5)(input logic clk,rst_n, input logic v, input logic [1:0] b, input logic [3:0] row, input logic [2:0] col, input logic wr, output logic rdy, output logic [2:0] cmd, output logic [1:0] cb, output logic [3:0] crow, output logic [2:0] ccol);
 typedef struct packed {logic v,wr; logic [1:0] b; logic [3:0] r; logic [2:0] c;} e_t; e_t q [Q]; logic [Q-1:0] age [Q];
 logic [3:0] or_ [BK]; logic [BK-1:0] op; logic [2:0] tm [BK]; logic [2:0] ras [BK];
 logic [Q-1:0] hit,miss,old; logic [Q-1:0] ch,cm; logic [1:0] fr;
 for (genvar i=0;i<Q;i++) begin : g always_comb begin hit[i]=q[i].v&&op[q[i].b]&&or_[q[i].b]==q[i].r&&tm[q[i].b]==0; miss[i]=q[i].v&&tm[q[i].b]==0&&!(op[q[i].b]&&or_[q[i].b]==q[i].r)&&(!op[q[i].b]||ras[q[i].b]==0); end
  assign ch[i]=hit[i]&&!(|(age[i]&hit)); assign cm[i]=miss[i]&&~|(age[i]&miss); assign old[i]=q[i].v; end
 assign rdy=~&old; always_comb begin priority casez (~old) 4'b???1: fr=0; 4'b??10: fr=1; 4'b?100: fr=2; default: fr=3; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q<='{default:'0}; age<='{default:'0}; op<='0; tm<='{BK{'0}}; ras<='{BK{'0}}; or_<='{default:4'h0}; cmd<=0; {cb,crow,ccol}<='0; end
 else begin cmd<=0;
  for (int k=0;k<BK;k++) begin if (tm[k]!=0) tm[k]<=tm[k]-1'b1; if (ras[k]!=0) ras[k]<=ras[k]-1'b1; end
  if (|ch) begin for (int i=0;i<Q;i++) if (ch[i]) begin cmd<= q[i].wr?3'd4:3'd3; cb<=q[i].b; ccol<=q[i].c; crow<=q[i].r; q[i].v<=0; for (int j=0;j<Q;j++) age[j][i]<=0; end end
  else if (|cm) for (int i=0;i<Q;i++) if (cm[i]) begin cb<=q[i].b; crow<=q[i].r; if (op[q[i].b]) begin cmd<=2; op[q[i].b]<=0; tm[q[i].b]<=3'(tRP); end else begin cmd<=1; op[q[i].b]<=1; or_[q[i].b]<=q[i].r; tm[q[i].b]<=3'(tRCD); ras[q[i].b]<=3'(tRAS); end end
  if (v&rdy) begin q[fr]<='{1'b1,wr,b,row,col}; age[fr]<=old & ~(|ch ? ch : '0); for (int j=0;j<Q;j++) if (j!=fr) age[j][fr]<=0; end
 end
endmodule
module b2_age #(parameter N=6)(input logic clk,rst, input logic [N-1:0] al, rq, output logic [N-1:0] g);
 logic m [N][N]; // upper triangle only
 always_comb for (int i=0;i<N;i++) begin g[i]=rq[i]; for (int j=0;j<N;j++) if (j!=i) g[i] &= ~(rq[j] & (j<i ? m[j][i] : ~m[i][j])); end
 for (genvar i=0;i<N;i++) for (genvar j=0;j<N;j++) if (j>i) begin : up always_ff @(posedge clk) if (rst) m[i][j]<=1'b1; else if (al[i]) m[i][j]<=1'b0; else if (al[j]) m[i][j]<=1'b1; end else begin : lo assign m[i][j]=1'b0; end
endmodule
module b2_ecc(input logic clk, input logic [63:0] d, input logic [71:0] e, output logic [71:0] c, output logic [63:0] q, output logic sb,db);
 function automatic logic [71:1] spread(input logic [63:0] x); int k; k=0; spread='0; for (int i=1;i<72;i++) if ((i&(i-1))!=0) spread[i]=x[k++]; endfunction
 function automatic logic [6:0] syn(input logic [71:1] x); syn='0; for (int i=1;i<72;i++) if (x[i]) syn ^= 7'(i); endfunction
 function automatic logic [63:0] gather(input logic [71:1] x); int k; k=0; for (int i=1;i<72;i++) if ((i&(i-1))!=0) begin gather[k]=x[i]; k++; end endfunction
 logic [71:0] w,r,f; logic [6:0] s;
 always_comb begin w={spread(d),1'b0}; s=syn(w[71:1]); for (int i=0;i<7;i++) w[1<<i]=s[i]; w[0]=^w[71:1]; end
 logic [6:0] t; always_comb begin r=c^e; t=syn(r[71:1]); f=r; if (^r && t<72) f[t]=~f[t]; end
 always_ff @(posedge clk) begin c<=w; q<=gather(f[71:1]); sb<=^r; db<=~^r&&t!=0; end
endmodule
module b2_ref(input logic clk,rst_n,idle,ack, output logic req,urg, output logic [3:0] pend);
 logic [6:0] t; wire tick=t==7'd99; always @(posedge clk or negedge rst_n) if (!rst_n) t<=0; else t<=tick?7'd0:t+7'd1;
 always @(posedge clk or negedge rst_n) if (!rst_n) pend<=0; else pend<=pend+(tick&&!(&pend))-(ack&&|pend); assign req=pend>0&&idle||urg; assign urg=pend>=4'd8;
endmodule
