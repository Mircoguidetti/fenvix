// CRC32 parallel, LFSR, scrambler, hamming ECC encode/decode, gray, barrel - functions with loops in package given params
module d03 #(parameter DW = 32) (input logic clk, rst, input logic v, input logic [DW-1:0] d, input logic [6:0] flip, output logic [31:0] crc, output logic [DW-1:0] q, output logic se, de, output logic [22:0] lf);
  localparam int PW = 6;
  function automatic logic [31:0] cn(logic [31:0] c, logic [DW-1:0] x); logic f; for (int i = DW-1; i >= 0; i--) begin f = c[31] ^ x[i]; c = {c[30:0], 1'b0} ^ (f ? 32'h04c11db7 : 0); end return c; endfunction
  function automatic int pos(int i); int p = 1, k = -1; while (k < i) begin if ((p & (p - 1)) != 0) k++; p++; end return p - 1; endfunction
  logic [38:0] cw, rx; logic [38:0] st; logic [5:0] sy; logic [PW:0] pr;
  for (genvar i = 0; i < DW; i++) begin : g assign cw[pos(i)] = d[i]; assign q[i] = rx[pos(i)] ^ (sy == pos(i) && se); end
  for (genvar p = 0; p < PW; p++) begin : h logic x; always_comb begin x = 0; for (int i = 0; i < DW; i++) if ((pos(i) >> p) & 1) x ^= d[i]; end assign cw[1 << p] = x; end
  assign cw[0] = ^cw[38:1];
  always_comb begin rx = st; if (flip < 39) rx[flip] = ~st[flip]; sy = 0; for (int i = 1; i < 39; i++) if (rx[i]) sy ^= 6'(i); se = ^rx; de = !se && sy != 0; end
  always_ff @(posedge clk) begin if (rst) begin crc <= '1; lf <= 23'h1; end else if (v) begin crc <= cn(crc, d); st <= cw; for (int i = 0; i < 4; i++) lf = {lf[21:0], lf[22] ^ lf[17]}; end end
endmodule
