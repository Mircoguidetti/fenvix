// loops with break/continue over 512+ bit vectors, find-first with masks, bitmap allocator with two ports, page walker, moving window writes on wide regs
module o2 #(parameter int P = 576) (input logic clk, rst_n, input logic [1:0] al, input logic fr, input logic [9:0] fi, output logic [1:0] ok, output logic [1:0][9:0] id, output logic [9:0] cnt, input logic lw, input logic hs, input logic [1:0] ln, input logic [63:0] ld, input logic [7:0] lbe, output logic [63:0] lo, output logic [15:0] sig);
  logic [P-1:0] bm, bn;
  always_comb begin bn = bm; ok = '0; id = '0; for (int p = 0; p < 2; p++) if (al[p]) for (int w = 0; w < P/64; w++) begin if (&bn[w*64 +: 64]) continue; for (int b = 0; b < 64; b++) if (!bn[w*64 + b]) begin ok[p] = 1'b1; id[p] = 10'(w*64 + b); break; end bn[id[p]] = 1'b1; break; end if (fr && fi < P) bn[fi] = 1'b0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin bm <= {P{1'b0}} | 9'h1f0; cnt <= 5; end else begin bm <= bn; cnt <= cnt + 10'(ok[0]) + 10'(ok[1]) - 10'(fr && fi < P && bm[fi]); end
  logic [1:0][3:0][7:0][7:0] lb; always_ff @(posedge clk) if (lw) begin for (int b = 0; b < 8; b++) if (lbe[b]) lb[hs][ln][b] <= ld[b*8 +: 8]; else lb[~hs][ln][7-b] <= lb[hs][ln ^ 2'd1][b]; if (lbe == 8'h0f) lb[hs][{ln[1], 1'b1}][3:0] <= lb[!hs][ln][7:4]; end assign lo = lb[hs][ln];
  always_comb begin sig = 16'hffff; for (int h = 0; h < 2; h++) for (int l = 0; l < 4; l++) begin if (lb[h][l][0] == 8'h00) break; if (lb[h][l][1] == 8'hff) continue; sig = {sig[14:0], sig[15]} ^ {lb[h][l][3], lb[h][l][7]}; end end
endmodule
