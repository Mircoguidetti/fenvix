// top e1_rowf
// top e1_shft
// top e1_cast
// top e1_minus
// top e1_wbuf
// top e1_masked
// functions with local arrays of wide rows, filled a lane at a time
module e1_rowf #(parameter N=8)(input logic clk, input logic [N-1:0][15:0] d, input logic [2:0] k, output logic [N-1:0][15:0] q, output logic [15:0] mx);
 function automatic logic [N-1:0][15:0] tr(input logic [N-1:0][15:0] x, input logic [2:0] k); logic [N-1:0][15:0] s [4];
  for (int i=0;i<N;i++) s[0][i]=x[i]; for (int t=1;t<4;t++) for (int i=0;i<N;i++) begin s[t][i]= k[t-1] ? s[t-1][(i+(1<<(t-1)))%N] : s[t-1][i]; if (s[t][i][15]) s[t][i][7:0]=~s[t][i][7:0]; end
  for (int i=0;i<N;i++) tr[i]=s[3][i]; endfunction
 function automatic logic [15:0] mxf(input logic [N-1:0][15:0] x); logic [N-1:0][15:0] s [2]; s[0]=x; s[1]='0; for (int l=N/2;l>0;l/=2) begin for (int i=0;i<l;i++) s[1][i]=s[0][2*i]>s[0][2*i+1]?s[0][2*i]:s[0][2*i+1]; s[0]=s[1]; end return s[0][0]; endfunction
 always_ff @(posedge clk) begin q<=tr(d,k); mx<=mxf(d); end
endmodule
// row aligner with 512 bit rows, byte masks, partial fields and variable lane in the middle
module e1_shft #(parameter B=32)(input logic clk, input logic [B*8-1:0] d, input logic [4:0] off, len, input logic en, input logic [1:0] w, output logic [B*8-1:0] q, output logic [B-1:0] v, output logic [7:0] pk);
 logic [B-1:0][8:0] r [3], n [3];
 always_comb begin n=r; if (en) for (int i=0;i<B;i++) begin automatic int j=i+int'(off); if (i<=len) begin if (j<B) n[w%3][j]={1'b1,d[8*i+:8]}; else n[(w+1)%3][j-B]={1'b1,d[8*i+:8]}; end end
  if (n[0][3][8]) n[0][3][7:4]=n[1][3][3:0]; if (&w) begin n[2]=n[0]; n[2][off]=9'h1a5; n[2][0][8]=~n[2][1][8]; end end
 always_ff @(posedge clk) r<=n; for (genvar i=0;i<B;i++) assign q[8*i+:8]=r[0][i][7:0]^r[2][i][7:0], v[i]=r[1][i][8]; assign pk=n[2][off][7:0];
endmodule
module e1_cast(input logic clk, input logic signed [3:0][7:0] w, input logic [2:0] s, output logic [31:0] a,b, output logic [15:0] c, output logic [39:0] e, output logic [31:0] f, output logic signed [15:0] g);
 always_ff @(posedge clk) begin a<=32'(w>>>s); b<=32'(w/3); c<=16'(w>>>4); e<=40'(w); f<=32'(w)>>>s; g<=32'(signed'(w[3]))*w[2]; end
endmodule
module e1_minus(input logic clk,rst, input logic [15:0] rq, input logic [15:0][7:0] pr, output logic [15:0] gn, output logic [3:0] ix, output logic nn);
 int best; logic signed [4:0] w; always_comb begin best=-1; for (int i=0;i<16;i++) if (rq[i] && (best<0 || pr[i]>pr[best])) best=i; gn='0; if (best>=0) gn[best]=1'b1; nn=best==-1; ix=4'(best); end
endmodule
// fifo of wide words assembled from narrow beats, with element of element
module e1_wbuf(input logic clk,rst_n,iv, input logic [63:0] id, input logic il, output logic ir,ov, input logic or_, output logic [511:0] od, output logic [7:0] ok);
 logic [7:0][63:0] m [2]; logic [1:0][7:0] k; logic [2:0] c; logic wp,rp; logic [1:0] f; assign ir=!f[wp], ov=f[rp], od=m[rp], ok=k[rp];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin k<='0; c<=0; wp<=0; rp<=0; f<=0; end else begin if (ov&or_) begin f[rp]<=0; k[rp]<='0; rp<=~rp; end if (iv&ir) begin m[wp][c]<=id; k[wp][c]<=1; c<=c+1; if (il||&c) begin f[wp]<=1; wp<=~wp; c<=0; end end end
endmodule
module e1_masked(input logic clk, input logic [3:0] a, input logic [7:0][15:0] d, input logic [7:0] m, input logic [1:0] op, output logic [7:0][15:0] q);
 logic [7:0][15:0] r [16]; logic [7:0][15:0] o; always_comb begin o=r[a]; for (int i=0;i<8;i++) unique0 case (1'b1) !m[i]: ; op==0: o[i]=d[i]; op==1: o[i]=o[i]+d[i]; op==2: o[i][15-:8]=o[(i+1)%8][7:0]; endcase end
 always_ff @(posedge clk) begin r[a]<=o; if (op==3) for (int i=0;i<8;i+=2) if (m[i]) r[a][i][0+:4]<=r[a^1][i+1][4+:4]; q<=r[a]; end
endmodule
