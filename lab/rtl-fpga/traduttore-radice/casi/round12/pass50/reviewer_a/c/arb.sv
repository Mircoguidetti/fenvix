module t #(parameter N=5)(input clk, rst_n, input [N-1:0] req, input [N-1:0][2:0] pri, input rdy, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output logic v);
 logic [N-1:0] mask, mr, p, best; logic [2:0] hi;
 always_comb begin hi='0; for (int i=0;i<N;i++) if (req[i] && pri[i]>hi) hi=pri[i]; foreach (best[i]) best[i] = req[i] & (pri[i]==hi);
  mr = best & mask; p = mr!=0 ? mr & -mr : best & (~best+1'b1); gnt = rdy ? p : '0; v=|p; idx='x; unique case (1'b1) p[0]: idx=0; p[1]: idx=1; p[2]: idx=2; p[3]: idx=3; p[4]: idx=4; default: idx='0; endcase end
 always_ff @(posedge clk, negedge rst_n) if (~rst_n) mask <= '1; else if (v & rdy) mask <= ~((p - 1'b1) | p);
 a1: assert property (@(posedge clk) disable iff (!rst_n) $onehot0(gnt));
endmodule
