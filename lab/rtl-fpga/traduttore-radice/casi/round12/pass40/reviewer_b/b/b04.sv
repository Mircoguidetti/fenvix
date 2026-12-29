// wide adder tree, signed, 32 lanes with popcount, mask, pipeline
module b04 #(parameter N=32,W=8)(input clk, input rst, input en, input [N-1:0] msk, input signed [N-1:0][W-1:0] a, b, input clr, output logic signed [31:0] acc, output logic [5:0] cnt, output logic ovf);
 localparam L=$clog2(N); logic signed [31:0] t [0:L][0:N-1]; logic [L:0] v; logic signed [2*W-1:0] pr [N];
 always_ff @(posedge clk) if (en) for (int i=0;i<N;i++) pr[i] <= msk[i] ? $signed(a[i])*$signed(b[i]) : '0;
 always_comb for (int i=0;i<N;i++) t[0][i]=32'(pr[i]);
 for (genvar l=1;l<=L;l++) for (genvar i=0;i<(N>>l);i++) always_ff @(posedge clk) t[l][i] <= t[l-1][2*i]+t[l-1][2*i+1];
 always_ff @(posedge clk) if (rst) v<='0; else v<={v[L-1:0],en};
 logic signed [32:0] nx; assign nx = {acc[31],acc}+{t[L][0][31],t[L][0]};
 always_ff @(posedge clk) if (rst|clr) begin acc<='0; ovf<=0; end else if (v[L]) begin if (nx[32]!=nx[31]) begin acc <= nx[32]?32'sh8000_0000:32'sh7fff_ffff; ovf<=1; end else acc<=nx[31:0]; end
 always_comb cnt=$countones(msk);
endmodule
