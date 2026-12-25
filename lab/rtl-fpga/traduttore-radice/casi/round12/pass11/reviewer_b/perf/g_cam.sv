// top=t
module t #(N=256,W=32)(input clk, rst, wr, inv, input [$clog2(N)-1:0] wa, input [W-1:0] wd, k, m, output logic hit, output logic [$clog2(N)-1:0] ix, output logic [N-1:0] mv); logic [W-1:0] tag[N]; logic [N-1:0] v;
 for (genvar i=0;i<N;i++) begin : e always_ff @(posedge clk) if (rst) v[i]<=0; else if (wr&&wa==i) begin v[i]<=!inv; tag[i]<=wd; end assign mv[i]=v[i]&&((tag[i]^k)&m)=='0; end
 always_comb begin hit=0; ix='0; for (int i=N-1;i>=0;i--) if (mv[i]) begin hit=1; ix=$bits(ix)'(i); end end endmodule
