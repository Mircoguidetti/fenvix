module t(clk, rst, req, wt, gnt, sel, any, sum); parameter N = 6; parameter W = 5; input clk, rst; input [N-1:0] req; input [N*W-1:0] wt; output [N-1:0] gnt; output [2:0] sel; output any; output [W+2:0] sum;
 reg [N-1:0] gnt; reg [2:0] sel, last; reg any; reg [W+2:0] sum; integer i, j; reg [W-1:0] best;
 always @(posedge clk or posedge rst) if (rst) begin gnt <= 0; last <= 0; any <= 0; sel <= 0; sum <= 0; end else begin : arb
   gnt <= 0; any <= 0; best = 0; sum <= 0;
   begin : scan for (i = 0; i < N; i = i + 1) begin : one for (j = 0; j < 2; j = j + 1) begin if (j > last) disable one; if (req[(i + last + j) % N] && wt[((i + last + j) % N)*W +: W] > best) begin best = wt[((i + last + j) % N)*W +: W]; sel <= (i + last + j) % N; last <= (i + last + j) % N; any <= 1; gnt <= 0; gnt[(i + last + j) % N] <= 1; if (best == {W{1'b1}}) disable scan; end end sum <= best + i; end end
 end
endmodule
