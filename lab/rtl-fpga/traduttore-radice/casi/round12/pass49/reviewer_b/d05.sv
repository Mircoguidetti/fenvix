//C clk=2
// sha256 round + message schedule, K table by function
module d05(input clk, input ld, en, input [511:0] blk, input [255:0] iv, output logic [255:0] h, output logic [5:0] t, output done);
 function automatic [31:0] ror(input [31:0] x, input int n); return (x >> n) | (x << (32 - n)); endfunction
 localparam logic [0:7][31:0] K = {32'h428a2f98, 32'h71374491, 32'hb5c0fbcf, 32'he9b5dba5, 32'h3956c25b, 32'h59f111f1, 32'h923f82a4, 32'hab1c5ed5};
 logic [31:0] w [0:15], a [8]; logic [31:0] t1, t2, nw; wire [31:0] s0 = ror(w[1], 7) ^ ror(w[1], 18) ^ (w[1] >> 3), s1 = ror(w[14], 17) ^ ror(w[14], 19) ^ (w[14] >> 10);
 always_comb begin nw = w[0] + s0 + w[9] + s1; t1 = a[7] + (ror(a[4], 6) ^ ror(a[4], 11) ^ ror(a[4], 25)) + ((a[4] & a[5]) ^ (~a[4] & a[6])) + K[t[2:0]] + w[0]; t2 = (ror(a[0], 2) ^ ror(a[0], 13) ^ ror(a[0], 22)) + ((a[0] & a[1]) ^ (a[0] & a[2]) ^ (a[1] & a[2])); end
 always_ff @(posedge clk) if (ld) begin for (int i = 0; i < 16; i++) w[i] <= blk[511 - 32 * i -: 32]; {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]} <= iv; t <= 0; end else if (en) begin w[15] <= nw; w[0:14] <= w[1:15]; a[1:7] <= a[0:6]; a[4] <= a[3] + t1; a[0] <= t1 + t2; t <= t + 1; end
 always_comb for (int i = 0; i < 8; i++) h[255 - 32 * i -: 32] = a[i] + iv[255 - 32 * i -: 32]; assign done = &t;
endmodule
