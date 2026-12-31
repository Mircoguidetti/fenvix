//C c06 clk=2
// CRC32 over 128 bits, scrambler, SECDED 64 encoder/decoder
package cp; function automatic logic [31:0] crc(input logic [31:0] c, input logic [127:0] d, input logic [15:0] k); crc = c; for (int b = 0; b < 16; b++) if (k[b]) for (int i = 0; i < 8; i++) crc = {1'b0, crc[31:1]} ^ (32'hEDB88320 & {32{crc[0] ^ d[8*b+i]}}); endfunction
 function automatic logic [7:0] enc(input logic [63:0] d); logic [71:0] cw; int j; cw = '0; j = 0; for (int i = 1; i < 72; i++) if ((i & (i-1)) != 0) begin cw[i] = d[j]; j++; end for (int p = 0; p < 7; p++) begin enc[p] = 0; for (int i = 1; i < 72; i++) if (i[p]) enc[p] ^= cw[i]; end enc[7] = ^d ^ ^enc[6:0]; endfunction
 function automatic logic [63:0] fix(input logic [63:0] d, input logic [6:0] s); int j; fix = d; j = 0; for (int i = 1; i < 72; i++) if (i & (i-1)) begin if (s == 7'(i)) fix[j] = ~d[j]; j++; end endfunction endpackage
module c06 import cp::*; (input clk, rst_n, sop, v, input [127:0] d, input [15:0] k, output logic [31:0] c, output logic [127:0] sc, input [63:0] wd, input [71:0] rx, output logic [71:0] tx, output logic [63:0] rd, output logic ce, ue);
  logic [57:0] l; logic [7:0] sy; 
  always_comb begin sy = enc(rx[63:0]) ^ rx[71:64]; sy[7] = ^rx; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '1; l <= '1; end else if (v) begin automatic logic [57:0] s = l; c <= crc(sop ? '1 : c, d, k); for (int i = 0; i < 128; i++) begin sc[i] <= d[i] ^ s[57] ^ s[38]; s = {s[56:0], s[57] ^ s[38]}; end l <= s; end
  always_ff @(posedge clk) begin tx <= {enc(wd), wd}; rd <= sy[7] ? fix(rx[63:0], sy[6:0]) : rx[63:0]; ce <= sy[7]; ue <= ~sy[7] & |sy[6:0]; end
endmodule
