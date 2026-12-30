module t02 #(parameter int W = 512) (input logic clk, rst_n, v, sop, input logic [W-1:0] d, output logic [31:0] crc, output logic [W-1:0] sc);
  function automatic logic [31:0] nx(input logic [31:0] c, input logic [W-1:0] x); logic [31:0] r; r = c; for (int i = 0; i < W; i++) r = {1'b0, r[31:1]} ^ ((r[0] ^ x[i]) ? 32'hEDB88320 : 32'h0); return r; endfunction
  logic [57:0] s; function automatic logic [W+57:0] scr(input logic [57:0] s, input logic [W-1:0] x); logic [57:0] t; logic [W-1:0] o; t = s; for (int i = 0; i < W; i++) begin o[i] = x[i] ^ t[38] ^ t[57]; t = {t[56:0], o[i]}; end return {t, o}; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin crc <= '1; s <= '1; sc <= '0; end else if (v) begin crc <= nx(sop ? 32'hffffffff : crc, d); {s, sc} <= scr(s, d); end
endmodule
