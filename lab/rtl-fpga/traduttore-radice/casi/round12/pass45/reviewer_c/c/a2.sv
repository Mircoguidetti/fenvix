// top a2_csr
// top a2_cmp
// top a2_fifo2
// sparse: bitmap intersection with popcount rank, csr walker, two-write fifo
module a2_csr #(parameter N=16)(input logic clk, input logic [N-1:0] ma,mb, input logic [N-1:0][7:0] va,vb, input logic st, output logic signed [15:0] p, output logic v,busy, output logic [4:0] ia,ib);
 logic [N-1:0] m; logic [3:0] k;
 function automatic logic [4:0] rank(input logic [N-1:0] x, input logic [3:0] k); rank=0; for (int i=0;i<N;i++) if (i<k) rank += 5'(x[i]); endfunction
 always_comb begin k='0; for (int i=N-1;i>=0;i--) if (m[i]) k=4'(i); end
 assign ia=rank(ma,k), ib=rank(mb,k), busy=|m;
 always_ff @(posedge clk) begin v<=0; if (st) m<=ma&mb; else if (|m) begin m<=m&(m-1'b1); v<=1; p<=$signed(va[ia[3:0]])*$signed(vb[ib[3:0]]); end end
endmodule
module a2_cmp(input logic clk, input logic [7:0][15:0] key, input logic [7:0] vld, input logic [15:0] probe, output logic hit, multi, output logic [2:0] idx, output logic [7:0] oh, output logic [3:0] cnt);
 logic [7:0] h; always_comb foreach (h[i]) h[i] = vld[i] && key[i] ==? 16'b1???_10??_????_???? && key[i][15:4]==probe[15:4];
 always_ff @(posedge clk) begin hit<=|h; multi<=!$onehot0(h); oh<=h & -h; cnt<=4'($countones(h)); idx<='x;
  for (int i=0;i<8;i++) if (h[i]) begin idx<=3'(i); break; end end
endmodule
module a2_fifo2 #(parameter D=6, type T=struct packed{logic l; logic [6:0] d;})(input logic clk,rst, input logic [1:0] push, input T [1:0] di, input logic [1:0] pop, output T [1:0] do_, output logic [$clog2(D+1)-1:0] n, output logic ovf);
 T mem [D]; logic [$clog2(D)-1:0] wp,rp;
 function automatic logic [$clog2(D)-1:0] add(input logic [$clog2(D)-1:0] p, input int k); int t; t=int'(p)+k; return $bits(p)'(t>=D ? t-D : t); endfunction
 var int np; int nq; assign np = $countones(push), nq = $countones(pop);
 always_comb for (int i=0;i<2;i++) do_[i]=mem[add(rp,i)];
 always_ff @(posedge clk) if (rst) begin wp<=0; rp<=0; n<=0; ovf<=0; end else begin
   if (push[0]) mem[wp]<=di[0]; if (push[1]) mem[add(wp,int'(push[0]))]<=di[1];
   wp<=add(wp,np); rp<=add(rp,nq); n<=$bits(n)'(n+np-nq); ovf<=ovf | (int'(n)+np-nq > D); end
endmodule
