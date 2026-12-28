module div_seq #(parameter W=16)(input clk, rst_n, start, sgn, input [W-1:0] n,d, output logic busy, done, output logic [W-1:0] q, r);
  logic [W-1:0] dd, qq; logic [W:0] rr; logic [$clog2(W+1)-1:0] c; logic nq,nr; wire [W:0] t={rr[W-1:0],qq[W-1]}-{1'b0,dd};
  always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin busy<=0; done<=0; q<=0; r<=0; {nq,nr,c,dd,qq,rr}<='0; end else begin done<=0; if(start&~busy) begin busy<=1; c<=W; nq<=sgn&(n[W-1]^d[W-1]); nr<=sgn&n[W-1]; qq<=(sgn&n[W-1])?-n:n; dd<=(sgn&&d[W-1])?~d+1:d; rr<=0; end
   else if(busy) begin if(c==0) begin busy<=0; done<=1; q<=nq?-qq:qq; r<=nr?-rr[W-1:0]:rr[W-1:0]; end else begin c<=c-1; if(t[W]) begin rr<={rr[W-1:0],qq[W-1]}; qq<={qq[W-2:0],1'b0}; end else begin rr<=t; qq<={qq[W-2:0],1'b1}; end end end end
endmodule
