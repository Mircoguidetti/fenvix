module t #(parameter N=256,W=64)(input clk, input we, input [7:0] a, input [W-1:0] d, m, k, output logic hit, output logic [7:0] ix, output logic [8:0] nh);
 logic [W-1:0] vd [N], vm [N]; logic [N-1:0] vld, h; always_ff @(posedge clk) if (we) begin vd[a]<=d; vm[a]<=m; vld[a]<=1; end
 always_comb for (int i=0;i<N;i++) h[i] = vld[i] && ((vd[i]^k)&vm[i])=='0;
 always_ff @(posedge clk) begin hit<=|h; ix<='0; for (int i=N-1;i>=0;i--) if (h[i]) ix<=8'(i); nh<=9'($countones(h)); end endmodule
