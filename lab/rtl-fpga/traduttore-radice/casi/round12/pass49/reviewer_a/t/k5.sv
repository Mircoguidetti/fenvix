//TOP t
module t(input clk, input we, input [7:0] wa, input [63:0] k, input [63:0] mk, output logic hit, output logic [7:0] ix, output logic [8:0] cnt); logic [63:0] m [256], mm [256]; logic [255:0] v, h; always_ff @(posedge clk) begin if (we) begin m[wa] <= k; mm[wa] <= mk; v[wa] <= 1; end end
 always_comb begin for (int i=0;i<256;i++) h[i] = v[i] & ((m[i] ^ k) & mm[i]) == 0; ix = 0; for (int i=255;i>=0;i--) if (h[i]) ix = 8'(i); hit = |h; cnt = 0; for (int i=0;i<256;i++) cnt += 9'(h[i]); end endmodule
