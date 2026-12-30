// crc32 over 512 bits in one clock with byte count, and lfsr scrambler of 64 bits per clock
module t05 (input logic clk, rst, input logic [511:0] d, input logic [5:0] n, input logic v, output logic [31:0] crc, output logic [63:0] scr); logic [57:0] l;
  function automatic logic [31:0] b8(logic [31:0] c, logic [7:0] x); logic [31:0] r; r = c; for (int i = 0; i < 8; i++) r = r[0] ^ x[i] ? (r >> 1) ^ 32'hEDB88320 : r >> 1; return r; endfunction
  logic [31:0] nx; logic [57:0] ln; always_comb begin nx = crc; for (int i = 0; i < 64; i++) if (i <= n) nx = b8(nx, d[8*i +: 8]); end
  always_comb begin ln = l; for (int i = 0; i < 64; i++) begin scr[i] = d[i] ^ ln[57] ^ ln[38]; ln = {ln[56:0], scr[i]}; end end
  always_ff @(posedge clk) if (rst) begin crc <= '1; l <= '1; end else if (v) begin crc <= nx; l <= ln; end
endmodule
