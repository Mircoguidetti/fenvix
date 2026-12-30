module cg(input clk, en, te, output gclk); logic q; always_latch if (!clk) q = en | te; assign gclk = clk & q; endmodule
module bank #(parameter D = 16, W = 32)(input clk, ce, we, input [W/8-1:0] be, input [$clog2(D)-1:0] a, input [W-1:0] d, output logic [W-1:0] q);
 logic [W-1:0] m [D]; always_ff @(posedge clk) if (ce) begin if (we) begin for (int i = 0; i < W/8; i++) if (be[i]) m[a][i*8 +: 8] <= d[i*8 +: 8]; end else q <= m[a]; end endmodule
module x3 #(parameter B = 4)(input clk, rst_n, te, input [1:0] rq, input [1:0] we, input [1:0][5:0] ad, input [1:0][31:0] wd, input [1:0][3:0] be, output logic [1:0] gnt, output logic [1:0] rv, output logic [1:0][31:0] rd, input si, output so);
 logic [B-1:0] ce, bw, gc, pr; logic [B-1:0][3:0] ba, bb; logic [B-1:0][31:0] bd, bq; logic [1:0][1:0] sel;
 always_comb begin ce = '0; bw = '0; ba = 'x; bb = '0; bd = 'x; gnt = '0; for (int b = 0; b < B; b++) for (int k = 0; k < 2; k++) begin automatic int p = (k + pr[b]) % 2; if (rq[p] && ad[p][1:0] == b && !ce[b]) begin ce[b] = 1; gnt[p] = 1; bw[b] = we[p]; ba[b] = ad[p][5:2]; bb[b] = be[p]; bd[b] = wd[p]; end end end
 for (genvar g = 0; g < B; g++) begin : bk cg u(clk, ce[g], te, gc[g]); bank #(16, 32) m(gc[g], ce[g], bw[g], bb[g], ba[g], bd[g], bq[g]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pr <= '0; rv <= '0; sel <= '0; end else if (te) {pr, rv, sel} <= {pr[2:0], rv, sel, si}; else begin for (int b = 0; b < B; b++) if (ce[b]) pr[b] <= ~pr[b]; rv <= gnt & ~we; for (int p = 0; p < 2; p++) if (gnt[p]) sel[p] <= ad[p][1:0]; end
 assign so = pr[3]; always_comb for (int p = 0; p < 2; p++) rd[p] = rv[p] ? bq[sel[p]] : '0;
endmodule
