module c07 #(parameter W=16)(input clk, rst, input go, sgn, input [W-1:0] n, d, output logic [W-1:0] q, r, output logic done, output logic [W/2-1:0] sq);
 logic [$clog2(W):0] c; logic [2*W:0] pr; logic [W-1:0] dv; logic nq,nr,busy; wire [W:0] df = pr[2*W-1:W-1] - {1'b0,dv};
 always_ff @(posedge clk) if (rst) begin busy<=0; done<=0; end else begin done<=0; if (go&&!busy) begin busy<=1; c<=W; pr<={{(W+1){1'b0}}, sgn&&n[W-1]?-n:n}; dv<=sgn&&d[W-1]?-d:d; nq<=sgn&&(n[W-1]^d[W-1])&&|d; nr<=sgn&&n[W-1]; end
  else if (busy) begin if (c!=0) begin c<=c-1; pr <= df[W] ? {pr[2*W-1:0],1'b0} : {df[W-1:0],pr[W-2:0],1'b1}; end else begin busy<=0; done<=1; q<=nq?-pr[W-1:0]:pr[W-1:0]; r<=nr?-pr[2*W-1:W]:pr[2*W-1:W]; end end end
 always_comb begin logic [W-1:0] x; logic [W-1:0] rt, bt; x=n; rt=0; bt = 1<<(W-2); for (int i=0;i<W/2;i++) begin if (x >= rt+bt) begin x -= rt+bt; rt=(rt>>1)+bt; end else rt>>=1; bt>>=2; end sq=rt[W/2-1:0]; end
endmodule
