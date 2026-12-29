module n4 #(parameter N=64)(input clk, rst, input lk, input [7:0] va, input fill, input [5:0] ix, output logic [5:0] vic, output logic hit);
 logic [N-2:0] pl; logic [N-1:0] v,h; logic [7:0] tg [N];
 always_comb begin for (int i=0;i<N;i++) h[i]=v[i]&&tg[i]==va; hit=|h; end always_comb begin begin int n; n=0; vic='0; for (int l=0;l<6;l++) begin vic[5-l]=pl[n]; n=2*n+1+int'(pl[n]); end end end
 always_ff @(posedge clk) if (rst) begin v<='0; pl<='0; end else begin if (fill) begin v[ix]<=1; tg[ix]<=va; end if (lk) for (int i=0;i<N;i++) if (h[i]) for (int l=0;l<6;l++) pl[(1<<l)-1+(i>>(6-l))]<=~i[5-l]; end
endmodule
