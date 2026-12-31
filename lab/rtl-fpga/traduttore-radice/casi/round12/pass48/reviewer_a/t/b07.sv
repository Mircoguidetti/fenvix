// 1024 bit crc32 in one tick, and lfsr scrambler, popcount
module t #(W=1024)(input logic clk, rst, v, input logic [W-1:0] d, output logic [31:0] crc, output logic [W-1:0] s, output logic [10:0] pc, output logic [9:0] lz);
  function automatic logic [31:0] nx(input logic [31:0] c, input logic [W-1:0] x); nx = c; for (int i = 0; i < W; i++) nx = {nx[30:0], 1'b0} ^ ((nx[31] ^ x[i]) ? 32'h04C11DB7 : 32'h0); endfunction
  logic [57:0] l; logic [57:0] ln; logic [W-1:0] so;
  always_comb begin ln = l; for (int i = 0; i < W; i++) begin so[i] = d[i] ^ ln[57] ^ ln[38]; ln = {ln[56:0], so[i]}; end end
  always_ff @(posedge clk) if (rst) begin crc <= '1; l <= '1; end else if (v) begin crc <= nx(crc, d); l <= ln; s <= so; pc <= $countones(d); lz <= '1; for (int i = 0; i < W; i++) if (d[i]) lz <= 10'(W - 1 - i); end
endmodule
