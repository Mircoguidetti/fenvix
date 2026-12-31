module t #(parameter S=256,W=16)(input clk, rst, input [7:0] s, input hit, input [3:0] hw, output logic [3:0] vic);
 logic [W-2:0] tr [S]; function automatic logic [3:0] fv(input logic [W-2:0] t); int n; n=0; for (int l=3;l>=0;l--) begin fv[l]=t[n]; n=2*n+1+t[n]; end endfunction
 function automatic logic [W-2:0] up(input logic [W-2:0] t, input logic [3:0] w); int n; n=0; up=t; for (int l=3;l>=0;l--) begin up[n]=~w[l]; n=2*n+1+w[l]; end endfunction
 assign vic=fv(tr[s]); always_ff @(posedge clk) if (rst) for (int i=0;i<S;i++) tr[i]<='0; else tr[s]<=up(tr[s], hit?hw:vic); endmodule
