// CRC32 over 512 bit, bitonic sort 32, popcount 4096, transposer 32x32x8, delay line 512x256
module misc (input logic clk, rst, input logic v, input logic [511:0] d, input logic [4095:0] big, output logic [31:0] crc, output logic [12:0] pc, output logic [31:0][15:0] srt, input logic row, input logic [4:0] ix, output logic [31:0][7:0] tq, output logic [255:0] dl);
 function automatic logic [31:0] crc_next(input logic [31:0] c, input logic [511:0] x); crc_next = c; for (int i = 511; i >= 0; i--) crc_next = {crc_next[30:0], 1'b0} ^ ((crc_next[31] ^ x[i]) ? 32'h04C11DB7 : 32'h0); endfunction
 always_ff @(posedge clk) if (rst) crc <= '1; else if (v) crc <= crc_next(crc, d);
 always_ff @(posedge clk) begin automatic int n = 0; for (int i = 0; i < 4096; i++) n += big[i]; pc <= n; end
 function automatic logic [31:0][15:0] bsort(input logic [31:0][15:0] x); logic [15:0] t; for (int k = 2; k <= 32; k *= 2) for (int j = k/2; j > 0; j /= 2) for (int i = 0; i < 32; i++) begin int l; l = i ^ j; if (l > i) if ((x[i] > x[l]) == ((i & k) == 0)) begin t = x[i]; x[i] = x[l]; x[l] = t; end end return x; endfunction
 always_ff @(posedge clk) if (v) srt <= bsort(d);
 logic [31:0][31:0][7:0] tr; always_ff @(posedge clk) if (v) begin if (row) tr[ix] <= d[255:0]; else for (int r = 0; r < 32; r++) tr[r][ix] <= d[8*r +: 8]; end
 always_comb for (int r = 0; r < 32; r++) tq[r] = row ? tr[r][ix] : tr[ix][r];
 logic [255:0] sr [512]; always_ff @(posedge clk) begin sr[0] <= d[511:256]; for (int i = 1; i < 512; i++) sr[i] <= sr[i-1]; end assign dl = sr[511];
endmodule
