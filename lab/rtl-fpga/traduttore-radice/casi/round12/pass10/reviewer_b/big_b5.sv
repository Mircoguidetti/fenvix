module b5 #(parameter D=64, W=72)(input clk, rst, input push, pop, input [W-1:0] di, input [8:0] be, output logic [W-1:0] do_, output [7:0] lvl, output full, empty, input [5:0] sa, output [W-1:0] so, output logic [63:0] par);
 logic [D*W-1:0] mem; logic [6:0] wp, rp; assign lvl = 8'(7'(wp-rp)); assign full = lvl==D; assign empty = wp==rp;
 always_ff @(posedge clk) if (rst) begin wp<=0; rp<=0; end else begin if (push&&!full) begin wp<=wp+1; for (int b=0;b<9;b++) if (be[b]) mem[wp[5:0]*W + b*8 +: 8] <= di[b*8 +: 8]; end if (pop&&!empty) rp<=rp+1; end
 assign do_ = mem[rp[5:0]*W +: W]; assign so = mem[(D-1-sa)*W + (W-1) -: W];
 always_comb for (int i=0;i<D;i++) par[i] = ^mem[i*W +: W];
endmodule
