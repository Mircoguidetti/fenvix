// width converter 32->8 and 8->32 with ready/valid, last, keep; uses casez & do-while & foreach
module t(input logic clk, rst_n, input logic [3:0][7:0] sd, input logic [3:0] sk, input logic sl, sv, output logic sr, output logic [7:0] bd, output logic bl, bv, input logic br, output logic [31:0] wd, output logic [3:0] wk, output logic wv, wl, input logic wr);
 logic [3:0][7:0] h; logic [3:0] k; logic l; logic [1:0] p; always_comb begin p = 0; casez (k) 4'b???1: p=0; 4'b??10: p=1; 4'b?100: p=2; 4'b1000: p=3; default: p=0; endcase end
 assign bv = |k, bd = h[p], bl = l & ((k & (k-1)) == 0), sr = ~|k | (br & ((k & (k-4'd1)) == 0));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin k<=0; l<=0; h<=0; end else if (sv & sr) begin k<=sk; l<=sl; h<=sd; end else if (bv&br) k <= k & (k-1);
 logic [1:0] c; wire bg = bv & br & (~wv|wr); always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c<=0; wv<=0; wl<=0; wk<=0; wd<=0; end else begin int i; if (wr) wv<=0; if (bg) begin i = 0; do begin if (i==c) begin wd[8*i+:8] <= bd; wk[i] <= 1; end else if (c==0) wk[i]<=0; i++; end while (i<4); c <= bl ? 0 : c+1; wv <= bl | &c; wl<=bl; end end endmodule
